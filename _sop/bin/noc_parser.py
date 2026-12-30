#!/tools/gnu/python/3.5.0/5x/bin/python3

import logging
import argparse
import configparser
import re

AP = argparse.ArgumentParser(add_help=False)
AP.add_argument("-rnoc_cfg", dest="rnoc_cfg", help="config file to process")

class StreamIF:
    def __init__(self, bus_width, ec_width):
        self.bus_width = bus_width
        self.ec_width = ec_width
        self.master_signals = ['vld', 'sop', 'eop',
                               'err', 'data', 'ec']
        self.master_ctrl_signals = ['vld', 'sop', 'eop', 'err']
        self.master_common_signals = ['data', 'ec']
        self.slave_signals  = ['rdy']
        
    def MasterSigNames(self, prefix):
        a = list()
        for sig in self.master_signals:
            a.append("{}_{}".format(prefix, sig))
        return a

    def SlaveSigNames(self, prefix):
        a = list()
        for sig in self.slave_signals:
            a.append("{}_{}".format(prefix, sig))
        return a
        
    def MasterCtrlSigDeclarations(self, sig_type, prefix, mda=None):
        a = list()
        if mda is not None:
            mda_width = "[{}:0]".format(mda-1)
        else:
            mda_width = ""

        for i in self.master_ctrl_signals:
            a.append('{} {} {}_{}'.format(sig_type, mda_width, prefix, i))
        return a


    def MasterCommonSigDeclarations(self, sig_type, prefix, mda=None):
        a = list()
        if mda is not None:
            mda_width = "[{}:0]".format(mda-1)
        else:
            mda_width = ""

        a.append('{} {} [{}:0] {}_data'.format(sig_type, mda_width, self.bus_width-1, prefix))
        a.append('{} {} [{}:0] {}_ec'.format(sig_type, mda_width, self.ec_width-1, prefix))

        return a


    def MasterSigDeclarations(self, sig_type, prefix, mda=None):
        a = self.MasterCtrlSigDeclarations(sig_type, prefix, mda)
        a += self.MasterCommonSigDeclarations(sig_type, prefix, mda)
        return a

    def SlaveSigDeclarations(self, sig_type, prefix, mda=None):
        a = list()
        if mda is not None:
            mda_width = '[{}:0]'.format(mda-1)
        else:
            mda_width = ''

        width = ''
        for i in self.slave_signals:
            a.append('{} {} {} {}_{}'.format(sig_type, mda_width, width,
                                             prefix, i))
        return a

            



class RangeItem:
    def __init__(self, range_str):
        range_mo  = re.match(r'([0-9]+) *- *([0-9]+)$', range_str)
        single_mo = re.match(r'([0-9]+)$', range_str)
            
        if range_mo:
            self.Min = int(range_mo.group(1))
            self.Max = int(range_mo.group(2))
        elif single_mo:
            self.Min = int(single_mo.group(1))
            self.Max = int(single_mo.group(1))
        else:
            raise Exception

    def __str__(self):
        return "'{{{}, {}}}".format(self.Min, self.Max)

    def __eq__(self, x):
        if self.Min == x.Min and self.Max == x.Max:
            return True
        else:
            return False

    def __hash__(self):
         return hash((self.Min, self.Max))
                

        
class Ranges:
    def __init__(self, range_list_str = None):
        self.logger = logging.getLogger("TargetRange")
        self.ranges = list()
        if range_list_str is not None:
            for r in re.split(r', *', range_list_str):
                try:
                    self.ranges.append(RangeItem(r))
                except Exception:
                    self.logger.error("Bad range format '{}'".format(r))
                    raise Exception

        self.cnt = len(self.ranges)


    def __str__(self):
        return "'{{ {} }}".format(', '.join(['{}'.format(r) for r in self.ranges]))

    def __add__(self, x):
        if type(x) == type(self):
            self.ranges += x.ranges
            self.cnt = len(self.ranges)
            return self            
        else:
            self.logger.error("Ranges can't add with other types")
            raise Exception
        
    def GetRangesStr(self, cnt=None):
        if cnt is None:
            cnt = self.cnt
            
        if self.cnt > cnt:
            self.logger.error("can't truncate range {} to {} items".format(self, cnt))
            raise Exception
        elif self.cnt < cnt:
            padding_ranges = [self.ranges[-1]] * (cnt - self.cnt)
        else:
            padding_ranges = list()

        return "'{{ {} }}".format(', '.join(["{}".format(r) for r in self.ranges+padding_ranges]))

        


