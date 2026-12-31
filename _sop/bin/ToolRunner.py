#! /usr/bin/env python3

import logging
import teelog
import argparse
import re
import math
import os
import os.path
import time
import subprocess
import sys
import datetime
import pathlib
# import traceback

AP = argparse.ArgumentParser(add_help=False)
AP.add_argument("--check-result", dest="check_result", action="store_true",
                help="Only check result")

AP.add_argument("--flow-name", "--tool-name", "-t", dest="flow_name", required=True,
                choices=["vlogan", "vcs", "vc_fca",
                         "vc_lp", "vc_lint", "vc_cdc", "vc_rdc", "vc_dwlib",
                         "sg_check",
                         "etools_syn",
                         "dc_syn", "dc_vgstat",
                         "fm",
                         "ptgca", "ptshell",
                         "quartus",
                         "vericom",
                         "custom"],
                help="EDA flow to run")

AP.add_argument("--module-name", "-m", dest="module_name", required=True, action="store",
                help='Module name for checking')
AP.add_argument("--directory", "-d", dest="directory", required=True,
                help="Working directory")
AP.add_argument("--log", "-l", dest="log_file",
                help="Log file")
AP.add_argument("--tcl-script", "-f", dest="tcl_script",
                help="Tcl Script file")
AP.add_argument("--no-session-log", dest="no_session_log", action="store_true",
                help="wrap command but don't create session log")

# VCS options
AP.add_argument("--vlog-filelist", dest="vlog_filelist",
                help="Verilog filelist")
AP.add_argument("--use-mda", dest="use_mda", action="store_true",
                help="Use MDA mode in memory wrapper ")

# VCLP options
AP.add_argument("--vc_lp_restart_tcl", dest="vc_lp_restart_tcl",
                help="tcl for vp_lp restart")
AP.add_argument("--vc_lp_check_flow", dest="vc_lp_check_flow",
                help="vc_lp check_flow")

# VC_STATIC options
AP.add_argument("--hierarchical_flow", dest="hierarchical_flow", action="store_true",
                help="Enable hierarchical CDC/RDC flow")

# DC options
AP.add_argument("--dc-shell", dest="dc_shell", action="store",
                help="dc_shell executable to use, could be dc_shell or dcnxt_shell")
AP.add_argument("--wait-timeout", "-wto", dest="wait_timeout", action="store", default="30",
                help="Number of minutes to wait before exit when license is not available")
AP.add_argument("--topographical_mode", "--topo", dest="topographical_mode", action="store_true", 
                help="Enable topographical mode in DC")

# PT options
AP.add_argument("--allow-pt-error", dest="allow_pt_error", action="store_true",
                help="Allow error during post checking in ptshell ETM building to support non-exit during etm_syn_flow")


# Quartus options
AP.add_argument("--quartus-exe", dest="quartus_exe", action="store",
                help="quartus executable file name, such quartus_sh, quartus_syn, quartus_fit, etc")

AP.add_argument("other_args", action="store", nargs="*",
                help="Other arguments literally passed to tools")


# Spyglass options
AP.add_argument("--enable-sg-sdc-goal", dest="enable_sg_sdc_goal", action="store_true",
                help="Enable spygalss constraints/sdc_audit,constraints/sdc_check,constraints/sdc_redundancy,constraints/sdc_exception_struct,txv_verification/fp_mcp_verification goals")

AP.add_argument("--enable-sg-sdc-num",dest="enable_sg_sdc_num",default="0",
                help="0,enable all 1,enable sdc_audit only 2,enable sdc_check only 3,enable sdc_redundancy only 4,enable sdc_exception_struct only 5,enable fp_mcp_verification only")

AP.add_argument("--enable-sg-cdc-goal", dest="enable_sg_cdc_goal", action="store_true",
                help="Enable spyglass cdc/cdc_verify_struct goal")

AP.add_argument("--enable-sg-dft-goal", dest="enable_sg_dft_goal", action="store_true",
                help="Enable local defined dft_goal in spyglass")

