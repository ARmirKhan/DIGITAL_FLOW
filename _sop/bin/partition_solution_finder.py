#!/usr/bin/env python3

import os
import math
import csv
import argparse
import shutil
import fcntl
import subprocess
import logging
import teelog
import re
import time
import numpy

AP = argparse.ArgumentParser(parents=[teelog.AP,])
AP.add_argument("--wraplist", "-w", dest="wrap_list", required=False,
                help='wraper list that do not has partition solution, only has mod/freq/channel_height/func_mem/wrap_mem columns ')
AP.add_argument("--solutionlist", "-s", dest="solution_list",
                help='solution finder result list')
AP.add_argument("--allsolutionlist", "-al", dest="all_list", 
                help='all list of finder')
AP.add_argument("--compiler_para_file", "-c", dest="compiler_para_file", help='module sim.log is used to generated this module\'s filelist')
AP.add_argument("--additional_cycle", "-a", dest="additional_cycle", help='additional cycle num')
AP.add_argument("--partition", "-p", dest='partition', 
                help='Memory partion file')
AP.add_argument("--physical-memory-type", "-t", dest='phys_mem_vendor', 
                default='armts05',
                choices=['tsmc_28hpc', 'tsmc_28hpc_plus', 'tsmcn5p', 'tsmcn05', 'arm', 'armts05', 'armfcits05', 'umc40', 'umc55', 'xilinx', 'snpsts28', 'snpsts12', 'snpsts05'],
                help="Physical memory type")

class NameSpace:
    pass

def log2(x):
    x1 = math.log(x)
    x2 = math.log(2)
    q     = x1 / x2
    #logging.debug("x1={}, x2={}, q=x1/x2={}".format(x1, x2, q))
    return q

def ceillog2(x):
    x1 = math.log(x)
    x2 = math.log(2)
    return math.ceil(x1/x2)

def IsNotPerfectPower2(x):
    q = log2(x)
    if math.ceil(q) != q:
        return True
    else:
        return False


class Memory:
    def __init__(self, name, ignore_pattern=list()):
        self.instances           = set()
        self.ParseMemoryName(name, ignore_pattern)

    def ParseMemoryName(self, name, ignore_pattern):
        self.extra_qualification = None
        self.redundancy          = None
        self.slice1              = None
        self.uhde                = None
        self.fci                 = None
        self.hde                 = None
        self.gate                = None
        self.ecc                 = None
        self.par                 = None
        self.bwm                 = None
        self.index               = None
        self.sel                 = None
        self.freq                = ''
        self.channel_height      = ''
        self.power_gating        = None                
        for i in re.split(r'_', name):
            if re.match(r'ram|rom', i):
                self.mem_type = i
            elif re.match(r'1p|sp|2p|dp', i):
                self.mem_port = i
            elif re.match(r'\d+x\d+', i):
                (depth, width) = re.split(r'x', i)
                self.depth = int(depth, 10)
                self.width = int(width, 10)
                self.addr_w = ceillog2(self.depth)
            elif re.match(r'extra|qualification', i):
                self.extra_qualification = True
            elif re.match(r'redundancy', i):
                self.redundancy = True
            elif re.match(r'slice1', i):
                self.slice1 = True
            elif re.match(r'uhde', i):
                self.uhde = True
            elif re.match(r'hde', i):
                self.hde = True
            elif re.match(r'gate', i):
                self.gate = True
            elif re.match(r'bwm', i):
                self.bwm = True
            elif re.match(r'ecc', i):
                self.ecc = True
            elif re.match(r'par', i):
                self.par = True
            elif i in ignore_pattern:
                continue
            #lakey-partition format update
            elif re.match(r'\d+MHz',i):
                self.freq = str(i).replace('MHz','')
            elif re.match(r'h\d+',i):
                self.channel_height = str(i).replace('h','')
            elif re.match(r'pg', i):
                self.power_gating = True                
            #wyatt-v3
            elif re.match(r'\d+',i):
                self.index = True
                self.sel = str(i)
            else:
                self.logger.error("Unrecoganized part:'{}' in '{}'".format(i, name))
                raise Exception

            if self.sel == None:
                self.sel = str(0)
    


    def __eq__(self, x):
        if self.extra_qualification == x.extra_qualification and \
           self.redundancy == x.redundancy and \
           self.ecc == x.ecc and \
           self.par == x.par and \
           self.bwm == x.bwm and \
           self.mem_type == x.mem_type and \
           self.mem_port == x.mem_port and \
           self.width == x.width and \
           self.depth == x.depth:
            return True
        else:
            return False


    def __str__(self):
        s = "{0.mem_type}_{0.mem_port}".format(self)
        if self.bwm:
            s += "_bwm"
        if self.extra_qualification:
            s += "_extra_qualification"
        if self.redundancy:
            s += "_redundancy"
        s += "_{0.depth}x{0.width}".format(self)
        if self.ecc:
            s += "_ecc"
        if self.par:
            s += "_par"
        if self.power_gating:
            s += "_pg"            
        if self.index:
            s += "_" + self.sel
        return s
    

    def AddInstance(self, inst):
        self.instances.add(inst)

class FunctionMemory(Memory):
    def __init__(self, name):
        self.logger = logging.getLogger("FuncMem")
        #self.wrap      = None
        self.wrap      = set()
        Memory.__init__(self, name)
        self.inst_num = 0

    def __hash__(self):
        return hash((self.mem_type, self.mem_port, self.depth, self.width,
                     self.extra_qualification, self.redundancy, self.ecc, self.par))
        
    def SetWrap(self, wrap):
        #self.wrap = wrap
        self.wrap.add(wrap)

    def AddInstNum(self):
        self.inst_num += 1

    def SetInstNum(self, num):
        self.inst_num =num

    def ParameterModuleName(self):
        s = "{0.mem_type}_{0.mem_port}".format(self)
        if self.bwm:
            s += "_bwm"
        if self.extra_qualification:
            s += "_extra_qualification"
        if self.redundancy:
            s += "_redundancy"
        return s
    def GenMakefile(self):
        s = ''
        #s += "# {0} {0.wrap} {1}\n".format(self, len(self.instances))
        s += "# {0}".format(self)
        for j in self.wrap:
            s += " {0} ".format(j)
        s += "{0}\n".format(len(self.instances))
        for i in sorted(self.instances):
            s += "#  {}\n".format(i)
        s += "$(call declare-mod,{})\n".format(self)
        s += "$(call add,mod,{0},".format(self)
        for m in self.wrap:
            #print(self)
            s += " {0}".format(m)
        s += ")"
        s += "\n\n"
        return s