class RNOCTarget:
    def __init__(self, name, credit, ranges, interface='streamif'):
        self.logger    = logging.getLogger(name)
        self.name      = name
        self.interface = interface
        self.credit    = credit
        try:
            self.ranges = Ranges(ranges)
        except Exception:
            self.logger.error("Bad range in target {}".format(self.name))
            raise Exception

    def __str__(self):
        s = "{0.name}".format(self)
        return s;

    def __eq__(self, x):
        if self.name == x.name and self.credit == x.credit:
            return True
        else:
            return False

    def __hash__(self):
        return hash((self.name, self.credit))
        
    def AllTargets(self):
        return [self]
    
    def GetRangesStr(self, cnt):
        return self.ranges.GetRangesStr(cnt)

    def Elaborate(self, noc, upstream):
        self.upstream = upstream

    def GenRTLStr(self):
        s = 'rnocif #(.CREDIT_CNT ({}))\n'.format(self.credit)
        s += '("s/^req/{}_{}/",\n'.format(self.upstream, self)
        s += '.req_data ({}_xx_data),\n'.format(self.upstream)
        s += '.req_ec ({}_xx_ec),\n'.format(self.upstream)
        s += ' "s/^rsp/{}_{}/",\n'.format(self, self.upstream)
        s += '.rsp_rdy ({}_{}_rdy),\n'.format(self.upstream, self)
        s += '.credit_feedback ({}_rnocarb_credit_feedback)'.format(self)
        


        if self.interface == 'csr':
            s += ');\n'
            s += '\n'
            s += 'tgtif_csr\n'
            s += '("s/csr/{}_csr/",\n'.format(self)
            s += '.par_invert ({0}_par_invert),\n'.format(self)
            s += '.csr_vld (), .csr_vld_pulse ());\n'
        elif self.interface == 'apb':
            s += ');\n'
            s += '\n'
            s += 'tgtif_apb\n'
            s += '("s/apb/{}_apb/",\n'.format(self)
            s += '.par_invert ({0}_par_invert)\n'.format(self)
            s += ');\n'
        else:
            s += ',\n'
            s += '"s/target/{}/" );\n'.format(self)

        return s


    def GenRTLFile(self, dry_run=False):
        s = self.GenRTLStr()
        filename = 'rnoc_{}.mhdl'.format(self.name)
        self.logger.info("generate target {}".format(filename))
        if dry_run:
            print(s)
        else:
            with open(filename, 'w') as f:
                f.write(s)
                
            
class RNOCInitiator:
    def __init__(self, name, sid):
        self.logger = logging.getLogger(name)
        self.name   = name
        self.ranges = Ranges(sid)
        if sid is None:
            self.logger.error("must specify ID for initiator")
            raise Exception
            
    def __eq__(self, x):
        if self.name == x.name and self.sid == x.sid:
            return True
        else:
            return False

    def __hash__(self):
        return hash((self.name))

    def __str__(self):
        return self.name

    
