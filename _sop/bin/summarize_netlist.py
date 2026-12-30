#!/tools/gnu/python/3.5.0/5x/bin/python3

import logging
import argparse
import re
import os
from pathlib import Path

AP = argparse.ArgumentParser(add_help=False)
AP.add_argument('--synthesis-directory', '-d', dest='syn_dir',
                help='Synthesis base directory, default value is $PROJECT_TEST/signoff/syn')
AP.add_argument('--modules', '-m', dest='modules', nargs='*', 
                help="Netlist module names to be summarized")


class NLqor:
    def __init__(self, syn_dir):
        self.name   = '{}_qor'.format(syn_dir.stem)
        self.logger = logging.getLogger(self.name)
        self.qor = dict()
        self.keys = [r"Levels of Logic", r"Critical Path Length", r"Critical Path Slack", r"Critical Path Clk Period", r"Total Negative Slack", r"No. of Violating Paths", r"Worst Hold Violation", r"Total Hold Violation", r"No. of Hold Violations", r"Hierarchical Cell Count", r"Hierarchical Port Count", r"Leaf Cell Count", r"Buf/Inv Cell Count", r"Buf Cell Count", r"Inv Cell Count", r"CT Buf/Inv Cell Count", r"Combinational Cell Count", r"Sequential Cell Count", r"Macro Count", r"Combinational Area", r"Noncombinational Area", r"Buf/Inv Area", r"Total Buffer Area", r"Total Inverter Area", r"Macro/Black Box Area", r"Net Area", r"Cell Area", r"Design Area", r"Total Number of Nets", r"Nets With Violations", r"Max Trans Violations", r"Max Cap Violations", r"Resource Sharing", r"Logic Optimization", r"Mapping Optimization", r"Overall Compile Time", r"Overall Compile Wall Clock Time"]

        self.rpt = syn_dir / 'rpt/qor.rpt'
        if self.rpt.is_file():
            self.Parse()
            self.qor['gatecount'] = (self.qor['Combinational Area'] + self.qor['Noncombinational Area']) / 0.378
        else:
            self.logger.warning('No rpt/qor.rpt file found')




    def Parse(self):
        state = 's0'
        with self.rpt.open() as rpt:
            lineno = 0
            key = ''
            for line in rpt:
                lineno += 1
                if state == 's0':
                    for k in self.keys:
                        if re.search(k, line):
                            mo_na    = re.match(r'.*' + k + r": +(uninit|n/a)", line)
                            mo_value = re.match(r'.*' + k + r": +(-?[.0-9]+)", line)
                            if mo_na:
                                self.qor[k] = mo_na.group(1)
                            elif mo_value:
                                self.qor[k] = float(mo_value.group(1))
                                self.logger.debug("{} = {}".format(k, self.qor[k]))
                            else:
                                # line break
                                state = 's1'
                            key = k
                            break
                elif state == 's1':
                    mo = re.match(r'^ +([.0-9]+)', line)
                    if mo:
                        self.qor[key] = float(mo.group(1))
                        state = 's0';
                    else:
                        self.logger.error("{}:Can find value for '{}' after line break".format(lineno,key))
                        raise Exception
                        
                
                


class NLmemory:
    def __init__(self, syn_dir):
        self.name = '{}_memory'.format(syn_dir.stem)
        self.logger = logging.getLogger(self.name)
        self.rpt = syn_dir / 'rpt/memory_instance.rpt'
        self.total_bits = 0
        if self.rpt.is_file():
            self.Parse()
        # else:
        #     self.logger.warning('No rpt/memory_instance.rpt file found')

    def Parse(self):
        with self.rpt.open() as rpt:
            lineno = 0
            for line in rpt:
                lineno += 1
                mo = re.match(r'.*_([0-9]+)x([0-9]+)', line)
                if mo:
                    depth = int(mo.group(1), 10)
                    width = int(mo.group(2), 10)
                    bits = depth * width
                    self.logger.debug("{}: {}".format(mo.group(0), bits))
                    self.total_bits += bits
                    
                    



class ModuleNetlist:
    def __init__(self, syn_dir):
        self.name    = syn_dir.stem
        self.logger  = logging.getLogger(self.name)
        self.syn_dir = syn_dir

        self.Summarize()

    def Summarize(self):
        self.qor     = NLqor(self.syn_dir)
        self.memory  = NLmemory(self.syn_dir)

class AllModuleNetlist:
    def __init__(self, module_paths):
        self.logger = logging.getLogger('NLs')
        self.module_paths = module_paths
        self.nls = list()
        for m in self.module_paths:
            self.nls.append(ModuleNetlist(m))
        
    def Report(self):
        for nl in self.nls:
            self.logger.info("{}: gatecount={:.2f}, membits={}".format(nl.name,
                                                                   nl.qor.qor['gatecount'],
                                                                   nl.memory.total_bits))
                



if __name__ == '__main__':
    import teelog

    ap = argparse.ArgumentParser(add_help=True, parents=[AP, teelog.AP])
    args = ap.parse_args()
    teelog.Setup(args)

    syn_path = None

    if args.syn_dir:
        syn_path = Path(NetlistAuditSummary(args.syn_dir))
    else:
        project_test = os.environ.get('PROJECT_TEST', None)
        if project_test is not None:
            syn_path = Path(project_test) / 'signoff' / 'syn'
        else:
            logging.error("No PROJECT_TEST environment found")
            raise Exception

    module_paths = list()
    if args.modules is None:
        for i in syn_path.glob('*'):
            p = syn_path / i
            if p.is_dir():
                module_paths.append(p)
    else:
        for i in args.modules:
            p = syn_path / i
            if p.is_dir():
                module_paths.append(p)
            else:
                logging.warning("{} synthesis dir is not found".format(i))
                
    
    x = AllModuleNetlist(module_paths)
    x.Report()
