#!/usr/bin/env python3
#-*- coding:utf-8 -*-


import os
import argparse
import logging
import teelog
import sys


AP = argparse.ArgumentParser(parents=[teelog.AP,])
AP.add_argument("--romcodelist", "-l", dest="rom_code_list", required=True,
                help='list for rom partition and rom code')


class NameSpace:
    pass


class WrapRomCode():
    def __init__(self,name,depth,width,phy_depth,phy_width):
        self.name=name
        self.depth=depth
        self.width=width
        self.phy_width = phy_width
        self.phy_depth = phy_depth
        self.binfile = ''
        self.hexfile = ''

    def __eq__(self, x):
        if self.name  == x.name  and \
           self.depth == x.depth and \
           self.width == x.width:
            return True
        else:
            return False


    def __str__(self):
        s = self.name
        return s


    def SetPhy(self,phy):
        self.phyname = phy.strip('\n')


    def SetBin(self,binfile):
        self.binfile = binfile
        self.hexfile = self.binfile.replace('.bin','.rom.hex')


        
    def GenHex(self):
        rom_byte_width = int(self.width)/8
        binfile = open(self.binfile,"rb")
        hexfile = open(self.hexfile,"w+")
        ch = binfile.read(1) 
        i = 0
        byte_list = []
        while ch:
            i=i+1
            if i % rom_byte_width == 0:
                data = hex(ord(ch))[2:]
                #print(data)
                byte_list.insert(0,data.zfill(2))
                for byte in byte_list:
                    hexfile.write(byte)
                    hexfile.write(' ')
                hexfile.write("\n")
                byte_list.clear()
            else:
                data = hex(ord(ch))[2:]
                #print(data)
                byte_list.insert(0,data.zfill(2))         
            ch = binfile.read(1)
      
        binfile.close()
        hexfile.close()

    def GenPhysicalHex(self):
        hexfile = open(self.hexfile,"r")
        lines = hexfile.readlines() 
        i = 0
        for line in lines:
            i=i+1
            if i % int(self.phy_depth) == 0:
                byte_list=line.replace(' \n','').split(' ')
                #print(byte_list)
                j = (int(self.width)//8)
                for byte in byte_list:
                    j= j - 1
                    phyhexfilepath = '/workspace/naqu/lakey.hu/security_debug/naqu/design/memory/asic/rom_wrp_for_rom_code/'+ self.phyname + '_r' + str((i-1)//int(self.phy_depth)) + '_c' + str(j//(int(self.phy_width)//8)) + '.rom.hex'
                    phyhexfile = open(phyhexfilepath,"a+")
                    if j % (int(self.phy_width)//8) == 0:                        
                        phyhexfile.write(byte)
                        phyhexfile.write("\n")
                    else:
                        phyhexfile.write(byte)
                        #phyhexfile.write(' ')
                    phyhexfile.close() 
                byte_list.clear()
            else:
                byte_list=line.replace(' \n','').split(' ')
                #print(byte_list)
                j = (int(self.width)//8)
                #print(len(lines))
                for byte in byte_list:
                    j= j - 1
                    phyhexfilepath = '/workspace/naqu/lakey.hu/security_debug/naqu/design/memory/asic/rom_wrp_for_rom_code/'+ self.phyname + '_r' + str(i//int(self.phy_depth)) + '_c' + str(j//(int(self.phy_width)//8)) + '.rom.hex'
                    phyhexfile = open(phyhexfilepath,"a+")
                    if j % (int(self.phy_width)//8) == 0:                        
                        phyhexfile.write(byte)
                        phyhexfile.write("\n")
                    else:
                        phyhexfile.write(byte)
                        #phyhexfile.write(' ')
                    phyhexfile.close() 
                byte_list.clear()


    def GenPhysicalCDE(self):
        hexfile = open(self.hexfile,"r")
        lines = hexfile.readlines() 
        for i in range(0,int(self.depth)):
            if i < len(lines):
                byte_list=lines[i].replace(' \n','').split(' ')
                #print(byte_list)
                j = (int(self.width)//8)
                for byte in byte_list:
                    j= j - 1
                    phycdefilepath = '/workspace/naqu/lakey.hu/security_debug/naqu/design/memory/asic/rom_wrp_for_rom_code/'+ self.phyname + '_r' + str(i//int(self.phy_depth)) + '_c' + str(j//(int(self.phy_width)//8)) + '.rom.v'
                    phycdefile = open(phycdefilepath,"a+")
                    if (j % (int(self.phy_width)//8) == 0) and (i % int(self.phy_depth) != (int(self.phy_depth))-1):
                        phycdefile.write(byte)
                        phycdefile.write("\n")
                        phycdefile.write('@')
                        line_number = (i+1) % int(self.phy_depth)
                        line_number_str = '0x{:08X}'.format(line_number)
                        phycdefile.write(line_number_str.replace('0x',''))
                        phycdefile.write(' ')
                    else:
                        if (i % int(self.phy_depth) == 0) and ( j % (int(self.phy_width)//8) == (int(self.phy_width)//8)-1):
                            phycdefile.write('@00000000 ')
                        phycdefile.write(byte)
                        phycdefile.write('')
                    phycdefile.close() 
                byte_list.clear()
            else:
                for j in range(0, (int(self.width)//8)):
                    phycdefilepath = '/workspace/naqu/lakey.hu/security_debug/naqu/design/memory/asic/rom_wrp_for_rom_code/'+ self.phyname + '_r' + str(i//int(self.phy_depth)) + '_c' + str(j//(int(self.phy_width)//8)) + '.rom.v'
                    phycdefile = open(phycdefilepath,"a+")
                    if (j % (int(self.phy_width)//8) == (int(self.phy_width)//8-1)) and (i % int(self.phy_depth) != (int(self.phy_depth))-1):
                        phycdefile.write('00')
                        phycdefile.write("\n")
                        phycdefile.write('@')
                        line_number = (i+1) % int(self.phy_depth)
                        line_number_str = '0x{:08X}'.format(line_number)
                        phycdefile.write(line_number_str.replace('0x',''))
                        phycdefile.write(' ')
                    else:
                        if (i % int(self.phy_depth) == 0) and ( j % (int(self.phy_width)//8) == 0):
                            phycdefile.write('@00000000 ')
                        phycdefile.write('00')
                        phycdefile.write('')
                    phycdefile.close() 



class MemoryFactory:
    def __init__(self, name, mem_class):
        self.name      = name
        self.logger    = logging.getLogger(name)
        self.mems      = dict()
        self.mem_class = mem_class

    def __contains__(self, name):
        if name in self.mems:
            return True
        else:
            return False
    
    def __iter__(self):
        return iter(sorted(self.mems))

    def __getitem__(self, name):
        if name in self.mems:
            return self.mems[name]
        else:
            self.logger.error("No such memory: {}".format(name))
            raise Exception
    

    def Add(self, name,depth,width,phy_depth,phy_width):
        if name in self.mems:
            return self.mems[name]
        else:
            mem = self.mem_class(name,depth,width,phy_depth,phy_width)
            self.mems[str(mem)] = mem
            return mem


ROM_CODE = MemoryFactory('WrapRF', WrapRomCode)

            
def ParseRomCodeList(rom_code_list):
    logger = logging.getLogger("RomCodeList")
    with open(rom_code_list) as fh:
        for line in fh:
            line_list = line.split(' ')
            rom_name = line_list[0]
            rom_depth = line_list[1]
            rom_width = line_list[2]
            rom_phy_depth = line_list[3]
            rom_phy_width = line_list[4]
            rom_bin_file = line_list[5]
            rom_phyname = line_list[6]
            rom_code = ROM_CODE.Add(rom_name, rom_depth, rom_width, rom_phy_depth, rom_phy_width)
            rom_code.SetBin(rom_bin_file)
            rom_code.SetPhy(rom_phyname)


def GenWrapHex():
    logging.info("Generating wrapper rom hex code from binfile")
    for r in ROM_CODE:
        ROM_CODE[r].GenHex()

def GenPhysicalHex():
    logging.info("Generating physical rom hex code from wrap hex file")
    for r in ROM_CODE:
        ROM_CODE[r].GenPhysicalHex()

def GenPhysicalCDE():
    logging.info("Generating physical CDE romcode file  from wrap hex file")
    for r in ROM_CODE:
        ROM_CODE[r].GenPhysicalCDE()


if __name__ == '__main__':
    args = AP.parse_args()
    teelog.Setup(args)
    if args.rom_code_list:
        ParseRomCodeList(args.rom_code_list)
        GenWrapHex()
        GenPhysicalHex()
        GenPhysicalCDE()
        