class NOCDispatcher:
    def __init__(self, name, upstream, targets,
                 bus_width, ec_width,
                 target_id, target_id_w,
                 input_if_type = 0, output_if_type = 0, # 0 for StreamIF, 1 for BufferIF
                 input_master_prefix  = '{upstream}_{name}',
                 input_common_prefix = '{upstream}_xx',
                 input_slave_prefix   = '{name}_{upstream}',
                 output_master_prefix = '{name}_{target}',
                 output_common_prefix = '{name}_xx',
                 output_slave_prefix  = '{target}_{name}'):
        self.logger      = logging.getLogger(name)
        self.name        = name
        self.upstream    = upstream
        self.targets  = targets
        self.target_id   = target_id
        self.target_id_w = target_id_w
        self.bus_width   = bus_width
        self.ec_width   = ec_width
        self.streamif    = StreamIF(bus_width, ec_width)
        self.input_if_type  = input_if_type
        self.output_if_type = output_if_type
        self.input_master_prefix  = input_master_prefix 
        self.input_common_prefix  = input_common_prefix
        self.input_slave_prefix   = input_slave_prefix 
        self.output_master_prefix = output_master_prefix 
        self.output_common_prefix = output_common_prefix 
        self.output_slave_prefix  = output_slave_prefix 


    def __str__(self):
        return self.name
    
    def AllTargets(self):
        all_targets = list()
        for t in self.targets:
            all_targets += t.AllTargets()

        return all_targets

    def GenRTLStr(self):
        s = 'module rnoc_{}\n'.format(self.name)
        s += '(input clk, input rst_n,\n'

        prefix = self.input_master_prefix.format(upstream=self.upstream, name=self.name)
        s += ',\n'.join(self.streamif.MasterCtrlSigDeclarations('input', prefix))
        s += ',\n'
        prefix = self.input_common_prefix.format(upstream=self.upstream)
        s += ',\n'.join(self.streamif.MasterCommonSigDeclarations('input', prefix))
        if self.input_if_type == 0:
            s += ',\n'
            prefix = self.input_slave_prefix.format(upstream=self.upstream, name=self.name)
            s += ',\n'.join(self.streamif.SlaveSigDeclarations('output logic', prefix))
        s += ',\n'
        s += '\n'

        for target in self.targets:
            prefix = self.output_master_prefix.format(name=self.name, target=target)
            s += ',\n'.join(self.streamif.MasterCtrlSigDeclarations('output logic', prefix))
            if self.output_if_type == 0:
                prefix = self.output_slave_prefix.format(name=self.name, target=target)
                s += ',\n'
                s += ',\n'.join(self.streamif.SlaveSigDeclarations('input', prefix))
            s += ',\n'
            s += '\n'

        prefix = self.output_common_prefix.format(name=self.name)
        s += ',\n'.join(self.streamif.MasterCommonSigDeclarations('output logic', prefix))
        s += '\n'
        s += ');\n'

        target_group_cnt = 0
        target_range_cnt = list()
        target_range     = list()
        max_target_range_cnt = 0 
        for t in self.targets:
            target_group_cnt += 1
            ranges = t.ranges
            if max_target_range_cnt < ranges.cnt:
                max_target_range_cnt = ranges.cnt
            target_range_cnt.append(ranges.cnt)
            target_range.append(ranges)

        s += 'noc_dispatcher\n'
        s += '#(.BUS_WIDTH ({}), .EC_WIDTH ({}),\n'.format(self.bus_width, self.ec_width)
        s += '  .INPUT_IF_TYPE ({}), .OUTPUT_IF_TYPE ({}),\n'.format(self.input_if_type, self.output_if_type)
        s += '  .TARGET_ID ({}), .TARGET_ID_W ({}),\n'.format(self.target_id, self.target_id_w)
        s += '  .TARGET_GROUP_CNT ({}),\n'.format(target_group_cnt)
        s += "  .TARGET_RANGE_CNT ('{{ {} }}),\n".format(', '.join(['{}'.format(c) for c in target_range_cnt]))
        s += "  .TARGET_RANGE ('{{\n    {}\n}})\n".format(',\n    '.join(['{}'.format(r.GetRangesStr(max_target_range_cnt)) for r in target_range]))
        s += ')\n'
        s += 'x_noc_dispatcher\n'
        s += '(.clk (clk), .rst_n (rst_n),\n'

        prefix = self.input_master_prefix.format(upstream=self.upstream, name=self.name)
        s += ',\n'.join(['.req_{0} ({1}_{0})'.format(sig, prefix) for sig in self.streamif.master_ctrl_signals])
        s += ',\n'
        prefix = self.input_common_prefix.format(upstream=self.upstream)
        s += ',\n'.join(['.req_{0} ({1}_{0})'.format(sig, prefix) for sig in self.streamif.master_common_signals])
        s += ',\n'
        if self.input_if_type == 0:
            prefix = self.input_slave_prefix.format(upstream=self.upstream, name=self.name)
            s += ',\n'.join(['.req_{0} ({1}_{0})'.format(sig, prefix) for sig in self.streamif.slave_signals])
        else:
            s += ',\n'.join(['.req_{0} ()'.format(sig) for sig in self.streamif.slave_signals])

        s += ',\n'
        s += '\n'

        for sig in self.streamif.master_ctrl_signals:
            s += '.target_{} ({{ {} }}),\n'.format(sig,
                                                   ', '.join([(self.output_master_prefix + '_{sig}').format(name=self.name, target=target, sig=sig) for target in self.targets]))

        s += '\n'

        if self.output_if_type == 0: # StreamIF, need rdy
            s += '.target_rdy ({{ {} }}),\n'.format(', '.join([(self.output_slave_prefix + '_rdy').format(name=self.name, target=target) for target in self.targets]))
        else:
            s += ".target_rdy ({{ {} {{1'b0}} }}),\n".format(target_group_cnt)

        s += '\n'
        prefix = self.output_common_prefix.format(name=self.name)
        s += '.target_data ({}_data),\n'.format(prefix)
        s += '.target_ec ({}_ec)\n'.format(prefix)
        s += ');\n'

        s += 'endmodule'

        return s




    def GenRTLFile(self, dry_run=False):
        s = self.GenRTLStr()
        filename = 'rnoc_{}.v'.format(self.name)
        self.logger.info('generate dispatcher {}'.format(filename))
        if dry_run:
            print(s)
        else:
            with open(filename, 'w') as f:
                f.write(s)
                

