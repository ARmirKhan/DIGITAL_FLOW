cd c:/ruby
source vivado_lab_proc.tcl
set all_files [glob *.bit *.mcs]
puts "\n$all_files\n"
puts -nonewline "Enter file name listed above: "
set name [gets stdin]
if {[file isfile $name]} {
    set extension [file extension $name]
    if { $extension == {.bit} } {
        puts "prog_bit $name"
    } elseif { $extension == {.mcs} } {
        puts "prog_mcs $name"
    } else {
        puts "Error:Un-supported extension: '$extension'"
    }
} else {
    puts "Error:'$name' doesn't exis."
}
              