class WrapMemory (Memory):
    def __init__(self, name):
        # wrp_ram_2p_4096x156
        self.logger = logging.getLogger("WrapMem")
        self.vertical_conat = None
        self.partition_ref = None
        self.div = None
        self.rem = None
        self.func = set()
        self.mod_name = ''
        self.mod_name = name.replace('wrp_','').split('subsys_')[0]
        Memory.__init__(self, name.split('subsys_')[1], ('wrp',))
        self.dp_2p_bridge = None
        self.inst_num = 0
        self.solution_list = []

    def __eq__(self, x):
        if self.extra_qualification == x.extra_qualification and \
           self.redundancy == x.redundancy and \
           self.ecc == x.ecc and \
           self.par == x.par and \
           self.bwm == x.bwm and \
           self.mem_type == x.mem_type and \
           self.mem_port == x.mem_port and \
           self.width == x.width and \
           self.mod_name == x.mod_name and \
           self.sel == x.sel and \
           self.depth == x.depth:
            return True
        else:
            return False
        
    def SetFunc(self, func):
        self.func=func


    def GenWrapPorts(self,):
        s = ''
        indent = "       "
        if self.mem_type == 'rom':
            s += indent + "(input clk, rst_n, en,\n"
            s += indent + " input [ADDR_W-1:0] addr,\n"
            s += indent + " output [WIDTH-1:0] wrp_dout);\n"
        elif self.mem_type == 'ram':
            if self.mem_port == '1p':
                s += indent + "(input clk, rst_n, en, wr,\n"
                s += indent + " input [ADDR_W-1:0] addr,\n"
                s += indent + " input [WIDTH-1:0] wrp_din,\n"
                if self.bwm:
                    s += indent + " input [WIDTH-1:0] bwm,\n"                    
                if self.div.fci:
                    s += indent + " input [3:0] lre,\n"
                if self.div.power_gating:
                    s += indent + " input pdw,\n"
                    s += indent + " output prdyn,\n"
                s += indent + " output [WIDTH-1:0] wrp_dout);\n"
            elif self.mem_port == '2p':
                s += indent + "(input clka, rst_n_a, ena, wra, clkb, rst_n_b, enb,\n"
                s += indent + " input [ADDR_W-1:0] addra, addrb,\n"
                s += indent + " input [WIDTH-1:0]  wrp_dina,\n"
                if self.bwm:
                    s += indent + " input [WIDTH-1:0] bwma,\n"                    
                s += indent + " output [WIDTH-1:0] wrp_doutb);\n"
            elif self.mem_port == 'dp':
                s += indent + "(input clka, rst_n_a, ena, wra, clkb, rst_n_b, enb, wrb,\n"
                s += indent + " input [ADDR_W-1:0] addra, addrb,\n"
                s += indent + " input [WIDTH-1:0] wrp_dina, wrp_dinb,\n"
                if self.bwm:
                    s += indent + " input [WIDTH-1:0] bwma, bwmb\n"                    
                s += indent + " output [WIDTH-1:0] wrp_douta, wrp_doutb);\n"
            else:
                raise Exception("What the fuck of mem_port: {}".format(self.mem_port))
        else:
            raise Exception("What the fuck of mem_type: {}".format(self.mem_type))
        return s



    def __hash__(self):
        return hash((self.mem_type, self.mem_port, self.depth, self.width))

    def __str__(self):
        s = "wrp_" + self.mod_name +"subsys_"+ self.freq+"MHz_h"+self.channel_height+"_" + Memory.__str__(self)
        return s

    def AddInstNum(self):
        self.inst_num += 1

    def SetInstNum(self, num):
        self.inst_num =num

#    def SetPartition(self, div, rem):
#        self.div = div
#        self.rem = rem
#        self.CheckPartition()
#lakey v1 for new partition format
    def SetDIV(self, div):
        self.div = div
        #self.CheckPartition()

    def SetREM(self, rem):
        self.rem = rem
        self.CheckPartition()

    def CheckPartition(self):
        if self.rem and self.div.phys_type != self.rem.phys_type:
            self.logger.error("different type div and rem: {} and {}".format(self.div.phys_type,
                                                                             self.rem.phys_type))
            raise Exception
        if self.mem_port == '1p' and self.div.mapped_phys_port != '1p' and self.div.mapped_phys_port != 'sp':
            self.logger.error("1p can only be made from 1p, div is: {} ({})".format(self.div.mapped_phys_port,
                                                                                    self.div.phys_type))
            raise Exception
        if self.mem_port == 'dp' and self.div.mapped_phys_port != 'dp':
            self.logger.error("dp can only be made from dp, div is: {} ({})".format(self.div.mapped_phys_port,
                                                                                    self.div.phys_type))
            raise Exception
        if self.mem_port == '2p':
            if self.div.mapped_phys_port == 'dp':
                self.logger.info("2p made from dp: {} <- {}".format(self, self.div))
                self.dp_2p_bridge = True
            elif self.div.mapped_phys_port == '2p':
                pass
            else:
                self.logger.error("{}:2p can only be made from 2p/dp, div is: {} ({})".format(self,
                                                                                              self.div.mapped_phys_port,
                                                                                              self.div.phys_type))
                raise Exception
        if self.div.depth < self.depth:
            self.vertical_conat = True
            self.logger.info("vertical concat needed: {} <- {}".format(self, self.div))
            if IsNotPerfectPower2(self.div.depth):
                self.logger.error("Depth of div is not perfect power 2: {}".format(self.div.depth))
                raise Exception
#lakey v1 for new partition format
    def GenFilelist(self):            
        s = ""
        s += "$(call add,mod," + self.mod_name + ",{0})\n".format(self)
        return s


    def GenVerilog(self):
        s = "";
