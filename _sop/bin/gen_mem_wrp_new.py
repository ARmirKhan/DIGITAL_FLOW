#!/usr/bin/env python3

import logging
import teelog
import argparse
import re
import math



AP = argparse.ArgumentParser(parents=[teelog.AP,])
AP.add_argument("--sim-log", "-s", dest="sim_log", required=False, action="append",
                help='sim.log that contains [ram automation] lines')
AP.add_argument("--filelist", "-f", dest="filelist", help='module sim.log is used to generated this module\'s filelist')
AP.add_argument("--partition", "-p", dest='partition', 
                help='Memory partion file')
AP.add_argument("--physical-memory-type", "-t", dest='phys_mem_vendor', 
                default='tsmc_28hpc',
                choices=['tsmc_28hpc', 'tsmc_28hpc_plus', 'tsmcn5p', 'tsmcn05', 'arm', 'armts05', 'armfcits05', 'umc40', 'umc55', 'xilinx', 'snpsts28', 'snpsts12', 'snpsts05'],
                help="Physical memory type")
AP.add_argument("--with-inst-cnt", dest="with_inst_cnt", default=False, action='store_true',
                help='If present, number of instance is printed in wrapper_sheet.csv')
AP.add_argument("--check-partition", "-c",  dest="check_partition", default=False, action='store_true',
                help='If present, scripts will check if wrap has partition')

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
        self.ema                 = None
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
            elif re.match(r'ema', i):
                self.ema = True                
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
           self.ema == x.ema and \
           self.power_gating == x.power_gating and \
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
        if self.ema:
            s += "_ema"            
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
        self.func.add(func)

    def GenWrapPorts(self,):
        s = ''
        indent = "       "
        if self.mem_type == 'rom':
            s += indent + "(input clk_ug, rst_n, en, icg_te,\n"
            s += indent + " input [ADDR_W-1:0] addr,\n"
            if self.ema: s += " input [12:0] timing_tune,\n"
            s += indent + " output [WIDTH-1:0] wrp_dout);\n"
        elif self.mem_type == 'ram':
            if self.mem_port == '1p':
                s += indent + "(input clk_ug, rst_n, en, wr, icg_te,\n"
                s += indent + " input [ADDR_W-1:0] addr,\n"
                if self.ema: s += " input [12:0] timing_tune,\n"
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
                s += indent + "(input clka_ug, rst_n_a, ena, wra, clkb_ug, rst_n_b, enb, icg_te,\n"
                s += indent + " input [ADDR_W-1:0] addra, addrb,\n"
                if self.ema: s += " input [12:0] timing_tune,\n"
                s += indent + " input [WIDTH-1:0]  wrp_dina,\n"
                if self.bwm:
                    s += indent + " input [WIDTH-1:0] bwma,\n"                    
                s += indent + " output [WIDTH-1:0] wrp_doutb);\n"
            elif self.mem_port == 'dp':
                s += indent + "(input clka_ug, rst_n_a, ena, wra, clkb_ug, rst_n_b, enb, wrb, icg_te,\n"
                s += indent + " input [ADDR_W-1:0] addra, addrb,\n"
                if self.ema: s += " input [12:0] timing_tune,\n"
                s += indent + " input [WIDTH-1:0] wrp_dina, wrp_dinb,\n"
                if self.bwm:
                    s += indent + " input [WIDTH-1:0] bwma, bwmb\n"                    
                s += indent + " output [WIDTH-1:0] wrp_douta, wrp_doutb);\n"
            else:
                raise Exception("What the fuck of mem_port: {}".format(self.mem_port))
        else:
            raise Exception("What the fuck of mem_type: {}".format(self.mem_type))
        return s

    def GenWrapHierarchyDisplay(self,):
        s = ""
        s += "`ifdef DISPLAY_MEM_HIERARCHY\n"        
        s += "  integer row_p;\n"
        s += "  integer col_p;\n"
        s += "  // synopsys translate_off\n"
        s += "  initial begin\n"
        s += "    string hierarchy_string = \"\";\n"
        s += "    for (row_p = 0; (row_p < ROW); row_p = (row_p + 1)) begin\n"
        s += "      hierarchy_string =\"\";\n"
        s += "	    for (col_p = 0; (col_p < COL); col_p = (col_p + 1)) begin\n"
        s += "        hierarchy_string = {{hierarchy_string,\" \", \".row_inst[\", $sformatf(\"%0d\",row_p), \"].col_inst[\", $sformatf(\"%0d\",col_p), \"].{}\"}};\n".format(self.div)
        s += "      end\n"
        s += "	    if (REM_WIDTH) begin\n"
        s += "	      if (REM_M_WIDTH > REM_WIDTH) begin\n"
        s += "          hierarchy_string = {{hierarchy_string,\" \", \".row_inst[\", $sformatf(\"%0d\",row_p), \"].over_concat_div\", \".{}\"}};\n".format(self.rem)
        s += "        end\n"
        s += "	      else  begin\n"
        s += "          hierarchy_string = {{hierarchy_string,\" \", \".row_inst[\", $sformatf(\"%0d\",row_p), \"].perfect_rem\", \".{}\"}};\n".format(self.rem)
        s += "        end\n"
        s += "      end\n"
        s += "      $display(\"[ram hierarchy %-i]: %s\",hierarchy_string);\n"
        s += "      end // for (row_p = 0; (row_p < ROW); row_p = (row_p + 1))\n"
        s += "  end\n"
        s += "  // synopsys translate_on\n"
        s += "`endif\n"
        return s


    def __hash__(self):
        return hash((self.mem_type, self.mem_port, self.depth, self.width))

    def __str__(self):
        s = "wrp_" + self.mod_name +"subsys_"+ self.freq+"MHz_h"+self.channel_height+"_" + Memory.__str__(self)
        return s

    def AddInstNum(self):
        self.inst_num += 1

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
        if self.channel_height == '210':
            if self.div.h280:
                self.logger.error("memory wrap {} is h210 but phy part DIV {} is h280".format(self, self.div))
                raise Exception
            if self.rem.h280:
                self.logger.error("memory wrap {} is h210 but phy part REM {} is h280".format(self, self.rem))
                raise Exception
        if self.channel_height == '280':
            if self.div.h210:
                self.logger.error("memory wrap {} is h280 but phy part DIV {} is h210".format(self, self.div))
                raise Exception
            if self.rem.h210:
                self.logger.error("memory wrap {} is h280 but phy part REM {} is h210".format(self, self.rem))
                raise Exception
            
        if math.ceil(self.depth/self.div.depth)*math.ceil(self.width/self.div.width) >16:
            self.logger.info("partition blocks over 16 warning: {} <- {}".format(self, self.div))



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
        s += "#(parameter DEPTH={0.depth}, parameter WIDTH={0.width}, parameter ADDR_W={0.addr_w}, parameter CG_ENABLE=1)\n".format(self)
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
            s += "  `internal_addr_connect(addr)\n"
            s += "  `create_row_sel(addr)\n"
        else:
            s += "  `internal_addr_connect(addra)\n"
            s += "  `internal_addr_connect(addrb)\n"
            s += "  `create_row_sel(addra)\n"
            s += "  `create_row_sel(addrb)\n"

        if self.width % self.div.width == 0:
            if self.mem_port == '1p':
                s += "  `create_row_col_clk_no_rem(clk_g)\n"
            elif self.div.phys_type== 'uhd2prf':
                s += "  `create_row_col_clk_no_rem(clka_g)\n"
            else:
                s += "  `create_row_col_clk_no_rem(clka_g)\n"
                s += "  `create_row_col_clk_no_rem(clkb_g)\n"
        else:
            if self.mem_port == '1p':
                s += "  `create_row_col_clk_with_rem(clk_g)\n"
            elif self.div.phys_type== 'uhd2prf':
                s += "  `create_row_col_clk_with_rem(clka_g)\n"
            else:
                s += "  `create_row_col_clk_with_rem(clka_g)\n"
                s += "  `create_row_col_clk_with_rem(clkb_g)\n"
        if self.mem_port == '1p':
            s += "  `wrapper_mux_1p\n"
        elif self.mem_port == '2p':
            s += "  `wrapper_mux(b)\n"
        elif self.mem_port == 'dp':
            s += "  `wrapper_mux(a)\n"
            s += "  `wrapper_mux(b)\n"
        else:
            self.logger.error("What the fuck of mem_port: {}".format(self.mem_port))
            raise Exception
        if self.ema: s += "  {0}\n".format(self.div.GenEmaDisplay())
        if self.dp_2p_bridge:
            s += "  `wrp_dp_2p_bridge\n"
            if self.bwm :
                s += "  `wrp_dp_2p_bridge_bwm\n"

        s += "  generate\n"
        s += "     for (row=0; row<ROW; row=row+1) begin:row_inst\n"
        s += "        for (col=0; col<COL; col=col+1) begin:col_inst\n"
        if self.mem_port == '1p':
            s += "           `physical_ram_1p_cg(col)\n"
        elif self.div.phys_type== 'uhd2prf':
            s += "           `physical_ram_1clk_2p_cg(col)\n"
        else:
            s += "           `physical_ram_2p_cg(col)\n"   
        s += "           {0} {0} {1};\n".format(self.div, self.div.GenConnection('div', self.ema))
        s += "        end\n"
        s += "        if (REM_WIDTH)\n"
        if self.mem_port == '1p':
            s += "           `physical_ram_1p_cg(COL)\n"
        elif self.div.phys_type== 'uhd2prf':
            s += "           `physical_ram_1clk_2p_cg(COL)\n"
        else:
            s += "           `physical_ram_2p_cg(COL)\n"
        #s += "        end\n"
        s += "        if (REM_WIDTH)\n"        
        s += "           if (REM_M_WIDTH > REM_WIDTH) begin:over_concat_div\n"
        s += "              {0} {0} {1};\n".format(self.rem, self.rem.GenConnection('over', self.ema))
        s += "           end\n"
        s += "           else begin: perfect_rem\n"
        s += "              {0} {0} {1};\n".format(self.rem, self.rem.GenConnection('rem', self.ema))
        s += "           end\n"
        #s += "        end\n"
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
        s += self.GenWrapHierarchyDisplay()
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
        rem_over_concat_template['rtl'] = 'row_inst[{0.row}].over_concat_div.'
        rem_over_concat_template['dft'] = '\\row_inst[{0.row}] .over_concat_div.'
        rem_over_concat_template['gls'] = 'row_inst_{0.row}__over_concat_div_'

        
        rem_perfect_template = dict()
        rem_perfect_template['rtl'] = 'row_inst[{0.row}].perfect_rem.'
        rem_perfect_template['dft'] = '\\row_inst[{0.row}] .perfect_rem.'
        rem_perfect_template['gls'] = 'row_inst_{0.row}__perfect_rem_'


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
                x.phy_width = self.div.width
                x.phy_width_2 = int(x.phy_width/2);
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
                    x.phy_width = self.rem.width
                    x.phy_width_2 = int(x.phy_width/2);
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
                                mda_var  = '{{' + 'hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(0) + ',hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(1) + '}}'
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
            x.phy_width = self.div.width
            x.phy_width_2 = int(x.phy_width/2);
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
                x.phy_width = self.rem.width
                x.phy_width_2 = int(x.phy_width/2);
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
                            mda_var  = '{{' + 'hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(0) + ',hierarchy.' + rem_over_concat_template[bd_type] + self.rem.MDABDTemplate(1) + '}}'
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
        s += "$(call add,mod,{0},cell_wrapper)\n".format(self)
        s += "\n"
        return s
        
        
    def GenConnection(self):
        s = ""
        s += "`wrp_{0.mem_type}_{0.mem_port}".format(self)
        if self.bwm: s += "_bwm"
        if self.div.fci: s += "_fci"
        if self.div.power_gating: s += "_pg"
        s += "_conn"
        if self.ema: s += ", `wrp_ram_ema_conn"
        return s

    
    def GenCaseBranches(self):
        s = ""
        s += "if (DEPTH=={0.depth} && WIDTH_TOTAL=={0.width} && SEL=={0.sel} && MODULE_NAME==\"{0.mod_name}\" && CHANNEL_HEIGHT=={0.channel_height} && FREQ=={0.freq}) begin {0} #(.CG_ENABLE(CG_ENABLE)) {0} ".format(self)
        #s += "if (DEPTH=={0.depth} && WIDTH_TOTAL=={0.width} && SEL=={1}) begin {0} {0} ".format(self,Selection)
        s += "({}); end".format(self.GenConnection())
        return s

