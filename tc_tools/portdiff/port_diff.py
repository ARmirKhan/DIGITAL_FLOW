#!/usr/bin/env python3
import re
import sys
import xlrd
import xlwt
import openpyxl
from openpyxl import load_workbook

newrtlfile   = sys.argv[2]
oldrtlfile   = sys.argv[1]
outexcelfile = sys.argv[3]

def port_list(rtlfile):

  with open(rtlfile,'r') as f:
    L = f.readlines()
    L = [i.rstrip().split('\n') for i in L]
   
  #print(L)
  list1 = []
  for i in range(len(L)):
    data0 = "".join(L[i])
    
    if(re.search("wire",data0) != None):
      data0t = data0.replace("wire","")
    else:
      data0t = data0
    data_tmp = data0t.replace(" ","")
    data_tmp1= data_tmp.replace("\t","")
    #print(data_tmp1)
    #print(data0t)
    if data_tmp1.startswith("output") or data_tmp1.startswith("input"):
      list1.insert(i,data0t)
      
  dir_list   = []
  width_list = []
  sname_list = []
  
  for i in range(len(list1)):
    data1 = "".join(list1[i])
    t_tmp = re.search("\[",data1)
    if(t_tmp == None):
      data_tmpe = data1.split()
      if(data_tmpe[0] == 'input'):
        dir_list.insert(i,'in')
      else:
        dir_list.insert(i,'out')
      width_list.insert(i,'1')
      sname_list.insert(i,data_tmpe[1].replace(",",""))
    else:
      data_tmpe = data1.split()
      data_new0 = re.sub('\[','',data_tmpe[1])
      width_1 = re.sub('\:.*','',data_new0)
      width = int(width_1) + 1
      width_list.insert(i,str(width))
      
      if(data_tmpe[0] == 'input'):
        dir_list.insert(i,'in')
      else:
        dir_list.insert(i,'out')
        
      sname_list.insert(i,data_tmpe[2].replace(",",""))
      
  return(sname_list,width_list,dir_list)

r0_list = port_list(oldrtlfile)
p0_list = r0_list[0]
#print(p0_list)
p01_list = r0_list[1]
p02_list = r0_list[2]

r1_list = port_list(newrtlfile)
p1_list = r1_list[0]
#print(p1_list)
p11_list = r1_list[1]
p12_list = r1_list[2]

p0_set = set(p0_list)
p1_set = set(p1_list)

pnew0_list = []
pnew01_list = []
pnew02_list = []
pnew1_list = []
pnew11_list = []
pnew12_list = []

map0 = dict(zip(p0_list,p01_list))
map1 = dict(zip(p1_list,p11_list))

width_diff = [elem for elem in map0 if elem in map1 and map0[elem] != map1[elem]]

value_modify = [f"{map0[elem]}->{map1[elem]}" for elem in width_diff]

for idx, elem in enumerate(p0_list):
  if elem not in p1_list:
    pnew0_list.append(elem)
    pnew01_list.append(p01_list[idx])
    pnew02_list.append(p02_list[idx])
    
for idx, elem in enumerate(p1_list):
  if elem not in p0_list:
    pnew1_list.append(elem)
    pnew11_list.append(p11_list[idx])
    pnew12_list.append(p12_list[idx])
    
pnew1_list.insert(0,"New Version Add")
pnew11_list.insert(0,"Width")
pnew12_list.insert(0,"Direction")

pnew0_list.insert(0,"Old Version Delete")
pnew01_list.insert(0,"Width")
pnew02_list.insert(0,"Direction")

width_diff.insert(0,"Width Changed Port")
value_modify.insert(0,"Changed Of Value")

wb3 = xlwt.Workbook(outexcelfile)
ws3 = wb3.add_sheet('dif')

for i in range(len(pnew0_list)):
  ws3.write(i,0,pnew0_list[i].replace(",",""))
  ws3.write(i,1,pnew01_list[i])
  ws3.write(i,2,pnew02_list[i])

for i in range(len(pnew1_list)):
  ws3.write(i,4,pnew1_list[i].replace(",",""))
  ws3.write(i,5,pnew11_list[i])
  ws3.write(i,6,pnew12_list[i])
 
for i in range(len(width_diff)):
  ws3.write(i,9,width_diff[i])
  ws3.write(i,10,value_modify[i])

wb3.save(outexcelfile)


