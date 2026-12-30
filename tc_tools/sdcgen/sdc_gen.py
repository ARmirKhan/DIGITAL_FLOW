
import re
import sys

import openpyxl
from openpyxl import load_workbook

excelfile = sys.argv[1]
#sdcfile   = sys.argv[2]

wb = load_workbook(excelfile)

ws0 = wb['clk_define']
ws1 = wb['IO&clock_dev']

clock_list = []
port_list  = []

clock_list = [cell.value for cell in ws0[1]]
port_list  = [cell.value for cell in ws1[1]]

def colnum_find(rowlist,colname):
  for i in range(len(rowlist)):
    if(rowlist[i] == colname):
      colnum = i
      return colnum
      
clk_list   = []
type_list  = []
fre_list   = []
root_lsit  = []
div_list   = []
group      = []
#clock info
clk_list   = [row[colnum_find(clock_list,'Clock_name')].value for row in ws0.iter_rows(min_row=2)]
type_list  = [row[colnum_find(clock_list,'Clock_type')].value for row in ws0.iter_rows(min_row=2)]
fre_list   = [row[colnum_find(clock_list,'Frequency')].value for row in ws0.iter_rows(min_row=2)]
root_list  = [row[colnum_find(clock_list,'root_clock')].value for row in ws0.iter_rows(min_row=2)]
div_list   = [row[colnum_find(clock_list,'divide_value')].value for row in ws0.iter_rows(min_row=2)]
group_list = [row[colnum_find(clock_list,'clock_group')].value for row in ws0.iter_rows(min_row=2)]
dp_list    = [row[colnum_find(clock_list,'define_point_internal')].value for row in ws0.iter_rows(min_row=2)]
 
#io info
io_list    = [row[colnum_find(port_list,'port_name')].value for row in ws1.iter_rows(min_row=2)]
stype_list = [row[colnum_find(port_list,'port_type')].value for row in ws1.iter_rows(min_row=2)]
clkrp_list = [row[colnum_find(port_list,'clock')].value for row in ws1.iter_rows(min_row=2)]
delay_list = [row[colnum_find(port_list,'delay_value')].value for row in ws1.iter_rows(min_row=2)]
dir_list   = [row[colnum_find(port_list,'port_direction')].value for row in ws1.iter_rows(min_row=2)]

#sdc gen
#f1 = open(sdcfile,"w")
f1 = open('Internal.sdc',"w")
p_list = []

f1.write(('%s\n' %("set HIERARCHY ''")))

for i in range(len(fre_list)):
  data0 = 'set ' + str(clk_list[i]) + '_P ' + str(fre_list[i])
  dtmp = str(clk_list[i]) + '_P'
  p_list.append(dtmp)
  f1.write(('%s\n' %(data0)))
  
f1.write(('%s\n' %("")))
f1.write(('%s\n' %("#Create Clocks")))

for i in range(len(type_list)):
  if(type_list[i] == 'normal'):
    data1 = 'create_clock -name "'+str(clk_list[i])+'" [get_ports "'+str(clk_list[i])+'"] -period "${'+str(p_list[i])+'}" -waveform "[expr ${'+str(p_list[i])+'}*0.00] [expr ${'+str(p_list[i])+'}*0.50]"'
    f1.write(('%s\n' %(data1)))
  elif(type_list[i] == 'virtual'):
    data2 = 'create_clock -name "'+str(clk_list[i])+'" -period "${'+str(p_list[i])+'}" -waveform "[expr ${'+str(p_list[i])+'}*0.00] [expr ${'+str(p_list[i])+'}*0.50]"'
    f1.write(('%s\n' %(data2)))
    
f1.write(('%s\n' %("")))
f1.write(('%s\n' %("#Generate Clock")))
for i in range(len(type_list)):
  if(type_list[i] == 'generate'):
    if(dp_list[i] == 'N'):
      datag = 'create_generate_clock -name "'+str(clk_list[i])+'" [get_ports "'+str(clk_list[i])+'"] -source "'+str(root_list[i])+'" -divide_by "'+str(div_list[i])+'"'
      f1.write(('%s\n' %(datag)))
    else:
      datag = 'create_generate_clock -name "'+str(clk_list[i])+'" [get_pins "'+str(dp_list[i])+'"] -source "'+str(root_list[i])+'" -divide_by "'+str(div_list[i])+'"'
      f1.write(('%s\n' %(datag)))

  
#clk group
f1.write(('%s\n' %("")))
f1.write(('%s\n' %("#Clock Groups")))
clock_group_dict = {}
for i,n in enumerate(group_list):
  if n not in clock_group_dict:
    clock_group_dict[n] = []
  clock_group_dict[n].append(clk_list[i])
  
for gn in sorted(clock_group_dict.keys()):
  dtmp = " ".join(clock_group_dict[gn])
  dagroupw = f"set clock_group{gn} {{{dtmp}}}"
  f1.write(('%s\n' %(dagroupw)))
 
f1.write(('%s\n' %("")))
f1.write(('%s' %("set_clock_groups -asynchronous -allow_paths -name clock_group_async")))
for gn in sorted(clock_group_dict.keys()):
  dtmp = " ".join(clock_group_dict[gn])
  dagroupw = f" -group $clock_group{gn} {{{dtmp}}}"
  f1.write(('%s' %(dagroupw)))


f1.write(('%s\n' %("")))
f1.write(('%s\n' %("")))
f1.write(('%s\n' %("#Set Reset")))
for i in range(len(stype_list)):
  if(stype_list[i] == 'rst'):
    datat = 'set_ideal_network -no_propagate [get_ports "${HIERARCHY}'+io_list[i]+'"]'
    f1.write(('%s\n' %(datat)))
    
f1.write(('%s\n' %("")))
f1.write(('%s\n' %("#Set Case")))
for i in range(len(stype_list)):
  if(stype_list[i] == 'static'):
    dst = 'set_case_analysis 0 [get_ports "${HIERARCHY}'+io_list[i]+'"]'
    f1.write(('%s\n' %(dst)))


f1.write(('%s\n' %("")))
f1.write(('%s\n' %("")))
f1.write(('%s\n' %("")))
f1.write(('%s\n' %("source -echo -verbose ./External.sdc")))


f2 = open('External.sdc',"w")
p_list = []


f2.write(('%s\n' %("")))
f2.write(('%s\n' %("#IO Delay")))

def ioscriptw(stype0_list,dir0_list,clkrp0_list,delay0_list,io0_list,iotype,direaction):
  for i in range(len(stype0_list)):
    if(stype0_list[i] == iotype and dir0_list[i] == direaction):
      data3 = 'set_'+str(dir0_list[i])+'put_delay -clock '+str(clkrp0_list[i])+' [expr ${'+str(clkrp0_list[i])+'_P}*'+str(delay0_list[i])+'] [get_ports "${HIERARCHY}'+io_list[i]+'"]'
      f2.write(('%s\n' %(data3)))      
      
f2.write(('%s\n' %("#Async IO")))
ioscriptw(stype_list,dir_list,clkrp_list,delay_list,io_list,'async','in')
ioscriptw(stype_list,dir_list,clkrp_list,delay_list,io_list,'async','out')
f2.write(('%s\n' %("")))
f2.write(('%s\n' %("#Sync IO")))
ioscriptw(stype_list,dir_list,clkrp_list,delay_list,io_list,'normal','in')
ioscriptw(stype_list,dir_list,clkrp_list,delay_list,io_list,'normal','out')