class PhysicalMemory(Memory):
    def __init__(self, vendor, line):
        self.vendor = vendor
        self.logger = logging.getLogger("{}Mem".format(vendor))
        # spsram arm_ram_1p_bwm_32x3 
        # a = re.split(r'\s+', line)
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

    def GenConnection(self, mode, ema):
        s = "(`{0.vendor}_{0.mem_type}_{0.mapped_phys_port}".format(self)
        if self.bwm: s += "_bwm"
        s += "_conn_{1}, ".format(self, mode)
        s += "`{0.vendor}_{0.mem_type}_{0.mapped_phys_port}".format(self)
        if self.bwm: s += "_bwm"
        if ema:
            s += "_conn_ema)"
        else:
            s += "_conn)"
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"        
        s += "`{0.vendor}_{0.mem_type}_{0.mapped_phys_port}".format(self)
        if self.bwm: s += "_bwm"
        s += "_ema_display\n"
        s += "`endif\n"
        return s

    def GenMakefile(self):
        # should be called before concrete physical memory
        s = ""
        s += "$(call declare-mod,{})\n".format(self)
        s += "$(call add,ismemory,{},1)\n".format(self)
        return s


class TSMC28HPCMemory (PhysicalMemory):
    def __init__(self, line):
        PhysicalMemory.__init__(self, 'tsmc', line)

    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        s += "$(call add,sim,{0},$(memory_home)/lib/{0.phys_type}/{0}/VERILOG$(tsmc_mem_model_dir)/{0}_$(tsmc_mem_pvt)$(tsmc_mem_model_suffix).v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/lib/{0.phys_type}/{0}/NLDM/{0}_$(tsmc_mem_pvt).db)\n".format(self)
        s += "\n"
        return s
    

class TSMC28HPCPlusMemory (PhysicalMemory):
    phys_type = ['uhdspsram',     'uhddpsram',     'spsram',     'dpsram',     '2prf',       'rom',        '1prf']
    prefix    = ['ts1n28hpcpuhd', 'tsdn28hpcpuhd', 'ts1n28hpcp', 'tsdn28hpcp', 'ts6n28hpcp', 'ts3n28hpcp', 'ts5n28hpcp']
    port      = ['1p',            'dp',            '1p',         'dp',         '2p',         '1p',         '1p']
    

    def __init__(self, line):
        self.vendor = 'tsmc'
        self.logger = logging.getLogger("tmsc_28hpcp_mem")
        a = re.split(r'\s+', line)
        self.type_dir = a[0]
        self.mem_dir = a[1]
        self.vt = None
        self.cm = None
        self.seg = None
        self.bweb = None
        self.bist = None
        self.bist_simplified = None
        self.awt = None
        self.slp = None
        self.sd = None
        self.dr = None
        self.red = None
        self.parse_tsmc_memory_name(a)

    def __eq__(self, x):
        if self.width == x.width and \
           self.depth == x.depth and \
           self.bweb == x.bweb and \
           self.phys_type == x.phys_type :
            return True
        else:
            return False
    

    def __str__(self):
        return '{}'.format(self.module_name.upper())

    def parse_tsmc_memory_name(self, line_array):
        (self.module_name, self.version) = re.split(r'_', self.mem_dir)
        for i in range(0, len(TSMC28HPCPlusMemory.prefix)):
            if re.match(TSMC28HPCPlusMemory.prefix[i], self.module_name):
                self.phys_type = TSMC28HPCPlusMemory.phys_type[i]
                self.prefix = TSMC28HPCPlusMemory.prefix[i]
                self.mapped_phys_port = TSMC28HPCPlusMemory.port[i]
                self.parse_common_name()
                self.parse_flags()
                if self.phys_type == 'uhdspsram':
                    try: 
                        self.rtsel = line_array[2]
                        self.wtsel = line_array[3]
                    except IndexError:
                        self.logger.error("{} {}:missing RTSEL and WTSEL".format(self.type_dir, self.mem_dir))
                        raise Exception
                break
        else:
            self.logger.error("bad TSMC 28hpc+ memory name: {}".format(self.module_name))
            raise Exception
        
        if self.phys_type != self.type_dir:
            self.logger.error("parsed type {} is conflict with specified type {}".format(self.phys_type, self.type_dir))
            raise Exception;
    

    def parse_common_name(self):
        name_str = self.module_name[len(self.prefix):]
        m = re.match(r'(.vt)(.*)', name_str)
        if m:
            self.vt = m.group(1)
            self.cell_type = m.group(2)[0]
            name_str = m.group(2)[1:]
        else:
            self.cell_type = name_str[0]
            name_str = name_str[1:]

        m = re.match(r'([0-9]+)x([0-9]+)m([0-9]+)(.*)', name_str)
        if m :
            self.depth = int(m.group(1))
            self.addr_w = ceillog2(self.depth)
            self.width = int(m.group(2))
            self.cm = int(m.group(3))
            self.flags = m.group(4)
        else:
            self.logger.error('No dimension found for:{}'.format(self.module_name))
            raise Exception


    def parse_flags(self):
        if self.phys_type in ['uhdspsram', 'spsram', 'dpsram', '2prf', 'rom']:
            self.seg = self.flags[0]
            flags = self.flags[1:]
        else:
            flags = self.flags

        for f in flags:
            if f in 'w':
                self.bweb = f
            elif f in 'b':
                self.bist = f
            elif f in 'a':
                self.awt = f
            elif f in 's':
                self.slp = f
            elif f in 'o':
                self.sd = f
            elif f in 'd':
                self.dr = f
            elif f in 'y':
                self.bist_simplified = f
            elif f in 'r':
                self.red = f
                


    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        s += "$(call add,sim,{0},$(memory_home)/lib/{0.type_dir}/{0.mem_dir}/VERILOG$(tsmc_mem_model_dir)/{0.mem_dir}_$(tsmc_mem_pvt)$(tsmc_mem_model_suffix).v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/lib/{0.type_dir}/{0.mem_dir}/NLDM/{0.mem_dir}_$(tsmc_mem_pvt).db)\n".format(self)
        s += "\n"
        return s

    def GenConnection(self, mode, ema):
        s = '('
        if self.phys_type == 'uhdspsram':
            s += ".RTSEL (2'b{}), .WTSEL (2'b{}), ".format(self.rtsel, self.wtsel)
        
        s += "`{0.vendor}_{0.phys_type}_conn_{1}, ".format(self, mode)
        s += "`{0.vendor}_{0.phys_type}".format(self)
        if ema:
            s += "_conn_ema"
        else:
            s += "_conn"
        if self.bweb: 
            s += ', '
            s += "`{0.vendor}_{0.mapped_phys_port}_bweb_conn_{1}".format(self, mode)
        s += ')'
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"        
        s += "`{0.vendor}_{0.phys_type}".format(self)
        s += "_ema_display\n"
        s += "`endif\n"
        return s


class TSMCN5PMemory (PhysicalMemory):
    phys_type = ['spsbsram', 'spmbsram',  '2prf',   'rom',    'uhd2prf']
    prefix    = ['ts1n5psb', 'ts1n5pmb',  'ts6n5p', 'ts3n5p', 'ts6n5p']
    port      = ['1p',       '1p',        '2p',     '1p',     '2p']
    

    def __init__(self, line):
        self.vendor = 'tsmcn5p'
        self.logger = logging.getLogger("tmscn5p")
        a = re.split(r'-', line)
        self.type_dir = a[0]
        self.mem_dir = a[1]
        self.flags = None
        self.vt = None
        self.cm = None
        self.seg = None
        self.bweb = None
        self.bist = None
        self.awt = None
        self.slp = None
        self.sd = None
        self.dr = None
        self.red = None
        self.parse_tsmc_memory_name(a)

    def __eq__(self, x):
        if self.width == x.width and \
           self.depth == x.depth and \
           self.bweb == x.bweb and \
           self.phys_type == x.phys_type :
            return True
        else:
            return False
    

    def __str__(self):
        return '{}'.format(self.module_name.upper())

    def parse_tsmc_memory_name(self, line_array):
        (self.module_name, self.version) = re.split(r'_', self.mem_dir)
        for i in range(0, len(TSMCN5PMemory.prefix)):
            if re.match(TSMCN5PMemory.prefix[i], self.module_name):
                self.prefix = TSMCN5PMemory.prefix[i]
                self.parse_common_name()
                if self.prefix == 'ts6n6p': 
                    if self.cell_type == 'a': 
                        self.phys_type = '2prf'
                    else: 
                        self.phys_type = 'uhd2prf'
                else:
                    self.phys_type = TSMCN5PMemory.phys_type[i]
                self.mapped_phys_port = TSMCN5PMemory.port[i]
                self.parse_flags()
                break
        else:
            self.logger.error("bad TSMCN5P memory name: {}".format(self.module_name))
            raise Exception
        
        if self.phys_type != self.type_dir:
            self.logger.error("parsed type {} is conflict with specified type {}".format(self.phys_type, self.type_dir))
            raise Exception;
    

    def parse_common_name(self):
        name_str = self.module_name[len(self.prefix):]
        m = re.match(r'(.vt)(.*)', name_str)
        if m:
            self.vt = m.group(1)
            self.cell_type = m.group(2)[0]
            name_str = m.group(2)[1:]
        else:
            self.cell_type = name_str[0]
            name_str = name_str[1:]

        m = re.match(r'([0-9]+)x([0-9]+)m([0-9]+)(.*)', name_str)
        if m :
            self.depth = int(m.group(1))
            self.addr_w = ceillog2(self.depth)
            self.width = int(m.group(2))
            self.cm = int(m.group(3))
            self.flags = m.group(4)
        else:
            self.logger.error('No dimension found for:{}'.format(self.module_name))
            raise Exception


    def parse_flags(self):
        if self.phys_type in ['spmbsram', '2prf']:
            self.seg = self.flags[0]
            flags = self.flags[1:]
        else:
            flags = self.flags

        if flags[-2:0] == 'cp': 
            self.red = 'cp'
            flags = flags[0:-2]

        for f in flags:
            if f in 'w':
                self.bweb = f
            elif f in 'b':
                self.bist = f
            elif f in 'z':
                self.swt = f
            elif f in 'h':
                self.slp = f
            elif f in 'o':
                self.sd = f
            elif f in 'd':
                self.dr = f


    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        s += "$(call add,sim,{0},$(memory_home)/lib/{0.type_dir}/{0.mem_dir}/VERILOG$(tsmc_mem_model_dir)/{0.module_name}$(tsmc_mem_model_suffix).v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/lib/{0.type_dir}/{0.mem_dir}/CCS/{0.module_name}_$(tcbn05p_mem_pvt).db)\n".format(self)
        s += "$(call add,mkway,{0},$(memory_home)/lib/{0.type_dir}/{0.mem_dir}/MILKYWAY/{0.module_name})\n".format(self)
        s += "\n"
        return s

    def GenConnection(self, mode, ema):
        s = '('
        if self.phys_type == 'uhdspsram':
            s += ".RTSEL (2'b{}), .WTSEL (2'b{}), ".format(self.rtsel, self.wtsel)
        
        s += "`{0.vendor}_{0.phys_type}_conn_{1}, ".format(self, mode)
        s += "`{0.vendor}_{0.phys_type}".format(self)
        if ema:
            s += "_conn_ema"
        else:
            s += "_conn"
        if self.bweb: 
            s += ', '
            s += "`{0.vendor}_{0.mapped_phys_port}_bweb_conn_{1}".format(self, mode)
        s += ')'
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"        
        s += "`{0.vendor}_{0.phys_type}".format(self)
        s += "_ema_display\n"
        s += "`endif\n"
        return s



