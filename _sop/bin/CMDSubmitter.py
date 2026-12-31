#! /usr/bin/env python3

import logging
import teelog
import argparse
import re
import os
import subprocess
import sys

AP = argparse.ArgumentParser(add_help=False)

AP.add_argument("--submitter-type", dest="submitter_type", 
                choices=["csd",
                         "tongchips",
                         "ptg",
                         "bare",],
                help="Specifiy command submitter type")

# bsub options
AP.add_argument("--bsub-enable", "-lsf", "-bsub", "-b", dest="bsub_enable", action="store_true",
                help="Enable LSF")
AP.add_argument("--bsub-log", dest="bsub_log", action="store_true",
                help="Enable LSF")
AP.add_argument("--bsub-mode", "-bm", dest="bsub_mode", default="interactive",
                choices=["interactive", "sync", "batch"],
                help="command submission mode")
AP.add_argument("--bsub-project", "-P", dest="bsub_project",
                help="Project of the jobs")
AP.add_argument("--bsub-queue", "-q", dest="bsub_queue",
                help="Name of bsub queue")
AP.add_argument("--bsub-resource", "-R", dest="bsub_resource",
                help="Reource requirement. e.g., 'rusage[mem=10g]'")
AP.add_argument("--bsub-cpu", "-n", dest="bsub_cpu", type=int,
                help="Number of CPU core for the task")

class CMDSubmitter:
    def __init__(self, args, name):
        self.name  = name
        self.args  = args
        self.logger = logging.getLogger(name)
        self.runner = None

    def WrapCMD(self):
        pass

    def Run(self):
        pass

class BareSubmitter(CMDSubmitter):
    def __init__(self, args):
        CMDSubmitter.__init__(self, args, "BareSubmitter")

    def Run(self):
        self.runner.Run()

class LSFSubmitter(CMDSubmitter):
    def __init__(self, args):
        CMDSubmitter.__init__(self, args, "LSFSubmitter")
        self.interactive_default_q = None
        self.sync_default_q = None
        self.batch_default_q = None
        self.default_resource = None
        self.default_project = None
        self.cmd = list()

    def WrapCMD(self):
        self.cmd.append("bsub")

        if self.args.bsub_cpu:
            self.cmd.append("-n")
            self.cmd.append('{}'.format(self.args.bsub_cpu))


        self.cmd.append("-J")
        self.cmd.append(self.runner.GetJobName())

        if self.args.bsub_project:
            self.cmd.append("-P")
            self.cmd.append(self.args.bsub_project)
        elif self.default_project:
            self.cmd.append("-P")
            self.cmd.append(self.default_project)            

        self.cmd.append("-R")
        if self.args.bsub_resource:
            self.cmd.append('"{}"'.format(self.args.bsub_resource))
        else:
            self.cmd.append('"{}"'.format(self.default_resource))

        if self.args.bsub_log:
            self.cmd.append("-oo")
            self.cmd.append("{}/bsub.log".format(self.runner.directory))

        if self.args.bsub_mode == "interactive":
            if self.args.bsub_queue == "normal":
                self.cmd.append("-q")
                self.cmd.append(self.args.bsub_queue)
                self.cmd.append("-K")
            else:
                self.cmd.append("-Is")
                self.cmd.append("-q")
                print(self.args.bsub_queue)
                if self.args.bsub_queue != None:
                    self.cmd.append(self.args.bsub_queue)
                else:
                    self.cmd.append(self.interactive_default_q)
                
        elif self.args.bsub_mode == "sync":
            self.cmd.append("-K")
            if self.args.bsub_queue:
                self.cmd.append("-q")
                self.cmd.append(self.args.bsub_queue)
            elif self.sync_default_q:
                self.cmd.append("-q")
                self.cmd.append(self.sync_default_q)

        elif self.args.bsub_mode == "batch":
            if self.args.bsub_queue:
                self.cmd.append("-q")
                self.cmd.append(self.args.bsub_queue)
            elif self.batch_default_q:
                self.cmd.append("-q")
                self.cmd.append(self.batch_default_q)
        else:
            self.logger.error("Unknown bsub_mode:{}".format(self.args.bsub_mode))
            raise Exception()

        # Construct a shell command to run to clearly separate 'submitter' and 'runner'
        self.cmd.extend(self.runner.GetShellCMD())


    def Run(self):
        self.WrapCMD()

        with open("{}/bsub.{}".format(self.args.directory, self.args.flow_name), "w") as CMD:
            CMD.write("{}\n".format(" ".join(self.cmd)))
        
        self.cmd_process = subprocess.Popen(self.cmd,
                                            universal_newlines=True,
                                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                            bufsize=1)

        for line in self.cmd_process.stdout:
            line = line.rstrip()
            job_id   = re.match(r"Job <(.*)> is submi.*", line)
            job_node = re.match(r"<<Starting on (.*)>>", line)
            job_wait = re.match(r"<<Waiting for dispatch ...>>", line)
            job_done = re.match(r"<<Job is finished>>", line)
            if job_id:
                self.job_id = job_id.group(1)
            elif job_wait:
                pass
            elif job_node:
                self.job_node = job_node.group(1)
                self.logger.info("{0.job_id} on {0.job_node} starts:{1}".format(self, " ".join(self.cmd)))
            elif job_done:
                self.logger.info("{0.job_id} on {0.job_node} is done:{1}".format(self, " ".join(self.cmd)))
            else:
                print(line+"\r",)

        # get returncode
        while self.cmd_process.poll() is None: pass
        sys.exit(self.cmd_process.returncode)

