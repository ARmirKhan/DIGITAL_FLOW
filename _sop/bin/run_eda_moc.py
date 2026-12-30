#! /usr/bin/env python3
import run_eda
import teelog
import argparse

class RunFactoryMOC(run_eda.RunFactory):
    def __init__(self, args):
        run_eda.RunFactory.__init__(self, args)

        if self.args.bsub_project is None:
            self.args.bsub_project = "moc"

        self.args.bsub_interactive_default_q = "interactive"
        self.args.bsub_sync_default_q = "normal"
        self.args.bsub_batch_default_q = "normal"

        if self.args.bsub_resource is None:
            self.args.bsub_resource = "rusage[mem=5G]"


ap = argparse.ArgumentParser(parents=[teelog.AP, run_eda.AP,],
                             add_help=True)
args = ap.parse_args()
teelog.Setup(args)

fact = RunFactoryMOC(args)
fact.Run()