class ToolRunner:
    def __init__(self, args):
        self.args = args
        self.logger = logging.getLogger("{0.flow_name}:{0.module_name}".format(self.args))
        # traceback.print_stack()
        self.session_log_file = "{0.args.directory}/cmd.{0.args.flow_name}.session_log".format(self)

        self.error_log_pattern = list()
        self.error_in_log = list()
        self.cmd_process   = None
        self.postparselog_pass = True
        self.cmd_session_pass = True
        self.timestamp = datetime.datetime.now()

    def MoveExistingLog(self, filename):
        if os.path.exists(filename):
            log_mtime_struct = time.localtime(os.path.getmtime(filename))
            log_mtime_str    = "{0.tm_year}-{0.tm_mon:02}-{0.tm_mday:02}__{0.tm_hour:02}:{0.tm_min:02}:{0.tm_sec:02}".format(log_mtime_struct)
            old_filename = "{}.{}".format(filename,log_mtime_str)
            mv_cmd = ["mv", filename, old_filename]
            self.logger.info("{}".format(" ".join(mv_cmd)))
            r = subprocess.run(mv_cmd)
            r.check_returncode()

    def GetJobName(self):
        s = "{0.args.flow_name}:{0.args.module_name}".format(self)
        return s

    def ConstructCMD(self):
        pass

    def GetShellCMD(self):
        cmd = list()
        cmd.append(str((pathlib.Path(__file__).parent / "ToolRunner.py").resolve()))
        cmd.append("-t")
        cmd.append(self.args.flow_name)
        cmd.append("-m")
        cmd.append(self.args.module_name)
        cmd.append("-d")
        cmd.append(self.args.directory)
        
        if self.args.check_result:
           cmd.append("--check-result")

        if self.args.log_file:
            cmd.append("-l")
            cmd.append(self.args.log_file)

        if self.args.tcl_script:
            cmd.append("-f")
            cmd.append(self.args.tcl_script)

        if self.args.vlog_filelist:
            cmd.append("--vlog-filelist")
            cmd.append(self.args.vlog_filelist)

        if self.args.use_mda:
            cmd.append("--use-mda")

        if self.args.vc_lp_restart_tcl:
            vc_lp_tcl= self.args.vc_lp_restart_tcl.split("+")
            os.system("cp %s %s" % (vc_lp_tcl[0], self.args.directory))           
            os.system("cp %s %s" % (vc_lp_tcl[1], self.args.directory))
            cmd.append("-f")
            cmd.append(vc_lp_tcl[1])
        
        if self.args.vc_lp_check_flow:
            cmd.append("--vc_lp_check_flow")
            cmd.append("pre_sam")


        if self.args.dc_shell:
            cmd.append("--dc-shell")
            cmd.append(self.args.dc_shell)

        if self.args.topographical_mode:
            cmd.append("--topographical_mode")

        if self.args.enable_sg_sdc_goal:
            cmd.append("--enable-sg-sdc-goal")
            cmd.append("--enable-sg-sdc-num=%s"%(self.args.enable_sg_sdc_num))
            
        if self.args.enable_sg_cdc_goal:
            cmd.append("--enable-sg-cdc-goal")

        if self.args.enable_sg_dft_goal:
            cmd.append("--enable-sg-dft-goal")


        cmd.append("-wto")
        cmd.append(self.args.wait_timeout)

        if self.args.quartus_exe:
            cmd.append("--quartus-exe")
            cmd.append(self.args.quartus_exe)

        if self.args.no_session_log:
            cmd.append("--no-session-log")

        if self.args.hierarchical_flow:
            cmd.append("--hierarchical_flow")

        cmd.append("--")
        cmd.extend(self.args.other_args)

        return cmd


    def RunCMD(self):
        if self.args.no_session_log:
            self.logger.info("Skip session log generation")
        else:
            self.MoveExistingLog(self.session_log_file)
            self.logger.addHandler(teelog.CreateFileHandler(self.args, self.session_log_file))
        cmd = self.ConstructCMD()
        os.chdir(self.args.directory)
        with open("cmd.{}".format(self.args.flow_name), "w") as CMD:
            CMD.write("{}\n".format(" ".join(cmd)))

        self.logger.info("{}".format(" ".join(cmd)))
        self.cmd_process = subprocess.Popen(cmd,
                                            universal_newlines=True,
                                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                            bufsize=1)
        lineno = 0
        for line in self.cmd_process.stdout:
            lineno += 1
            self.LogFilter(lineno, line)

        # get returncode
        while self.cmd_process.poll() is None: pass
        if self.cmd_process.returncode != 0:
            self.logger.error("command '{}' failed:{}".format(" ".join(self.cmd_process.args),
                                                              self.cmd_process.returncode))
            sys.exit(self.cmd_process.returncode)
        else:
            self.logger.info("execution done, start post processing")
            self.PostProcess()
            
        
    def LogFilter(self, lineno, line):
        line=line.rstrip()
        self.logger.origin(line)


    def PostProcess(self):
        if self.error_in_log:
            self.cmd_session_pass = False
            for e in self.error_in_log:
                self.logger.error(e)
                self.logger.error("command \"{}\" failed due to error detected in log.".format(" ".join(self.cmd_process.args)))


    def CheckResult(self):
        try:
            self.ParseLog()
        except Exception:
            self.logger.warning("Log for {0.args.module_name} is unavailable".format(self))


    def ParseLog(self):
        self.logger.error("ParserLog() is not implemented")
        sys.exit(1)

    def Run(self):
        if self.args.check_result:
            self.CheckResult()
        else:
            self.RunCMD()