class NOCAggregator:
    def __init__(self, name, initiators, targets, downstream,
                 bus_width, ec_width,
                 target_id, target_id_w,
                 priority, priority_w,
                 output_if_type = 0, # 0 for StreamIF, 1 for BufferIF
                 fixed_pkt_size_en = 0, fixed_pkt_size = 1,
                 credit_chk_mode = 0,
                 range_decoder_en = 0, 
                 input_master_prefix  = '{initiator}_{name}',
                 input_slave_prefix   = '{name}_{initiator}',
                 output_master_prefix = '{name}_{downstream}',
                 output_slave_prefix  = '{downstream}_{name}',
                 credit_fb_prefix     = '{target}_{name}'):
        self.logger          = logging.getLogger(name)
        self.name            = name
        self.targets         = targets
        self.initiators      = initiators
        self.downstream      = downstream
        self.bus_width       = bus_width
        self.ec_width       = ec_width
        self.target_id       = target_id
        self.target_id_w     = target_id_w
        self.priority        = priority
        self.priority_w      = priority_w
        self.output_if_type  = output_if_type
        self.fixed_pkt_size_en = fixed_pkt_size_en
        self.fixed_pkt_size    = fixed_pkt_size
        self.credit_chk_mode   = credit_chk_mode
        self.range_decoder_en  = range_decoder_en
        self.streamif          = StreamIF(bus_width, ec_width)
        self.input_master_prefix  = input_master_prefix 
        self.input_slave_prefix   = input_slave_prefix 
        self.output_master_prefix = output_master_prefix 
        self.output_slave_prefix  = output_slave_prefix 
        self.credit_fb_prefix     = credit_fb_prefix

        self.all_recursive_targets = list()
        self.max_target_range_cnt  = 0

        if self.credit_chk_mode != 0:
            for t in self.targets:
                ts = t.AllTargets()
                self.all_recursive_targets += ts

            self.max_target_range_cnt = max([t.ranges.cnt \
                                             for t in self.all_recursive_targets])
            self.target_cnt = len(self.all_recursive_targets)
        else:
            self.target_cnt = len(self.targets)

            

    def __str__(self):
        return self.name

    def GenRTLStr(self):
        s = 'module rnoc_{}\n'.format(self.name)
        s += '(input clk, input rst_n,\n'

        for initiator in self.initiators:
            prefix = self.input_master_prefix.format(initiator=initiator, name=self.name)
            s += ',\n'.join(self.streamif.MasterSigDeclarations('input', prefix))
            s += ',\n'
            prefix = self.input_slave_prefix.format(initiator=initiator, name=self.name)
            s += ',\n'.join(self.streamif.SlaveSigDeclarations('output logic', prefix))
            s += ',\n'
            s += '\n'

        prefix = self.output_master_prefix.format(name=self.name, downstream=self.downstream)
        s += ',\n'.join(self.streamif.MasterSigDeclarations('output logic', prefix))
        s += ',\n'
        prefix = self.output_slave_prefix.format(name=self.name, downstream=self.downstream)
        s += ',\n'.join(self.streamif.SlaveSigDeclarations('input', prefix))

        if self.credit_chk_mode != 0:
            s += ',\n'
            s += '\n'
            s += ',\n'.join([('input ' + self.credit_fb_prefix + '_credit_feedback').format(target=target, name=self.name) \
                             for target in self.all_recursive_targets])
        s += ');\n'

        s += 'noc_aggregator\n'
        s += '#(.BUS_WIDTH ({}), .EC_WIDTH ({}),\n'.format(self.bus_width, self.ec_width)
        s += '  .OUTPUT_IF_TYPE ({}),\n'.format(self.output_if_type)
        s += '  .INITIATOR_CNT ({}),\n'.format(len(self.initiators))
        s += '  .TARGET_CNT ({}),\n'.format(self.target_cnt)
        s += '  .TARGET_ID ({}), .TARGET_ID_W ({}),\n'.format(self.target_id, self.target_id_w)
        s += '  .PRIORITY ({}), .PRIORITY_W ({}),\n'.format(self.priority, self.priority_w)
        s += '  .FIXED_PKT_SIZE_EN ({}), .FIXED_PKT_SIZE ({}),\n'.format(self.fixed_pkt_size_en, self.fixed_pkt_size)

        s += '  .RANGE_DECODER_EN ({}),\n'.format(self.range_decoder_en)
        if self.range_decoder_en:
            s += '  .TARGET_RANGE_CNT ( \'{{ {} }} ),\n'.format(', '.join(["{}".format(t.ranges.cnt) \
                                                                           for t in self.all_recursive_targets]))
            s += '  .TARGET_RANGE (\'{{\n    {} }}),\n'.format(',\n    '.join([t.GetRangesStr(self.max_target_range_cnt) \
                                                                               for t in self.all_recursive_targets]))

        s += '  .CREDIT_CHK_MODE ({}),\n'.format(self.credit_chk_mode)
        if self.credit_chk_mode:
            s += '  .TARGET_CREDIT (\'{{ {} }}),\n'.format(', '.join(["{}".format(t.credit) for t in self.all_recursive_targets]))

        s += '  .CONFIGURABLE_CREDIT (0) )\n'
        s += 'x_noc_aggregator\n'
        s += '(.clk (clk), .rst_n (rst_n),\n'
        s += '.credit_enable (), .credit_config_value (),\n'

        if self.credit_chk_mode:
            s += '.credit_feedback ({{\n  {} }}),\n'.format(',\n  '.join([(self.credit_fb_prefix + '_credit_feedback').format(target=target) \
                                                                          for target in self.all_recursive_targets]))
        else:
            s += ".credit_feedback (1'b0),\n"
        s += '\n'
      
        for sig in self.streamif.master_signals:
            s += '.req_{} ({{ {} }}),\n'.format(sig,
                                                ', '.join([(self.input_master_prefix + '_{sig}').format(initiator=i, name=self.name, sig=sig) for i in self.initiators]))
        for sig in self.streamif.slave_signals:
            s += '.req_{} ({{ {} }}),\n'.format(sig,
                                                ', '.join([(self.input_slave_prefix + '_{sig}').format(initiator=i, name=self.name, sig=sig) for i in self.initiators]))

        s += '\n'
        prefix = self.output_master_prefix.format(name=self.name, downstream=self.downstream)
        s += ',\n'.join(['.agg_{0} ({1}_{0})'.format(sig, prefix) for sig in self.streamif.master_signals])
        s += ',\n'
        prefix = self.output_slave_prefix.format(name=self.name, downstream=self.downstream)
        s += ',\n'.join(['.agg_{0} ({1}_{0})'.format(sig, prefix) for sig in self.streamif.slave_signals])
        s += ');\n'

        s += 'endmodule\n'

        return s


    def GenRTLFile(self, dry_run=False):
        s = self.GenRTLStr()
        filename = 'rnoc_{}.v'.format(self.name)
        self.logger.info("generate aggreagor {}".format(filename))
        if dry_run:
            print(s)
        else:
            with open(filename, 'w') as f:
                f.write(s)
