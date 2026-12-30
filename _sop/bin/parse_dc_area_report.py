#!/tools/gnu/python/3.5.0/5x/bin/python3

import re
import logging
import argparse

AP = argparse.ArgumentParser(add_help=False)
AP.add_argument("--area-report", "-a", dest="area_report", required=True,
                help='Area report produced by DC "report_area -hierarchical -nosplit"')
AP.add_argument("--scopes", "-s", dest="scopes", action='append', 
                help='Scopes to be calculated')
AP.add_argument("--show-mem-inst", "-m", dest="show_mem_inst", action='store_true')
AP.add_argument("--show-ip-inst", "-i", dest="show_ip_inst", action='store_true')
AP.add_argument("--no-other", dest="use_other", action='store_false')
AP.add_argument("--depth", "-d", type=int, default=0, dest="depth",
                help="Depth from the given scope")

class AreaValue:
    def __init__(self):
        self.total_area = 0
        self.total_perctage = 0
        self.cmb_area = 0
        self.seq_area = 0
        self.mem_area = 0
        self.mem_bits = 0
        self.mem_inst = list()
        self.ip_area = 0
        self.ip_inst = list()
        
    def __str__(self):
        s = "{0.cmb_area:.4f}, {0.seq_area:.4f}, {0.mem_area:.4f}, {0.mem_bits}, {0.ip_area:.4f}".format(self)
        return s

    def __iadd__(self, x):
        if AreaValue != type(x):
            raise Exception("AreaValue doesn't support add with other type: {}".format(type(x)))

        self.cmb_area += x.cmb_area
        self.seq_area += x.seq_area
        self.mem_area += x.mem_area
        self.mem_bits += x.mem_bits
        self.mem_inst += x.mem_inst
        self.ip_area += x.ip_area
        self.ip_inst += x.ip_inst
        return self

    def ShowMemInst(self, indent='\t', sep='\n'):
        s = indent
        x = sep + indent
        s += x.join(self.mem_inst)
        return s
    
    def ShowIPInst(self, indent='\t', sep='\n'):
        s = indent
        x = sep + indent
        s += x.join(self.ip_inst)
        return s
        


    def PrintCSV(self, scope, args):
        print("{0}, {1}".format(scope, self))
        if args.show_mem_inst:
            print("{}".format(self.ShowMemInst()))
        if args.show_ip_inst:
            print("{}".format(self.ShowIPInst()))
        

class InstArea:
    def __init__(self, lineno, line):
        self.lineno = lineno
        self.line = line
        self.area = AreaValue()

        a = re.split(r'\s+', line)
        self.scope = a[0]
        self.design_name = a[6]

        self.area.cmb_area = float(a[3])
        self.area.seq_area = float(a[4])
        self.area.mem_inst = list()
        self.area.ip_inst = list()

        self.bbox_area = float(a[5])

        ram = re.match(r'.*__wrp_ram_.p_([0-9]+)x([0-9]+)', self.design_name)
        ram_bwm = re.match(r'.*__wrp_ram_.p_bwm_([0-9]+)x([0-9]+)', self.design_name)

        # ROM is conisdered as IP, rather than memory
        # rom = re.match(r'.*__wrp_rom_.p_([0-9]+)x([0-9]+)', self.design_name)
        if ram:
            mo = ram
        elif ram_bwm:
            mo = ram_bwm
        else:
            mo = None
            
        if self.bbox_area > 0:
            if mo:
                depth = int(mo.group(1))
                width = int(mo.group(2))
                self.area.mem_bits =  depth * width
                self.area.mem_area = self.bbox_area
                self.area.mem_inst.append(self.scope)
                self.area.ip_area = 0
            else:
                self.area.mem_bits = 0
                self.area.mem_area = 0
                self.area.ip_area = self.bbox_area
                self.area.ip_inst.append(self.scope)
            
    def __str__(self):
        s = "{}:{}".format(self.lineno, self.scope)
        return s
        

class ScopeArea:
    def __init__(self, name, scope=None):
        self.logger = logging.getLogger(name)
        self.scope_area = dict()
        self.name = name
        if scope is None:
            self.scope = name
        else:
            self.scope = scope
        self.hier = self.scope.split('/')
        self.scope_area[self.scope] = AreaValue()

    def AddArea(self, inst, depth=0):
        if re.match(self.scope, inst.scope):
            a = inst.scope.split('/')
            hier_diff = len(a) - len(self.hier)
            if  hier_diff <= depth and hier_diff > 0:
                if inst.scope not in self.scope_area:
                    self.scope_area[inst.scope] = AreaValue()

        added = False
        for s in self.scope_area:
            if re.match(s, inst.scope):
                self.scope_area[s] += inst.area
                added = True
        return added

    def ForceAddArea(self, inst):
        self.scope_area['Others'] += inst.area
        

    def PrintCSV(self, args):
        for s in sorted(self.scope_area):
            self.scope_area[s].PrintCSV(s, args)


class ScopeManager:
    def __init__(self, scope_list, use_other):
        self.logger = logging.getLogger("ScopeMng")
        self.scopes = list()
        if scope_list:
            for s in scope_list:
                self.scopes.append(ScopeArea(s))

        if use_other:
            self.other = ScopeArea("Others")
        else:
            self.other = None

    def PrintCSV(self, args):
        scopes = self.scopes
        if self.other:
             scopes.append(self.other)
        for s in scopes:
            s.PrintCSV(args)
        

    def AddArea(self, inst, depth=0):
        added = False
        for s in self.scopes:
            if s.AddArea(inst, depth):
                added = True

        if not added and self.other:
            self.logger.debug("Unrecoganized scope: {}, add to 'Other'".format(inst))
            self.other.ForceAddArea(inst)


                
def ParseAreaReport(args):
    scope_manager = ScopeManager(args.scopes, args.use_other)
    with open(args.area_report, 'r') as RPT:
        lineno = 0
        state = 'idle'
        for line in RPT:
            lineno += 1
            logging.debug("{} : {} : {}".format(state, lineno, line))
            if state == 'idle':
                if re.match(r'Hierarchical cell +Absolute.*', line):
                    state = 'header'
            elif state == 'header':
                if re.match(r'[A-Za-z]', line):
                    state = 'found'
            elif state == 'found':
                if re.match(r'[^A-Za-z].*', line):
                    logging.debug("Exit report at {}:{}".format(lineno, line))
                    state = 'idle'
                    
            if state == 'found':
                logging.debug('fount on {}'.format(line))
                inst_area = InstArea(lineno, line)
                scope_manager.AddArea(inst_area, args.depth)

    scope_manager.PrintCSV(args)


if __name__ == '__main__':
    import teelog
    ap = argparse.ArgumentParser(parents=[AP, teelog.AP])
    args = ap.parse_args()
    teelog.Setup(args)
    ParseAreaReport(args)
    
                
        