class trVCLP(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("vc_static_shell")
        cmd.append("-session")
        cmd.append("vcst_lp")
        cmd.append("-output_log_file")
        cmd.append(self.args.log_file)
        cmd.append("-f")
        cmd.append(self.args.tcl_script)
        cmd.extend(self.args.other_args)
        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode != 0:
            sys.exit(self.cmd_process.returncode)
        ToolRunner.PostProcess(self)
        self.ParseLog()
        if self.parselog_pass:
            if self.args.vc_lp_check_flow:
                r = subprocess.run(["touch", ".lp_pre_sam_pass"])
            else:
                r = subprocess.run(["touch", ".lp_pass"])
            r.check_returncode()
            self.logger.info("vc_lp Pass on {}".format(self.args.module_name))
        self.logger.info("### Use following command to view result in GUI")
        self.logger.info("### To restore session after read design")
        self.logger.info("### cd {}; bsub -Is vc_static_shell -gui -restart rslt/design/Session_ReadDesign &".format(self.args.directory))
        self.logger.info("### To restore session after read upf")
        self.logger.info("### cd {}; bsub -Is vc_static_shell -gui -restart rslt/upf/Session_ReadUPF &".format(self.args.directory))
        self.logger.info("### To restore session after check_lp")
        self.logger.info("### cd {}; bsub -Is vc_static_shell -gui -restart rslt/full/lp &".format(self.args.directory))


    def ParseLog(self):
        log_file = "{}/rpt/report_lp.rpt".format(self.args.directory)
        self.log_mtime_struct = time.localtime(os.path.getmtime(log_file))
        self.log_mtime_str    = "{0.tm_year}-{0.tm_mon:02}-{0.tm_mday:02}__{0.tm_hour}:{0.tm_min}:{0.tm_sec}".format(self.log_mtime_struct)
        with open(log_file, "r") as LOG:
            lineno = 0
            for line in LOG:
                lineno += 1
                mo = re.match(r" *Total +([0-9]+) +([0-9]+) +([0-9]+).*", line)
                if mo:
                    #self.logger.info("Post-process, Summary found:'{}'".format(line.rstrip()))
                    self.error    = int(mo.group(1))
                    self.warning  = int(mo.group(2))
                    self.info     = int(mo.group(3))
                    break
            else:
                raise Exception("No summary found in log:{}:{}".format(log_file, lineno))

        if self.error:
            self.logger.error("{}: vc_lp Fail on {}:  error={}, warning={}".format(self.log_mtime_str,
                                                                                   self.args.module_name,
                                                                                   self.error,
                                                                                   self.warning))
            self.parselog_pass = False               
        elif self.warning:                           
            self.logger.warning("{}: vc_lp Fail on {}: error={}, warning={}".format(self.log_mtime_str,
                                                                                  self.args.module_name,
                                                                                  self.error,
                                                                                  self.warning))
            self.parselog_pass = False               
        else:                                        
            self.logger.info("{}: vc_lp Pass on {}: error={}, warning={}".format(self.log_mtime_str,
                                                                                           self.args.module_name,
                                                                                           self.error,
                                                                                           self.warning))
            self.parselog_pass = True

class trVCLint(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("vc_static_shell")
        cmd.append("-session")
        cmd.append("vcst_lint")
        cmd.append("-output_log_file")
        cmd.append(self.args.log_file)
        cmd.append("-f")
        cmd.append(self.args.tcl_script)
        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode != 0:
            sys.exit(self.cmd_process.returncode)
        ToolRunner.PostProcess(self)
        self.ParseLog()
        self.logger.info("### Use following command to view result in GUI")
        self.logger.info("### cd {}; bsub -Is vc_static_shell -gui -x \"restore_session -session rslt/session_lint\" -out_dir /tmp/$USER/vcst_tmp/lint/{} &".format(self.args.directory,
                                                                                                                            self.args.module_name))
        if self.parselog_pass:
            r = subprocess.run(["touch", ".lint_pass"])
            r.check_returncode()
            self.logger.info("vc_lint Pass on {}".format(self.args.module_name))
        else:
            self.logger.error("vc_lint fail on {} due to non-zero error/warning".format(self.args.module_name))
            sys.exit(1)
            

    def ParseLog(self):
        log_file = "{}/rpt/report_lint.rpt".format(self.args.directory)
        self.log_mtime_struct = time.localtime(os.path.getmtime(log_file))
        self.log_mtime_str    = "{0.tm_year}-{0.tm_mon:02}-{0.tm_mday:02}__{0.tm_hour}:{0.tm_min}:{0.tm_sec}".format(self.log_mtime_struct)
        with open(log_file, "r") as LOG:
            lineno = 0
            for line in LOG:
                lineno += 1
                mo = re.match(r" *Total +([0-9]+) +([0-9]+) +([0-9]+) +([0-9]+).*", line)
                if mo:
                    #self.logger.info("Post-process, Summary found:'{}'".format(line.rstrip()))
                    self.fatal    = int(mo.group(1))
                    self.error    = int(mo.group(2))
                    self.warning  = int(mo.group(3))
                    self.info     = int(mo.group(4))
                    break
            else:
                raise Exception("No summary found in log:{}:{}".format(log_file, lineno))

        if self.fatal or self.error:
            self.logger.error("{}: vc_lint Fail on {}: fatal={}, error={}, warning={}".format(self.log_mtime_str,
                                                                                              self.args.module_name,
                                                                                              self.fatal,
                                                                                              self.error,
                                                                                              self.warning))
            self.parselog_pass = False
        elif self.warning:
            self.logger.warning("{}: vc_lint Fail on {}: fatal={}, error={}, warning={}".format(self.log_mtime_str,
                                                                                             self.args.module_name,
                                                                                             self.fatal,
                                                                                             self.error,
                                                                                             self.warning))
            self.parselog_pass = False
        else:
            self.logger.info("{}: vc_lint Pass on {}: fatal={}, error={}, warning={}".format(self.log_mtime_str,
                                                                                             self.args.module_name,
                                                                                             self.fatal,
                                                                                             self.error,
                                                                                             self.warning))
            self.parselog_pass = True

class trVCCDC(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("vc_static_shell")
        cmd.append("-session")
        cmd.append("vcst_cdc")
        cmd.append("-output_log_file")
        cmd.append(self.args.log_file)
        cmd.append("-f")
        cmd.append(self.args.tcl_script)
        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode != 0:
            sys.exit(self.cmd_process.returncode)
        ToolRunner.PostProcess(self)
        self.ParseLog()
        self.logger.info("### Use following command to view result in GUI")
        self.logger.info("### cd {}; bsub -Is vc_static_shell -gui -x \"restore_session -session rslt/session_cdc\" -out_dir /tmp/$USER/vcst_tmp/cdc/{} &".format(self.args.directory,
                                                                                                                          self.args.module_name))
        if self.parselog_pass:
            r = subprocess.run(["touch", ".cdc_pass"])
            r.check_returncode()
            self.logger.info("vc_cdc Pass on {}".format(self.args.module_name))
        else:
            self.logger.error("vc_cdc Fail on {} due to non-zero error/warning".format(self.args.module_name))
            if self.args.hierarchical_flow:
                self.logger.error("vc_cdc flow keep going when hierarchical flow is enabled".format(self.args.module_name))
            else:
                sys.exit(1)
            

    def ParseLog(self):
        self.log_mtime_struct = time.localtime(0)
        all_cdc_stages = ("setup", "sync", "integrity", "conv", "glitch")
        self.fatal   = 0
        self.error   = 0
        self.warning = 0
        self.info    = 0
        for stage in all_cdc_stages:
            log_file = "{}/rpt/report_cdc.{}.rpt".format(self.args.directory, stage)
            x = time.localtime(os.path.getmtime(log_file))
            if x > self.log_mtime_struct:
                self.log_mtime_struct = x
                               
            with open(log_file, "r") as LOG:
                lineno = 0
                for line in LOG:
                    lineno += 1
                    mo = re.match(r" *Total +([0-9]+) +([0-9]+) +([0-9]+) +([0-9]+).*", line)
                    if mo:
                        #self.logger.info("Post-process, Summary found:'{}'".format(line.rstrip()))
                        self.fatal    += int(mo.group(1))
                        self.error    += int(mo.group(2))
                        self.warning  += int(mo.group(3))
                        self.info     += int(mo.group(4))
                        break
                else:
                    self.logger.warning("No summary found in log:{}:{}".format(log_file, lineno))

        self.log_mtime_str = "{0.tm_year}-{0.tm_mon:02}-{0.tm_mday:02}__{0.tm_hour}:{0.tm_min}:{0.tm_sec}".format(self.log_mtime_struct)
        
        if self.error:
            self.logger.error("{}: fail on {}: fatal={}, error={}, warning={}".format(self.log_mtime_str,
                                                                                      self.args.module_name,
                                                                                      self.fatal,
                                                                                      self.error,
                                                                                      self.warning))
            #self.logger.error("{}: fail on {}:error={}, warning={}".format(self.log_mtime_str,
            #                                                              self.args.module_name,
            #                                                              self.error,
            #                                                              self.warning))
            self.parselog_pass = False
        elif self.warning:
            self.logger.warning("{}: warning on {}: fatal={}, error={}, warning={}".format(self.log_mtime_str,
                                                                                           self.args.module_name,
                                                                                           self.fatal,
                                                                                           self.error,
                                                                                           self.warning))
            #self.logger.warning("{}: warning on {}:error={}, warning={}".format(self.log_mtime_str,
            #                                                                 self.args.module_name,
            #                                                                 self.error,
            #                                                                 self.warning))
            self.parselog_pass = False
        else:
            self.logger.info("{}: Pass on {}: fatal={}, error={}, warning={}".format(self.log_mtime_str,
                                                                                     self.args.module_name,
                                                                                     self.fatal,
                                                                                     self.error,
                                                                                     self.warning))
            #self.logger.info("{}: Pass on {}:error={}, warning={}".format(self.log_mtime_str,
            #                                                              self.args.module_name,
            #                                                              self.error,
            #                                                              self.warning))
            self.parselog_pass = True

class trVCRDC(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("vc_static_shell")
        cmd.append("-session")
        cmd.append("vcst_rdc")
        cmd.append("-output_log_file")
        cmd.append(self.args.log_file)
        cmd.append("-f")
        cmd.append(self.args.tcl_script)
        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode != 0:
            sys.exit(self.cmd_process.returncode)
        ToolRunner.PostProcess(self)
        self.ParseLog()
        self.logger.info("### Use following command to view result in GUI")
        self.logger.info("### cd {}; bsub -Is vc_static_shell -gui -x \"restore_session -session rslt/session_rdc\" -out_dir /tmp/$USER/vcst_tmp/rdc/{} &".format(self.args.directory,
                                                                                                                          self.args.module_name))
        if self.parselog_pass:
            r = subprocess.run(["touch", ".rdc_pass"])
            r.check_returncode()
            self.logger.info("vc_rdc Pass on {}".format(self.args.module_name))
        else:
            self.logger.error("vc_rdc Fail on {} due to non-zero error/warning".format(self.args.module_name))
            if self.args.hierarchical_flow:
                self.logger.error("vc_rdc flow keep going when hierarchical_flow is enabled".format(self.args.module_name))
            else:
                sys.exit(1)
            

    def ParseLog(self):
        self.log_mtime_struct = time.localtime(0)
        all_rdc_stages = ("setup", "corruption")
        self.fatal   = 0
        self.error   = 0
        self.warning = 0
        self.info    = 0
        for stage in all_rdc_stages:
            log_file = "{}/rpt/report_rdc.{}.rpt".format(self.args.directory, stage)
            x = time.localtime(os.path.getmtime(log_file))
            if x > self.log_mtime_struct:
                self.log_mtime_struct = x
                
            with open(log_file, "r") as LOG:
                lineno = 0
                for line in LOG:
                    lineno += 1
                    mo = re.match(r" *Total +([0-9]+) +([0-9]+) +([0-9]+) +([0-9]+).*", line)
                    if mo:
                        #self.logger.info("Post-process, Summary found:'{}'".format(line.rstrip()))
                        self.fatal    += int(mo.group(1))
                        self.error    += int(mo.group(2))
                        self.warning  += int(mo.group(3))
                        self.info     += int(mo.group(4))
                        break
                else:
                    self.logger.warning("No summary found in log:{}:{}".format(log_file, lineno))

        self.log_mtime_str = "{0.tm_year}-{0.tm_mon:02}-{0.tm_mday:02}__{0.tm_hour}:{0.tm_min}:{0.tm_sec}".format(self.log_mtime_struct)

        if self.error:
            self.logger.error("{}: fail on {}: fatal={}, error={}, warning={}".format(self.log_mtime_str,
                                                                                      self.args.module_name,
                                                                                      self.fatal,
                                                                                      self.error,
                                                                                      self.warning))
            #self.logger.error("{}: fail on {}:error={}, warning={}".format(self.log_mtime_str,
            #                                                              self.args.module_name,
            #                                                              self.error,
            #                                                              self.warning))
            self.parselog_pass = False
        elif self.warning:
            self.logger.warning("{}: warning on {}: fatal={}, error={}, warning={}".format(self.log_mtime_str,
                                                                                           self.args.module_name,
                                                                                           self.fatal,
                                                                                           self.error,
                                                                                           self.warning))
            #self.logger.warning("{}: warning on {}:error={}, warning={}".format(self.log_mtime_str,
            #                                                                 self.args.module_name,
            #                                                                 self.error,
            #                                                                 self.warning))
            self.parselog_pass = False
        else:
            self.logger.info("{}: Pass on {}: fatal={}, error={}, warning={}".format(self.log_mtime_str,
                                                                                     self.args.module_name,
                                                                                     self.fatal,
                                                                                     self.error,
                                                                                     self.warning))
            #self.logger.info("{}: Pass on {}:error={}, warning={}".format(self.log_mtime_str,
            #                                                              self.args.module_name,
            #                                                              self.error,
            #                                                              self.warning))
            self.parselog_pass = True

class trSGCHECK(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("spyglass")
        cmd.append("-project")
        cmd.append(self.args.tcl_script)
        cmd.append("-batch")
        cmd.append("-goal")
        goals = list()
        if self.args.enable_sg_sdc_goal:
            if self.args.enable_sg_sdc_num == '0':
                goals.append("constraints/sdc_audit,constraints/sdc_check,constraints/sdc_redundancy,constraints/sdc_exception_struct,txv_verification/fp_mcp_verification")
            elif self.args.enable_sg_sdc_num == '1':
                goals.append("constraints/sdc_audit")
            elif self.args.enable_sg_sdc_num == '2':
                goals.append("constraints/sdc_check")
            elif self.args.enable_sg_sdc_num == '3':
                goals.append("constraints/sdc_redundancy")
            elif self.args.enable_sg_sdc_num == '4':
                goals.append("constraints/sdc_exception_struct")
            elif self.args.enable_sg_sdc_num == '5':
                goals.append("txv_verification/fp_mcp_verification")
        if self.args.enable_sg_cdc_goal:
            goals.append("cdc/cdc_verify_struct")

        if self.args.enable_sg_dft_goal:
            goals.append("dft_goal")

        cmd.append(",".join(goals))
        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode != 0:
            sys.exit(self.cmd_process.returncode)
        ToolRunner.PostProcess(self)
        self.ParseLog()
        self.logger.info("### Use following command to view result in GUI")
        self.logger.info("### cd {}; bsub -Is spyglass -project {}.prj &".format(self.args.directory, self.args.module_name))
        if self.parselog_pass:
            r = subprocess.run(["touch", ".sg_pass"])
            r.check_returncode()
            self.logger.info("spyglass Pass on {}".format(self.args.module_name))
        else:
            self.logger.error("spyglass Fail on {} due to non-zero error/warning".format(self.args.module_name))
            if self.args.hierarchical_flow:
                self.logger.error("spyglass flow keep going when hierarchical_flow is enabled".format(self.args.module_name))
            else:
                sys.exit(1)
            

    def ParseLog(self):
        all_sg_log = list()
        if self.args.enable_sg_sdc_goal:
            if self.args.enable_sg_sdc_num == '0':
                all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_constraints_sdc_audit/spyglass.log".format(self.args.directory,
                                                                                                                    self.args.module_name))
                all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_constraints_sdc_check/spyglass.log".format(self.args.directory,
                                                                                                                    self.args.module_name))
                all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_constraints_sdc_redundancy/spyglass.log".format(self.args.directory,
                                                                                                                    self.args.module_name))
                all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_constraints_sdc_exception_struct/spyglass.log".format(self.args.directory,
                                                                                                                    self.args.module_name))
                all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_txv_verification_fp_mcp_verification/spyglass.log".format(self.args.directory,
                                                                                                                self.args.module_name))
            elif self.args.enable_sg_sdc_num == '1':
                all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_constraints_sdc_audit/spyglass.log".format(self.args.directory,
                                                                                                                    self.args.module_name))
            elif self.args.enable_sg_sdc_num == '2':
                all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_constraints_sdc_check/spyglass.log".format(self.args.directory,
                                                                                                                    self.args.module_name))
            elif self.args.enable_sg_sdc_num == '3':
                all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_constraints_sdc_redundancy/spyglass.log".format(self.args.directory,
                                                                                                                    self.args.module_name))
            elif self.args.enable_sg_sdc_num == '4':
                all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_constraints_sdc_exception_struct/spyglass.log".format(self.args.directory,
                                                                                                                    self.args.module_name))
            elif self.args.enable_sg_sdc_num == '5':
                all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_txv_verification_fp_mcp_verification/spyglass.log".format(self.args.directory,
                                                                                                                self.args.module_name))


        if self.args.enable_sg_cdc_goal:
            all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_cdc_cdc_verify_struct/spyglass.log".format(self.args.directory,
                                                                                                                self.args.module_name))

        if self.args.enable_sg_dft_goal:
            all_sg_log.append("{0}/rslt/{1}/consolidated_reports/{1}_dft_goal/spyglass.log".format(self.args.directory,
                                                                                                   self.args.module_name))
        self.error   = 0
        self.warning = 0
        self.info    = 0
        for log_file in all_sg_log:
            log_file_mtime = time.localtime(os.path.getmtime(log_file))
            log_mtime_str = "{0.tm_year}-{0.tm_mon:02}-{0.tm_mday:02}__{0.tm_hour}:{0.tm_min}:{0.tm_sec}".format(log_file_mtime)
                
            with open(log_file, "r") as LOG:
                error   = 0
                warning = 0
                info    = 0
                lineno = 0
                for line in LOG:
                    lineno += 1
                    mo = re.match(r" *Total +: *([0-9]+) error.*, +([0-9]+) warning.*, +([0-9]+) .*", line)
                    if mo:
                        #self.logger.info("Post-process, Summary found:'{}'".format(line.rstrip()))
                        error   = int(mo.group(1))
                        warning = int(mo.group(2))
                        info    = int(mo.group(3))
                        self.error    += error
                        self.warning  += warning
                        self.info     += info
                        break
                else:
                    self.logger.warning("No summary found in log:{}:{}".format(log_file, lineno))

                if error:
                    self.logger.error("{}:{}: fail on {}:error={}, warning={}".format(log_mtime_str,
                                                                                      log_file,
                                                                                      self.args.module_name,
                                                                                      self.error,
                                                                                      self.warning))
                elif warning:
                    self.logger.warning("{}:{}: fail on {}:error={}, warning={}".format(log_mtime_str,
                                                                                     log_file,
                                                                                     self.args.module_name,
                                                                                     self.error,
                                                                                     self.warning))
        if self.error or self.warning:
            self.parselog_pass = False
        else:
            self.parselog_pass = True

