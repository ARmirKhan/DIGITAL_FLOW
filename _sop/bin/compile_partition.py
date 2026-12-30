import os


if __name__ == "__main__":
    with open ('incremental_partition.csv','r') as input_file:
        incremental=input_file.readlines()

    with open('partition.csv','r')as partition_file:
        partition=partition_file.readlines()

    addition=[]
    conflict_partition_warning=0
    need_updata=0
    for line in incremental:
        if line not in partition:
            addition.append(line)
            need_updata=1
        else:
          with open ('conflict_partition.txt','a')as conflict_partition_file:
            conflict_partition_file.write(line)
            conflict_partition_file.write('\n')
        conflict_partition_warning=1
        
    if need_updata==1:
        with open('partition.csv','a')as partition:
            partition.writelines(addition)

        
    solution_list=[]
    for line in incremental:
        solution_list.append(line.strip('\n').split(',')[7])

    conflict_physical_block_waring=0
    os.chdir('/workspace/naqu/lakey.hu/mem_gen/memory_generator/new_memory')
#   armts05_sramsphd_hs_${depth}x${width}m${mux}_fb${bank}fs${slice}${bwm_suffix}${reddc}da
    for solution in solution_list:
        dir_name=solution;
        solution_name=solution.split('_') 
        complier=solution_name[1].replace('hd','').replace('hs','')
        depth=solution_name[3].split('x')[0]
        width=solution_name[3].split('x')[1].split('m')[0]
        mux=solution_name[3].split('x')[1].split('m')[1]
        bank=solution_name[4].split('fs')[0].replace('fb','')
        slice_num=solution_name[4].split('fs')[1].replace('wm1','').replace('cr','').replace('da','')
        bwm=1 if(solution_name[4].split('fs')[1].find('wm1')>0) else 0
        red=1 if(solution_name[4].split('fs')[1].find('cr')>0) else 0

        print(dir_name)
        print(os.getcwd())
        if dir_name in os.listdir('/eda/backend/naqu/memory/arm_h210'):
            try:
                with open ('/eda/backend/naqu/memory/arm_h210/%s/memory_information.txt'%dir_name,'r')as compile_info_file:
                    compile_info=compile_info_file.read()
                compile_info=compile_info.split(' ')
                if(compile_info[0],compile_info[1],compile_info[2],compile_info[3],compile_info[4],compile_info[5],compile_info[6],compile_info[7],compile_info[8])!=(dir_name,complier,depth,width,mux,bank,slice_num,bwm,red):
                    with open ('/workspace/naqu/lakey.hu/mem_gen/memory_generator/share/conflict_physical_block.txt','a')as conflict_file:
                        conflict_file.write(dir_name+'\n')
                        conflict_file.write('%s %s %s %s %s %s %s %s %s\n\n'%(dir_name,complier,depth,width,mux,bank,slice_num,bwm,red))
                        conflict_physical_block_waring=1
            except:
                with open ('/workspace/naqu/lakey.hu/mem_gen/memory_generator/share/conflict_physical_block.txt','a')as conflict_file:
                    conflict_file.write(dir_name+'\n')
                    conflict_file.write('%s %s %s %s %s %s %s %s %s\n\n'%(dir_name,complier,depth,width,mux,bank,slice_num,bwm,red))
                    conflict_physical_block_waring=1
            continue
        elif dir_name not in os.listdir():
            try:
                os.mkdir(dir_name)
            except FileExistsError:
                print(FileExistsError)
                            
            os.chdir(dir_name)
            print(os.getcwd())
            if(complier=='rfsp'):
                #os.system('bsub -Is source /workspace/naqu/lakey.hu/mem_gen/memory_generator/rf_sp_generator_raw.sh %s %s %s %s %s %s %s'%(solution[2],solution[3],solution[4],solution[5],solution[6],solution[7],solution[8]))
                print('bsub -Is source /workspace/naqu/lakey.hu/mem_gen/memory_generator/rf_sp_generator_raw.sh %s %s %s %s %s %s %s'%(depth,width,mux,bank,slice_num,bwm,red))
            elif(complier=='rf2p'):
                #os.system('bsub -Is source /workspace/naqu/lakey.hu/mem_gen/memory_generator/rf_2p_generator_raw.sh %s %s %s %s %s %s %s'%(solution[2],solution[3],solution[4],solution[5],solution[6],solution[7],solution[8]))
                print('bsub -Is source /workspace/naqu/lakey.hu/mem_gen/memory_generator/rf_2p_generator_raw.sh %s %s %s %s %s %s %s'%(depth,width,mux,bank,slice_num,bwm,red))  
            elif(complier=='sramsp'):
                #os.system('bsub -Is source /workspace/naqu/lakey.hu/mem_gen/memory_generator/sram_sp_generator_raw.sh %s %s %s %s %s %s %s'%(solution[2],solution[3],solution[4],solution[5],solution[6],solution[7],solution[8]))
                print('bsub -Is source /workspace/naqu/lakey.hu/mem_gen/memory_generator/sram_sp_generator_raw.sh %s %s %s %s %s %s %s'%(depth,width,mux,bank,slice_num,bwm,red))
            print('\n')
            with open ('./memory_information.txt','w')as compile_info_file:
                compile_info_string='%s %s %s %s %s %s %s %s %s'%(dir_name,complier,depth,width,mux,bank,slice_num,bwm,red)
                compile_info_file.write(compile_info_string)
            os.chdir('..')
        else: continue


    if conflict_physical_block_waring==1:print('conflict physical block warning!')
    if conflict_partition_warning==1:print('conflict partition warning!')












