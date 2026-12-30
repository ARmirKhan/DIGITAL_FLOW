#!/usr/bin/perl -w
##useage:
##runpx.pl \
##-mode           \
##-link_lib_tcl   \
##-op_cond        \
##-vg / -vf            \
##-current_design \
##-sdc            \
##-parasitics     \
##-wave           \
##-strip_path     \
##-time_window    \

use Getopt::Long;
use Cwd;


my $current_dir = getcwd;


# try to recover the command line
my $run_cmd = 'runpx';
foreach (@ARGV) {
  $run_cmd =~ s/$/ $_/;
}

my $mode; 
my $link_lib_tcl; 
my $vg; 
my $vfl;  # verilog file list
my $current_design; 
my $sdc; 
my $parasitics; 
my $wave; 
my $strip_path; 
my $time_window; 
my $op_cond;

my $optionexitvalue = 
  GetOptions( 
              "mode=s"          => \$mode,
              "link_lib_tcl=s"  => \$link_lib_tcl,
              "op_cond=s"       => \$op_cond,
              "vg=s"            => \$vg,
              "vfl=s"           => \$vfl,
              "current_design=s"=> \$current_design,
              "sdc=s"           => \$sdc,
              "parasitics=s"    => \$parasitics,
              "wave=s"          => \$wave,
              "strip_path=s"    => \$strip_path, 
              "time_window=s"   => \$time_window
              );
print_help_and_die() if $optionexitvalue == 0; # die if bad option

my $work_dir= "px_work/$current_design";
&run_system_cmd("mkdir -p $work_dir");





###############################
my $vfiles;
if(defined($vg)){
  $vfiles = $vg;
}

if(defined($vfl)){
  if(!open(VFH, "<$vfl")){
    die "can not open $vfl";
  }
  my $line;
  while($line=<VFH>){
    print $line;
    chomp $line;
    if($line =~ /project\/verif|ABJ|define|memory|behavior|IO|PMC_MINI|phy_cregs_x4|^\s*$/){
      next;
    }
    elsif($line =~ /^\//){
      $vfiles = "$vfiles \\\n$line";
    }
    else{
      $vfiles = "$vfiles \\\n$current_dir/$line";
    }
  }
  close VFH;

}

#/backend/tsmc28hpc/SC/TSMCHOME/digital/Front_End/verilog/tcbn28hpcbwp40p140_100a/tcbn28hpcbwp40p140.v
#/backend/tsmc28hpc/SC/TSMCHOME/digital/Front_End/verilog/tcbn28hpcbwp40p140cg_100b/tcbn28hpcbwp40p140cg.v
#/backend/tsmc28hpc/SC/TSMCHOME/digital/Front_End/verilog/tcbn28hpcbwp40p140syn_100a/tcbn28hpcbwp40p140syn.v
#/backend/tsmc28hpc/SC/TSMCHOME/digital/Front_End/verilog/tcbn28hpcbwp35p140_100a/tcbn28hpcbwp35p140.v
#/backend/tsmc28hpc/IO/TSMCHOME/digital/Front_End/verilog/tphn28hpcgv18e_120a/tphn28hpcgv18e.v

#################################

chdir $work_dir;
my $tcl_file = "$current_design.tcl";
open(TFH, ">$tcl_file");
print "gen $tcl_file\n";
&gen_tcl();
&run_system_cmd("echo \"#!/bin/tcsh\npt_shell -file $tcl_file | tee pt_px.log\" > ./run");
&run_system_cmd("chmod +x ./run");
&run_system_cmd("./run");
close TFH;

sub gen_tcl {
print TFH "#####################################################    \n"; 
print TFH "# Set the Power Analysis Mode                            \n";
print TFH "#####################################################    \n";
print TFH "set power_enable_analysis true                           \n";
print TFH "set power_analysis_mode $mode                            \n";
print TFH "set op_cond $op_cond                                     \n";
print TFH "#####################################################    \n";
print TFH "# link design                                            \n";
print TFH "#####################################################    \n";
print TFH "#set search_path \"../src/hdl/gate ../src/lib/snps . \"  \n";
#print TFH "set link_library \" * \"                                 \n";
print TFH "read_verilog {$vfiles}                                   \n";
print TFH "source ../../$link_lib_tcl                               \n";
print TFH "current_design $current_design                           \n";
print TFH "link                                                     \n";
print TFH "#####################################################    \n";
print TFH "# set transition time / annotate parasitics              \n";
print TFH "#####################################################    \n";
print TFH "read_sdc $sdc                                            \n";
print TFH "#set_disable_timing [get_lib_pins ssc_core_typ/*/G]      \n";
print TFH "read_parasitics $parasitics                              \n";
print TFH "#set_operating_conditions $op_cond -analysis_type on_chip_variation \n";
print TFH "set_operating_conditions -analysis_type on_chip_variation \n";
print TFH "#####################################################    \n";
print TFH "check_timing                                             \n";
print TFH "update_timing                                            \n";
print TFH "report_timing                                            \n";
print TFH "#####################################################    \n";
print TFH "# read switching activity file                           \n";
print TFH "#####################################################    \n";
print TFH "read_vcd -time $time_window $wave -strip_path $strip_path\n";
print TFH "# analyze power                                          \n";
print TFH "#####################################################    \n";
print TFH "check_power                                              \n";
print TFH "set_power_analysis_options -waveform_format fsdb -waveform_output primetime_px\n";
print TFH "update_power                                             \n";
print TFH "report_power -hierarchy -levels 2 -sort_by total_power   \n";
print TFH "report_power                                             \n";
print TFH "#write_script                                             \n";
print TFH "save_session  px.ses                                     \n";
print TFH "quit                                                     \n";
}

sub print_help_and_die {
  system "grep ^## $0 | sed -e s/^##//";
  die;
}

sub run_system_cmd {
  my $cmd = shift (@_);
  print "$cmd\n";
  my $exitvalue = system $cmd;
  if($exitvalue){
    print STDERR "system command failed: \"$cmd\"\n";
  }
  return $exitvalue;
}