class trVCDW(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("vc_static_shell")
        cmd.append("-no_ui")
        cmd.append("-f")
        cmd.append(self.args.tcl_script)
        cmd.append("-output_log_file")
        cmd.append(self.args.log_file)
        return cmd

    def PostProcess(self):
        r = subprocess.run(["touch", ".dw_lib.done"])
        r.check_returncode()
        self.logger.info("vc_dwlib Pass")

class trEtools(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)
        self.error_log_pattern = (
            r".*Finished task.*Result:.*error.*",
            r".*Unable to resolve reference.*"
            )

    def ConstructCMD(self):
        cmd = list()
        cmd.append("designNavigator")
        cmd.append("-no_ui")
        cmd.append("-script")
        cmd.append(self.args.tcl_script)
        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode != 0:
            sys.exit(self.cmd_process.returncode)
        ToolRunner.PostProcess(self)
        if self.cmd_session_pass:
            self.logger.info("etools_syn Pass on {}".format(self.args.module_name))


    def LogFilter(self, lineno, line):
        ToolRunner.LogFilter(self, lineno, line)
        for p in self.error_log_pattern:
            if re.match(p, line):
                self.error_in_log.append(line)

class trVLOGAN(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("vlogan")
        cmd.append("-full64")
        cmd.append("-sverilog")
        cmd.append("-l")
        cmd.append(self.args.log_file)

        if self.args.use_mda:
            cmd.append("+define+USE_MDA")

        cmd.append("-f")
        if self.args.vlog_filelist:
            cmd.append(self.args.vlog_filelist)
        else:
            self.logger.error("No vlog_filelist")
            raise Exception

        cmd.extend(self.args.other_args)

        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode == 0:
            r = subprocess.run(["touch", ".vlogan_done"])
            r.check_returncode()
            self.logger.info("vlogan Pass on {}".format(self.args.module_name))
        else:
            self.logger.error("vlogan FAIL on {}".format(self.args.module_name))
            sys.exit(1)

class trVCS(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("vcs")
        cmd.append("-full64")
        cmd.append("-sverilog")
        cmd.append("-l")
        cmd.append(self.args.log_file)


        if self.args.use_mda:
            cmd.append("+define+USE_MDA")

        if self.args.vlog_filelist:
            cmd.append("-f")
            cmd.append(self.args.vlog_filelist)

        cmd.extend(self.args.other_args)

        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode == 0:
            self.logger.info("vcs Pass on {}".format(self.args.module_name))
        else:
            sys.exit(1)

class trVCFCA(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("vcf")
        cmd.append("-f run.tcl -batch")

        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode == 0:
            self.logger.info("vc_fca Pass on {}".format(self.args.module_name))
        else:
            sys.exit(1)

class trDC(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()

        if self.args.dc_shell is None:
            self.logger.error("--dc-shell must be specified")
            raise Exception
        else:
            cmd.append(self.args.dc_shell)

        # Minimize peak memory for DC NXT synthesis
        if (os.path.basename(self.args.dc_shell) == "dcnxt_shell" and self.args.flow_name == "dc_syn"):
            cmd.append("-minimize_peak_mem")

        if self.args.topographical_mode:
            cmd.append("-topographical_mode")

        cmd.append("-output_log_file")
        cmd.append(self.args.log_file)
        cmd.append("-f")
        cmd.append(self.args.tcl_script)

        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode != 0:
            self.logger.error("{} Fail on {}".format(self.args.flow_name, self.args.module_name))
            sys.exit(self.cmd_process.returncode)
        ToolRunner.PostProcess(self)


class trDCSyn(trDC):
    def __init__(self, args):
        trDC.__init__(self, args, "dc_syn")

class trDCVGstat(trDC):
    def __init__(self, args):
        trDC.__init__(self, args, "dc_vgstat")

class trPTGCA(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("pt_shell")
        cmd.append("-constraints")
        cmd.append("-file")
        cmd.append(self.args.tcl_script)

        cmd.extend(self.args.other_args)

        return cmd

    def PostProcess(self):
        self.logger.info("### Use following command to view result in GUI")
        self.logger.info("### cd {}; bsub -Is pt_shell -constraint -x \"restore_session rslt/{}.session\"".format(self.args.directory, self.args.module_name))
        if self.cmd_process.returncode == 0:
            self.logger.info("ptgca Pass on {}".format(self.args.module_name))
        else:
            sys.exit(1)

class trPTSHELL(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("pt_shell")
        cmd.append("-file")
        cmd.append(self.args.tcl_script)
        cmd.append("-output_log_file")
        cmd.append(self.args.log_file)

        cmd.extend(self.args.other_args)

        return cmd

    def PostProcess(self):
        post_cmd = ('grep', 'CMD-', self.args.log_file)
        with open('rpt/cmd_info.rpt', 'w') as OUT_FILE:
            self.post_cmd_process = subprocess.Popen(post_cmd,
                                                     universal_newlines=True,
                                                     stdout=OUT_FILE,
                                                     stderr=subprocess.STDOUT,
                                                     bufsize=1)
        while self.post_cmd_process.poll() is None: pass
        if self.post_cmd_process.returncode == 0:
            self.logger.warning("command '{}' found text".format(" ".join(self.post_cmd_process.args)))
        elif self.post_cmd_process.returncode == 1:
            self.logger.info("command '{}' found nothing".format(" ".join(self.post_cmd_process.args)))
        else:
            self.logger.warning("command '{}' failed:{}".format(" ".join(self.post_cmd_process.args),
                                                                    self.post_cmd_process.returncode))
        
        post_cmd = ('egrep', 'SEL-004|SEL-005|UITE-461|UITE-130|PTE-075|UITE-461|UITE-137|UITE-136|PTE-042|UITE-216|UITE-217', self.args.log_file)
        with open('rpt/log_info.rpt', 'w') as OUT_FILE:
            self.post_cmd_process = subprocess.Popen(post_cmd,
                                                     universal_newlines=True,
                                                     stdout=OUT_FILE,
                                                     stderr=subprocess.STDOUT,
                                                     bufsize=1)
        while self.post_cmd_process.poll() is None: pass
        if self.post_cmd_process.returncode == 0:
            self.logger.warning("command '{}' found text".format(" ".join(self.post_cmd_process.args)))
        elif self.post_cmd_process.returncode == 1:
            self.logger.info("command '{}' found nothing".format(" ".join(self.post_cmd_process.args)))
        else:
            self.logger.warning("command '{}' failed:{}".format(" ".join(self.post_cmd_process.args),
                                                                    self.post_cmd_process.returncode))


        self.logger.info("### Use following command to view result in GUI")
        self.logger.info("### cd {}; bsub -Is pt_shell -x \"restore_session rslt/{}.session\"".format(self.args.directory, self.args.module_name))
        if self.cmd_process.returncode == 0:
            self.logger.info("ptshell Completes on {}".format(self.args.module_name))
        else:
            self.logger.error("ptshell Error on {}".format(self.args.module_name))
            if self.args.allow_pt_error:
                self.logger.info("Keep running because allow_pt_error is set")
            else:
                sys.exit(1)

class trQuartus(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()

        if self.args.quartus_exe is None:
            self.logger.error("--quartus-exe must be specified")
            raise Exception
        else:
            cmd.append(self.args.quartus_exe)

        cmd.extend(self.args.other_args)

        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode == 0:
            self.logger.info("{} Done on {}".format(self.args.flow_name, self.args.module_name))
        else:
            sys.exit(1)

class trVericom(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()

        cmd.append("vericom")
        cmd.append("-2012")

        cmd.append("-f")
        cmd.append(self.args.vlog_filelist)

        cmd.append("-lib")
        cmd.append(self.args.module_name)

        cmd.append("-logdir")
        cmd.append("vericomLog")

        cmd.extend(self.args.other_args)

        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode == 0:
            self.logger.info("{} Done on {}".format(self.args.flow_name, self.args.module_name))
        else:
            sys.exit(1)

class trCustom(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.extend(self.args.other_args)

        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode == 0:
            self.logger.info("{} Done on {}".format(self.args.flow_name, self.args.module_name))
        else:
            sys.exit(1)

class trFM(ToolRunner):
    def __init__(self, args):
        ToolRunner.__init__(self, args)

    def ConstructCMD(self):
        cmd = list()
        cmd.append("fm_shell")
        cmd.append("-f")
        cmd.append(self.args.tcl_script)
        return cmd

    def PostProcess(self):
        if self.cmd_process.returncode != 0:
            self.logger.error("{} Fail on {}".format(self.args.flow_name, self.args.module_name))
            sys.exit(self.cmd_process.returncode)
        ToolRunner.PostProcess(self)

class RunnerFactory:
    def __init__(self, args):
        self.logger = logging.getLogger("RunnerFactory")
        self.all_tr_classes = {"vc_lp"      : trVCLP,
                               "vc_lint"    : trVCLint,
                               "vc_cdc"     : trVCCDC,
                               "vc_rdc"     : trVCRDC,
                               "vc_dwlib"   : trVCDW,
                               "sg_check"   : trSGCHECK,
                               "etools_syn" : trEtools,
                               "vlogan"     : trVLOGAN,
                               "vcs"        : trVCS,
                               "vc_fca"     : trVCFCA,
                               "dc_syn"     : trDC,
                               "dc_vgstat"  : trDC,
                               "fm"         : trFM,
                               "ptgca"      : trPTGCA,
                               "ptshell"    : trPTSHELL,
                               "quartus"    : trQuartus,
                               "vericom"    : trVericom,
                               "custom"     : trCustom
        }
        self.args = args
        if self.args.flow_name in self.all_tr_classes:
            self.runner_class = self.all_tr_classes[self.args.flow_name]
            self.runner = self.runner_class(self.args)
        else:
            self.logger.error("Flow Name '{}' is not implemented yet".format(self.args.flow_name))
            raise Exception

    def Run(self):
        self.runner.Run()

if __name__ == "__main__":
    ap = argparse.ArgumentParser(parents=[teelog.AP, AP],
                                 add_help=True)
    args = ap.parse_args()
    teelog.Setup(args)
    
    rf = RunnerFactory(args)
    rf.Run()
