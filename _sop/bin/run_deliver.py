#!/usr/bin/env python3

import argparse
import subprocess
import sys
import datetime
import time
import logging
import os
import re

AP = argparse.ArgumentParser(add_help=False)
AP.add_argument('--task-name', "-t", dest="task_name", 
                choices=["fm8_quartus", "fm8_vcst", "fm8_vcs",
                         "etools_dm6_elab", "etools_dm6_syn", 
                         "etools_dm8_elab", "etools_dm8_syn", 
                         "dm6_synenc", "dm6_vcs", "dm6_vcst", "all"],
                help="Give the name of the deliver task"
                )

AP.add_argument("--commit-id", "-id", dest="commit_id", default="HEAD",
                help="Commit ID or branch name based on which, deliver is created"
                )

AP.add_argument("--only-set-branch", dest="only_set_brach", action="store_true",
                help="Only set branch, and skip task running, used as first step in CI/CD"
                )

AP.add_argument("--skip-set-branch", dest="skip_set_branch", action="store_true",
                help="Skip setting branch, directly run task, used in CI/CD"
                )

AP.add_argument("--force-lfs-branch", dest="force_lfs_branch", 
                help="Specify and re-use an existing LFS branch"
                )

AP.add_argument("--dry-run", dest="dry_run", action="store_true",
                help="Just print comamnds, don't run"
                )

class DeliverTask:
    def __init__(self, name):
        self.name = name
        self.task_cmd = list()
        self.commit_cmd = list()
        self.logger = logging.getLogger(self.name)

    def AddTaskCmd(self, cmd):
        self.task_cmd.append(cmd)

    def AddCommitCmd(self, cmd):
        self.commit_cmd.append(cmd)

    def Run(self):
        os.chdir(os.environ['PROJECT_TEST'])
        for cmd in self.task_cmd:
            self.logger.info(" ".join(cmd))
            rslt = subprocess.run(cmd, check=True)
                


class DeliverBranchManager:
    def __init__(self, name, args):
        self.name = name
        self.args = args
        self.logger = logging.getLogger(self.name)

    def CheckHEADBranch(self):
        os.chdir(os.environ['PROJECT_SRC'])

        cmd = ["git", "rev-parse", "--abbrev-ref", "HEAD"]
        self.logger.info("Getting branch name of HEAD: {}".format(" ".join(cmd)))
        rslt = subprocess.run(cmd, stdout=subprocess.PIPE, text=True, check=True)
        self.logger.info("HEAD is on: {}".format(rslt.stdout.rstrip()))
        match = re.match(r"lfs_[0-9a-z_]+", rslt.stdout.rstrip())
        if match: 
            self.head_branch_name = match.group(0)
            self.logger.info("Current on LFS: {}".format(self.head_branch_name))
        else:
            self.head_branch_name = None
            self.logger.info("HEAD is not LFS branch")


    def GetLFSBranchName(self):
        cmd = ["git", "show", "-s", "--format=%cD", args.commit_id]
        self.logger.info("Get timestamp of {}: {}".format(args.commit_id, " ".join(cmd)))
        rslt = subprocess.run(cmd, stdout=subprocess.PIPE, text=True, check=True)

        cmd = ["date", "-d", rslt.stdout.rstrip(), "+%m%d"]
        self.logger.info("Extract timestamp: {}".format(" ".join(cmd)))
        rslt = subprocess.run(cmd, stdout=subprocess.PIPE, text=True, check=True)
        self.timestamp = rslt.stdout.rstrip()
        
        cmd = ["git", "rev-parse", args.commit_id]
        self.logger.info("Get commit hash of {}: {}".format(args.commit_id, " ".join(cmd)))
        rslt = subprocess.run(cmd, stdout=subprocess.PIPE, text=True, check=True)
        self.commit_hash = rslt.stdout[0:6]
        
        self.ts_hash = "{}_{}".format(self.timestamp, self.commit_hash)
        self.lfs_branch_name = "lfs_{}".format(self.ts_hash)

        cmd = ["git", "branch", "--list", self.lfs_branch_name]
        self.logger.info("check if {} exists: {}".format(self.lfs_branch_name, " ".join(cmd)))
        rslt = subprocess.run(cmd, stdout=subprocess.PIPE, text=True, check=True)
        if rslt.stdout.rstrip() :
            self.logger.info("{} exists".format(self.lfs_branch_name))
            self.lfs_branch_exist = True
        else:
            self.logger.info("{} doesn't exist, will create".format(self.lfs_branch_name))
            self.lfs_branch_exist = False
        

    def SwitchToLFSBranch(self):
        if self.args.force_lfs_branch:
            cmd = ["git", "checkout", self.args.force_lfs_branch]
            self.logger.info("Force to use {} as LFS branch: {}".format(self.args.force_lfs_branch, " ".join(cmd)))
            rslt = subprocess.run(cmd, check=True)
        elif self.head_branch_name != self.lfs_branch_name:
            if self.lfs_branch_exist:
                cmd = ["git", "checkout", self.lfs_branch_name]
                self.logger.info("checkout LFS branch: {}".format(" ".join(cmd)))
                rslt = subprocess.run(cmd, check=True)
            else:
                cmd = ["git", "checkout", "-b", self.lfs_branch_name, args.commit_id]
                self.logger.info("Create LFS branch: {}".format(" ".join(cmd)))
                rslt = subprocess.run(cmd, check=True)
        else:
            self.logger.info("already on LFS branch ({.lfs_branch_name})".format(self))
            

    def SetDeliverBranch(self):
        self.CheckHEADBranch()
        self.GetLFSBranchName()

        if self.args.skip_set_branch:
            self.logger.info("Skip setting branch, keep using {}".format(self.head_branch_name))
        else:
            self.SwitchToLFSBranch()