#wyatt-v1-20220507
class TSMCN05Memory (PhysicalMemory):
    phys_type = ['spsbsram', 'sphssram', 'spmbsram',  '2prf',   'rom',    'uhd2prf']
    prefix    = ['ts1n05sb', 'ts1n05hs', 'ts1n05mb',  'ts6n05', 'ts3n05', 'ts6n05']
    port      = ['1p',         '1p',       '1p',        '2p',     '1p',     '2p']
    

    def __init__(self, line):
        self.vendor = 'tsmcn05'
        self.logger = logging.getLogger("tsmcn05")
        #a = re.split(r'-', line)
        #self.type_dir = a[0]
        #self.mem_dir = a[1]
        a = line
        self.mem_dir = a
        self.flags = None
        self.vt = None
        self.cm = None
        self.seg = None
        self.bweb = None
        self.bist = None
        self.awt = None
        self.slp = None
        self.sd = None
        self.dr = None
        self.red = None
        self.slice1 = None
        self.fci = None
        self.h280 = None
        self.h210 = None        
        self.redundancy = None
        self.power_gating = None        
        self.parse_tsmc_memory_name(a)

    def __eq__(self, x):
        if self.width == x.width and \
           self.depth == x.depth and \
           self.bweb == x.bweb and \
           self.phys_type == x.phys_type :
            return True
        else:
            return False
    

    def __str__(self):
        return '{}'.format(self.module_name.upper())

    def parse_tsmc_memory_name(self, line_array):
        (self.module_name, self.version) = re.split(r'_', self.mem_dir)
        for i in range(0, len(TSMCN05Memory.prefix)):
            if re.match(TSMCN05Memory.prefix[i], self.module_name):
                self.prefix = TSMCN05Memory.prefix[i]
                self.parse_common_name()
                if self.prefix == 'ts6n05': 
                    if self.cell_type == 'a': 
                        self.phys_type = '2prf'
                    else: 
                        self.phys_type = 'uhd2prf'
                else:
                    self.phys_type = TSMCN05Memory.phys_type[i]
                self.mapped_phys_port = TSMCN05Memory.port[i]
                self.parse_flags()
                break
        else:
            self.logger.error("bad TSMCN05 memory name: {}".format(self.module_name))
            raise Exception
        
        #if self.phys_type != self.type_dir:
        #    self.logger.error("parsed type {} is conflict with specified type {}".format(self.phys_type, self.type_dir))
        #    raise Exception;
    

    def parse_common_name(self):
        name_str = self.module_name[len(self.prefix):]
        m = re.match(r'(.*?vt)(.*)', name_str)
        if m:
            self.vt = m.group(1)
            self.cell_type = m.group(2)[0]
            name_str = m.group(2)[1:]
        else:
            self.cell_type = name_str[0]
            name_str = name_str[1:]

        m = re.match(r'([0-9]+)x([0-9]+)m([0-9]+)(.*)', name_str)
        if m :
            self.depth = int(m.group(1))
            self.addr_w = ceillog2(self.depth)
            self.width = int(m.group(2))
            self.cm = int(m.group(3))
            self.flags = m.group(4)
        else:
            self.logger.error('No dimension found for:{}'.format(self.module_name))
            raise Exception
        
        if name_str[-1]=='y':
            self.h280 = True
        else:
            self.h210 = True


    def parse_flags(self):
        if self.phys_type in ['spmbsram', '2prf']:
            self.seg = self.flags[0]
            flags = self.flags[1:]
        else:
            flags = self.flags

        if flags[-2:0] == 'cp': 
            self.red = 'cp'
            flags = flags[0:-2]

        for f in flags:
            if f in 'w':
                self.bweb = f
            elif f in 'b':
                self.bist = f
            elif f in 'z':
                self.swt = f
            elif f in 'h':
                self.slp = f
            elif f in 'o':
                self.sd = f
            elif f in 'd':
                self.dr = f


    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        #s += "$(call add,sim,{0},$(memory_home)/tsmc/{0.module_name}.v)\n".format(self)
        #s += "$(call add,lklib,{0},$(memory_home)/tsmc/{0.module_name}_$(tcbn05p_mem_pvt).db)\n".format(self)
        #s += "$(call add,mkway,{0},$(memory_home)/tsmc/{0.module_name})\n".format(self)
        s += "$(call add,mod,{0},TSMCN05_PG)\n".format(self)
        s += "$(call add,sim,{0},$(memory_home)/tsmc/{0.mem_dir}/VERILOG$(tsmc_mem_model_dir)/{0.module_name}$(tsmc_mem_model_suffix).v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/tsmc/{0.mem_dir}/CCS/{0.module_name}_$(tsmcn05_mem_pvt).db)\n".format(self)
        #s += "$(call add,mkway,{0},$(memory_home)/tsmc/{0.type_dir}/{0.mem_dir}/MILKYWAY/{0.module_name})\n".format(self)
        s += "\n"
        return s

    def GenConnection(self, mode, ema):
        s = '('
        if self.phys_type == 'uhdspsram':
            s += ".RTSEL (2'b{}), .WTSEL (2'b{}), ".format(self.rtsel, self.wtsel)
        
        s += "`{0.vendor}_{0.phys_type}_conn_{1}, ".format(self, mode)
        s += "`{0.vendor}_{0.phys_type}".format(self)
        if ema:
            s += "_conn_ema"
        else:
            s += "_conn"
        if self.bweb: 
            s += ', '
            s += "`{0.vendor}_{0.mapped_phys_port}_bweb_conn_{1}".format(self, mode)
        s += ')'
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"        
        s += "`{0.vendor}_{0.phys_type}".format(self)
        s += "_ema_display\n"
        s += "`endif\n"
        return s



    def MDABDTemplate(self,Selection):
        s = "{}.u_ram_core.memory [{{0.addr}}][{{0.mda_width}}-1:0]".format(self)

        return s        

class ARMMemory (PhysicalMemory):
    def __init__(self, line):
        PhysicalMemory.__init__(self, 'arm', line)

    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        s += "$(call add,sim,{0},$(memory_home)/lib/{0}/{0}$(arm_mem_model_suffix)).v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/lib/{0}/{0}_$(arm_mem_pvt).db)\n".format(self)
        s += "\n"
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
        self.h280 = None
        self.h210 = None
        self.power_gating = None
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
        self.bank = arm_feature[0:3]
        self.slice_v = arm_feature[3:6]
        if self.slice_v == 'fs1':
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


            


    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        s += "$(call add,mod,{0},ARM_PG)\n".format(self)
        s += "$(call add,sim,{0},$(memory_home)/arm/{0}/{0}$(arm_mem_model_suffix).v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/arm/{0}/{0}_$(arm_ts05_mem_pvt).db_ccs_tnv)\n".format(self)
        #s += "$(call add,sim,{0},$(memory_home)/lib/{0}/{0}.v)\n".format(self)
        #s += "$(call add,lklib,{0},$(memory_home)/lib/{0}/{0}_$(arm_mem_pvt).db)\n".format(self)
        s += "\n"
        return s

    def GenConnection(self, mode, ema):
        s = "(`{0.vendor}_{0.mem_type}_{0.mapped_phys_port}".format(self)
        #if self.uhde: s += "_uhde"
        if self.hde: s += "_hde"
        if self.bwm: s += "_bwm"
        s += "_conn_{1}, ".format(self, mode)
        s += "`{0.vendor}_{0.mem_type}_{0.mapped_phys_port}".format(self)
        if self.hde: s += "_hde"
        if self.bwm: s += "_bwm"
        if ema:
            s += "_conn_ema"
        else:
            s += "_conn"
        if self.redundancy:
            s += ", "
            if self.slice1:
                s += "`{0.vendor}_redundancy_slice1_conn_{1}".format(self,mode)
            else:
                s += "`{0.vendor}_redundancy_conn_{1}".format(self,mode)
        if self.power_gating:
            s += ", "
            s +=  "`{0.vendor}_gate_conn_{1}".format(self,mode)
        s += ")"
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"
        s += "`{0.vendor}_{0.mem_type}_{0.mapped_phys_port}".format(self)
        if self.hde: s += "_hde"
        if self.bwm: s += "_bwm"
        s += "_ema_display\n"
        s += "`endif\n"
        return s
    
    def MDABDTemplate(self,Selection):
        if self.redundancy:
            if self.slice1:
                s = "{}.uPRIM00.array[{{0.addr}}][{{0.mda_width}}-1:0]".format(self)
            elif self.mux == 1 and (self.width)%8 >0:
                if Selection:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.phy_width_2}}-3:0]".format(self,self)
                else:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.mda_width}}+1:{{0.phy_width_2}}]".format(self,self)
            elif (self.mux == 2 and (self.width)%4 >0) or (self.sram and self.mux == 4 and (self.width)%4 >0):
                if Selection:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.phy_width_2}}-2:0]".format(self,self)
                else:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.mda_width}}+1:{{0.phy_width_2}}+1]".format(self,self)
            else:
                if Selection:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.phy_width_2}}-1:0]".format(self,self)
                else:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.mda_width}}+1:{{0.phy_width_2}}+2]".format(self,self)
        else:
            s = "{}.uPRIM00.array[{{0.addr}}][{{0.mda_width}}-1:0]".format(self)

        return s


