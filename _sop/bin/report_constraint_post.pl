#!/usr/bin/perl

my $in_file = $base_dir . '/' . '.report_constraint.rpt';

open IFH, $in_file or die "Can't open $in_file for read!\n";

my @path_info;
my $out_dir;
my $out_file;
my $rpt_file;
my $target_group_found = 0;
my $str;
my $num = 1;

while (<IFH>) {
  chomp;

  if(/max_delay\/setup \(\'(\w+)\' group\)/) {
    # exit this script when the target group has already been parsed
    if($target_group_found) {
      last;
    } elsif($1 eq $group) {
      $target_group_found = 1;
      $out_file = $base_dir . '/' . 'group__' . $group . '/' . '.rpt_vio_path.tcl';
      $rpt_file = $base_dir . '/' . 'group__' . $group . '/' . 'all_violations.rpt';
    }
  } elsif ($target_group_found) {
    @path_info = split /\s+/;

    if($path_info[3] eq '(VIOLATED)') {
      $str = $str . "echo \"# Endpoint $num: $path_info[1]\" >> $rpt_file\n";
      $str = $str . "report_timing -capacitance -transition_time -nets -to $path_info[1] -group $group -nworst $nworst >> $rpt_file\n";
      $num += 1;
    }
  }
}

my $end_num = $num - 1;

if($num > 1) {
  my $out_dir = $base_dir . '/' . 'group__' . $group;
  system "mkdir -p $out_dir";
  open OFH, ">$out_file" or die "Can't open $out_file for write!\n";
  print OFH "echo \"#############################################################################\" >> $rpt_file\n";
  print OFH "echo \"# Total $end_num violated endpoints. Report $nworst paths for each endpoint.\" >> $rpt_file\n";
  print OFH "echo \"#############################################################################\\n\\n\" >> $rpt_file\n";
  print OFH $str;
}

close IFH;
close OFH;