#        s += "`define {}_div {}\n".format(self, self.div)
#        s += "`define {}_rem {}\n".format(self, self.rem)
        s += "module {} ".format(self)
        s += "#(parameter DEPTH={0.depth}, parameter WIDTH={0.width}, parameter ADDR_W={0.addr_w})\n".format(self)
        s += self.GenWrapPorts()

        s += '`include "common_funcs.vh"\n'
        s += '`include "connection_template.vh"\n'
        s += '`include "bd_{}.vh"\n'.format(self)
        s += "  localparam DIV_M_DEPTH  = {};\n".format(self.div.depth)
        s += "  localparam DIV_M_WIDTH  = {};\n".format(self.div.width)
        s += "  localparam DIV_M_ADDR_W = {};\n".format(self.div.addr_w)
        s += "  localparam REM_M_WIDTH  = {};\n".format(self.rem.width)
        s += "  localparam REM_WIDTH    = WIDTH % DIV_M_WIDTH;\n"
        #if self.div.redundancy:
        s += "  localparam ARM_REDUNDANCY_DIV_W    = log2(DIV_M_WIDTH);\n"
        s += "  localparam ARM_REDUNDANCY_REM_W    = log2(REM_M_WIDTH);\n"
        s += "  localparam COL          = WIDTH / DIV_M_WIDTH;\n"
        s += "  localparam ROW          = DEPTH <= DIV_M_DEPTH ? 1 : \n"
        s += "                            DEPTH/DIV_M_DEPTH + (DEPTH%DIV_M_DEPTH ? 1:0);\n"

        if self.div.vendor == 'umc55':
            s += "  localparam DIV_UMC_BITS   = {};\n".format(self.div.bits)
            s += "  localparam DIV_UMC_BYTES  = {};\n".format(self.div.groups)
            s += "  localparam REM_UMC_BITS   = {};\n".format(self.rem.bits)
            s += "  localparam REM_UMC_BYTES  = {};\n".format(self.rem.groups)

        s += "  wire [ROW-1:0][WIDTH-1:0] par_dout, par_douta, par_doutb;\n"
        s += "  wire [ROW-1:0][DIV_M_WIDTH-REM_WIDTH-1:0] dummy_dout, dummy_douta, dummy_doutb;\n"
        # s += "  wire [WIDTH-1:0]  wrp_din, wrp_dina, wrp_dinb, wrp_dout, wrp_douta, wrp_doutb;\n"
        # s += "  wire wr, wra, wrb, en, ena, enb, clk, clka, clkb;\n"
        if self.div.power_gating:
            s += "  localparam COL_PG = COL + (WIDTH%DIV_M_WIDTH? 1:0);\n"
            s += "  wire [ROW-1:0][COL_PG-1:0] PDW;\n"
            s += "  wire [ROW-1:0][COL_PG-1:0] PRDYN;\n"
        s += "  genvar  i, col, row;\n"

        if self.mem_port == '1p':
            s += "  `internal_addr_connect(addr);\n"
            s += "  `create_row_sel(addr);\n"
        else:
            s += "  `internal_addr_connect(addra);\n"
            s += "  `internal_addr_connect(addrb);\n"
            s += "  `create_row_sel(addra);\n"
            s += "  `create_row_sel(addrb);\n"

        if self.mem_port == '1p':
            s += "  `wrapper_mux_1p;\n"
        elif self.mem_port == '2p':
            s += "  `wrapper_mux(b);\n"
        elif self.mem_port == 'dp':
            s += "  `wrapper_mux(a);\n"
            s += "  `wrapper_mux(b);\n"
        else:
            self.logger.error("What the fuck of mem_port: {}".format(self.mem_port))
            raise Exception

        if self.dp_2p_bridge:
            s += "  `wrp_dp_2p_bridge;\n"
            if self.bwm :
                s += "  `wrp_dp_2p_bridge_bwm;\n"

        s += "  generate\n"
        s += "     for (row=0; row<ROW; row=row+1) begin:row_inst\n"
        s += "        for (col=0; col<COL; col=col+1) begin:col_inst\n"
        s += "           {0} {0} {1};\n".format(self.div, self.div.GenConnection('div'))
        s += "        end\n"
        s += "        if (REM_WIDTH)\n"
        s += "           if (REM_M_WIDTH > REM_WIDTH) begin:over_concat_div\n"
        s += "              {0} {0} {1};\n".format(self.rem, self.rem.GenConnection('over'))
        s += "           end\n"
        s += "           else begin: perfect_rem\n"
        s += "              {0} {0} {1};\n".format(self.rem, self.rem.GenConnection('rem'))
        s += "           end\n"
        if self.div.power_gating:
            s += "        for (col=0; col<COL_PG; col=col+1) begin:pgpin_connect\n"
            s += "           if (row == 0 && col == 0) begin:fist_memory\n"
            s += "              assign PDW[row][col] = pdw;\n"
            s += "           end\n"
            s += "           else if (col == 0) begin:col1_memory\n"
            s += "              assign PDW[row][col] = PRDYN[row-1][COL_PG-1];\n"
            s += "           end\n"
            s += "           else begin\n"
            s += "              assign PDW[row][col] = PRDYN[row][col-1];\n"
            s += "           end\n"
            s += "        end\n"
        s += "      end\n"
        s += "   endgenerate\n"
        if self.div.power_gating:
            s += "   assign prdyn = PRDYN[ROW-1][COL_PG-1];\n"
        s += "endmodule\n"
    
        return s



    

    def GenBackdoor(self, bd_type, access_type):
        '''
        bd_type:
         - rtl: Original RTL 
         - gls: Netlist for Gatelevel simulation
         - dft: Post DFT RTL, hierarchy name might be changed
        access_type: rd, wr
        '''
        
        div_col_inst_template = dict()
        div_col_inst_template['rtl'] = 'row_inst[{0.row}].col_inst[{0.col}].'
        div_col_inst_template['dft'] = '\\row_inst[{0.row}] .\\col_inst[{0.col}] .'
        div_col_inst_template['gls'] = 'row_inst_{0.row}__col_inst_{0.col}__'

        rem_over_concat_template = dict()
        rem_over_concat_template['rtl'] = 'rem_row_inst[{0.row}].over_concat_div.'
        rem_over_concat_template['dft'] = '\\rem_row_inst[{0.row}] .over_concat_div.'
        rem_over_concat_template['gls'] = 'rem_row_inst_{0.row}__over_concat_div_'

        
        rem_perfect_template = dict()
        rem_perfect_template['rtl'] = 'rem_row_inst[{0.row}].perfect_rem.'
        rem_perfect_template['dft'] = '\\rem_row_inst[{0.row}] .perfect_rem.'
        rem_perfect_template['gls'] = 'rem_row_inst_{0.row}__perfect_rem_'


        self.rem_width = self.width % self.div.width
        if self.depth <= self.div.depth:
            self.rows = 1
        else:
            self.rows = int(self.depth / self.div.depth)
            if self.depth % self.div.depth: 
                self.rows += 1

        self.cols = int(self.width/self.div.width)

        s = "`define bd_{}_template_{}(suffix, hierarchy) \\\n".format(access_type, self)

        if access_type == 'rd': 
            s += "function reg [{}-1:0] bd_rd_{}_``suffix; \\\n".format(self.width, self)
        else:
            s += "function reg [{}-1:0] bd_wr_{}_``suffix; \\\n".format(self.width, self)
        
        s += "input reg [{}-1:0] addr; \\\n".format(self.addr_w)

        if access_type == 'wr': 
            s += "input reg [{}-1:0] wr_data; \\\n".format(self.width)
                      
        s += "reg [{}-1:0]         data; \\\n".format(self.width)

        if access_type == 'wr': 
            s += "data = wr_data; \\\n";

        x = NameSpace()
        x.div_width = self.div.width
        x.width = self.width
        x.rem_width = self.rem_width

        if self.vertical_conat: 
            s += 'case (addr[{}-1 : {}]) \\\n'.format(self.addr_w, self.div.addr_w)
            for row in range(0, self.rows):
                x.row = row
                x.addr = 'addr[{}-1 : 0]'.format(self.div.addr_w)
                x.mda_width = self.div.width
                x.mda_width_2 = int(x.mda_width/2);
                s += "{} : begin \\\n".format(row)
                for col in range(0, self.cols):
                    x.col = col
                    data_var = 'data[{0.div_width} * {0.col} +: {0.div_width}]'
                    if self.div.redundancy:
                        if self.div.slice1:
                            mda_var  = 'hierarchy.' + div_col_inst_template[bd_type] + self.div.MDABDTemplate(0)
                        else:
                            mda_var  = '{{' + 'hierarchy.' + div_col_inst_template[bd_type] + self.div.MDABDTemplate(0) + ',hierarchy.' + div_col_inst_template[bd_type] + self.div.MDABDTemplate(1) + '}}'
                    else:
                        mda_var  = 'hierarchy.' + div_col_inst_template[bd_type] + self.div.MDABDTemplate(0)
                    if access_type == 'wr': 
                        s += (mda_var + ' = ' + data_var + '; \\\n').format(x)
                    else:
                        s += (data_var + ' = ' + mda_var + '; \\\n').format(x)

                if self.rem_width:
                    x.mda_width = self.rem_width
                    x.mda_width_2 = int(x.mda_width/2);
                    data_var = 'data[{0.width}-1 -: {0.rem_width}]'
                    if self.rem_width == self.rem.width:
                        if self.rem.redundancy:
                            if self.rem.slice1:
                                mda_var  = 'hierarchy.' + rem_perfect_template[bd_type] + self.rem.MDABDTemplate(0)
                            else:
                                mda_var  = '{{' + 'hierarchy.' + rem_perfect_template[bd_type] + self.rem.MDABDTemplate(0) + ',hierarchy.' + rem_perfect_template[bd_type] + self.rem.MDABDTemplate(1) + '}}'
                        else:
                            mda_var  = 'hierarchy.' + rem_perfect_template[bd_type] + self.rem.MDABDTemplate(0)
                    else:
                        if self.rem.redundancy:
                            if self.rem.slice1:
                                mda_var  = 'hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(0)
                            else:
                                mda_var  = '{{' + 'hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(0) + 'hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(1) + '}}'
                        else:
                            mda_var  = 'hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(0)
                    if access_type == 'wr': 
                        s += (mda_var + ' = ' + data_var + '; \\\n').format(x)
                    else:
                        s += (data_var + ' = ' + mda_var + '; \\\n').format(x)
                
                s += "end \\\n"
            s += "endcase \\\n"                    
        else:
            x.row = 0
            x.addr = 'addr'
            x.mda_width = self.div.width
            x.mda_width_2 = int(x.mda_width/2);
            for col in range(0, self.cols):
                x.col = col
                data_var = 'data[{0.div_width} * {0.col} +: {0.div_width}]'
                if self.div.redundancy:
                    if self.div.slice1:
                        mda_var  = 'hierarchy.' + div_col_inst_template[bd_type] + self.div.MDABDTemplate(0)
                    else:
                        mda_var  = '{{' + 'hierarchy.' + div_col_inst_template[bd_type] + self.div.MDABDTemplate(0) + ',hierarchy.' + div_col_inst_template[bd_type] + self.div.MDABDTemplate(1) + '}}'
                else:
                    mda_var  = 'hierarchy.' + div_col_inst_template[bd_type] + self.div.MDABDTemplate(0)
                if access_type == 'wr': 
                    s += (mda_var + ' = ' + data_var + '; \\\n').format(x)
                else:
                    s += (data_var + ' = ' + mda_var + '; \\\n').format(x)

            if self.rem_width:
                x.mda_width = self.rem_width
                x.mda_width_2 = int(x.mda_width/2);
                data_var = 'data[{0.width}-1 -: {0.rem_width}]'
                if self.rem_width == self.rem.width:
                    if self.rem.redundancy:
                        if self.rem.slice1:
                            mda_var  = 'hierarchy.' + rem_perfect_template[bd_type] + self.rem.MDABDTemplate(0)
                        else:
                            mda_var  = '{{' + 'hierarchy.' + rem_perfect_template[bd_type] + self.rem.MDABDTemplate(0) + ',hierarchy.' + rem_perfect_template[bd_type] + self.rem.MDABDTemplate(1) + '}}'
                    else:
                        mda_var  = 'hierarchy.' + rem_perfect_template[bd_type] + self.rem.MDABDTemplate(0)
                else:
                    if self.rem.redundancy:
                        if self.rem.slice1:
                            mda_var  = 'hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(0)
                        else:
                            mda_var  = '{{' + 'hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(0) + 'hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(1) + '}}'
                    else:
                        mda_var  = 'hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(0)
                if access_type == 'wr': 
                    s += (mda_var + ' = ' + data_var + '; \\\n').format(x)
                else:
                    s += (data_var + ' = ' + mda_var + '; \\\n').format(x)


        if access_type == 'rd': 
            s += "bd_rd_{}_``suffix = data; \\\n".format(self)

        s += "endfunction\n"
        return s

    def GenMakefile(self):
        s = ""
        s += "# {0} : {0.div}".format(self)
        self.logger.debug("div:{}, rem:{}".format(self.div, self.rem))
        if self.div == self.rem:
            s += "\n"
        else:
            s += " {0.rem}\n".format(self)
        s += "#   {0.partition_ref}\n".format(self)
        if self.vertical_conat:
            s += "#   veritcial concatenation\n"
        if self.dp_2p_bridge:
            s += "#   Dual-port to 2-port bridge\n"
        s += "$(call declare-mod,{})\n".format(self)
        s += "$(call add,ismemorywrap,{},1)\n".format(self)        
        s += "$(call add,rtl,{0},$(memory_home)/{0}.v)\n".format(self)
        s += "$(call add,ihdr,{0},$(memory_home)/bd_{0}.vh)\n".format(self)
        s += "$(call add,mod,{0},connection_template encode_mux_2d memory_wrapper_backdoor)\n".format(self)
        s += "$(call add,mod,{0},{0.div})\n".format(self)
        if self.div != self.rem:
            s += "$(call add,mod,{0},{0.rem})\n".format(self)
        s += "\n"
        return s
        
        
    def GenConnection(self):
        s = ""
        s += "`wrp_{0.mem_type}_{0.mem_port}".format(self)
        if self.bwm: s += "_bwm"
        if self.div.fci: s += "_fci"
        if self.div.power_gating: s += "_pg"
        s += "_conn"
        return s

    
    def GenCaseBranches(self):
        s = ""
        s += "if (DEPTH=={0.depth} && WIDTH_TOTAL=={0.width} && SEL=={0.sel} && MODULE_NAME==\"{0.mod_name}\" && CHANNEL_HEIGHT=={0.channel_height} && FREQ=={0.freq}) begin {0} {0} ".format(self)
        #s += "if (DEPTH=={0.depth} && WIDTH_TOTAL=={0.width} && SEL=={1}) begin {0} {0} ".format(self,Selection)
        s += "({}); end".format(self.GenConnection())
        return s


    def SelectSolution(self):
        l = []
        i = 0
        divisor=32
        for i in range(len(self.solution_list)):
            item_list=self.solution_list[i]
            if item_list[6]=='DIV' and math.ceil(self.depth/int(item_list[7].split('_')[3].split('x')[0]))<divisor:
                l.clear()
                l.append(self.solution_list[i])
                divisor = math.ceil(self.depth/int(item_list[7].split('_')[3].split('x')[0]))
                if i < len(self.solution_list)-1 and self.solution_list[i+1][6]=='REM':
                    l.append(self.solution_list[i+1])

        return l
    
