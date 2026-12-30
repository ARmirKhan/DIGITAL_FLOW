#!/usr/bin/env python3
import re
import sys

import openpyxl
from openpyxl import load_workbook

verilogfile = sys.argv[1]
excelfile   = sys.argv[2]

with open(verilogfile, 'r') as f:
  L = f.readlines()
  L = [i.rstrip().split('\n') for i in L]
  
  
list1 = []
for i in range(len(L)):
  data0 = "".join(L[i])
  if(re.search("wire",data0) != None):
    data0t = data0.replace("wire","")
  else:
    data0t = data0
   
  data_tmp = data0t.replace(" ","")
  data_tmp1= data_tmp.replace("\t","")
  
  if data_tmp1.startswith("output") or data_tmp1.startswith("input"):
    list1.insert(i,data0t)
#print(list1)    
dir_list   = []
width_list = []
sname_list = []
delay_list = []

for i in range(len(list1)):
  data1 = "".join(list1[i])
  t_tmp = re.search("\[",data1)
  if(t_tmp == None):
    data_tmp = data1.split()
    if(data_tmp[0] == 'input'):
      dir_list.insert(i,'in')
    else:
      dir_list.insert(i,'out')
    
    width_list.insert(i,"1")
    sname_list.insert(i,data_tmp[1])
  
  else:
    data_tmp = data1.split()
    data_new0 = re.sub('\[','',data_tmp[1])
    width_1 = re.sub('\:.*','',data_new0)
    width = int(width_1) + 1
    width_list.insert(i,str(width))
    
    if(data_tmp[0] == 'input'):
      dir_list.insert(i,'in')
    else:
      dir_list.insert(i,'out')
    sname_list.insert(i,data_tmp[2])
  delay_list.insert(i,'0.7')
  
#print(delay_list)

wb = openpyxl.load_workbook(excelfile)

ws = wb['IO&clock_dev']

row1_list = ws['1']

def colnum_find(rowlist,colname):
  for i in range(len(rowlist)):
    if(rowlist[i].value == colname):
      colnum = i + 1
      return colnum
      
sname_colnum = colnum_find(row1_list,'port_name')
width_colnum = colnum_find(row1_list,'width')
dir_colnum   = colnum_find(row1_list,'port_direction')
delay_colnum = colnum_find(row1_list,'delay_value')

pnew_list = []
for i in range(len(sname_list)):
  tmp = sname_list[i].replace(",","")
  pnew_list.append(tmp)

#print(sname_colnum)
#print(width_colnum)
#print(dir_colnum)
#print(delay_colnum)
 
for i in range(len(pnew_list)):
  ws.cell(row=i+2,column=sname_colnum).value = pnew_list[i]
  ws.cell(row=i+2,column=width_colnum).value = width_list[i]
  ws.cell(row=i+2,column=dir_colnum).value = dir_list[i]
  ws.cell(row=i+2,column=delay_colnum).value = delay_list[i]
  
wb.save(excelfile)
