#!/usr/bin/env python3

import os
import math
import argparse
import logging
import teelog
import re

AP = argparse.ArgumentParser(parents=[teelog.AP,])
AP.add_argument("--memdbpath", "-p", dest="memory_db_path", required=True, action="append",
                help='memory data base path')



class NameSpace:
    pass

class MemChecker:
    def __init__(self, name):
        self.logger = logging.getLogger("FuncMem")
        self.view_list      = set()
        self.physical_mem   = set()
        self.ParseCheckerName(name)

    def ParseCheckerName(self, name):
        self.vendor   = ''
        self.mem_type = ''
        self.mem_port = ''
        self.fci      = None
        for i in re.split(r'_', name):
            if re.match(r'arm|tsmc', i):
                self.vendor= i
            elif re.match(r'sram|rf', i):
                self.mem_type = i
            elif re.match(r'1p|sp|2p|dp', i):
                self.mem_port = i
            elif re.match('fci', i):
                self.fic = True
            else:
                self.logger.error("Unrecoganized part:'{}' in '{}'".format(i, name))
                raise Exception

    def __eq__(self, x):
        if self.vendor   == x.vendor and \
           self.mem_type == x.mem_type and \
           self.fci      == x.fci and \
           self.mem_port == x.mem_port:
            return True
        else:
            return False


    def __str__(self):
        s = "{0.vendor}_{0.mem_type}_{0.mem_port}".format(self)
        if self.fci:
            s += "_fci"
        return s

    def AddPhysicalMem(self, physical_mem):
        self.physical_mem.add(physical_mem)

    def SetViewList(self, view_list):
        self.view_list   = (view_list)

    def CheckDb(self):
        for mem in self.physical_mem:
            mem_name = re.split('/',mem)[-1]
            file_list = os.listdir(mem)
            for view in self.view_list:
                filename = mem_name + view
                if filename in file_list:
                    #print("file {} exist".format(filename))
                    continue
                else:
                    self.logger.error("file {} not exist".format(filename))



