#! /usr/bin/env python3

import teelog
import argparse
import ToolRunner
import CMDSubmitter

AP = argparse.ArgumentParser(add_help=False, parents=[ToolRunner.AP, CMDSubmitter.AP])

if __name__ == "__main__":
    ap = argparse.ArgumentParser(add_help=True, parents=[teelog.AP, AP])
    args = ap.parse_args()
    teelog.Setup(args)

    rf = ToolRunner.RunnerFactory(args)
    sf = CMDSubmitter.SubmitterFactory(args)
    sf.SetRunner(rf.runner)

    sf.Run()
