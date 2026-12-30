# set sram_dir to sram dir 
#set sram_dir $env(TSMC_HOME)/28HPC_MC
#set sram_dir /home/liguoqian/28HPC_MC
set sram_dir /home/liguoqian/sapphire/release_tsmc28hpc_mem_20150805

# change work dir
cd $sram_dir
# search internal sram type and sram name dir 
#set sram_type_list [glob -nocomplain */]
set sram_type_list [list 1prf 2prf spsram dpsram]

#printvar $sram_type_list
# set sram_name dir
foreach sram_type $sram_type_list {
  cd ${sram_dir}/${sram_type}
  set sram_name_list [glob -nocomplain */]
  foreach sram_name $sram_name_list {
    cd ${sram_dir}/$sram_type/$sram_name/NLDM
    set sram_corner_list [glob *.lib]
    foreach sram_lib_file $sram_corner_list { 

      read_lib $sram_lib_file

      set idx [string first {.lib} $sram_lib_file]
      set sram_corner_name [string replace $sram_lib_file $idx [expr ${idx}+3]]

      set idx [string first {_120} $sram_corner_name]
      set sram_lib_name [string replace $sram_corner_name $idx [expr ${idx}+4]]

      write_lib $sram_lib_name -format db -output ${sram_corner_name}.db
    }
  }
}