class ARMFCITS05Memory (PhysicalMemory):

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
        self.redundancy = True
        self.power_gating = None
        self.sram = None
        self.LR4 = None
        self.LR2 = None
        self.fci = None
        self.UHS = None
        self.h280 = None
        self.h210 = None        
        self.parse_fci_memory_name(a)
        self.parse_fci()


    
    def __eq__(self, x):
        if self.width == x.width and \
           self.depth == x.depth and \
           self.phys_type == x.phys_type :
            return True
        else:
            return False

    def __str__(self):
        return '{}'.format(self.module_name.upper())

    def parse_fci_memory_name(self, line_array):
        for i in re.split(r'_', line_array):
            if re.match(r'FCIRFSPHS', i):
                self.mem_port = '1p'
                self.mapped_phys_port = '1p'
            elif re.match(r'FCISRAMSPHD', i):
                self.sram = True
                self.mem_port = '1p'
                self.mapped_phys_port = '1p'
            elif re.match(r'FCIRF2PHS', i):
                self.mem_port = '2p'
                self.mapped_phys_port = '2p'
            elif re.match(r'FCISRAM2PHD', i):
                self.sram = True
                self.mem_port = '2p'
                self.mapped_phys_port = '2p'
            elif re.search(r'WM1', i):
                self.bwm = True
                if re.search(r'FS1', i):
                    self.slice1 = True
            elif re.search(r'FS1', i):
                self.slice1 = True
            elif re.search(r'LR2', i):
                self.LR2 = True
            elif re.search(r'LR4', i):
                self.LR4 = True
            elif re.search(r'UHS', i):
                self.UHS = True
            elif re.match(r'\d+X\d+', i):
                (depth, width_tmp) = re.split(r'X', i)
                (width, mux) = re.split(r'M',width_tmp)
                self.depth = int(depth, 10)
                self.width = int(width, 10)
                self.addr_w = ceillog2(self.depth)
                self.mux  = int(mux,10)
            elif re.search(r'WS',i):
                self.h280=True
            elif re.search(r'DA',i):
                self.h210=True

    def parse_fci(self):
        if self.LR4 or self.LR2:
            self.fci = True
            


    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        #s += "$(call add,mod,{0},ARM_PG)\n".format(self)
        if self.sram:
            s += "$(call add,sim,{0},$(fci_memory_home)/fcisram_sp_hde_perseus_svt_mvt/$(fcisram_sp_version)/verilog/{0.module_name}.v)\n".format(self)
            s += "$(call add,lklib,{0},$(fci_memory_home)/fcisram_sp_hde_perseus_svt_mvt/$(fcisram_sp_version)/db-ccs-tnv/{0.module_name}_$(arm_ts05_mem_pvt).db)\n".format(self)
        elif self.mem_port == '2p':
            s += "$(call add,sim,{0},$(fci_memory_home)/fcirf_2p_hsc_perseus_svt_mvt/$(fcirf_2p_version)/verilog/{0.module_name}.v)\n".format(self)
            s += "$(call add,lklib,{0},$(fci_memory_home)/fcirf_2p_hsc_perseus_svt_mvt/$(fcirf_2p_version)/db-ccs-tnv/{0.module_name}_$(arm_ts05_mem_pvt).db)\n".format(self)
        elif self.UHS:
            s += "$(call add,sim,{0},$(fci_memory_home)/fcirf_sp_hse_perseus_lvt_mvt/$(fcirf_sp_lvt_version)/verilog/{0.module_name}.v)\n".format(self)
            s += "$(call add,lklib,{0},$(fci_memory_home)/fcirf_sp_hse_perseus_lvt_mvt/$(fcirf_sp_lvt_version)/db-ccs-tnv/{0.module_name}_$(arm_ts05_mem_pvt).db)\n".format(self)
        else:
            s += "$(call add,sim,{0},$(fci_memory_home)/fcirf_sp_hse_perseus_svt_mvt/$(fcirf_sp_svt_version)/verilog/{0.module_name}.v)\n".format(self)
            s += "$(call add,lklib,{0},$(fci_memory_home)/fcirf_sp_hse_perseus_svt_mvt/$(fcirf_sp_svt_version)/db-ccs-tnv/{0.module_name}_$(arm_ts05_mem_pvt).db)\n".format(self)
        s += "\n"
        return s

    def GenConnection(self, mode, ema):
        s = "(`{0.vendor}_{0.mem_type}_{0.mem_port}".format(self)
        if self.sram: s += "_hde"
        if self.bwm: s += "_bwm"
        s += "_conn_{1},".format(self, mode)
        s += "`{0.vendor}_{0.mem_type}_{0.mem_port}".format(self)
        if self.sram: s += "_hde"
        if self.bwm: s += "_bwm"
        if ema:
            s += "_conn_ema"
        else:
            s += "_conn"
        #s += ", `{0.vendor}_{0.mem_port}_fci_conn_{1}".format(self,mode)
        if not(self.sram or (self.mem_port == '2p')):
            s += ", `{0.vendor}_fci_ecen_conn_{1}".format(self,mode)
        #if not(self.sram or (self.mem_port == '2p') or self.bwm or (self.depth == 512) or (self.depth == 1024)):
        if self.LR2:
            s += ", `{0.vendor}_fci_lre2_conn_{1}".format(self,mode)
        elif self.LR4:
            s += ", `{0.vendor}_fci_lre4_conn_{1}".format(self,mode)
        if self.redundancy:
            s += ", "
            if self.slice1:
                s += "`{0.vendor}_redundancy_lr1_conn_{1}".format(self,mode)
            elif self.LR4:
                s += "`{0.vendor}_redundancy_lr4_conn_{1}".format(self,mode)
            else:
                s += "`{0.vendor}_redundancy_lr2_conn_{1}".format(self,mode)
        if self.gate:
            s += ", "
            s +=  "`{0.vendor}_gate_conn".format(self)
        s += ")"
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"        
        s += "`{0.vendor}_{0.mem_type}_{0.mem_port}".format(self)
        if self.hde: s += "_hde"
        if self.bwm: s += "_bwm"
        s += "_ema_display\n"
        s += "`endif\n"
        return s


    def MDABDTemplate(self,Selection):
        if self.redundancy:
            if self.slice1:
                s = "{}.uPRIM00.array[{{0.addr}}][{{0.mda_width}}-1:0]".format(self)
            elif self.mux == 1 and (self.width)%8 >0:
                if Selection:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.phy_width_2}}-3:0]".format(self,self)
                else:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.mda_width}}+1:{{0.phy_width_2}}]".format(self,self)
            elif (self.mux == 2 and (self.width)%4 >0) or (self.sram and self.mux == 4 and (self.width)%4 >0):
                if Selection:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.phy_width_2}}-2:0]".format(self,self)
                else:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.mda_width}}+1:{{0.phy_width_2}}+1]".format(self,self)
            else:
                if Selection:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.phy_width_2}}-1:0]".format(self,self)
                else:
                    s = "{}.uPRIM00.array[{{0.addr}}][{{0.mda_width}}+1:{{0.phy_width_2}}+2]".format(self,self)
        else:
            s = "{}.uPRIM00.array[{{0.addr}}][{{0.mda_width}}-1:0]".format(self)

        return s



class UMC40Memory (PhysicalMemory):
    def __init__(self, line):
        self.vendor = 'umc40'
        self.logger = logging.getLogger("{}Mem".format(self.vendor))
        self.umc_module_name = line.rstrip()
    
        self.extra_qualification = None
        self.ecc = None
        self.bwm = None

        # e.g. SHLH40_128X32X1CM4b1  SPLVTLB40_8192X32BM1b1A
        a = re.split(r'_', self.umc_module_name)
        self.ip_version = a[0][-3]
        self.ip_type    = a[0][1]
        self.ip_version_type = "{}_S{}".format(self.ip_version, self.ip_type)

        if self.ip_version_type in ("G_SQ", "G_SE", "A_SE", "B_SP", "D_SH", "D_SY"):
            self.conn_type = ""
        elif self.ip_version_type in ("B_SH", "B_SY", "B_SZ", "A_SJ", "C_SJ"):
            self.conn_type = "N_"
        elif self.ip_version_type in ("L_SP",):
            self.conn_type = "S_"
        elif self.ip_version_type in ("L_SH", "L_SY", "H_SH", "H_SY", "L_SJ"):
            self.conn_type = "NRS_"
        else:
            self.logger.error("bad ip_verion_type '{}' for {}".format(self.ip_verion_type, line))
            raise Exception

        if self.ip_type in ('A', 'U', 'H', 'X', 'R', 'S', 'Y', 'E', 'L', 'Q'):
            self.mem_type = 'ram'
            self.phys_type = 'ram'
            self.mem_port = '1p'
            self.phys_port = '1p'
            self.mapped_phys_port = '1p'
        elif self.ip_type in ('W', 'V', 'B', 'G', 'Z'):
            self.mem_type = 'ram'
            self.phys_type = 'ram'
            self.mem_port = '2p'
            self.phys_port = '2p'
            self.mapped_phys_port = '2p'
        elif self.ip_type in ('J'):
            self.mem_type = 'ram'
            self.phys_type = 'ram'
            self.mem_port = 'dp'
            self.phys_port = 'dp'
            self.mapped_phys_port = 'dp'
        elif self.ip_type in ('C', 'M', 'D', 'O', 'I', 'P'):
            self.mem_type = 'rom'
            self.phys_type = 'rom'
            self.mem_port = '1p'
            self.phys_port = '1p'
            self.mapped_phys_port = '1p'
        else:
            self.logger.error("Unrecoganized type '{}' in {}".format(a[0][1], a[0]))
            raise Exception

        if self.mem_type == 'ram':
            size_mo = re.match(r'([0-9]+)X([0-9]+)X([0-9]+).*', a[1])
            self.depth = int(size_mo.group(1), 10)
            self.addr_w = ceillog2(self.depth)
            self.width = int(size_mo.group(2), 10)
            self.group = int(size_mo.group(3), 10)
        else:
            size_mo = re.match(r'([0-9]+)X([0-9]+).*', a[1])
            self.depth = int(size_mo.group(1), 10)
            self.addr_w = ceillog2(self.depth)
            self.width = int(size_mo.group(2), 10)
            self.group = 1




    def __str__(self):
        return self.umc_module_name


    def GenConnection(self, mode, ema):
        s = "(`{0.vendor}_{0.mem_type}_{0.mem_port}_conn_{0.conn_type}{1})".format(self, mode)
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"
        s += "`{0.vendor}_{0.mem_type}_{0.mem_port}".format(self)
        s += "_ema_display\n"
        s += "`endif\n"
        return s

    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        s += "$(call add,sim,{0},$(memory_home)/lib/{0}/{0}.v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/lib/{0}/{0}_$(umc_mem_pvt)$(lib_suffix).db)\n".format(self)
        s += '\n'
        return s


