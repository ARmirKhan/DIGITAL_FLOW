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

def pri_all_file(dir):
    names = os.listdir(dir)
    li = set()
    for name in names:
        full_name = os.path.join(dir,name)
        if os.path.isdir(full_name):
            #print(full_name)
            #li.add(full_name)
            li.update(pri_all_file(full_name))
        else:
            li.add(full_name)
    return li


class NameSpace:
    pass

class MemChecker:
    def __init__(self, name):
        self.logger = logging.getLogger("MemChecker")
        self.view_list      = set()
        self.physical_mem   = set()
        self.example_name   = ''
        self.ParseCheckerName(name)

    def ParseCheckerName(self, name):
        self.vendor   = ''
        self.mem_type = ''
        self.mem_port = ''
        self.fci      = None
        for i in re.split(r'_', name):
            if re.match(r'arm|tsmc', i):
                self.vendor= i
            elif re.match(r'sram|rf|rom', i):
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

    def SetExampleName(self, example_name):
        self.example_name   = example_name
        
    def CheckDb(self):
        for mem in self.physical_mem:
            mem_name = '/' + re.split('/',mem)[-1]
            print(mem_name)
            file_list = pri_all_file(mem)
            for view in self.view_list:
                if (mem_name.startswith('/ts')):
                    filename = view.replace('/tongchips_lib/project/naqu/pre_100p/tsmc/','/tongchips_lib/project/naqu/100p/tsmc/').replace(self.example_name.split('_120a')[0],mem_name.split('_120a')[0]).replace(self.example_name,mem_name)
                else:
                    filename = view.replace('/tongchips_lib/project/naqu/pre_100p/tsmc/','/tongchips_lib/project/naqu/100p/tsmc/').replace(self.example_name,mem_name).replace(self.example_name.split('_120a')[0],mem_name)
                #filename = view.replace(self.example_name,mem_name).replace(self.example_name.split('_')[0],mem_name.split('_')[0])
                if filename in file_list:
                    #print("file {} exist".format(filename))
                    continue
                elif filename.replace(self.example_name.upper(),mem_name).replace(self.example_name.split('_120')[0].upper(),mem_name) in file_list:
                    #print("file {} exist".format(filename))
                    continue
                elif filename.replace(self.example_name.upper(),mem_name).replace(self.example_name.split('_120')[0].upper(),mem_name.split('_120')[0].upper()) in file_list:
                    #print("file {} exist".format(filename))
                    continue
                else:
                    self.logger.error("file {} not exist".format(filename))



def GenChecker():
    tsmc_sramsp_filelist = pri_all_file('/tongchips_lib/project/naqu/85p/tsmc/ts1n05hslvta256x21m4zhocpy_120b')
    tsmc_sram_sp = MemChecker('tsmc_sram_sp')
    tsmc_sram_sp.SetViewList(tsmc_sramsp_filelist)
    tsmc_sram_sp.SetExampleName('/ts1n05hslvta256x21m4zhocpy_120b')
    tsmc_romsp_filelist = pri_all_file('/tongchips_lib/project/naqu/pre_100p/tsmc/ts3n05ulvta2048x16m16zoy_120a')
    tsmc_rom_sp = MemChecker('tsmc_rom_sp')
    tsmc_rom_sp.SetViewList(tsmc_romsp_filelist)
    tsmc_rom_sp.SetExampleName('/ts3n05ulvta2048x16m16zoy_120a')
    tsmc_sram2p_filelist = pri_all_file('/tongchips_lib/project/naqu/pre_100p/tsmc/ts6n05ulvtb84x210m1zhocp_120a')
    tsmc_sram_2p = MemChecker('tsmc_sram_2p')
    tsmc_sram_2p.SetViewList(tsmc_sram2p_filelist)
    tsmc_sram_2p.SetExampleName('/ts6n05ulvtb84x210m1zhocp_120a')
    return tsmc_sram_sp,tsmc_rom_sp,tsmc_sram_2p



def ParseMem(memory_db_path,tsmc_sram_sp,tsmc_rrom_sp,tsmc_sram_2p):
    logger = logging.getLogger("ParseMem")
    mem_name = re.split('/',memory_db_path)[-1]
    #print(mem_name)
    if mem_name.startswith('ts1n05'):
        tsmc_sram_sp.AddPhysicalMem(mem)
    elif mem_name.startswith('ts3n05') or 'ts3n05' in mem_name:
        tsmc_rom_sp.AddPhysicalMem(mem)
    elif mem_name.startswith('ts6n05'):
        tsmc_sram_2p.AddPhysicalMem(mem)
    else:
        logger.error("no such memory:{}, which vendor?".format(mem))

def CheckMem(tsmc_sram_sp,tsmc_rom_sp,tsmc_sram_2p):
    tsmc_sram_sp.CheckDb()
    tsmc_rom_sp.CheckDb()
    tsmc_sram_2p.CheckDb()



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
    tsmc_sram_sp,tsmc_rom_sp,tsmc_sram_2p=GenChecker()
    for mem in args.memory_db_path:
        ParseMem(mem,tsmc_sram_sp,tsmc_rom_sp,tsmc_sram_2p)
    CheckMem(tsmc_sram_sp,tsmc_rom_sp,tsmc_sram_2p)