class PhysicalMemory(Memory):
    def __init__(self, vendor, line):
        self.vendor = vendor
        self.tcyclea=0
        self.tcycleb=0                
        self.geomx,geomy=0,0
        self.area=0
        self.tcq=0                
        self.icc_c_rd1=0
        self.icc_c_wr1=0
        self.icc_p_rd1=0
        self.icc_p_wr1=0
        self.icc_standby_c_chipdisable=0    
        self.icc_standby_p_chipdisable=0    
        self.icc_standby_c_chipenable=0    
        self.icc_standby_p_chipenable=0    
        self.icc_standby_c_qnap=0
        self.icc_standby_p_qnap=0    
        self.icc_standby_c_retention=0    
        self.icc_standby_p_retention=0
        self.tckh=0
        self.tckl=0            
        self.logger = logging.getLogger("{}Mem".format(vendor))
        Memory.__init__(self, line, (vendor,))
        self.phys_type = self.mem_port
        if self.phys_type in ('1p', 'sp', '1prf', 'spsram', 'rf1', 'ram_1ptst', 'ram_1p'):
            self.mapped_phys_port = '1p'
        elif self.phys_type in ('2p', '2prf'):
            self.mapped_phys_port = '2p'
        elif self.phys_type in ('dp', 'dpsram', 'dpsync', 'ram_dpsync'):
            self.mapped_phys_port = 'dp'
        elif self.phys_type in ('rom', 'rom_1p'):
            self.mapped_phys_port = '1p'
        else:
            self.logger.error("Unknown {} physical memory type:{}".format(self.vendor,
                                                                          self.phys_type))
            raise Exception
    
    def __str__(self):
        s = "{0.vendor}_{0.mem_type}_{0.mem_port}".format(self)
        if self.uhde: s += "_uhde"
        if self.hde: s += "_hde"
        if self.bwm: s += "_bwm"
        if self.redundancy: s += "_redundancy"
        if self.gate: s += "_gate"
        if self.slice1: s += "_slice1"
        s += "_{0.depth}x{0.width}".format(self)
        return s

