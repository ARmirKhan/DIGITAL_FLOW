#!/tools/gnu/python/3.5.0/5x/bin/python3

import configparser
import logging
import pathlib
import argparse
import re
import teelog

AP = argparse.ArgumentParser(parents=[teelog.AP,])
AP.add_argument("--merge-tcl", dest="merge_tcl",
                help="Output merged Tcl file")
AP.add_argument("--gen-makefile", dest="gen_makefile",
                help="Generate gen_dynamic_eco.mk")
AP.add_argument("--current-block", dest="current_block", 
                help="Name of current synthesis or PR block under ECO")
AP.add_argument("--related-eco-block", dest="related_block", action='store_true',
                help="Output other ECO block names in this calling.")
AP.add_argument("--eco-type", dest="eco_type", choices=['syneco', 'preco'], default='syneco', 
                help="Current type of ECO to manage")
AP.add_argument("--eco-dirs", dest="eco_dirs", default=[], nargs='*')

class ECOTcl:
    def __init__(self, tclfile=None):
        self.tcl = list()
        self.tcl.append("#-- start of {} --\n".format(tclfile))
        if tclfile and tclfile.is_file():
            lineno = 0
            with open(str(tclfile), "r") as tcl:
                for line in tcl:
                    lineno += 1
                    if not re.match(r' *ude_syneco_(start|end)', line):
                        self.tcl.append(line)
        self.tcl.append("#-- end of {} --\n".format(tclfile))

    def __str__(self):
        s = "".join(self.tcl)
        return s
        

class ECO:
    def __init__(self, ini_file):
        self.logger   = logging.getLogger("{}".format(ini_file))
        self.ini_file = ini_file
        if ini_file.is_file():
            self.ParseINI(ini_file)
        else:
            self.logger.error("Invalid ini file")
            raise Exception

    def __str__(self):
        s = "{}@{}".format(self.name, self.ini_file)
        return s

    def ParseINI(self, ini_file):
        ini = configparser.ConfigParser()
        ini.optionxform = str
        ini.read(str(ini_file))
        if not 'doc' in ini:
            self.logger.error("No [doc] section for ECO")
            raise Exception
        else:
            doc = ini['doc']
            self.name = doc.get('name', None)
            if self.name is None:
                self.logger.error("No 'doc/name' for ECO")
                raise Exception
            else:
                self.logger.info("{}".format(self.name))

            self.issue = doc.get('issue', None)
            if self.issue is None:
                self.logger.error("No 'doc/issue' for ECO")
                raise Exception
            else:
                self.logger.debug("issue:{}".format(self.issue))

            self.fix = doc.get('fix', None)
            if self.fix is None:
                self.logger.error("No 'doc/fix' for ECO")
                raise Exception
            else:
                self.logger.debug("fix:{}".format(self.fix))

            
        self.tcl = {'syneco': dict(), 'preco':dict()}
        for eco_type in self.tcl:
            if eco_type in ini:
                for blk in ini[eco_type]:
                    tcl = ini[eco_type].get(blk, ".")
                    self.tcl[eco_type][blk] = ECOTcl(ini_file.parents[0] / tcl)
                    self.logger.info("{}:{}, {}".format(eco_type, blk, tcl))

                

class MergedECO:
    def __init__(self):
        self.logger = logging.getLogger("MergedECO")
        self.name   = ""
        self.eco    = list()
        self.tcl    = {"syneco" : dict(),
                       "preco"  : dict()}

    def __add__(self, eco):
        self.eco.append(eco)
        self.name += " {}".format(eco)
        for eco_type in eco.tcl:
            for blk in eco.tcl[eco_type]:
                if blk in self.tcl[eco_type]:
                    self.tcl[eco_type][blk] += "\n"
                    self.tcl[eco_type][blk] += "{}".format(eco.tcl[eco_type][blk])
                else:
                    self.tcl[eco_type][blk] = "{}".format(eco.tcl[eco_type][blk])
        return self

    def __str__(self):
        return "Mergeed ECO of: {}".format(self.name)

    def GenTcl(self, eco_type, blk_name, tclfile=None):
        s = "# {}\n\n".format(self.name)
        if blk_name in self.tcl[eco_type]:
            s += "ude_{}_start\n".format(eco_type)
            s += self.tcl[eco_type][blk_name]
            s += "ude_{}_end\n".format(eco_type)
        if tclfile is not None:
            with open(tclfile, "w") as tcl:
                tcl.write(s)

    def GenMakefile(self, makefile):
        s = "# {}\n\n".format(self.name)
        for blk in self.tcl['syneco']:
            s += "$(call add,fm_synddc,{0},$(PROJECT_TEST)/signoff/syneco/{0}/rslt/{0}.mapped.ddc)\n".format(blk)
        s += "ifneq ($(filter syneco,$(MAKECMDGOALS)),)\n"
        if len(self.tcl['syneco']):
            s += "$(call syneco-dependency-rule,$(syn_top_mod))\n"
        # split loop to make sure following function call will get fm_synddc instead of default synddc
        for blk in self.tcl['syneco']:
            s += "$(eval $(call syneco-synblk-rule,{}))\n".format(blk)
        s += "endif\n"
        
        s += "ifneq ($(filter synfm,$(MAKECMDGOALS)),)\n"
        s += "$(foreach m,$(call qget, ,{},synblk),$(eval $(call synfm-rule,$m)))\n".format(" ".join(self.tcl['syneco'].keys()))
        s += "endif\n"
        
        s += "\n"
        for blk in self.tcl['preco']:
            s += "$(call add,fm_prvg,{0},$(PROJECT_TEST)/signoff/preco/{0}/rslt/{0}.post_pr.vg)\n".format(blk)        

        s += "ifneq ($(filter preco,$(MAKECMDGOALS)),)\n"
        if len(self.tcl['preco']):
            s += "$(call preco-dependency-rule,$(pr_top_mod))\n"
        # split loop to make sure following function call will get fm_prvg instead of default prvg
        for blk in self.tcl['preco']:
            s += "$(eval $(call preco-prblk-rule,{}))\n".format(blk)
        s += "endif\n"
        
        s += "ifneq ($(filter prfm,$(MAKECMDGOALS)),)\n"
        s += "$(eval $(call prfm-rule,$(syn_top_mod),$(pr_top_mod)))\n"
        s += "endif\n"

        with open(makefile, "w") as mk:
            mk.write(s)

    



if __name__ == "__main__":
    args = AP.parse_args()
    teelog.Setup(args)

    merged_eco = MergedECO()

    for d in args.eco_dirs:
        eco = ECO(pathlib.Path(d) / "readme.ini")
        merged_eco = merged_eco + eco
        
    if args.gen_makefile:
        merged_eco.GenMakefile(args.gen_makefile)

    if args.merge_tcl:
        merged_eco.GenTcl(args.eco_type, args.current_block, args.merge_tcl)

    if args.related_block:
        all_block = set(merged_eco.tcl[args.eco_type].keys())
        related_block = all_block - {args.current_block}
        print(" ".join(related_block))
