#! /usr/bin/env python3

import logging
import argparse
import re
import math
import os
import subprocess


AP = argparse.ArgumentParser(add_help=False)
AP.add_argument("--module-name", "-m", dest="module_name", required=True, action="store",
                help='Module name for checking')
AP.add_argument("--directory", "-d", dest='directory', 
                help='Memory partion file')
AP.add_argument("--log", "-l", dest='log_file', 
                help='Log file')
AP.add_argument("--tcl-script", "-f", dest='tcl_script', 
                help="Tcl Script file")
AP.add_argument("--skip-main", "-s", dest='skip_main', action="store_true",
                help="Only run post process")

class RunVCStaticLint:
    def __init__(self, args):
        self.module    = args.module_name
        self.directory = args.directory
        self.script    = args.tcl_script
        self.log_file  = args.log_file
        self.args      = args
        self.logger = logging.getLogger("vc_lint:{}".format(self.module))

    def Run(self):
        os.chdir(self.directory)
        if not args.skip_main: 
            process = subprocess.Popen(["bsub", "-Is",
                                        "vc_static_shell", "-output_log_file", self.log_file, "-f", self.script],
                                       text=True,
                                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                       bufsize=1)

            for line in process.stdout:
                #line = line.rstrip()
                job_id   = re.match(r'Job <(.*)> is submi.*', line)
                job_node = re.match(r'<<Starting on (.*)>>', line)
                wt  = re.match(r'<<Waiting for dispatch.*>>', line)
                if job_id: 
                    print(job_id.group(1))
                elif job_node:
                    print(job_node.group(1))
                else:
                    # tee
                    print("{}\r".format(line), end='')

            # get returncode
            while process.poll() is None: pass

        self.PostProcess()

    def PostProcess(self):
        log_file = "{}/rpt/report_lint.rpt".format(self.directory)
        with open(log_file, 'r') as LOG:
            lineno = 0
            for line in LOG:
                lineno += 1
                mo = re.match(r' *Total +([0-9]+) +([0-9]+) +([0-9]+) +([0-9]+).*', line)
                if mo:
                    self.logger.info("Summary found:{}".format(line))
                    self.fatal    = int(mo.group(1))
                    self.error    = int(mo.group(2))
                    self.warning  = int(mo.group(3))
                    self.info     = int(mo.group(4))
                    break
            else:
                raise Exception("No summary found in log:{}:{}".format(log_file, lineno))

        if self.fatal == 0 and self.error == 0 and self.warning == 0:
            r = subprocess.run(["touch", ".lint_done"])
            r.check_returncode()
            print("vc_lint on {} successfully done".format(self.module))
        else:
            print("vc_lint on {}: fatal={}, error={}, warning={}".format(self.module,
                                                                         self.fatal,
                                                                         self.error,
                                                                         self.warning))
if __name__ == "__main__":
    import teelog
    ap = argparse.ArgumentParser(parents=[teelog.AP, AP,],
                                 add_help=True)
    args = ap.parse_args()
    teelog.Setup(args)
    x = RunVCStaticLint(args)
    x.Run()