class CSDLSFSubmitter(LSFSubmitter):
    def __init__(self, args):
        LSFSubmitter.__init__(self, args)
        self.interactive_default_q = "interactive"
        self.sync_default_q = "normal"
        self.batch_default_q = "normal"
        self.default_resource = "rusage[mem=2GB]"
        self.default_project = "moc"

class PTGLSFSubmitter(LSFSubmitter):
    def __init__(self, args):
        LSFSubmitter.__init__(self, args)
        self.interactive_default_q = "interactive.q"
        self.sync_default_q = "m-m1-be.q"
        self.batch_default_q = "m-m1-be-q."
        self.default_resource = "rusage[mem=5GB]"
        self.default_project = "m-m1"

class TONGCHIPSLSFSubmitter(LSFSubmitter):
    def __init__(self, args):
        LSFSubmitter.__init__(self, args)
        self.interactive_default_q = "interactive"
        self.sync_default_q = "interactive"
        self.batch_default_q = "interactive"
        self.default_resource = "rusage[mem=5GB]"
        self.default_project = "vast"
        # self.default_cpu = 16

class SubmitterFactory:
    def __init__(self, args):
        self.logger = logging.getLogger("SubmitterFactory")
        self.all_cs_classes = {"csd"    : CSDLSFSubmitter,
                               "ptg"    : PTGLSFSubmitter,
                               "tongchips"     : TONGCHIPSLSFSubmitter,
                               "bare"   : BareSubmitter,
                               }
        self.args = args
        self.cmd_submitter_class = None
        self.cmd_submitter = None
        
        if self.args.submitter_type is None:
            self.InferSubmitter()
        else:
            self.cmd_submitter_class = self.all_cs_classes[self.args.submitter_type]

        self.cmd_submitter = self.cmd_submitter_class(self.args)

    def InferSubmitter(self):
        hostname = os.environ["HOSTNAME"]
        if re.match(r'.*cluster\.csd.*', hostname):
            self.cmd_submitter_class = self.all_cs_classes["csd"]
        elif re.match(r'.*t-head\.cn', hostname):
            self.cmd_submitter_class = self.all_cs_classes["ptg"]
        elif re.match(r'login|node', hostname):
            self.cmd_submitter_class = self.all_cs_classes["tongchips"]
        else:
            self.cmd_submitter_class = self.all_cs_classes["bare"]

    def Run(self):
        self.cmd_submitter.Run()
    
    def SetRunner(self, runner):
        self.cmd_submitter.runner = runner