if __name__ == "__main__":
    import teelog
    ap = argparse.ArgumentParser(parents=[teelog.AP, AP],
                                 add_help=True)
    args = ap.parse_args()
    teelog.Setup(args)

    br_mng = DeliverBranchManager("moc_deliver", args)
    br_mng.SetDeliverBranch()
    rc_ts = br_mng.ts_hash

    if args.only_set_brach:
        sys.exit(0)


    fm8_quartus = DeliverTask("fm8_quartus")
    fm8_quartus.task_cmd.append(("make", "quartus_syn", "module=avs_top avs_top_bl avs_top_hp", "flow_cfg=intel_fm8", "-j", "6"))
    fm8_quartus.task_cmd.append( ("gzip", "intel_fm8/quartus/avs_top/resynthesis/avs_top.root_partition.vqm", "-c", ">", "avs_top_{}.root_partition.vqm.gz".format(rc_ts)) )
    fm8_quartus.task_cmd.append(("git", "add",
                                   "intel_fm8/quartus/avs_top",
                                   "intel_fm8/quartus/avs_top_bl",
                                   "intel_fm8/quartus/avs_top_hp"))
    fm8_quartus.task_cmd.append(("git", "commit",
                                   "intel_fm8/quartus/avs_top",
                                   "intel_fm8/quartus/avs_top_bl",
                                   "intel_fm8/quartus/avs_top_hp",
                                   "-m", "lfs: quartus_syn"))

    fm8_vcs = DeliverTask("fm8_vcs")
    fm8_vcs.task_cmd.append(("rm", "-rfv", "intel_fm8/vcs_sim_rtl/"))
    fm8_vcs.task_cmd.append(("rm", "-rfv", "intem_fm8/vericom/avs_top"))
    fm8_vcs.task_cmd.append(("rm", "-rfv", "fm8_vcs_sim_rtl_{}.tar.gz".format(rc_ts)))
    fm8_vcs.task_cmd.append(("make", "vlogan_elab", "module=avs_top", "flow_cfg=intel_fm8"))
    fm8_vcs.task_cmd.append(("make", "encrypt_rtl", "module=avs_top", "flow_cfg=intel_fm8", "output_dir=intel_fm8/vcs_sim_rtl"))

    fm8_vcs.task_cmd.append(("cp", "-r", "intel_fm8/vcs_sim_rtl", "fm8_vcs_sim_rtl_{}".format(rc_ts)))
    fm8_vcs.task_cmd.append(("tar", "zcvf", "fm8_vcs_sim_rtl_{}.tar.gz".format(rc_ts), "fm8_vcs_sim_rtl_{}".format(rc_ts)))
    fm8_vcs.task_cmd.append(("rm", "-rf", "fm8_vcs_sim_rtl_{}".format(rc_ts)))

    fm8_vcs.task_cmd.append(("git", "add", "intel_fm8/vcs_sim_rtl"))
    fm8_vcs.task_cmd.append(("git", "commit", "intel_fm8/vcs_sim_rtl", "-m", "lfs: FM8 vcs sim RTL"))

    fm8_vcst = DeliverTask("fm8_vcst")
    fm8_vcst.task_cmd.append(("rm", "-rf", "intel_fm8/vc_static"))
    fm8_vcst.task_cmd.append(("make", "vc_lint", "vc_rdc", "module=avs_top", "flow_cfg=intel_fm8", "bsub_mode=sync"))

    fm8_vcst.task_cmd.append(("git", "add", "intel_fm8/vc_static/*"))
    fm8_vcst.task_cmd.append(("git", "commit", "intel_fm8/vc_static/*", "-m", "lfs: FM8 vc_lint vc_rdc"))

    etools_dm6_elab = DeliverTask("etools_dm6_elab")
    etools_dm6_elab.task_cmd.append(("make", "etools_syn", "module=avs_top", "flow_cfg=intel_dm6"))
    etools_dm6_elab.task_cmd.append(("git", "add", "intel_dm6/etools/avs_top"))
    etools_dm6_elab.task_cmd.append(("git", "commit", "intel_dm6/etools/avs_top", "-m", "lfs: intel_dm6 etools elaborate"))

    etools_dm6_syn = DeliverTask("etools_dm6_syn")
    etools_dm6_syn.task_cmd.append(("make", "etools_syn", "module=avs_top", "flow_cfg=intel_dm6", "etools_full_syn=1"))
    etools_dm6_syn.task_cmd.append(("git", "add", "intel_dm6/etools/avs_top"))
    etools_dm6_syn.task_cmd.append(("git", "commit", "intel_dm6/etools/avs_top", "-m", "lfs: intel_dm6 etools full syn"))

    etools_dm8_elab = DeliverTask("etools_dm8_elab")
    etools_dm8_elab.task_cmd.append(("make", "etools_syn", "module=avs_top", "flow_cfg=intel_dm8"))
    etools_dm8_elab.task_cmd.append(("git", "add", "intel_dm8/etools/avs_top"))
    etools_dm8_elab.task_cmd.append(("git", "commit", "intel_dm8/etools/avs_top", "-m", "lfs: intel_dm8 etools elaborate"))

    etools_dm8_syn = DeliverTask("etools_dm8_syn")
    etools_dm8_syn.task_cmd.append(("make", "etools_syn", "module=avs_top", "flow_cfg=intel_dm8", "etools_full_syn=1"))
    etools_dm8_syn.task_cmd.append(("git", "add", "intel_dm8/etools/avs_top"))
    etools_dm8_syn.task_cmd.append(("git", "commit", "intel_dm8/etools/avs_top", "-m", "lfs: intel_dm8 etools full syn"))

    dm6_synenc = DeliverTask("dm6_synenc")
    dm6_synenc.task_cmd.append(("make", "synenc_rtl", "module=avs_top", "flow_cfg=intel_dm6",
                                "output_dir=intel_dm6/synenc_rtl", "bsub_mode=sync"))
    
    dm6_synenc.task_cmd.append(("cp", "-r", "intel_dm6/synenc_rtl", "synenc_rtl_{}".format(rc_ts)))
    dm6_synenc.task_cmd.append(("tar", "zcvf", "synenc_rtl_{}.tar.gz".format(rc_ts), "synenc_rtl_{0}".format(rc_ts)))
    dm6_synenc.task_cmd.append(("rm", "-rf", "synenc_rtl_{}".format(rc_ts)))
    dm6_synenc.task_cmd.append(("git", "add", "intel_dm6/synenc_rtl"))
    dm6_synenc.task_cmd.append(("git", "commit", "intel_dm6/synenc_rtl", "-m", "lfs: intel_dm6 etools DC RTL"))

    dm6_vcs = DeliverTask("dm6_vcs")
    dm6_vcs.task_cmd.append(("rm", "-rfv", "intel_dm6/vcs_sim_rtl/"))
    dm6_vcs.task_cmd.append(("rm", "-rfv", "intem_dm6/vericom/avs_top"))
    fm8_vcs.task_cmd.append(("rm", "-rf", "dm6_vcs_sim_rtl_{}.tar.gz".format(rc_ts)))
    dm6_vcs.task_cmd.append(("make", "vlogan_elab", "encrypt_rtl", "module=avs_top",
                             "flow_cfg=intel_dm6", "output_dir=intel_dm6/vcs_sim_rtl"))

    dm6_vcs.task_cmd.append(("cp", "-r", "intel_dm6/vcs_sim_rtl", "dm6_vcs_sim_rtl_{}".format(rc_ts)))
    dm6_vcs.task_cmd.append(("tar", "zcvf", "dm6_vcs_sim_rtl_{}.tar.gz".format(rc_ts), "dm6_vcs_sim_rtl_{}".format(rc_ts)))
    dm6_vcs.task_cmd.append(("rm", "-rf", "dm6_vcs_sim_rtl_{}".format(rc_ts)))
    dm6_vcs.task_cmd.append(("git", "add", "intel_dm6/vcs_sim_rtl"))
    dm6_vcs.task_cmd.append(("git", "commit", "intel_dm6/vcs_sim_rtl", "-m", "lfs: intel_dm6 vcs sim RTL"))

    dm6_vcst = DeliverTask("dm6_vcst")
    dm6_vcst.task_cmd.append(("rm", "-rf", "intel_dm6/vc_static"))
    dm6_vcst.task_cmd.append(("make", "vc_lint", "vc_rdc", "module=avs_top", "flow_cfg=intel_dm6"))
    dm6_vcst.task_cmd.append(("git", "add", "intel_dm6/vc_static"))
    dm6_vcst.task_cmd.append(("git", "commit", "intel_dm6/vc_static", "-m", "lfs: intel_dm6 vc_lint vc_rdc"))


    all_tasks = {"fm8_quartus"     : fm8_quartus,
                 "fm8_vcst"        : fm8_vcst,
                 "fm8_vcs"         : fm8_vcs,
                 "etools_dm6_elab" : etools_dm6_elab,
                 "etools_dm6_syn"  : etools_dm6_syn,
                 "etools_dm8_elab" : etools_dm8_elab,
                 "etools_dm8_syn"  : etools_dm8_syn,
                 "dm6_synenc"      : dm6_synenc,
                 "dm6_vcs"         : dm6_vcs,
                 "dm6_vcst"        : dm6_vcst
                 }

    all_tasks[args.task_name].Run()