class RNOCArbiter:
    def __init__(self,noc):
        self.name = 'rnocarb'
        self.logger = logging.getLogger(self.name)
        self.noc    = noc
        self.dummy_target = noc.dummy_target
        self.direct_targets = noc.direct_targets
        self.req_aggregator = NOCAggregator(name='topreqagg',
                                            initiators=noc.initiators,
                                            targets=noc.direct_targets,
                                            downstream='topreqdisp',
                                            bus_width=noc.bus_width,
                                            ec_width=noc.ec_width,
                                            target_id=noc.req_target_id,
                                            target_id_w=noc.req_target_id_w,
                                            priority=noc.priority,
                                            priority_w=noc.priority_w,
                                            output_if_type=1,
                                            fixed_pkt_size_en=1, fixed_pkt_size=1,
                                            credit_chk_mode=2,
                                            range_decoder_en=1,
                                            input_master_prefix='{initiator}_rnoc',
                                            input_slave_prefix='rnoc_{initiator}',
                                            output_master_prefix='topreqagg_topreqdisp',
                                            output_slave_prefix='topreqdisp_topreqagg',
                                            credit_fb_prefix='{target}_rnocarb')

        self.req_dispatcher = NOCDispatcher(name='topreqdisp',
                                            upstream='topreqagg',
                                            targets=noc.direct_targets,
                                            bus_width=noc.bus_width,
                                            ec_width=noc.ec_width,
                                            target_id=noc.req_target_id,
                                            target_id_w=noc.req_target_id_w,
                                            input_if_type=0, output_if_type=1,
                                            input_master_prefix='topreqagg_topreqdisp',
                                            input_common_prefix='topreqagg_topreqdisp',
                                            input_slave_prefix='topreqdisp_topreqagg',
                                            output_master_prefix='rnocarb_{target}',
                                            output_common_prefix='rnocarb_xx',
                                            output_slave_prefix='{target}_rnocarb')

        if noc.dummy_initiator is None:
            initiators = noc.initiators
        else:
            initiators = noc.initiators + [noc.dummy_initiator]
        self.rsp_dispatcher = NOCDispatcher(name='toprspdisp',
                                            upstream='toprspagg',
                                            targets=initiators,
                                            bus_width=noc.bus_width,
                                            ec_width=noc.ec_width,
                                            target_id=noc.rsp_target_id,
                                            target_id_w=noc.rsp_target_id_w,
                                            input_if_type=0, output_if_type=0,
                                            input_master_prefix='toprspagg_toprspdisp',
                                            input_common_prefix='toprspagg_toprspdisp',
                                            input_slave_prefix='toprspdisp_toprspagg',
                                            output_master_prefix='rnoc_{target}',
                                            output_common_prefix='rnoc_xx',
                                            output_slave_prefix='{target}_rnoc')

        self.rsp_aggregator = NOCAggregator(name='toprspagg',
                                            initiators=noc.direct_targets,
                                            targets=[self.rsp_dispatcher],
                                            downstream='toprspagg',
                                            bus_width=noc.bus_width,
                                            ec_width=noc.ec_width,
                                            target_id=noc.rsp_target_id,
                                            target_id_w=noc.rsp_target_id_w,
                                            priority=noc.priority,
                                            priority_w=noc.priority_w,
                                            output_if_type=0,
                                            credit_chk_mode=0,
                                            range_decoder_en=0,
                                            input_master_prefix='{initiator}_rnocarb',
                                            input_slave_prefix='rnocarb_{initiator}',
                                            output_master_prefix='toprspagg_toprspdisp',
                                            output_slave_prefix='toprspdisp_toprspagg')
        

        
    def __str__(self):
        return self.name
    def GenRTLStr(self):
        s  = ''
        s += 'output rnocarb_xx_data, rnocarb_xx_ec, rnoc_xx_data, rnoc_xx_ec;\n'
        s += 'rnoc_topreqagg;\n'
        s += 'rnoc_topreqdisp;\n'
        s += 'rnoc_toprspagg;\n'
        s += 'rnoc_toprspdisp;\n'
        s += 'rnoc_dummy_target #(.CREDIT_CNT ({}), .INITIATOR_CNT ({}));\n'.format(self.dummy_target.credit,
                                                                                    len(self.noc.initiators))
        s += 'rnoc_dummy_initiator;'

        return s

    def GenRTLFile(self, dry_run=False):
        s = self.GenRTLStr()

        filename = 'rnoc_arbiter.mhdl'
        self.logger.info('generate {}'.format(filename))
        if dry_run:
            print(s)
        else:
            with open(filename, 'w') as f:
                f.write(s)

        for m in [self.req_aggregator, self.req_dispatcher,
                  self.rsp_aggregator, self.rsp_dispatcher]:
            m.GenRTLFile(dry_run)

        for t in self.direct_targets:
            if t is not self.dummy_target:
                t.GenRTLFile(dry_run)

