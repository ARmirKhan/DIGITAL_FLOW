set sram_dir /home/liguoqian/sapphire/release_tsmc28hpc_mem_20150805

set f [open "mem_db_list" w]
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
    set sram_ssg_list [glob *ssg0p81v125c.db]
    foreach sram_db_file $sram_ssg_list { 
    puts $f "$sram_dir/$sram_type/${sram_name}NLDM/$sram_db_file"
    }
  }
}

close $f