class UMC55Memory (PhysicalMemory):
    def __init__(self, line):
        self.vendor = 'umc55'
        self.logger = logging.getLogger("{}Mem".format(self.vendor))
        (self.mem_dir, self.umc_module_name) = re.split(r' +', line.rstrip())
    
        self.extra_qualification = None
        self.ecc = None
        self.bwm = None

        # e.g. SHLH40_128X32X1CM4b1  SPLVTLB40_8192X32BM1b1A
        a = re.split(r'_', self.umc_module_name)
        self.ip_version = a[0][-3]
        self.ip_type    = a[0][1]
        self.ip_version_type = "{}_S{}".format(self.ip_version, self.ip_type)

        if self.ip_version_type in ("A_SY", "A_SZ", "A_SP", ):
            self.conn_type = ""
        elif self.ip_version_type in ("B_SH", "B_SY", "B_SZ", "A_SJ", "C_SJ"):
            self.conn_type = "N_"
        elif self.ip_version_type in ("L_SP",):
            self.conn_type = "S_"
        elif self.ip_version_type in ("L_SH", "L_SY", "H_SH", "H_SY", "L_SJ"):
            self.conn_type = "NRS_"
        else:
            self.logger.error("bad ip_verion_type '{}' for {}".format(self.ip_version_type, line))
            raise Exception

        if self.ip_type in ('Y',):
            self.mem_type = 'ram'
            self.phys_type = 'ram'
            self.mem_port = '1p'
            self.phys_port = '1p'
            self.mapped_phys_port = '1p'
        elif self.ip_type in ('Z', ):
            self.mem_type = 'ram'
            self.phys_type = 'ram'
            self.mem_port = '2p'
            self.phys_port = '2p'
            self.mapped_phys_port = '2p'
        elif self.ip_type in ('J'):
            self.mem_type = 'ram'
            self.phys_type = 'ram'
            self.mem_port = 'dp'
            self.phys_port = 'dp'
            self.mapped_phys_port = 'dp'
        elif self.ip_type in ('P', ):
            self.mem_type = 'rom'
            self.phys_type = 'rom'
            self.mem_port = '1p'
            self.phys_port = '1p'
            self.mapped_phys_port = '1p'
        else:
            self.logger.error("Unrecoganized type '{}' in {}".format(a[0][1], a[0]))
            raise Exception

        if self.mem_type == 'ram':
            size_mo = re.match(r'([0-9]+)X([0-9]+)X([0-9]+).*', a[1])
            self.depth = int(size_mo.group(1), 10)
            self.addr_w = ceillog2(self.depth)
            self.bits   = int(size_mo.group(2), 10)
            self.groups = int(size_mo.group(3), 10)
            self.width = self.bits * self.groups
        else:
            size_mo = re.match(r'([0-9]+)X([0-9]+).*', a[1])
            self.depth = int(size_mo.group(1), 10)
            self.addr_w = ceillog2(self.depth)
            self.bits  = int(size_mo.group(2), 10)
            self.groups = 1
            self.width = self.bits * self.groups


    def __str__(self):
        return self.umc_module_name


    def GenConnection(self, mode , ema):
        if self.groups > 1: 
            s = "(`{0.vendor}_{0.mem_type}_{0.mem_port}_bwm_conn_{0.conn_type}{1})".format(self, mode)
        else:
            s = "(`{0.vendor}_{0.mem_type}_{0.mem_port}_conn_{0.conn_type}{1})".format(self, mode)
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"
        s += "`{0.vendor}_{0.mem_type}_{0.mem_port}".format(self)
        s += "_ema_display\n"
        s += "`endif\n"
        return s


    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        s += "$(call add,sim,{0},$(memory_home)/lib/{0.mem_dir}/{0}/{0}.v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/lib/{0.mem_dir}/{0}/{0}_$(umc_mem_pvt).db)\n".format(self)
        s += '\n'
        return s


class XilinxMemory (PhysicalMemory):
    def __init__(self, line):
        self.vendor = 'xilinx'
        self.logger = logging.getLogger("{}Mem".format(self.vendor))
    
        # e.g., uv440_ram_2p_128x33 uv440_ram_2p_128x13_manual
        # Usually, there is no manual module.  xilinx_module_name is
        # the generated memory that has xci.  If there is manual
        # module, warpper will use manual module as div or rem module. 
        a = re.split(r'\s+', line)

        # e.g., uv440_ram_1p_128x32
        if len(a) == 1:
            self.xilinx_module_name = a[0]
            self.manual_module_name = None
            self.ParseMemoryName(self.xilinx_module_name, ('uv440', 'xilinx'))
        else:
            self.xilinx_module_name = a[0]
            self.manual_module_name = a[1]
            self.ParseMemoryName(self.manual_module_name, ('uv440', 'xilinx', 'manual'))
        
        self.phys_type = self.mem_type
        self.mapped_phys_port = self.mem_port
    
    
    def __str__(self):
        if self.manual_module_name :
            return self.manual_module_name
        else:
            return self.xilinx_module_name

    def GenConnection(self, mode, ema):
        s = "(`{0.vendor}_{0.mem_type}_{0.mem_port}".format(self)
        if self.bwm:
            s += "_bwm"
        s += "_conn_{1})".format(self, mode)
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"
        s += "`{0.vendor}_{0.mem_type}_{0.mem_port}".format(self)
        if self.bwm: s += "_bwm"
        s += "_ema_display\n"
        s += "`endif\n"
        return s

    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self.xilinx_module_name)
        s += "$(call add,sim,{0},$(memory_home)/lib/{0}/{0}_sim_netlist.v)\n".format(self.xilinx_module_name)
        s += "$(call add,xci,{0},$(memory_home)/lib/{0}/{0}.xci)\n".format(self.xilinx_module_name)
        s += "$(call add,mod,{0},vivado_sim_model_base)\n".format(self.xilinx_module_name)
        if self.manual_module_name:
            s += "$(call declare-mod,{})\n".format(self.manual_module_name)
            s += "$(call add,rtl,{0},$(com_rtl_dir)/memory/$(mem_vendor)/{0}.v)\n".format(self.manual_module_name)
            s += "$(call add,mod,{0},{1})\n".format(self.manual_module_name, self.xilinx_module_name)

        s += "\n"
        return s

class SynopsysTS28Memory (PhysicalMemory):
    def __init__(self, line):
        self.vendor = 'snpsts28'
        self.logger = logging.getLogger(self.vendor)
        self.phys_module_name = line
        self.parse_snpsts28_memory_name(line)
    
    def __eq__(self, x):
        if self.width == x.width and \
           self.depth == x.depth and \
           self.bw == x.bw and \
           self.phys_type == x.phys_type :
            return True
        else:
            return False
    

    def __str__(self):
        return self.phys_module_name
    

    def parse_snpsts28_memory_name(self, module_name):
        self.logger.debug(module_name)
        self.product_family = module_name[0:2]
        module_name = module_name[2:]

        self.logger.debug(module_name)
        self.sub_family = module_name[0:3]
        module_name = module_name[3:]

        self.logger.debug(module_name)
        self.sync = module_name[0]
        module_name = module_name[1:]

        self.logger.debug(module_name)
        self.process = module_name[0:3]
        module_name = module_name[3:]

        self.logger.debug(module_name)
        self.vt = module_name[0]
        module_name = module_name[1:]

        self.logger.debug(module_name)
        port = module_name[0:2]
        module_name = module_name[2:]

        self.phys_type = '{}{}'.format(self.sub_family, port)
        if self.sub_family == 'dsl':
            # dsl is 2p22, which means 'dp'
            self.mapped_phys_port = 'dp'
        else:
            self.mapped_phys_port = port

        self.logger.debug(module_name)
        m = re.match(r'([0-9]+)x([0-9]+)m([0-9]+)(.*)', module_name)
        if m:
            self.depth = int(m.group(1), 10)
            self.addr_w = ceillog2(self.depth)
            self.width = int(m.group(2), 10)
            self.cm    = int(m.group(3), 10)
            module_name = m.group(4)
        else:
            self.logger.error('Bad name: {}: No size found'.format(self.phys_module_name))
            raise Exception

        self.logger.debug(module_name)
        self.banks = int(module_name[1], 10)
        module_name = module_name[2:]

        self.logger.debug(module_name)
        self.bw = int(module_name[1], 10)
        module_name = module_name[2:]

        self.logger.debug(module_name)
        self.center_decode = int(module_name[1], 10)
        module_name = module_name[2:]

        self.logger.debug(module_name)
        self.pg_enable = int(module_name[1], 10)
        module_name = module_name[2:]

        self.logger.debug(module_name)
        self.vdda_enable = int(module_name[1], 10)
        module_name = module_name[2:]

        self.logger.debug(module_name)
        flag = module_name[0:2]
        module_name = module_name[2:]
        if flag == 'r1':
            self.redundancy_enable = True
            self.bist_enable = True
        elif flag == 't0':
            self.redundancy_enable = False
            self.bist_enable = False
        elif flag == 't1':
            self.redundancy_enable = False
            self.bist_enable = True
        elif flag == 'l1':
            self.redundancy_enable = True
            self.bist_enable = False
        else:
            self.logger.error("Bad name: {}: Illegal redundancy and bist combination".format(self.phys_module_name))
            raise Exception

        self.logger.debug(module_name)
        flag = module_name[0]
        if flag == 'x':
            self.wtz_enable = int(module_name[1], 10)
            self.atpgmode_enable = None
            module_name = module_name[2:]
        elif flag == 'a':
            self.wtz_enable = None
            self.atpgmode_enable = int(module_name[1], 10)
            module_name = module_name[2:]
        else:
            self.wtz_enable = None
            self.atpgmode_enable = None

        self.logger.debug(module_name)
        if module_name[0] == 'z': 
            self.ls_enable = int(module_name[1], 10)
            module_name = module_name[2:]
        else:
            self.ls_enable = None

        self.logger.debug(module_name)
        if module_name == 's00':
            self.timing_mode = 'VDDMIN'
        elif module_name == 's01':
            self.timing_mode = 'SLOW'
        elif module_name == 's10':
            self.timing_mode = 'DEFAULT'
        elif module_name == 's11':
            self.timing_mode == 'FAST'
        else:
            self.logger.error("Bad name: {}: Unexpected end of name".format(self.phys_module_name))
            raise Exception

    
    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        s += "$(call add,sim,{0},$(memory_home)/lib/{0}/$(snps_ts28_mem_pvt)/{0}.v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/lib/{0}/$(snps_ts28_mem_pvt)/{0}.db)\n".format(self)
        s += "\n"
        return s
    
        
    def GenConnection(self, mode, ema):
        s = '('
        s += "`{0.vendor}_{0.phys_type}_conn_{1}".format(self, mode)
        if self.bw: 
            s += ', '
            s += "`{0.vendor}_{0.phys_type}_bwconn_{1}".format(self, mode)
        s += ')'
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"
        s += "`{0.vendor}_{0.phys_type}".format(self)
        s += "_ema_display\n"
        s += "`endif\n"
        return s
        
        
