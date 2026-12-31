import os
import math
import csv
#import xlsxwriter
import shutil
import fcntl
import subprocess
def get_ppa_tsmc(dir_name):
    tcyclea=0
    tcycleb=0                
    geomx,geomy=0,0
    area=0
    tcq=0                
    icc_c_rd1=0
    icc_c_wr1=0
    icc_p_rd1=0
    icc_p_wr1=0
    icc_standby_c_chipdisable=0	
    icc_standby_p_chipdisable=0	
    icc_standby_c_chipenable=0	
    icc_standby_p_chipenable=0	
    icc_standby_c_qnap=0
    icc_standby_p_qnap=0	
    icc_standby_c_retention=0	
    icc_standby_p_retention=0
    tckh=0
    tckl=0
    os.chdir('/eda/backend/naqu/memory/tsmc/%s/DATASHEET'%dir_name)    
    for filename in os.listdir('/eda/backend/naqu/memory/tsmc/%s/DATASHEET'%dir_name):
        if (filename.find('ssgnp_0p675v_0c_cworst_ccworst_t.ds')>=0):
            with open (filename,'r') as current_file:
                for line in current_file:
                    if line.startswith('tcyc '):
                        spliter=line.replace('tcyc','').strip(' \n').split('(')
                        spliter[0]=spliter[0].strip()
                        #print(spliter)                        
                        tcyclea=float(spliter[0].strip())
                    if line.startswith('tcd '):
                        spliter=line.replace('tcd','').strip(' \n').split('(')
                        spliter[0]=spliter[0].strip()
                        #print(spliter)                        
                        tcq=float(spliter[0].strip())
                    if line.startswith('Width'):
                        spliter=line.replace('Width','').strip(' \n').split('(')
                        spliter[0]=spliter[0].strip()
                        geomx=float(spliter[0].strip())
                    if line.startswith('Height'):
                        spliter=line.replace('Height','').strip(' \n').split('(')
                        spliter[0]=spliter[0].strip()
                        geomy=float(spliter[0].strip())
                    if line.startswith('Area'):
                        spliter=line.replace('Area','').strip(' \n').split('(')
                        spliter[0]=spliter[0].strip()
                        area=float(spliter[0].strip())
                    if line.startswith('tckh '):
                        spliter=line.replace('tckh','').strip(' \n').split('(')
                        spliter[0]=spliter[0].strip()
                        #print(spliter)                        
                        tckh=float(spliter[0].strip())
                    if line.startswith('tckl '):
                        spliter=line.replace('tckl','').strip(' \n').split('(')
                        spliter[0]=spliter[0].strip()
                        #print(spliter)                        
                        tckl=float(spliter[0].strip())
    return tcyclea,tcycleb,geomx,geomy,area,tcq,icc_c_rd1,icc_c_wr1,icc_p_rd1,icc_p_wr1,icc_standby_c_chipdisable,icc_standby_p_chipdisable,icc_standby_c_chipenable,icc_standby_p_chipenable,icc_standby_c_qnap,icc_standby_p_qnap,icc_standby_c_retention,icc_standby_p_retention,tckh,tckl                         