class RNOCPargw:
    def __init__(self, name, targets_str):
        self.logger = logging.getLogger(name)
        self.name = name
        self.targets_str = targets_str
        self.targets = list()

    def __str__(self):
        return self.name

    def __eq__(self, x):
        if self.name == x.name and self.targets_str == x.targets_str:
            return True
        else:
            return False

    def __hash__(self):
        return hash((self.name, self.targets_str))

    def __getattr__(self, name):
        if name == 'ranges':
            ranges = Ranges(None)
            for c in self.targets:
                ranges += c.ranges
            return ranges
        else:
            self.logger.error("unable to get attribute '{}'".format(name))
            raise AttributeError


    def AllTargets(self):
        all_targets = list()
        for t in self.targets:
            all_targets += t.AllTargets()

        return all_targets
    
    def Elaborate(self, noc, upstream):
        for t in re.split(r', *',self.targets_str):
            if t in noc:
                self.targets.append(noc[t])
                noc[t].Elaborate(noc, self)
            else:
                self.logger.error("No such target/pargw '{}' in pargw {}".format(t,
                                                                                 self.name))
                raise Exception

        self.req_dispatcher = NOCDispatcher(name='{}disp'.format(self.name),
                                            upstream=upstream, targets=self.targets,
                                            bus_width=noc.bus_width,
                                            ec_width=noc.ec_width,
                                            target_id=noc.req_target_id,
                                            target_id_w=noc.req_target_id_w,
                                            input_if_type=1, output_if_type=1,
                                            input_master_prefix='{}_{}'.format(upstream, self.name),
                                            input_common_prefix='{}_xx'.format(upstream),
                                            input_slave_prefix='{}_{}'.format(self.name, upstream),
                                            output_master_prefix=self.name + '_{target}',
                                            output_common_prefix=self.name + '_xx',
                                            output_slave_prefix='{target}_' + self.name)

        self.rsp_aggregator = NOCAggregator(name='{}agg'.format(self.name),
                                            initiators=self.targets,
                                            targets=[upstream], downstream=upstream, 
                                            bus_width=noc.bus_width,
                                            ec_width=noc.ec_width,
                                            target_id=noc.rsp_target_id,
                                            target_id_w=noc.rsp_target_id_w,
                                            priority=noc.priority,
                                            priority_w=noc.priority_w,
                                            output_if_type=0,
                                            fixed_pkt_size_en=1, fixed_pkt_size=1,
                                            credit_chk_mode=0,
                                            range_decoder_en=0,
                                            input_master_prefix='{initiator}_' + self.name,
                                            input_slave_prefix=self.name + '_{initiator}',
                                            output_master_prefix='{}_{}'.format(self.name, upstream),
                                            output_slave_prefix='{}_{}'.format(upstream, self.name))




    def GenRTLStr(self):
        s = 'rnoc_{}disp;\n'.format(self.name)
        s += 'rnoc_{}agg;\n'.format(self.name)
        return s


    def GenRTLFile(self, dry_run=False):
        s = self.GenRTLStr()
        filename = 'rnoc_{}.mhdl'.format(self.name)
        self.logger.info('generate {}'.format(filename))
        if dry_run:
            print(s)
        else:
            with open(filename, 'w') as f:
                f.write(s)

        self.req_dispatcher.GenRTLFile(dry_run)
        self.rsp_aggregator.GenRTLFile(dry_run)

        for t in self.targets:
            t.GenRTLFile(dry_run)