class SynopsysTS12Memory (PhysicalMemory):
    def __init__(self, line):
        self.vendor = 'snpsts12'
        self.logger = logging.getLogger(self.vendor)
        self.phys_module_name = line
        self.parse_snpsts12_memory_name(line)
    
    def __eq__(self, x):
        if self.width == x.width and \
           self.depth == x.depth and \
           self.bw == x.bw and \
           self.phys_type == x.phys_type :
            return True
        else:
            return False
    

    def __str__(self):
        return self.phys_module_name
    

    def parse_snpsts12_memory_name(self, module_name):
        # seg 1
        self.logger.debug(module_name)
        self.product_family = module_name[0:2]
        module_name = module_name[2:]

        # seg 2
        self.logger.debug(module_name)
        self.sub_family = module_name[0:3]
        module_name = module_name[3:]

        # seg 3
        self.logger.debug(module_name)
        self.sync = module_name[0]
        module_name = module_name[1:]

        # seg 4
        self.logger.debug(module_name)
        self.process = module_name[0:3]
        module_name = module_name[3:]

        # seg 5
        self.logger.debug(module_name)
        self.vt = module_name[0]
        module_name = module_name[1:]

        # seg 6
        self.logger.debug(module_name)
        port = module_name[0:2]
        module_name = module_name[2:]

        self.phys_type = '{}{}'.format(self.sub_family, port)
        if self.sub_family == 'dsl':
            # dsl is 2p22, which means 'dp'
            self.mapped_phys_port = 'dp'
        else:
            self.mapped_phys_port = port


        # seg 7, 8, 9
        self.logger.debug(module_name)
        m = re.match(r'([0-9]+)x([0-9]+)m([0-9]+)(.*)', module_name)
        if m:
            self.depth = int(m.group(1), 10)
            self.addr_w = ceillog2(self.depth)
            self.width = int(m.group(2), 10)
            self.cm    = int(m.group(3), 10)
            module_name = m.group(4)
        else:
            self.logger.error('Bad name: {}: No size found'.format(self.phys_module_name))
            raise Exception

        # seg 10
        self.logger.debug(module_name)
        self.banks = int(module_name[1], 10)
        module_name = module_name[2:]

        # seg 11
        self.logger.debug(module_name)
        self.bw = int(module_name[1], 10)
        module_name = module_name[2:]

        # seg 12
        self.logger.debug(module_name)
        self.center_decode = int(module_name[1], 10)
        module_name = module_name[2:]

        # seg 13: p<0|1>
        self.logger.debug(module_name)
        self.pg_enable = int(module_name[1], 10)
        module_name = module_name[2:]

        # seg 14: d<0|1>
        self.logger.debug(module_name)
        self.vdda_enable = int(module_name[1], 10)
        module_name = module_name[2:]

        # seg 15: <t0|l1|l2|l3|t1|r1|r2|r3>
        self.logger.debug(module_name)
        flag = module_name[0:2]
        module_name = module_name[2:]
        if flag == 't0':
            self.bist_enable = False
            self.row_redundancy = False
            self.redundancy_enable = False
        elif flag == 'l1':
            self.bist_enable = False
            self.row_redundancy = False
            self.redundancy_enable = True
        elif flag == 'l2':
            self.bist_enable = False
            self.row_redundancy = True
            self.redundancy_enable = False
        elif flag == 'l3':
            self.bist_enable = False
            self.row_redundancy = True
            self.redundancy_enable = True
        elif flag == 't1':
            self.bist_enable = True
            self.row_redundancy = False
            self.redundancy_enable = False
        elif flag == 'r1':
            self.bist_enable = True
            self.row_redundancy = False
            self.redundancy_enable = True
        elif flag == 'r2':
            self.bist_enable = True
            self.row_redundancy = True
            self.redundancy_enable = False
        elif flag == 'r3':
            self.bist_enable = True
            self.row_redundancy = True
            self.redundancy_enable = True
        else:
            self.logger.error("Bad name: {}: Illegal redundancy and bist combination: {}".format(self.phys_module_name, flag))
            raise Exception

        # order of s<0|1|2|3|4>, x<1>, a<0|1>, <sd|hd> are undeterministic
        # when approach z<0|1>, exit loop
        # for all compiler 
        self.wtz_enable = False # x<1>
        self.atpgmode_enable = False # a<0|1>
        self.timing_mode = None # s<0|1|2|3|4>
        self.output_driver = None # <sd|hd>
        self.ls_enable = False # z<0|1>
        while True:
            self.logger.debug(module_name)
            flag = module_name[0:2]
            module_name = module_name[2:]
            if flag == 's0':
                self.timing_mode='VDDMIN'
            elif flag == 's1':
                self.timing_mode='SLOW'
            elif flag == 's2':
                self.timing_mode='DEFAULT'
            elif flag == 's3':
                self.timing_mode='FAST'
            elif flag == 's4':
                self.timing_mode='FASTER'

            elif flag == 'x1':
                self.wtz_enable = True
            
            elif flag == 'a0':
                self.atpgmode_enable = False
            elif flag == 'a1':
                self.atpgmode_enable = True
            
            elif flag == 'sd':
                self.output_driver = 'STANDARD'
            elif flag == 'hd':
                self.output_driver = 'HIGH'
            
            elif flag == 'z0':
                self.ls_enable = False
            elif flag == 'z1':
                self.ls_enable = True

            else:
                module_name = flag + module_name
                break
        
        # seg 20: rw<00|01|10|11> read/write assist
        self.logger.debug(module_name)
        flag = module_name[0:4]
        module_name = module_name[4:]
        if flag == 'rw00':
            self.read_assist  = False
            self.write_assist = False
        elif flag == 'rw01':
            self.read_assist  = False
            self.write_assist = True
        elif flag == 'rw10':
            self.read_assist  = True
            self.write_assist = False
        elif flag == 'rw11':
            self.read_assist  = True
            self.write_assist = True
        else:
            self.logger.error("Bad name: {}: Illegal read/write assist: {}".format(self.phys_module_name, flag))
            raise Exception

    
    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        s += "$(call add,sim,{0},$(memory_home)/lib/{0}/$(snps_ts12_mem_pvt)/{0}.v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/lib/{0}/$(snps_ts12_mem_pvt)/{0}.db)\n".format(self)
        s += "\n"
        return s
    
        
    def GenConnection(self, mode, ema):
        s = '('
        s += "`{0.vendor}_{0.phys_type}_test_rnm_conn".format(self, mode)
        s += ", "
        s += "`{0.vendor}_{0.phys_type}_conn_{1}".format(self, mode)
        if self.bw: 
            s += ', '
            s += "`{0.vendor}_{0.phys_type}_bwconn_{1}".format(self, mode)
        if self.ls_enable:
            s += ', '
            s += "`{0.vendor}_{0.phys_type}_ls_enable_conn".format(self)
        s += ')'
        return s
#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"
        s += "`{0.vendor}_{0.phys_type}".format(self)
        s += "_ema_display\n"
        s += "`endif\n"
        return s

    
class SynopsysTS05Memory (PhysicalMemory):
    def __init__(self, line):
        self.vendor = 'snpsts05'
        self.slice1 = None
        self.fci = None
        self.redundancy = None
        self.power_gating = None        
        self.logger = logging.getLogger(self.vendor)
        self.phys_module_name = line
        self.parse_snpsts05_memory_name(line)
    
    def __eq__(self, x):
        if self.width == x.width and \
           self.depth == x.depth and \
           self.bw == x.bw and \
           self.phys_type == x.phys_type :
            return True
        else:
            return False
    

    def __str__(self):
        return self.phys_module_name
    

    def parse_snpsts05_memory_name(self, module_name):
        # seg 1
        self.logger.debug(module_name)
        self.product_family = module_name[0:2]
        module_name = module_name[2:]

        # seg 2
        self.logger.debug(module_name)
        self.sub_family = module_name[0:3]
        module_name = module_name[3:]

        # seg 3
        self.logger.debug(module_name)
        self.sync = module_name[0]
        module_name = module_name[1:]

        # seg 4
        self.logger.debug(module_name)
        self.process = module_name[0:3]
        module_name = module_name[3:]

        # seg 5
        self.logger.debug(module_name)
        self.vt = module_name[0]
        module_name = module_name[1:]

        # seg 6
        self.logger.debug(module_name)
        port = module_name[0:2]
        module_name = module_name[2:]

        self.phys_type = '{}{}'.format(self.sub_family, port)
        if self.sub_family == 'dsl':
            # dsl is 2p22, which means 'dp'
            self.mapped_phys_port = 'dp'
        else:
            self.mapped_phys_port = port


        # seg 7, 8, 9
        self.logger.debug(module_name)
        m = re.match(r'([0-9]+)x([0-9]+)m([0-9]+)(.*)', module_name)
        if m:
            self.depth = int(m.group(1), 10)
            self.addr_w = ceillog2(self.depth)
            self.width = int(m.group(2), 10)
            self.cm    = int(m.group(3), 10)
            module_name = m.group(4)
        else:
            self.logger.error('Bad name: {}: No size found'.format(self.phys_module_name))
            raise Exception

        # seg 10
        self.logger.debug(module_name)
        self.banks = int(module_name[1], 10)
        module_name = module_name[2:]

        # seg 11
        self.logger.debug(module_name)
        self.bw = int(module_name[1], 10)
        module_name = module_name[2:]

        # seg 12
        self.logger.debug(module_name)
        self.center_decode = int(module_name[1], 10)
        module_name = module_name[2:]

        # seg 13: p<0|1>
        self.logger.debug(module_name)
        self.pg_enable = int(module_name[1], 10)
        module_name = module_name[2:]

        # seg 14: d<0|1|2>
        self.logger.debug(module_name)
        flag = module_name[0:2]
        module_name = module_name[2:]
        if flag == 'd0':
            self.vdda_enable = False
        elif flag == 'd1':
            self.vdda_enable = True
            self.ldr_enable = False
        elif flag == 'd2':
            self.vdda_enable = True
            self.ldr_enable = False
        else:
            self.logger.error("Bad name: {}: Illegal dual rail: {}".format(self.phys_module_name, flag))
            raise Exception

        # seg 15: <l0|l1|l2|r1|r1|r2|s0|s1|s2>  TCAM: t0|t1 are uncertain
        self.logger.debug(module_name)
        flag = module_name[0:2]
        module_name = module_name[2:]
        if flag == 'l0':
            self.bist_enable = False
            self.row_redundancy = False
            self.redundancy_enable = False
            self.scan_enable = False
        elif flag == 'l1':
            self.bist_enable = False
            self.row_redundancy = False
            self.redundancy_enable = True
            self.scan_enable = False
        elif flag == 'l2':
            self.bist_enable = False
            self.row_redundancy = True
            self.redundancy_enable = True
            self.scan_enable = False
        elif flag == 'r0':
            self.bist_enable = True
            self.row_redundancy = False
            self.redundancy_enable = False
            self.scan_enable = False
        elif flag == 'r1':
            self.bist_enable = True
            self.row_redundancy = False
            self.redundancy_enable = True
            self.scan_enable = False
        elif flag == 'r2':
            self.bist_enable = True
            self.row_redundancy = True
            self.redundancy_enable = True
            self.scan_enable = False
        elif flag == 's0':
            self.bist_enable = False
            self.row_redundancy = False
            self.redundancy_enable = False
            self.scan_enable = True
        elif flag == 's1':
            self.bist_enable = False
            self.row_redundancy = False
            self.redundancy_enable = True
            self.scan_enable = True
        elif flag == 's2':
            self.bist_enable = False
            self.row_redundancy = True
            self.redundancy_enable = True
            self.scan_enable = True
        else:
            self.logger.error("Bad name: {}: Illegal redundancy and bist combination: {}".format(self.phys_module_name, flag))
            raise Exception

        #seg 16: rm<0|1|2|3|4|5|6|7>
        self.logger.debug(module_name)
        self.timing_mode = module_name[0:3].upper()
        module_name = module_name[3:]


         # seg 17: rw<00|01|10|11> read/write assist
        self.logger.debug(module_name)
        flag = module_name[0:4]
        module_name = module_name[4:]
        if flag == 'rw00':
            self.read_assist  = False
            self.write_assist = False
        elif flag == 'rw01':
            self.read_assist  = False
            self.write_assist = True
        elif flag == 'rw10':
            self.read_assist  = True
            self.write_assist = False
        elif flag == 'rw11':
            self.read_assist  = True
            self.write_assist = True
        else:
            self.logger.error("Bad name: {}: Illegal read/write assist: {}".format(self.phys_module_name, flag))
            raise Exception

        #seg 18: e<10|18>
        self.logger.debug(module_name)
        flag = module_name[0:3]
        module_name = module_name[3:]
        if flag[0] == 'e':
            if flag == 'e10':
                self.small_edge10_enable = True
            elif flag == 'e18':
                self.small_edge10_enable = False
            else:
                self.logger.error("Bad name: {}: Illegal value for small_edge10_enable: {}".format(self.phy_module_name, flag))
                raise Exception
            self.logger.debug(module_name)
            flag = module_name[0:3]
            module_name = module_name[3:]

        #seg 19: zh<0|1>
        else:
            self.zha_enable = int(flag[2], 10)

        #seg 20: half word is False(0) always
        self.logger.debug(module_name)
        self.half_word_enable = False
        module_name = module_name[2:]

        #seg 21: ms<0|1> TCAM does not have this one
        self.logger.debug(module_name)
        self.strap_enable = int(module_name[2], 10)
        module_name = module_name[3:]

        #seg 22: mg<0|1>
        self.logger.debug(module_name)
        self.me_gating = int(module_name[2], 10)

    
    def GenMakefile(self):
        s = PhysicalMemory.GenMakefile(self)
        s += "$(call add,sim,{0},$(memory_home)/snps/{0}/$(snps_ts05_mem_pvt)/{0}.$(snps_ts05_pg)v)\n".format(self)
        s += "$(call add,lklib,{0},$(memory_home)/snps/{0}/$(snps_ts05_mem_pvt)/{0}.db)\n".format(self)
        s += "\n"
        return s
    
        
    def GenConnection(self, mode, ema):
        s = '('
        s += "`{0.vendor}_{0.phys_type}_test_rnm_conn".format(self, mode)
        s += ", "
        s += "`{0.vendor}_{0.phys_type}_conn_{1}".format(self, mode)
        if self.bw: 
            s += ', '
            s += "`{0.vendor}_{0.phys_type}_bwconn_{1}".format(self, mode)
        #if self.ls_enable:
        if True: #ls is always enabled in snpsts05
            s += ', '
            s += "`{0.vendor}_{0.phys_type}_ls_enable_conn".format(self)
        s += ')'
        return s