def GenChecker():
    arm_filelist = {'_antenna.clf', '_atpg.v', '.bitmap', '.cdl', '.cpf', '.ctl', '_emulation.v', '.tv', '.upf', '.v', '.gds2', '.lef', '.masis', '.mdt', '.memlib', '.prf', \
'_ffg_cworstccworstt_0p85v_0p85v_105c.avm', '_ffg_cworstccworstt_0p85v_0p85v_105c.dat', '_ffg_cworstccworstt_0p85v_0p85v_105c.db_ccs_tnv', '_ffg_cworstccworstt_0p85v_0p85v_105c.lib.gz', '_ffg_cworstccworstt_0p85v_0p85v_105c.lib_ccs_tnv.gz', '_ffg_cworstccworstt_0p85v_0p85v_105c.ps', \
'_ffg_typical_0p825v_0p825v_125c.avm', '_ffg_typical_0p825v_0p825v_125c.dat', '_ffg_typical_0p825v_0p825v_125c.db_ccs_tnv', '_ffg_typical_0p825v_0p825v_125c.lib.gz', '_ffg_typical_0p825v_0p825v_125c.lib_ccs_tnv.gz', '_ffg_typical_0p825v_0p825v_125c.ps', \
'_ffg_typical_0p85v_0p85v_105c.avm', '_ffg_typical_0p85v_0p85v_105c.dat', '_ffg_typical_0p85v_0p85v_105c.db_ccs_tnv', '_ffg_typical_0p85v_0p85v_105c.lib.gz', '_ffg_typical_0p85v_0p85v_105c.lib_ccs_tnv.gz', '_ffg_typical_0p85v_0p85v_105c.ps', \
'_ffg_typical_0p935v_0p935v_125c.avm', '_ffg_typical_0p935v_0p935v_125c.dat', '_ffg_typical_0p935v_0p935v_125c.db_ccs_tnv', '_ffg_typical_0p935v_0p935v_125c.lib.gz', '_ffg_typical_0p935v_0p935v_125c.lib_ccs_tnv.gz', '_ffg_typical_0p935v_0p935v_125c.ps', \
'_ffgnp_cbestccbestt_0p825v_0p825v_0c.dat', '_ffgnp_cbestccbestt_0p825v_0p825v_0c.db_ccs_tnv', '_ffgnp_cbestccbestt_0p825v_0p825v_0c.lib.gz', '_ffgnp_cbestccbestt_0p825v_0p825v_0c.lib_ccs_tnv.gz', '_ffgnp_cbestccbestt_0p825v_0p825v_0c.ps', \
'_ffgnp_cbestccbestt_0p825v_0p825v_125c.dat', '_ffgnp_cbestccbestt_0p825v_0p825v_125c.db_ccs_tnv', '_ffgnp_cbestccbestt_0p825v_0p825v_125c.lib.gz', '_ffgnp_cbestccbestt_0p825v_0p825v_125c.lib_ccs_tnv.gz', '_ffgnp_cbestccbestt_0p825v_0p825v_125c.ps', \
'_ffgnp_cbestccbestt_0p825v_0p825v_m40c.dat', '_ffgnp_cbestccbestt_0p825v_0p825v_m40c.db_ccs_tnv', '_ffgnp_cbestccbestt_0p825v_0p825v_m40c.lib.gz', '_ffgnp_cbestccbestt_0p825v_0p825v_m40c.lib_ccs_tnv.gz', '_ffgnp_cbestccbestt_0p825v_0p825v_m40c.ps', \
'_ffgnp_cbestccbestt_0p935v_0p935v_0c.dat', '_ffgnp_cbestccbestt_0p935v_0p935v_0c.db_ccs_tnv', '_ffgnp_cbestccbestt_0p935v_0p935v_0c.lib.gz', '_ffgnp_cbestccbestt_0p935v_0p935v_0c.lib_ccs_tnv.gz', '_ffgnp_cbestccbestt_0p935v_0p935v_0c.ps', \
'_ffgnp_cbestccbestt_0p935v_0p935v_125c.dat', '_ffgnp_cbestccbestt_0p935v_0p935v_125c.db_ccs_tnv', '_ffgnp_cbestccbestt_0p935v_0p935v_125c.lib.gz', '_ffgnp_cbestccbestt_0p935v_0p935v_125c.lib_ccs_tnv.gz', '_ffgnp_cbestccbestt_0p935v_0p935v_125c.ps', \
'_ffgnp_cbestccbestt_0p935v_0p935v_m40c.dat', '_ffgnp_cbestccbestt_0p935v_0p935v_m40c.db_ccs_tnv', '_ffgnp_cbestccbestt_0p935v_0p935v_m40c.lib.gz', '_ffgnp_cbestccbestt_0p935v_0p935v_m40c.lib_ccs_tnv.gz', '_ffgnp_cbestccbestt_0p935v_0p935v_m40c.ps', \
'_ffgnp_rcbestccbestt_0p825v_0p825v_0c.dat', '_ffgnp_rcbestccbestt_0p825v_0p825v_0c.db_ccs_tnv', '_ffgnp_rcbestccbestt_0p825v_0p825v_0c.lib.gz', '_ffgnp_rcbestccbestt_0p825v_0p825v_0c.lib_ccs_tnv.gz', '_ffgnp_rcbestccbestt_0p825v_0p825v_0c.ps', \
'_ffgnp_rcbestccbestt_0p825v_0p825v_125c.dat', '_ffgnp_rcbestccbestt_0p825v_0p825v_125c.db_ccs_tnv', '_ffgnp_rcbestccbestt_0p825v_0p825v_125c.lib.gz', '_ffgnp_rcbestccbestt_0p825v_0p825v_125c.lib_ccs_tnv.gz', '_ffgnp_rcbestccbestt_0p825v_0p825v_125c.ps', \
'_ffgnp_rcbestccbestt_0p825v_0p825v_m40c.dat', '_ffgnp_rcbestccbestt_0p825v_0p825v_m40c.db_ccs_tnv', '_ffgnp_rcbestccbestt_0p825v_0p825v_m40c.lib.gz', '_ffgnp_rcbestccbestt_0p825v_0p825v_m40c.lib_ccs_tnv.gz', '_ffgnp_rcbestccbestt_0p825v_0p825v_m40c.ps', \
'_ffgnp_rcbestccbestt_0p935v_0p935v_0c.dat', '_ffgnp_rcbestccbestt_0p935v_0p935v_0c.db_ccs_tnv', '_ffgnp_rcbestccbestt_0p935v_0p935v_0c.lib.gz', '_ffgnp_rcbestccbestt_0p935v_0p935v_0c.lib_ccs_tnv.gz', '_ffgnp_rcbestccbestt_0p935v_0p935v_0c.ps', \
'_ffgnp_rcbestccbestt_0p935v_0p935v_125c.dat', '_ffgnp_rcbestccbestt_0p935v_0p935v_125c.db_ccs_tnv', '_ffgnp_rcbestccbestt_0p935v_0p935v_125c.lib.gz', '_ffgnp_rcbestccbestt_0p935v_0p935v_125c.lib_ccs_tnv.gz', '_ffgnp_rcbestccbestt_0p935v_0p935v_125c.ps', \
'_ffgnp_rcbestccbestt_0p935v_0p935v_m40c.dat', '_ffgnp_rcbestccbestt_0p935v_0p935v_m40c.db_ccs_tnv', '_ffgnp_rcbestccbestt_0p935v_0p935v_m40c.lib.gz', '_ffgnp_rcbestccbestt_0p935v_0p935v_m40c.lib_ccs_tnv.gz', '_ffgnp_rcbestccbestt_0p935v_0p935v_m40c.ps', \
'_ssgnp_cworstccworstt_0p675v_0p675v_0c.dat', '_ssgnp_cworstccworstt_0p675v_0p675v_0c.db_ccs_tnv', '_ssgnp_cworstccworstt_0p675v_0p675v_0c.lib.gz', '_ssgnp_cworstccworstt_0p675v_0p675v_0c.lib_ccs_tnv.gz', '_ssgnp_cworstccworstt_0p675v_0p675v_0c.ps', \
'_ssgnp_cworstccworstt_0p675v_0p675v_125c.avm', '_ssgnp_cworstccworstt_0p675v_0p675v_125c.dat', '_ssgnp_cworstccworstt_0p675v_0p675v_125c.db_ccs_tnv', '_ssgnp_cworstccworstt_0p675v_0p675v_125c.lib.gz', '_ssgnp_cworstccworstt_0p675v_0p675v_125c.lib_ccs_tnv.gz', '_ssgnp_cworstccworstt_0p675v_0p675v_125c.ps', \
'_ssgnp_cworstccworstt_0p675v_0p675v_m40c.dat', '_ssgnp_cworstccworstt_0p675v_0p675v_m40c.db_ccs_tnv', '_ssgnp_cworstccworstt_0p675v_0p675v_m40c.lib.gz', '_ssgnp_cworstccworstt_0p675v_0p675v_m40c.lib_ccs_tnv.gz', '_ssgnp_cworstccworstt_0p675v_0p675v_m40c.ps', \
'_ssgnp_cworstccworstt_0p765v_0p765v_0c.dat', '_ssgnp_cworstccworstt_0p765v_0p765v_0c.db_ccs_tnv', '_ssgnp_cworstccworstt_0p765v_0p765v_0c.lib.gz', '_ssgnp_cworstccworstt_0p765v_0p765v_0c.lib_ccs_tnv.gz', '_ssgnp_cworstccworstt_0p765v_0p765v_0c.ps', \
'_ssgnp_cworstccworstt_0p765v_0p765v_125c.avm', '_ssgnp_cworstccworstt_0p765v_0p765v_125c.dat', '_ssgnp_cworstccworstt_0p765v_0p765v_125c.db_ccs_tnv', '_ssgnp_cworstccworstt_0p765v_0p765v_125c.lib.gz', '_ssgnp_cworstccworstt_0p765v_0p765v_125c.lib_ccs_tnv.gz', '_ssgnp_cworstccworstt_0p765v_0p765v_125c.ps', \
'_ssgnp_cworstccworstt_0p765v_0p765v_m40c.dat', '_ssgnp_cworstccworstt_0p765v_0p765v_m40c.db_ccs_tnv', '_ssgnp_cworstccworstt_0p765v_0p765v_m40c.lib.gz', '_ssgnp_cworstccworstt_0p765v_0p765v_m40c.lib_ccs_tnv.gz', '_ssgnp_cworstccworstt_0p765v_0p765v_m40c.ps', \
'_ssgnp_rcworstccworstt_0p675v_0p675v_0c.dat', '_ssgnp_rcworstccworstt_0p675v_0p675v_0c.db_ccs_tnv', '_ssgnp_rcworstccworstt_0p675v_0p675v_0c.lib.gz', '_ssgnp_rcworstccworstt_0p675v_0p675v_0c.lib_ccs_tnv.gz', '_ssgnp_rcworstccworstt_0p675v_0p675v_0c.ps', \
'_ssgnp_rcworstccworstt_0p675v_0p675v_125c.dat', '_ssgnp_rcworstccworstt_0p675v_0p675v_125c.db_ccs_tnv', '_ssgnp_rcworstccworstt_0p675v_0p675v_125c.lib.gz', '_ssgnp_rcworstccworstt_0p675v_0p675v_125c.lib_ccs_tnv.gz', '_ssgnp_rcworstccworstt_0p675v_0p675v_125c.ps', \
'_ssgnp_rcworstccworstt_0p675v_0p675v_m40c.dat', '_ssgnp_rcworstccworstt_0p675v_0p675v_m40c.db_ccs_tnv', '_ssgnp_rcworstccworstt_0p675v_0p675v_m40c.lib.gz', '_ssgnp_rcworstccworstt_0p675v_0p675v_m40c.lib_ccs_tnv.gz', '_ssgnp_rcworstccworstt_0p675v_0p675v_m40c.ps', \
'_ssgnp_rcworstccworstt_0p765v_0p765v_0c.dat', '_ssgnp_rcworstccworstt_0p765v_0p765v_0c.db_ccs_tnv', '_ssgnp_rcworstccworstt_0p765v_0p765v_0c.lib.gz', '_ssgnp_rcworstccworstt_0p765v_0p765v_0c.lib_ccs_tnv.gz', '_ssgnp_rcworstccworstt_0p765v_0p765v_0c.ps', \
'_ssgnp_rcworstccworstt_0p765v_0p765v_125c.dat', '_ssgnp_rcworstccworstt_0p765v_0p765v_125c.db_ccs_tnv', '_ssgnp_rcworstccworstt_0p765v_0p765v_125c.lib.gz', '_ssgnp_rcworstccworstt_0p765v_0p765v_125c.lib_ccs_tnv.gz', '_ssgnp_rcworstccworstt_0p765v_0p765v_125c.ps', \
'_ssgnp_rcworstccworstt_0p765v_0p765v_m40c.dat', '_ssgnp_rcworstccworstt_0p765v_0p765v_m40c.db_ccs_tnv', '_ssgnp_rcworstccworstt_0p765v_0p765v_m40c.lib.gz', '_ssgnp_rcworstccworstt_0p765v_0p765v_m40c.lib_ccs_tnv.gz', '_ssgnp_rcworstccworstt_0p765v_0p765v_m40c.ps', \
'_tt_typical_0p75v_0p75v_25c.dat', '_tt_typical_0p75v_0p75v_25c.db_ccs_tnv', '_tt_typical_0p75v_0p75v_25c.lib.gz', '_tt_typical_0p75v_0p75v_25c.lib_ccs_tnv.gz', '_tt_typical_0p75v_0p75v_25c.ps', \
'_tt_typical_0p75v_0p75v_85c.avm', '_tt_typical_0p75v_0p75v_85c.dat', '_tt_typical_0p75v_0p75v_85c.db_ccs_tnv', '_tt_typical_0p75v_0p75v_85c.lib.gz', '_tt_typical_0p75v_0p75v_85c.lib_ccs_tnv.gz', '_tt_typical_0p75v_0p75v_85c.ps', \
'_tt_typical_0p85v_0p85v_25c.dat', '_tt_typical_0p85v_0p85v_25c.db_ccs_tnv', '_tt_typical_0p85v_0p85v_25c.lib.gz', '_tt_typical_0p85v_0p85v_25c.lib_ccs_tnv.gz', '_tt_typical_0p85v_0p85v_25c.ps', \
'_tt_typical_0p85v_0p85v_85c.avm', '_tt_typical_0p85v_0p85v_85c.dat', '_tt_typical_0p85v_0p85v_85c.db_ccs_tnv', '_tt_typical_0p85v_0p85v_85c.lib.gz', '_tt_typical_0p85v_0p85v_85c.lib_ccs_tnv.gz', '_tt_typical_0p85v_0p85v_85c.ps', \
}
    arm_sram_sp = MemChecker('arm_sram_sp')
    arm_sram_sp.SetViewList(arm_filelist)
    arm_rf_sp = MemChecker('arm_rf_sp')
    arm_rf_sp.SetViewList(arm_filelist)
    arm_rf_2p = MemChecker('arm_rf_2p')
    arm_rf_2p.SetViewList(arm_filelist)
    return arm_sram_sp,arm_rf_sp,arm_rf_2p