def get_ppa_arm(dir_name,dir_path):
    tcyclea=0
    tcycleb=0                
    geomx,geomy=0,0
    area=0
    tcq=0                
    icc_c_rd1=0
    icc_c_wr1=0
    icc_p_rd1=0
    icc_p_wr1=0
    icc_standby_c_chipdisable=0	
    icc_standby_p_chipdisable=0	
    icc_standby_c_chipenable=0	
    icc_standby_p_chipenable=0	
    icc_standby_c_qnap=0
    icc_standby_p_qnap=0	
    icc_standby_c_retention=0	
    icc_standby_p_retention=0
    tckh=0
    tckl=0    
    os.chdir('%s'%dir_path)
    for filename in os.listdir('%s'%dir_path):
        if (filename.find('%s_ssgnp_cworstccworstt_0p675v_0p675v_0c.dat'%dir_name)>=0):
            with open (filename,'r') as current_file:
                for line in current_file:
                    if line.startswith('tcyc_ema2'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        alt=spliter[0].split('_')
                        alt[0]=alt[0][:-1]
                        alt='_'.join(alt)
                        if spliter[0]=='tcyc_ema2' or alt=='tcyc_ema2':
                            tcyclea=float(spliter[1].strip())
                    if line.startswith('tcyca_ema2'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        alt=spliter[0].split('_')
                        alt[0]=alt[0][:-1]
                        alt='_'.join(alt)
                        if spliter[0]=='tcyca_ema2' or alt=='tcyca_ema2':
                            tcyclea=float(spliter[1].strip())
                    if line.startswith('taccq_rd0'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        alt=spliter[0].split('_')
                        alt[0]=alt[0][:-1]
                        alt='_'.join(alt)
                        if spliter[0]=='taccq_rd0' or alt=='taccq_rd0':
                            tcq=float(spliter[1].strip())                           
                    if line.startswith('taccqa_rd0'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        alt=spliter[0].split('_')
                        alt[0]=alt[0][:-1]
                        alt='_'.join(alt)
                        if spliter[0]=='taccqa_rd0' or alt=='taccqa_rd0':
                            tcq=float(spliter[1].strip())                           
                    if line.startswith('tcycb_ema2'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        alt=spliter[0].split('_')
                        alt[0]=alt[0][:-1]
                        alt='_'.join(alt)
                        if spliter[0]=='tcycb_ema2' or alt=='tcycb_ema2':
                            tcycleb=float(spliter[1].strip())                       
                    if line.startswith('geomx'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='geomx':
                            geomx=float(spliter[1])
                    if line.startswith('geomy'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='geomy':
                            geomy=float(spliter[1])
                    if line.startswith('icc_c_rd1'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_c_rd1':
                            icc_c_rd1=float(spliter[1])
                    if line.startswith('icc_c_wr1'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_c_wr1':
                            icc_c_wr1=float(spliter[1])
                    if line.startswith('icc_p_rd1'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_p_rd1':
                            icc_p_rd1=float(spliter[1])
                    if line.startswith('icc_p_wr1'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_p_wr1':
                            icc_p_wr1=float(spliter[1])
                    if line.startswith('icc_c_rd1_a'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_c_rd1_a':
                            icc_c_rd1=float(spliter[1])
                    if line.startswith('icc_c_wr1_b'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_c_wr1_b':
                            icc_c_wr1=float(spliter[1])
                    if line.startswith('icc_p_rd1_a'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_p_rd1_a':
                            icc_p_rd1=float(spliter[1])
                    if line.startswith('icc_p_wr1_b'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_p_wr1_b':
                            icc_p_wr1=float(spliter[1])
                    if line.startswith('icc_standby_c_chipenable'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_standby_c_chipenable':
                            icc_standby_c_chipenable=float(spliter[1])
                    if line.startswith('icc_standby_p_chipenable'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_standby_p_chipenable':
                            icc_standby_p_chipenable=float(spliter[1])
                    if line.startswith('icc_standby_c_chipdisable'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_standby_c_chipdisable':
                            icc_standby_c_chipdisable=float(spliter[1])
                    if line.startswith('icc_standby_p_chipdisable'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_standby_p_chipdisable':
                            icc_standby_p_chipdisable=float(spliter[1])
                    if line.startswith('icc_standby_c_qnap'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_standby_c_qnap':
                            icc_standby_c_qnap=float(spliter[1])
                    if line.startswith('icc_standby_p_qnap'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_standby_p_qnap':
                            icc_standby_p_qnap=float(spliter[1])
                    if line.startswith('icc_standby_c_retention'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_standby_c_retention':
                            icc_standby_c_retention=float(spliter[1])
                    if line.startswith('icc_standby_p_retention'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_standby_p_retention':
                            icc_standby_p_retention=float(spliter[1])                                                        
                    if line.startswith('icc_standby_c_ret'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_standby_c_ret':
                            icc_standby_c_retention=float(spliter[1])
                    if line.startswith('icc_standby_p_ret'):
                        if':'in line:
                            spliter=line.split(':')
                        else:
                            spliter=line.split('\t')                        
                        spliter[0]=spliter[0].strip()
                        #print(spliter)
                        if spliter[0]=='icc_standby_p_ret':
                            icc_standby_p_retention=float(spliter[1])                                                        
            area=geomx*geomy
    '''        if (filename.find('ssgnp_cworstccworstt_0p675v_0p675v_0c.lib')>=0)
                    geomy=float(spliter[1])      
    if tcyc==0 or geomx==0 or geomy==0 or power==0:print('Read error!') '''
    return tcyclea,tcycleb,geomx,geomy,area,tcq,icc_c_rd1,icc_c_wr1,icc_p_rd1,icc_p_wr1,icc_standby_c_chipdisable,icc_standby_p_chipdisable,icc_standby_c_chipenable,icc_standby_p_chipenable,icc_standby_c_qnap,icc_standby_p_qnap,icc_standby_c_retention,icc_standby_p_retention,tckh,tckl 

if __name__ == "__main__":

    header = ['Module','Freq', 'Channel_height','Func_mem','Wrapper_name', 'instance_num', 'Phyical_part', 'Phyical_name', 'Tcycle_ema2_a(Min_period)', 'Tcycle_ema2_b(Min_period)', 'Geomx', 'Geomy', 'Area', 'tcq', 'Icc_c_rd1','Icc_c_wr1','Icc_p_rd1','Icc_p_wr1','Icc_standby_c_chipenable','Icc_standby_p_chipenable','Icc_standby_c_chipdisable','Icc_standby_p_chipdisable','Icc_standby_c_qnap','Icc_standby_p_qnap','Icc_standby_c_retention','Icc_standby_p_retention','Tckh(for tsmc)','Tckl(for tsmc)']
    
    data = []
    with open('wrap_without_partition.csv','r')as wrapper_sheet_file:
        wrap_sheet=wrapper_sheet_file.readlines()    
#    os.chdir('/workspace/naqu/lakey.hu/mem_gen/memory_generator/share/')
    with open('partiton','r')as partition_file:
        partition=partition_file.readlines()
    for partition_line in wrap_sheet:
        partition_listline=partition_line.split(',')
        wrap_item=partition_listline[4]
        if partition_listline[3].startswith('ram'):
            wrap_old='wrp_ram_'+ wrap_item.split('_ram_')[1]            
        else:
            wrap_old='wrp_rom_'+ wrap_item.split('_rom_')[1]            
        for i in range(len(partition)):
            if partition[i].startswith('#%s'%wrap_old):
                #print('%s'%partition[i])                
                wrapper_line=i
                while((i+1)<len(partition)):
                    i=i+1
                    if partition[i].startswith('#wrp'):
                        i=i-1
                        break
                    wrapper_name=wrap_item                    
                    if(i-wrapper_line-1)>0:
                        wrapper_name=wrap_item + '_%s'%str(i-wrapper_line-1)
                    line_list=partition[i].strip('\n').split(' ')
                    if (partition[i].find('T=tsmcn05')>=0):
                        if (partition[i].find('REM')>=0):
                            line_list=partition[i].strip('\n').replace('REM=','').replace('DIV=','').split(' ')
                            #print(line_list)                        
                            os.chdir('/eda/backend/naqu/memory/tsmc/')
                            if os.path.exists(line_list[0]) and os.path.exists(line_list[1]) :
                                phyical_part='DIV'
                                phyical_name=line_list[0]                
                                tcyclea,tcycleb,geomx,geomy,area,tcq,icc_c_rd1,icc_c_wr1,icc_p_rd1,icc_p_wr1,icc_standby_c_chipdisable,icc_standby_p_chipdisable,icc_standby_c_chipenable,icc_standby_p_chipenable,icc_standby_c_qnap,icc_standby_p_qnap,icc_standby_c_retention,icc_standby_p_retention,tckh,tckl=get_ppa_tsmc(phyical_name)
                                data.append(['%s'%partition_listline[0],'%s'%partition_listline[1],'%s'%partition_listline[2],'%s'%partition_listline[3],'%s'%wrapper_name,'%d'%int(partition_listline[5]),'%s'%phyical_part,'%s'%phyical_name,'%f'%tcyclea,'%f'%tcycleb,'%f'%geomx,'%f'%geomy,'%f'%area,'%s'%tcq,'%f'%icc_c_rd1,'%f'%icc_c_wr1,'%f'%icc_p_rd1,'%f'%icc_p_wr1,'%f'%icc_standby_c_chipdisable,'%f'%icc_standby_p_chipdisable,'%f'%icc_standby_c_chipenable,'%f'%icc_standby_p_chipenable,'%f'%icc_standby_c_qnap,'%f'%icc_standby_p_qnap,'%f'%icc_standby_c_retention,'%f'%icc_standby_p_retention,'%f'%tckh,'%f'%tckl])
                                phyical_part='REM'
                                phyical_name=line_list[1]                
                                tcyclea,tcycleb,geomx,geomy,area,tcq,icc_c_rd1,icc_c_wr1,icc_p_rd1,icc_p_wr1,icc_standby_c_chipdisable,icc_standby_p_chipdisable,icc_standby_c_chipenable,icc_standby_p_chipenable,icc_standby_c_qnap,icc_standby_p_qnap,icc_standby_c_retention,icc_standby_p_retention,tckh,tckl=get_ppa_tsmc(phyical_name)
                                data.append(['%s'%partition_listline[0],'%s'%partition_listline[1],'%s'%partition_listline[2],'%s'%partition_listline[3],'%s'%wrapper_name,'%d'%int(partition_listline[5]),'%s'%phyical_part,'%s'%phyical_name,'%f'%tcyclea,'%f'%tcycleb,'%f'%geomx,'%f'%geomy,'%f'%area,'%s'%tcq,'%f'%icc_c_rd1,'%f'%icc_c_wr1,'%f'%icc_p_rd1,'%f'%icc_p_wr1,'%f'%icc_standby_c_chipdisable,'%f'%icc_standby_p_chipdisable,'%f'%icc_standby_c_chipenable,'%f'%icc_standby_p_chipenable,'%f'%icc_standby_c_qnap,'%f'%icc_standby_p_qnap,'%f'%icc_standby_c_retention,'%f'%icc_standby_p_retention,'%f'%tckh,'%f'%tckl])
                        else:
                            line_list=partition[i].strip('\n').replace('DIV=','').split(' ')
                            os.chdir('/eda/backend/naqu/memory/tsmc/')  
                            if os.path.exists(line_list[0]) :                        
                                phyical_name=line_list[0]
                                phyical_part='DIV'
                                tcyclea,tcycleb,geomx,geomy,area,tcq,icc_c_rd1,icc_c_wr1,icc_p_rd1,icc_p_wr1,icc_standby_c_chipdisable,icc_standby_p_chipdisable,icc_standby_c_chipenable,icc_standby_p_chipenable,icc_standby_c_qnap,icc_standby_p_qnap,icc_standby_c_retention,icc_standby_p_retention,tckh,tckl=get_ppa_tsmc(phyical_name)
                                data.append(['%s'%partition_listline[0],'%s'%partition_listline[1],'%s'%partition_listline[2],'%s'%partition_listline[3],'%s'%wrapper_name,'%d'%int(partition_listline[5]),'%s'%phyical_part,'%s'%phyical_name,'%f'%tcyclea,'%f'%tcycleb,'%f'%geomx,'%f'%geomy,'%f'%area,'%s'%tcq,'%f'%icc_c_rd1,'%f'%icc_c_wr1,'%f'%icc_p_rd1,'%f'%icc_p_wr1,'%f'%icc_standby_c_chipdisable,'%f'%icc_standby_p_chipdisable,'%f'%icc_standby_c_chipenable,'%f'%icc_standby_p_chipenable,'%f'%icc_standby_c_qnap,'%f'%icc_standby_p_qnap,'%f'%icc_standby_c_retention,'%f'%icc_standby_p_retention,'%f'%tckh,'%f'%tckl])
        
                        
                    elif (partition[i].find('T=armfcits05')>=0):
                            if (partition[i].find('FCIRFSPHS_PERSEUS')>0):
                                if(partition[i].find('_UHS_')>0):
                                    phyical_path='fcirf_sp_hse_perseus_lvt_mvt/r6p0/datatable'
                                else:
                                    phyical_path='fcirf_sp_hse_perseus_svt_mvt/r5p0/datatable'
                            elif (partition[i].find('FCIRF2PHS_PERSEUS_UHS')>0):
                                phyical_path='fcirf_2p_hsc_perseus_svt_mvt/r7p0/datatable'
                            elif (partition[i].find('FCISRAMSPHD_PERSEUS_UHS')>0):
                                phyical_path='fcisram_sp_hde_perseus_svt_mvt/r7p0/datatable'
                            phyical_name=partition[i].replace('DIV=','').split(' ')[0]
                            phyical_part='DIV'                            
                            os.chdir('/tongchips_lib/vendor/arm/tsmc/cln05fb41001/%s/'%phyical_path)
                            #print(phyical_name)                                                                    
                            if os.path.exists('%s_ssgnp_cworstccworstt_0p675v_0p675v_0c.dat'%phyical_name) :                        
                                tcyclea,tcycleb,geomx,geomy,area,tcq,icc_c_rd1,icc_c_wr1,icc_p_rd1,icc_p_wr1,icc_standby_c_chipdisable,icc_standby_p_chipdisable,icc_standby_c_chipenable,icc_standby_p_chipenable,icc_standby_c_qnap,icc_standby_p_qnap,icc_standby_c_retention,icc_standby_p_retention,tckh,tckl=get_ppa_arm(phyical_name,'/tongchips_lib/vendor/arm/tsmc/cln05fb41001/%s/'%phyical_path)
                                data.append(['%s'%partition_listline[0],'%s'%partition_listline[1],'%s'%partition_listline[2],'%s'%partition_listline[3],'%s'%wrapper_name,'%d'%int(partition_listline[5]),'%s'%phyical_part,'%s'%phyical_name,'%f'%tcyclea,'%f'%tcycleb,'%f'%geomx,'%f'%geomy,'%f'%area,'%s'%tcq,'%f'%icc_c_rd1,'%f'%icc_c_wr1,'%f'%icc_p_rd1,'%f'%icc_p_wr1,'%f'%icc_standby_c_chipdisable,'%f'%icc_standby_p_chipdisable,'%f'%icc_standby_c_chipenable,'%f'%icc_standby_p_chipenable,'%f'%icc_standby_c_qnap,'%f'%icc_standby_p_qnap,'%f'%icc_standby_c_retention,'%f'%icc_standby_p_retention,'%f'%tckh,'%f'%tckl])
        
                    else:
                        if (partition[i].find('REM')>=0):
                            line_list=partition[i].strip('\n').replace('REM=','').replace('DIV=','').split(' ')
                            os.chdir('/tongchips_lib/memory/95p/')
                            #print(line_list)                        
                            if os.path.exists(line_list[0]) and os.path.exists(line_list[1]) :
                                phyical_part='DIV'
                                phyical_name=line_list[0]                
                                tcyclea,tcycleb,geomx,geomy,area,tcq,icc_c_rd1,icc_c_wr1,icc_p_rd1,icc_p_wr1,icc_standby_c_chipdisable,icc_standby_p_chipdisable,icc_standby_c_chipenable,icc_standby_p_chipenable,icc_standby_c_qnap,icc_standby_p_qnap,icc_standby_c_retention,icc_standby_p_retention,tckh,tckl=get_ppa_arm(phyical_name,'/tongchips_lib/memory/95p/%s'%phyical_name)
                                data.append(['%s'%partition_listline[0],'%s'%partition_listline[1],'%s'%partition_listline[2],'%s'%partition_listline[3],'%s'%wrapper_name,'%d'%int(partition_listline[5]),'%s'%phyical_part,'%s'%phyical_name,'%f'%tcyclea,'%f'%tcycleb,'%f'%geomx,'%f'%geomy,'%f'%area,'%s'%tcq,'%f'%icc_c_rd1,'%f'%icc_c_wr1,'%f'%icc_p_rd1,'%f'%icc_p_wr1,'%f'%icc_standby_c_chipdisable,'%f'%icc_standby_p_chipdisable,'%f'%icc_standby_c_chipenable,'%f'%icc_standby_p_chipenable,'%f'%icc_standby_c_qnap,'%f'%icc_standby_p_qnap,'%f'%icc_standby_c_retention,'%f'%icc_standby_p_retention,'%f'%tckh,'%f'%tckl])
                                phyical_part='REM'
                                phyical_name=line_list[1]                
                                tcyclea,tcycleb,geomx,geomy,area,tcq,icc_c_rd1,icc_c_wr1,icc_p_rd1,icc_p_wr1,icc_standby_c_chipdisable,icc_standby_p_chipdisable,icc_standby_c_chipenable,icc_standby_p_chipenable,icc_standby_c_qnap,icc_standby_p_qnap,icc_standby_c_retention,icc_standby_p_retention,tckh,tckl=get_ppa_arm(phyical_name,'/tongchips_lib/memory/95p/%s'%phyical_name)
                                data.append(['%s'%partition_listline[0],'%s'%partition_listline[1],'%s'%partition_listline[2],'%s'%partition_listline[3],'%s'%wrapper_name,'%d'%int(partition_listline[5]),'%s'%phyical_part,'%s'%phyical_name,'%f'%tcyclea,'%f'%tcycleb,'%f'%geomx,'%f'%geomy,'%f'%area,'%s'%tcq,'%f'%icc_c_rd1,'%f'%icc_c_wr1,'%f'%icc_p_rd1,'%f'%icc_p_wr1,'%f'%icc_standby_c_chipdisable,'%f'%icc_standby_p_chipdisable,'%f'%icc_standby_c_chipenable,'%f'%icc_standby_p_chipenable,'%f'%icc_standby_c_qnap,'%f'%icc_standby_p_qnap,'%f'%icc_standby_c_retention,'%f'%icc_standby_p_retention,'%f'%tckh,'%f'%tckl])

                        else:
                            #print(partition[i].strip('\n ').replace('DIV=',''))                        
                            os.chdir('/tongchips_lib/memory/95p/')   
                            if os.path.exists(partition[i].strip('\n ').replace('DIV=','')) :                        
                                phyical_name=partition[i].strip('\n ').replace('DIV=','')
                                phyical_part='DIV'
                                tcyclea,tcycleb,geomx,geomy,area,tcq,icc_c_rd1,icc_c_wr1,icc_p_rd1,icc_p_wr1,icc_standby_c_chipdisable,icc_standby_p_chipdisable,icc_standby_c_chipenable,icc_standby_p_chipenable,icc_standby_c_qnap,icc_standby_p_qnap,icc_standby_c_retention,icc_standby_p_retention,tckh,tckl=get_ppa_arm(phyical_name,'/tongchips_lib/memory/95p/%s'%phyical_name)
                                data.append(['%s'%partition_listline[0],'%s'%partition_listline[1],'%s'%partition_listline[2],'%s'%partition_listline[3],'%s'%wrapper_name,'%d'%int(partition_listline[5]),'%s'%phyical_part,'%s'%phyical_name,'%f'%tcyclea,'%f'%tcycleb,'%f'%geomx,'%f'%geomy,'%f'%area,'%s'%tcq,'%f'%icc_c_rd1,'%f'%icc_c_wr1,'%f'%icc_p_rd1,'%f'%icc_p_wr1,'%f'%icc_standby_c_chipdisable,'%f'%icc_standby_p_chipdisable,'%f'%icc_standby_c_chipenable,'%f'%icc_standby_p_chipenable,'%f'%icc_standby_c_qnap,'%f'%icc_standby_p_qnap,'%f'%icc_standby_c_retention,'%f'%icc_standby_p_retention,'%f'%tckh,'%f'%tckl])
                          
                              
    with open('/workspace/naqu/lakey.hu/mem_gen_new/mem_format_update/partition_new.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        # write the header
        writer.writerow(header)
        # write the data
        writer.writerows(data)