#lakey add for ema display
    def GenEmaDisplay(self):
        s = "`ifdef DISPLAY_MEM_HIERARCHY\n"
        s += "`{0.vendor}_{0.phys_type}".format(self)
        s += "_ema_display\n"
        s += "`endif\n"
        return s

    def MDABDTemplate(self,Selection):
        s = "{}.uPRIM00.array [{{0.addr}}][{{0.mda_width}}-1:0]".format(self)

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

PHYS_MEM = {'tsmc_28hpc'      : MemoryFactory('tsmc', TSMC28HPCMemory),
            'tsmc_28hpc_plus' : MemoryFactory('tsmc28hpc+', TSMC28HPCPlusMemory),
            'tsmcn5p'         : MemoryFactory('tsmcn5p', TSMCN5PMemory),
            'tsmcn05'         : MemoryFactory('tsmcn05', TSMCN05Memory),
            'arm'             : MemoryFactory('armMF', ARMMemory),
            'armts05'         : MemoryFactory('armts05MF', ARMTS05Memory),
            'armfcits05'      : MemoryFactory('armfcits05MF', ARMFCITS05Memory),
            'umc40'           : MemoryFactory('umc40MF', UMC40Memory),
            'umc55'           : MemoryFactory('umc55MF', UMC55Memory),
            'xilinx'          : MemoryFactory('xilinxMF', XilinxMemory),
            'snpsts28'        : MemoryFactory('SNPSTS28MF', SynopsysTS28Memory),
            'snpsts12'        : MemoryFactory('SNPSTS12MF', SynopsysTS12Memory),
            'snpsts05'        : MemoryFactory('SNPSTS05MF', SynopsysTS05Memory),
            }


#def str_sort2(str1):
#    for tmp in str1:
#        if tmp.isdigit():
#            return(False,tmp)
#        else:
#            return(True,tmp)


def GenCaseBranches():
    logging.info("Generate case branches")

    #Selection = 0;
    #Depth = 0;
    #Width = 0;
    case = dict()
    for w in sorted(WRAP_MEM):
        sel = "{0.mem_type}_{0.mem_port}".format(WRAP_MEM[w])
        if WRAP_MEM[w].bwm: sel += "_bwm"
        if WRAP_MEM[w].power_gating: sel += "_pg"
        if WRAP_MEM[w].ema: sel += "_ema"
        if not case.get(sel):
            case[sel] = list()
        #if WRAP_MEM[w].depth == Depth and WRAP_MEM[w].width == Width :
        #    Selection += 1
        #else:
        #    Selection = 0
        #Depth = WRAP_MEM[w].depth
        #Width = WRAP_MEM[w].width

        case[sel].append(WRAP_MEM[w].GenCaseBranches())

    for sel in case:
        f = "case_{}.vh".format(sel)
        logging.info("Generating {}".format(f))
        with open(f, 'w') as fh:
            fh.write("generate\n")
            fh.write('\nelse '.join(case[sel]))
            fh.write('\nelse begin\n')
            fh.write('`ifndef HJ_MEMORY_WRAP_DEBUG\n')
            fh.write(' `ifdef SOP_VCS_COMPILE_CHECK\n')
            fh.write('  cannnot_syn_default_memory_this_size_does_not_exist ();\n')
            fh.write(' `endif\n')
            fh.write('`endif\n')
            fh.write('  // synopsys translate_off\n')
            fh.write('  initial begin\n')
            fh.write('    $display("**Error:%m:memory_size-%0dx%0d is not generated.", DEPTH, WIDTH_TOTAL);\n')
            fh.write('    #1;\n')
            fh.write('    $finish;\n')
            fh.write('  end\n')
            fh.write('  // synopsys translate_on\n')
            fh.write('end\n')
            fh.write("endgenerate\n")

    
def GenMemFuncMakefile():
    f = "mem_func.mk"
    logging.info("Generating functional memory makefile: {}".format(f))
    with open(f, 'w') as fh:
        for f in sorted(FUNC_MEM):
            fh.write(FUNC_MEM[f].GenMakefile())
    
def GenMemWrapMakefile():
    f = "mem_wrapper.mk"
    logging.info("Generating wrapper memory makefile: {}".format(f))
    with open(f, "w") as fh:
        for w in sorted(WRAP_MEM):
            fh.write(WRAP_MEM[w].GenMakefile())
        #for t in sorted(PHYS_MEM[args.phys_mem_vendor]):
        #    fh.write(PHYS_MEM[args.phys_mem_vendor][t].GenMakefile())
        for vendor_name in sorted(vendor_set):
            for t in sorted(PHYS_MEM[vendor_name]):
                fh.write(PHYS_MEM[vendor_name][t].GenMakefile())

def GenFilelist():
    #module_name = filelist
    s = ""
#    s += "$(call add,mod," + module_name + ", \\\n"
    for f in sorted(WRAP_MEM):
        if WRAP_MEM[f] is None:
            s +="\n"
        else:
            s += WRAP_MEM[f].GenFilelist()
    fl_name = "list2_memory" + ".mk"
    logging.info("Generationg memory filelist: {}".format(fl_name))
    with open(fl_name,'w') as fh:
        fh.write(s)

def GenMakefile():
    GenMemFuncMakefile()
    GenMemWrapMakefile()

    
def GenBackdoor():
    logging.info("Generating verilog backdoor")
    for w in WRAP_MEM:
        f = "bd_{}.vh".format(WRAP_MEM[w])
        logging.debug("Generating wrapper memory verilog: {}".format(f))
        with open(f, 'w') as v:
            v.write('`ifndef __bd_{}__\n'.format(WRAP_MEM[w]))
            v.write('`define __bd_{}__\n'.format(WRAP_MEM[w]))
            v.write('\n')

            v.write('`ifdef USE_RTL_MEMORY_BACKDOOR\n')
            v.write('\n')

            v.write(WRAP_MEM[w].GenBackdoor('rtl', 'rd'))
            v.write('\n')
            v.write(WRAP_MEM[w].GenBackdoor('rtl', 'wr'))
            v.write('\n')

            v.write('`endif\n')
            v.write('\n')

            v.write('`ifdef USE_DFT_MEMORY_BACKDOOR\n')
            v.write('\n')

            v.write(WRAP_MEM[w].GenBackdoor('dft', 'rd'))
            v.write('\n')
            v.write(WRAP_MEM[w].GenBackdoor('dft', 'wr'))
            v.write('\n')

            v.write('`endif\n')
            v.write('\n')

            v.write('`ifdef USE_GLS_MEMORY_BACKDOOR\n')
            v.write('\n')

            v.write(WRAP_MEM[w].GenBackdoor('gls', 'rd'))
            v.write('\n')
            v.write(WRAP_MEM[w].GenBackdoor('gls', 'wr'))
            v.write('\n')
            v.write('`endif\n')

            v.write('\n')
            v.write('`endif\n')

def GenBackdoorMakefile():
    logging.info("Generating verilog backdoor")
    f = "mem_backdoor.mk"
    with open(f, 'w') as MK:
        MK.write('$(call declare-mod,memory_wrapper_backdoor)\n')
        MK.write('$(call add,idir,memory_wrapper_backdoor,$(memory_home))\n')
        MK.write('ifdef use_rtl_memory_backdoor\n')
        MK.write('$(call add,vcsopt,memory_wrapper_backdoor,+define+USE_RTL_MEMORY_BACKDOOR)\n')
        MK.write('endif\n')
        MK.write('ifdef use_dft_memory_backdoor\n')
        MK.write('$(call add,vcsopt,memory_wrapper_backdoor,+define+USE_DFT_MEMORY_BACKDOOR)\n')
        MK.write('endif\n')
        MK.write('ifdef use_gls_memory_backdoor\n')
        MK.write('$(call add,vcsopt,memory_wrapper_backdoor,+define+USE_GLS_MEMORY_BACKDOOR)\n')
        MK.write('endif\n')
    