def ParseMem(memory_db_path,arm_sram_sp,arm_rf_sp,arm_rf_2p):
    logger = logging.getLogger("ParseMem")
    mem_name = re.split('/',memory_db_path)[-1]
    if mem_name.startswith('armts05_sramsp'):
        arm_sram_sp.AddPhysicalMem(mem)
    elif mem_name.startswith('armts05_rfsp'):
        arm_rf_sp.AddPhysicalMem(mem)
    elif mem_name.startswith('armts05_rf2p'):
        arm_rf_2p.AddPhysicalMem(mem)
    else:
        logger.error("no such memory:{}, which vendor?".format(mem))

def CheckMem(arm_sram_sp,arm_rf_sp,arm_rf_2p):
    arm_sram_sp.CheckDb()
    arm_rf_sp.CheckDb()
    arm_rf_2p.CheckDb()



'''            
        for i in re.split(r'_', name):
            elif re.serach(r'sram|rf', i):
                self.mem_type = i
            elif re.search(r'1p|sp|2p|dp', i):
                self.mem_port = i
(self.vendor, self.mem_info, self.peripheral_option, self.size_mux, self.arm_feature) = re.split(r'_', self.mem_dir)
        if re.search(r'sp',self.mem_info):
            self.mem_port = '1p'
            self.mapped_phys_port = '1p'
        elif re.search(r'2p',self.mem_info):
            self.mem_port = '2p'
            self.mapped_phys_port = '2p'
            
        if re.search(r'sram',self.mem_info):
            self.sram = True
            self.hde = True
        elif re.search(r'rf',self.mem_info):
            self.rf = True
'''



if __name__ == '__main__':
    args = AP.parse_args()
    teelog.Setup(args)
    arm_sram_sp,arm_rf_sp,arm_rf_2p=GenChecker()
    for mem in args.memory_db_path:
        ParseMem(mem,arm_sram_sp,arm_rf_sp,arm_rf_2p)
    CheckMem(arm_sram_sp,arm_rf_sp,arm_rf_2p)