class RNOC:
    def __init__(self, cfg):
        self.logger = logging.getLogger("rnoc")
        self.targets    = list()
        self.pargws     = list()
        self.initiators = list()
        self.dummy_initiator = None
        self.direct_targets = list()
        self.ParseCfg(cfg)



    def __contains__(self, x):
        if type(x) == RNOCTarget:
            if x in self.all_targets:
                return True
            else:
                return False
        elif type(x) == RNOCPargw:
            if x in self.all_pargws:
                return True
            else:
                return False
        elif type(x) == str:
            for t in self.targets + self.pargws:
                if t.name == x:
                    return True
            else:
                return False

    def __getitem__(self, key):
        for t in self.targets + self.pargws:
            if t.name == key:
                return t
        else:
            self.logger.error("can't get non-existing target/pargw in {}: {}".format(self, key))
            raise Exception
                    

    def ParseCfg(self, cfg_file):
        cfg = configparser.ConfigParser()
        cfg.read(cfg_file)
        
        direct_targets_str = ''
        for s in cfg.sections():
            if s == 'rnoc':
                self.bus_width = cfg[s].getint('bus_width', fallback=32)
                self.ec_width = cfg[s].getint('ec_width', fallback=1)
                self.streamif  = StreamIF(self.bus_width, self.ec_width)

                self.req_target_id   = cfg[s].getint('req_target_id', fallback=4)
                self.req_target_id_w = cfg[s].getint('req_target_id_w', fallback=8)
                self.rsp_target_id   = cfg[s].getint('rsp_target_id', fallback=21)
                self.rsp_target_id_w = cfg[s].getint('rsp_target_id_w', fallback=3)
                self.priority        = cfg[s].getint('priority', fallback=12)
                self.priority_w      = cfg[s].getint('priority_w', fallback=1)

                dummy_initiator_range_str = cfg[s].get('dummy_initiator_range', fallback=None)
                if dummy_initiator_range_str is not None:
                    self.dummy_initiator = RNOCInitiator('dummy_initiator', dummy_initiator_range_str)
                
                direct_targets_str = cfg[s].get('direct_targets', fallback=None)
                dummy_credit  = cfg[s].getint('dummy_target_credit', fallback=1)
                dummy_tid_str = cfg[s].get('dummy_target_range', fallback='')
                self.dummy_target = RNOCTarget('regdummy', dummy_credit, dummy_tid_str)
                self.targets.append( self.dummy_target )
                self.direct_targets.append(self.dummy_target)
            else:
                s_type = cfg[s].get('type', fallback='target')
                if  s_type == 'target':
                    credit    = cfg[s].getint('credit', fallback=1)
                    tid_str   = cfg[s].get('range', fallback='')
                    interface = cfg[s].get('interface', fallback='StreamIF')
                    self.targets.append( RNOCTarget(s, credit, tid_str, interface) )
                elif s_type == 'pargw':
                    content = cfg[s].get('content')
                    self.pargws.append( RNOCPargw(s, content) )
                elif s_type == 'initiator':
                    sid = cfg[s].get('id', fallback=None)
                    self.initiators.append(RNOCInitiator(s, sid))
                else:
                    self.logger.error("unknonw type {} on {}".format(s_type, s))
                    raise Exception
                    

        if direct_targets_str is None:
            self.logger.error('direct_targets must be specified')
            raise Exception
        else:
            for t in re.split(r', *', direct_targets_str):
                if t in self:
                    self.direct_targets.append(self[t])
                else:
                    self.logger.error("Bad target '{}' in direct target list".format(t))
                    raise Exception

        # if self.dummy_initiator is None:
        #     if len(self.initiators) != 8:
        #         self.logger.error('initiator count ({}) != 8'.format(len(self.initiators)))
        #         raise Exception
        # else:
        #     if len(self.initiators) + self.dummy_initiator.ranges.cnt != 8:
        #         self.logger.error("initiator count ({}) + dummy initiator ranges ({}) != 8.".format(len(self.initiators),
        #                                                                                             self.dummy_initiator.ranges.cnt))
        #         raise Exception
            

        for t in self.direct_targets:
            t.Elaborate(self, "rnocarb")
        self.rnoc_arbiter = RNOCArbiter(self)



    def GenRTLFile(self, dry_run=False):
        self.rnoc_arbiter.GenRTLFile(dry_run)
        


if __name__ == '__main__':
    import teelog

    ap = argparse.ArgumentParser(add_help=True, parents=[AP, teelog.AP])
    args = ap.parse_args()

    teelog.Setup(args)
    rnoc = RNOC(args.rnoc_cfg)
    rnoc.GenRTLFile()
            
        
        
    
                