def GenVerilogWrapper():
    logging.info("Generating wrapper memory verilog")
    for w in WRAP_MEM:
        f = "{}.v".format(WRAP_MEM[w])
        logging.debug("Generating wrapper memory verilog: {}".format(f))
        with open(f, 'w') as v:
            v.write(WRAP_MEM[w].GenVerilog())


#def GenWrapperSheet(with_inst_cnt):
#    sheet = "wrapper_sheet.csv"
#    with open(sheet, 'w') as s:
#        for m in WRAP_MEM:
#            s.write('{0}, {0.mem_type}, {0.mem_port}, {0.depth}, {0.width}, {0.bwm}, {0.inst_num}'.format(WRAP_MEM[m]))
#            if with_inst_cnt:
#                s.write(', {}\n'.format(len(WRAP_MEM[m].instances)))
#            else:
#                s.write('\n')
            
    
#def GenFuncMemSheet(with_inst_cnt):
#    sheet = 'func_mem_sheet.csv'
#    with open(sheet, 'w') as s:
#        for m in FUNC_MEM:
#            #s.write('{0}, {0.depth}, {0.width}, {0.wrap.width}, {0.wrap}'.format(FUNC_MEM[m]))
#            s.write('{0}, {0.depth}, {0.width}, '.format(FUNC_MEM[m]))
#            #for n in range(len(FUNC_MEM[m].wrap)):
#            for n in FUNC_MEM[m].wrap:
#                s.write('{0.width}, {0}'.format(n))
#            if with_inst_cnt:
#                s.write(', {}, {}'.format(len(FUNC_MEM[m].wrap.instances), FUNC_MEM[m].wrap.instances))
#            s.write(', {0.inst_num}'.format(FUNC_MEM[m]))
#            s.write('\n')

#lakey partition format update        
def Genpartition(with_inst_cnt):
    sheet = 'wrap_without_partition.csv'
    with open(sheet, 'w') as s:
        for m in FUNC_MEM:
            #s.write('{0}, {0.depth}, {0.width}, {0.wrap.width}, {0.wrap}'.format(FUNC_MEM[m]))
            #s.write('{0.mod_name}, {0}, {0.freq}, '.format(FUNC_MEM[m]))
            #for n in range(len(FUNC_MEM[m].wrap)):
            for n in FUNC_MEM[m].wrap:
                if n.rem is None:
                    for l in FUNC_MEM[m].wrap:
                        print(l)
                    s.write('{0.mod_name},{0.freq},{0.channel_height},'.format(n))
                    s.write('{0},'.format(FUNC_MEM[m]))
                    s.write('{0}'.format(n))                
                    if with_inst_cnt:
                        s.write(',{},{}'.format(len(FUNC_MEM[m].wrap.instances), FUNC_MEM[m].wrap.instances))
                    s.write(', {0.inst_num}'.format(FUNC_MEM[m]))
                    s.write('\n')


#lakey v1 for partition format update
def ParseSimLog(sim_log):
    '''
    Format is:
       [ram automation]:top.module_a.x_ram_1p:ram_1p_1024x32_ecc:wrp_modname_freq_channelheight_ram_1p_1024x32
    '''
    logger = logging.getLogger("SimLog")
    with open(sim_log) as fh:
        lineno = 0
        for line in fh:
            lineno += 1
            line = line.rstrip()
            ram_auto_mo = re.match(r'\[ram automation\]', line)
            if ram_auto_mo:
                (header, inst, func, wrap) = re.split(r':', line)
                func_mem = FUNC_MEM.Add(func)
                wrap_mem = WRAP_MEM.Add(wrap)
                #print(wrap_mem)
                func_mem.AddInstance(inst)
                func_mem.SetWrap(wrap_mem)
                func_mem.AddInstNum()
                wrap_mem.AddInstance(inst)
                wrap_mem.AddInstNum()
                wrap_mem.SetFunc(func)

                logger.debug("{}:{}, func mem: {} <- {}:{}".format(sim_log, lineno,
                                                                   func_mem, wrap_mem, inst))


#lakey v1 for partition format update
def ParsePartition(partition, phys_mem_vendor,check_partition):
    logger = logging.getLogger("Partition")
    state = "wrap"
    lineno = 0
    wrap_mem = None
    default_vendor = phys_mem_vendor
    with open(partition) as fh:
        for line in fh:
            lineno += 1
            line_list = line.split(',')
            flag = 0 # determine if wrapper is used
            sel = 0 # selection of connection scheme
            wrap_name = line_list[4]
            name = re.sub(r'#(tsmc|arm|wrp)_', r'wrp_', wrap_name)
            logger.debug("wrapper is {}".format(name))
            if name not in WRAP_MEM:
                logger.debug("{}:{}: memory '{}' not used by any wrapper".format(partition, lineno, wrap_name))
                flag = 1
            else:
                #func = re.sub(r'wrp_',r'',name)                
                wrap_mem = WRAP_MEM[name]
#                if wrap_mem.partition_ref:
                    #logger.error("{}:{}: partition of wrapper '{}' has already been defined at '{}'".format(partition, lineno, wrap_name, wrap_mem.partition_ref))
            if flag == 1: # this memory is not uesd
                continue
            elif line_list[6]=='':
                logger.error("No div module for {}".format(wrap_mem))
                raise Exception
            else:
                if line_list[7].startswith('armts05'):
                    phys_mem_vendor = 'armts05'
                elif line_list[7].startswith('FCI'):
                    phys_mem_vendor = 'armfcits05'
                elif line_list[7].startswith('sa'):
                    phys_mem_vendor = 'snpsts05'
                elif line_list[7].startswith('ts'):
                    phys_mem_vendor = 'tsmcn05'
                else:
                    phys_mem_vendor = default_vendor                        
                vendor_set.add(phys_mem_vendor)                
                if line_list[6]=='DIV':
                    div_mem = PHYS_MEM[phys_mem_vendor].Add(line_list[7])                    
                    wrap_mem.SetDIV(div_mem)
                    wrap_mem.SetREM(div_mem)
                if line_list[6]=='REM':                    
                    rem_mem = PHYS_MEM[phys_mem_vendor].Add(line_list[7])                                        
                    wrap_mem.SetREM(rem_mem)
                wrap_mem.partition_ref = "{}:{}".format(partition, lineno)
                logger.debug("{} = {} : {}".format(wrap_mem, wrap_mem.div, wrap_mem.rem))

    for w in WRAP_MEM:
            if WRAP_MEM[w].rem is None:
                logger.error("{} don't have physical memory".format(w))
                if(check_partition):raise Exception    

'''            
    for w in WRAP_MEM:
        if WRAP_MEM[w].rem is None:
            logger.error("{} don't have physical memory".format(w))
            if(check_partition):raise Exception    
'''                
'''
def ParsePartition(partition, phys_mem_vendor):
    logger = logging.getLogger("Partition")
    state = "wrap"
    lineno = 0
    wrap_mem = None
    default_vendor = phys_mem_vendor
    with open(partition) as fh:
        for line in fh:
            lineno += 1
            line = line.rstrip()
            if re.match(r' *#', line):
                flag = 0 # determine if wrapper is used
                sel = 0 # selection of connection scheme
                # name mem_type mem_port depth width
                a = re.split(r'\s+|,\s*', line)
                wrap_name = a[0]
                name = re.sub(r'#(tsmc|arm|wrp)_', r'wrp_', wrap_name)
                logger.debug("wrapper is {}".format(name))
                if name not in WRAP_MEM:
                    logger.debug("{}:{}: memory '{}' not used by any wrapper".format(partition, lineno, wrap_name))
                    flag = 1
                else:
                    #func = re.sub(r'wrp_',r'',name)
                    wrap_mem = WRAP_MEM[name]
                    if wrap_mem.partition_ref:
                        logger.error("{}:{}: partition of wrapper '{}' has already been defined at '{}'".format(partition, lineno, wrap_name, wrap_mem.partition_ref))
            else:
                if flag == 1: # this memory is not uesd
                    continue
                elif re.match(r'^\s*$', line):
                    logger.error("No div module for {}".format(wrap_mem))
                    raise Exception
                else:
                    if sel != 0:
                        name_sel = name + '_' + str(sel)
                        for func in WRAP_MEM[name].func:
                            func_mem = FUNC_MEM[func]
                            func_mem.SetWrap(name_sel)
                        wrap_mem = WRAP_MEM.Add(name_sel)
                    result = re.search(r'T=(\w+)', line)
                    if result == None:
                        phys_mem_vendor = default_vendor
                    else:
                        phys_mem_vendor = result.group(1)
                    vendor_set.add(phys_mem_vendor)

                    result = re.search(r'DIV=(\S+)', line)
                    if result == None:
                        logger.error("No div module for {}".format(wrap_mem))
                        raise Exception
                    else:
                        div_mem = PHYS_MEM[phys_mem_vendor].Add(result.group(1))

                    result = re.search(r'REM=(\S+)', line)
                    if result == None:
                        rem_mem = div_mem
                    else:
                        rem_mem = PHYS_MEM[phys_mem_vendor].Add(result.group(1))
                    
                    #if len(line_list) == 1: # no rem
                    #    rem_mem = div_mem
                    #else:
                    #    rem_mem = PHYS_MEM[phys_mem_vendor].Add(line_list[1])
                    wrap_mem.SetPartition(div_mem, rem_mem)
                    wrap_mem.partition_ref = "{}:{}".format(partition, lineno)
                    logger.debug("{} = {} : {}".format(wrap_mem, div_mem, rem_mem))
                    sel += 1
            
    for w in WRAP_MEM:
        if WRAP_MEM[w].div is None:
            logger.error("{} don't have physical memory".format(w))
            raise Exception
'''


if __name__ == '__main__':
    args = AP.parse_args()
    teelog.Setup(args)
    
    
    if args.sim_log:
        for f in args.sim_log:
            ParseSimLog(f)
    
#    GenMemFuncMakefile()
#    GenFuncMemSheet(args.with_inst_cnt)
#    Genparition(args.with_inst_cnt)
    if args.filelist:
        ParseSimLog(args.filelist)
        #GenFilelist(args.filelist)

    vendor_set=set()

    if args.partition:
        ParsePartition(args.partition, args.phys_mem_vendor,args.check_partition)
        if args.check_partition:
            GenCaseBranches()
            GenMemFuncMakefile()
            GenMemWrapMakefile()
            GenVerilogWrapper()
            GenBackdoor()
            GenBackdoorMakefile()
            GenFilelist()        
    Genpartition(args.with_inst_cnt)
#    GenWrapperSheet(args.with_inst_cnt)