class ARMTS05Memory (PhysicalMemory):
    #def __init__(self, line):
    #    PhysicalMemory.__init__(self, 'armts05', line)

    def __init__(self, line):
        self.vendor = 'armts05'
        self.logger = logging.getLogger("armts05")
        self.mem_type = 'ram'
        self.phys_type = 'ram'
        a = line
        self.mem_dir = a
        self.module_name = a
        self.slice1 = None
        self.bwm = None
        self.gate = None
        self.fci = None
        self.redundancy = None
        self.sram = None
        self.hde = None
        self.rf = None
        self.power_gating = None
        self.depth = 0
        self.width = 0
        self.tcyclea=0
        self.tcycleb=0                
        self.geomx,geomy=0,0
        self.area=0
        self.tcq=0                
        self.icc_c_rd1=0
        self.icc_c_wr1=0
        self.icc_p_rd1=0
        self.icc_p_wr1=0
        self.icc_standby_c_chipdisable=0    
        self.icc_standby_p_chipdisable=0    
        self.icc_standby_c_chipenable=0    
        self.icc_standby_p_chipenable=0    
        self.icc_standby_c_qnap=0
        self.icc_standby_p_qnap=0    
        self.icc_standby_c_retention=0    
        self.icc_standby_p_retention=0
        self.tckh=0
        self.tckl=0                    
        self.parse_arm_memory_name(a)


    
    def __eq__(self, x):
        if self.width == x.width and \
           self.depth == x.depth and \
           self.phys_type == x.phys_type :
            return True
        else:
            return False

    def __str__(self):
        return '{}'.format(self.module_name)

    def parse_arm_memory_name(self, line_array):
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
            
        if re.match(r'\d+x\d+', self.size_mux):
            (depth, width_tmp) = re.split(r'x', self.size_mux)
            (width, mux) = re.split(r'm',width_tmp)
            self.depth = int(depth, 10)
            self.width = int(width, 10)
            self.addr_w = ceillog2(self.depth)
            self.mux = int(mux, 10)

        arm_feature = self.arm_feature
        self.bank = arm_feature[0:2]
        self.slice = arm_feature[3:5]
        if(self.slice == 'fs1'):
            self.slice1 = True
        #0-pseudo scan only 1-pseudo scan + bist mux 2-full scan only 3-full scan + bist mux
        #self.scan = arm_feature[6:8]
        arm_feature = arm_feature[6:]
        #write mask on
        if re.search(r'wm1',arm_feature):
            self.bwm = True
        #power gating
        if re.search(r'pg',arm_feature):
            self.power_gating = True
        #column redundancy
        if re.search(r'cr',arm_feature):
            self.redundancy = True
        #input gating for dynamic power
        if re.search(r'ig',arm_feature):
            self.input_gating = True
        #white space abutment--280
        if re.search(r'ws',arm_feature):
            self.h280 = True
        #h210 cpp51 abutment
        if re.search(r'da',arm_feature):
            self.h210 = True
            
    def get_ppa(self):
        filename='armts05_memory_case/%s_ssgnp_cworstccworstt_0p675v_0p675v_0c.dat'%self.module_name #need shell scripts need to gointo armts05_memory_case
        if self.bwm:bwm_num=1
        else:bwm_num=0
        if self.redundancy:red_num=1
        else:red_num=0
        if self.power_gating:pg_num=1
        else:pg_num=0
        if self.sram:sram_suffix='sram'
        else:sram_suffix='rf'
        if self.mem_port=='1p':port_suffix='sp'
        else:port_suffix='2p'
        try:
            with open (filename,'r') as current_file:
                datafile=current_file.readlines()
        except:
            os.system('bsub -Is source /workspace/naqu/lakey.hu/mem_gen_new/%s_%s_generator.sh %d %d %d %d %d %d %d %d'%(sram_suffix,port_suffix,self.depth,self.width,self.mux,int(self.arm_feature[2]),int(self.arm_feature[5]),bwm_num,red_num,pg_num))
            time.sleep(60)
            with open (filename,'r') as current_file:
                datafile=current_file.readlines()
        for line in datafile:
            if line.startswith('tcyc_ema2'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.tcyclea=float(spliter[1].strip())
            if line.startswith('tcyca_ema2'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.tcyclea=float(spliter[1].strip())
            if line.startswith('taccq_rd0'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.tcq=float(spliter[1].strip())                           
            if line.startswith('taccqa_rd0'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.tcq=float(spliter[1].strip())                           
            if line.startswith('tcycb_ema2'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.tcycleb=float(spliter[1].strip())                       
            if line.startswith('geomx'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.geomx=float(spliter[1])
            if line.startswith('geomy'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.geomy=float(spliter[1])
            if line.startswith('icc_c_rd1'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_c_rd1=float(spliter[1])
            if line.startswith('icc_c_wr1'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_c_wr1=float(spliter[1])
            if line.startswith('icc_p_rd1'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_p_rd1=float(spliter[1])
            if line.startswith('icc_p_wr1'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_p_wr1=float(spliter[1])
            if line.startswith('icc_c_rd1_a'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_c_rd1=float(spliter[1])
            if line.startswith('icc_c_wr1_b'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_c_wr1=float(spliter[1])
            if line.startswith('icc_p_rd1_a'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_p_rd1=float(spliter[1])
            if line.startswith('icc_p_wr1_b'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_p_wr1=float(spliter[1])
            if line.startswith('icc_standby_c_chipenable'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_standby_c_chipenable=float(spliter[1])
            if line.startswith('icc_standby_p_chipenable'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_standby_p_chipenable=float(spliter[1])
            if line.startswith('icc_standby_c_chipdisable'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_standby_c_chipdisable=float(spliter[1])
            if line.startswith('icc_standby_p_chipdisable'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_standby_p_chipdisable=float(spliter[1])
            if line.startswith('icc_standby_c_qnap'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_standby_c_qnap=float(spliter[1])
            if line.startswith('icc_standby_p_qnap'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_standby_p_qnap=float(spliter[1])
            if line.startswith('icc_standby_c_retention'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_standby_c_retention=float(spliter[1])
            if line.startswith('icc_standby_p_retention'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_standby_p_retention=float(spliter[1])                                                        
            if line.startswith('icc_standby_c_ret'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_standby_c_retention=float(spliter[1])
            if line.startswith('icc_standby_p_ret'):
                if':'in line:
                    spliter=line.split(':')
                else:
                    spliter=line.split('\t')                        
                self.icc_standby_p_retention=float(spliter[1])                                                        
        self.area=self.geomx*self.geomy


class MemoryComplier:
    def __init__(self, name):
        self.ParseCompilerName(name)

    def ParseCompilerName(self, name):
        self.vendor              = 'armts05'
        self.type_suffix         = ''
        self.flexible_slice      = ''
        self.flexible_banking    = ''
        self.mux                 = ''
        self.words_min           = 0
        self.words_max           = 0
        self.words_step          = 0
        self.bits_min            = 0
        self.bits_max            = 0
        self.bits_step           = 0
        for i in re.split(r'_', name):
            if  re.match(r'1p|sp|2p|dp', i):
                self.mem_port = i
            elif re.match(r'sram|rf', i):
                self.mem_type = i
            elif re.match(r'\d+w\d+w\d+', i):
                (words_min, words_max, words_step) = re.split(r'w', i)
                self.words_min  = int(words_min, 10)
                self.words_max  = int(words_max, 10)
                self.words_step = int(words_step, 10)
            elif re.match(r'\d+b\d+b\d+', i):
                (bits_min, bits_max, bits_step) = re.split(r'b', i)
                self.bits_min  = int(bits_min, 10)
                self.bits_max  = int(bits_max, 10)
                self.bits_step = int(bits_step, 10)
            elif re.match(r'm\d+b\d+s\d+', i):
                (mux, flexible_banking, flexible_slice) = re.split(r'\D', i.strip('m'))
                self.mux               = mux
                self.flexible_banking  = flexible_banking
                self.flexible_slice    = flexible_slice
            else:
                self.logger.error("Unrecoganized part:'{}' in '{}'".format(i, name))
                raise Exception
        if self.mem_type == 'sram': self.type_suffix='hd'
        else:self.type_suffix='hs'
        
    def solution_check(self,wrap,div_width,rem_width,depth):
        solved=0
        div_mem_name=self.vendor+'_'+self.mem_type+self.mem_port+self.type_suffix+'_hs_'+str(depth)+'x'+str(div_width)+'m'+self.mux+'_fb'+self.flexible_banking+'fs'+self.flexible_slice+'crda'
        #print(div_mem_name)
        div_mem = PHYS_MEM['armts05'].Add(div_mem_name)
        div_mem.get_ppa()
        if div_mem.tcyclea<1000/(int(WRAP_MEM[wrap].freq)*1.3):
            solved=1            
            WRAP_MEM[wrap].solution_list.append(['%s'%WRAP_MEM[wrap].mod_name,'%s'%WRAP_MEM[wrap].freq,'%s'%WRAP_MEM[wrap].channel_height,'{0}'.format(WRAP_MEM[wrap].func),'%s'%WRAP_MEM[wrap],'%0d'%int(WRAP_MEM[wrap].inst_num),'DIV','%s'%div_mem,'%f'%div_mem.tcyclea,'%f'%div_mem.tcycleb,'%f'%div_mem.geomx,'%f'%div_mem.geomy,'%f'%div_mem.area,'%s'%div_mem.tcq,'%f'%div_mem.icc_c_rd1,'%f'%div_mem.icc_c_wr1,'%f'%div_mem.icc_p_rd1,'%f'%div_mem.icc_p_wr1,'%f'%div_mem.icc_standby_c_chipdisable,'%f'%div_mem.icc_standby_p_chipdisable,'%f'%div_mem.icc_standby_c_chipenable,'%f'%div_mem.icc_standby_p_chipenable,'%f'%div_mem.icc_standby_c_qnap,'%f'%div_mem.icc_standby_p_qnap,'%f'%div_mem.icc_standby_c_retention,'%f'%div_mem.icc_standby_p_retention,'%f'%div_mem.tckh,'%f'%div_mem.tckl])            
            if div_width != rem_width:
                rem_mem_name=self.vendor+'_'+self.mem_type+self.mem_port+self.type_suffix+'_hs_'+str(depth)+'x'+str(rem_width)+'m'+self.mux+'_fb'+self.flexible_banking+'fs'+self.flexible_slice+'crda'
                rem_mem = PHYS_MEM['armts05'].Add(rem_mem_name)
                rem_mem.get_ppa()
                WRAP_MEM[wrap].solution_list.append(['%s'%WRAP_MEM[wrap].mod_name,'%s'%WRAP_MEM[wrap].freq,'%s'%WRAP_MEM[wrap].channel_height,'%s'%WRAP_MEM[wrap].func,'%s'%WRAP_MEM[wrap],'%0d'%int(WRAP_MEM[wrap].inst_num),'REM','%s'%rem_mem,'%f'%rem_mem.tcyclea,'%f'%rem_mem.tcycleb,'%f'%rem_mem.geomx,'%f'%rem_mem.geomy,'%f'%rem_mem.area,'%s'%rem_mem.tcq,'%f'%rem_mem.icc_c_rd1,'%f'%rem_mem.icc_c_wr1,'%f'%rem_mem.icc_p_rd1,'%f'%rem_mem.icc_p_wr1,'%f'%rem_mem.icc_standby_c_chipdisable,'%f'%rem_mem.icc_standby_p_chipdisable,'%f'%rem_mem.icc_standby_c_chipenable,'%f'%rem_mem.icc_standby_p_chipenable,'%f'%rem_mem.icc_standby_c_qnap,'%f'%rem_mem.icc_standby_p_qnap,'%f'%rem_mem.icc_standby_c_retention,'%f'%rem_mem.icc_standby_p_retention,'%f'%rem_mem.tckh,'%f'%rem_mem.tckl])            
        return solved

    def solution_finder(self, wrap, additional_cycle):
        width_divisor=1
        depth_divisor=0
        rem_width=0
        div_width=0
        cycle_num=0
        goal_depth=WRAP_MEM[wrap].depth
        goal_width=WRAP_MEM[wrap].width
        if 2*goal_width <= self.bits_min or 2*goal_depth <= self.words_min:
            cycle_num = int(additional_cycle)+1            
        if goal_width <= self.bits_max :#try not div width
            width_divisor=1
            div_width=max(self.bits_min,math.ceil(goal_width/self.bits_step)*self.bits_step)
            rem_width=div_width
        else:
            #average first strategy
            while goal_width/width_divisor>self.bits_max:
                width_divisor+=1
            div_width=math.ceil(math.ceil(goal_width/width_divisor)/self.bits_step)*self.bits_step
            #big first strategy
            rem_width=div_width
            if width_divisor*div_width >= (goal_width + self.bits_step):                
                divisor=div_width
                while goal_width%divisor<self.bits_min and divisor<=self.bits_max:  #line is: 40 within 2520, 36 within 20160, 30 whithin 112350
                    divisor+=self.bits_step
                div_width=divisor
                rem_width=math.ceil(math.ceil(goal_width%divisor)/self.bits_step)*self.bits_step
                width_divisor=goal_width//div_width+1
            #width div complete
        while cycle_num <= int(additional_cycle):        
        #divide depth log2(1.2)=0.263 log2(1.1)=0.138
            abs_meet=0
            depth_divisor+=1
            while True:
                if goal_depth/depth_divisor>self.words_max:
                    depth_divisor+=1
                elif goal_depth < self.words_min:
                    if (self.words_min-goal_depth) <= self.words_step or self.flexible_banking == 1:
                        cycle_num=int(additional_cycle)
                        break
                    else:
                        cycle_num=int(additional_cycle)+1
                        break
                elif depth_divisor == 1 and goal_depth <= self.words_max:
                    break
                else:
                    if goal_depth/depth_divisor>=self.words_min:
                        if math.log(goal_depth/depth_divisor,2)!=math.log(goal_depth/depth_divisor,2)//1 and (math.log(goal_depth/depth_divisor,2)+0.138)//1-math.log(goal_depth/depth_divisor,2)//1==0:
                            if 2**math.ceil(math.log(goal_depth/depth_divisor,2))*depth_divisor-goal_depth>26:
                                depth_divisor+=1
                                #print(depth_divisor)
                            else:
                                abs_meet=1
                                break
                        else:
                             break
                    else:
                        cycle_num=int(additional_cycle)+1
                        break
            if depth_divisor == 1:
                depth = max(self.words_step * (math.ceil(goal_depth/self.words_step)),self.words_min)
            elif goal_depth/depth_divisor>self.words_min:
                if abs_meet==0:
                    depth=int(2**((math.log(goal_depth/depth_divisor,2)+0.138)//1))
                else:
                    depth=int(2**(math.ceil(math.log(goal_depth/depth_divisor,2))))
            else:
                depth=self.words_min
            if width_divisor*depth_divisor > 32:
                cycle_num = int(additional_cycle)+1
            elif cycle_num <= int(additional_cycle):
                cycle_num += self.solution_check(wrap,div_width,rem_width,depth)    


    def __eq__(self, x):
        if  self.vendor              == self.vendor and\
            self.type_suffix         == self.type_suffix and\
            self.flexible_slice      == self.flexible_slice and\
            self.flexible_banking    == self.flexible_banking and\
            self.mux                 == self.mux and\
            self.words_min           == self.words_min and\
            self.words_max           == self.words_max and\
            self.words_step          == self.words_step and\
            self.bits_min            == self.bits_min and\
            self.bits_max            == self.bits_max and\
            self.bits_step           == self.bits_step:
            return True
        else:
            return False


    def __str__(self):
        s = "{0.mem_type}_{0.mem_port}_m{0.mux}b{0.flexible_banking}s{0.flexible_slice}_{0.words_min}w{0.words_max}w{0.words_step}_{0.bits_min}b{0.bits_max}b{0.bits_step}".format(self)
        return s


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
    

    def Add(self, name):
        if name in self.mems:
            return self.mems[name]
        else:
            mem = self.mem_class(name)
            self.mems[str(mem)] = mem
            return mem
        
FUNC_MEM = MemoryFactory('FuncMF', FunctionMemory)
WRAP_MEM = MemoryFactory('WrapMF', WrapMemory)
MEM_CO = MemoryFactory('MemComp', MemoryComplier)
PHYS_MEM = {'armts05'         : MemoryFactory('armts05MF', ARMTS05Memory),
            }


def ParseWrapList(wrap_list, phys_mem_vendor):
    default_vendor = phys_mem_vendor
    with open(wrap_list) as fh:
        for line in fh:
            line_list = line.split(',')
            func_name = line_list[3]
            logging.debug("func_meme is {}".format(func_name))              
            func_mem = FUNC_MEM.Add(func_name)
            wrap_name = line_list[4]
            wrap_name = re.sub(r'#(tsmc|arm|wrp)_', r'wrp_', wrap_name)
            logging.debug("wrapper is {}".format(wrap_name))              
            wrap_mem = WRAP_MEM.Add(wrap_name)
            func_mem.SetWrap(wrap_mem)
            func_mem.SetInstNum(line_list[5])
            wrap_mem.SetFunc(func_mem)
            wrap_mem.SetInstNum(line_list[5])


def ParseCompilerPara(compiler_para_file):
    with open(compiler_para_file) as fh:
        for line in fh:
            comp_name=line
            mem_co = MEM_CO.Add(comp_name)

def FindSolution(additional_cycle, all_list, solution_list):
    list1=[]
    list2=[]
    for w in sorted(WRAP_MEM):
        for c in sorted(MEM_CO):
            if MEM_CO[c].mem_port == WRAP_MEM[w].mem_port or (MEM_CO[c].mem_port=='sp' and WRAP_MEM[w].mem_port=='1p'):
                MEM_CO[c].solution_finder(w,additional_cycle)
        for i in range(len(WRAP_MEM[w].SelectSolution())):
            list1.append(WRAP_MEM[w].SelectSolution()[i])
        for j in range(len(WRAP_MEM[w].solution_list)):
            list2.append(WRAP_MEM[w].solution_list[j])
        with open(solution_list,'a',newline='') as output_file1:
            writer = csv.writer(output_file1)
            writer.writerows(list1)
        with open(all_list,'a',newline='') as output_file2:
            writer = csv.writer(output_file2)
            writer.writerows(list2)        
    

       
if __name__ == '__main__':
    args = AP.parse_args()
    teelog.Setup(args)
    ParseWrapList(args.wrap_list, args.phys_mem_vendor)
    ParseCompilerPara(args.compiler_para_file)
    FindSolution(args.additional_cycle, args.all_list, args.solution_list)
