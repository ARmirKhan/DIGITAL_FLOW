#! /usr/bin/perl

use strict;
use Getopt::Long;

my $csv_file;


GetOptions("csv=s" => \$csv_file);

my %col = ('Order' => 0, 'Usage' => 1, 'Side' => 2, 'Package_Signal' => 3, 'Substrate Signal' => 4, 'Die Signal' => 5, 'Scan_Sharing' => 6, 'Ball' => 7, 'Bump' => 8, 'Bump X' => 9, 'Bump Y' => 10, 'Direction' => 11, 'Type' => 12, 'Vendor' => 13, 'Hierarchy' => 14, 'Inst Name' => 15, 'Cell_Type' => 16, 'Cellpin (pad)' => 17, 'Voltage' => 18, 'Current' => 19, 'Pullup_pulldown' => 20, 'Schmitt Trigger' => 21, 'Slew Rate Control' => 22, 'POS En' => 23, 'Power Down Select' => 24, 'Mode' => 25, 'Common Root Sig' => 26, 'Cell Width' => 27, 'Cell Height' => 28, 'Cell Offset' => 29, 'Power Segment' => 30, 'Block' => 31, 'Comments' => 32, );

my $line_no=0;
my @ports;

open CSV, "$csv_file" or die "Error:Can't open $csv_file for read:$!";
while (<CSV>) {
    $line_no++;
    chomp;
    
    my @cell = split(/, */,$_);
    
    my %port;
    if ($cell[$col{"Package_Signal"}] && 
        ($cell[$col{"Package_Signal"}] ne "Package_Signal"))  {

        $port{"package_signal"} = $cell[$col{"Package_Signal"}];
        $port{"die_sigal"}      = $cell[$col{"Die Signal"}];
        $port{"direction"}      = $cell[$col{"Direction"}];
        $port{"type"}           = $cell[$col{"Type"}];
        $port{"vendor"}         = $cell[$col{"Vendor"}];
        $port{"hierarchy"}      = $cell[$col{"Hierarchy"}];
        $port{"instance"}       = $cell[$col{"Inst Name"}];

        push @ports, \%port;
    }
}

close CSV;


my $io_verilog = "io.mhdl";
open IO, "> $io_verilog" or die "Error:Can't open $io_verilog for write:$!";

foreach (@ports) {
    my %port = %{$_};
    if ($port{"hierarchy"} eq "x_io") {
        if ($port{"direction"} eq "In") {
            print IO sprintf("output\t%s_i;\n", $port{"package_signal"});
            print IO sprintf("inout\t%s_pad;\n", $port{"package_signal"});
            print IO sprintf("PRWDWUWHWSWDGE_H_G %s (\n", $port{"instance"});
            print IO sprintf(" .HE\t(1'b0),\n");
            print IO sprintf(" .ST1\t(1'b0),\n");
            print IO sprintf(" .ST0\t(1'b0),\n");
            print IO sprintf(" .IE\t(1'b1),\n");
            print IO sprintf(" .C\t(%s_i),\n", $port{"package_signal"});
            print IO sprintf(" .PE\t(1'b1),\n");
            print IO sprintf(" .PS\t(1'b0),\n");
            print IO sprintf(" .DS1\t(1'b0),\n");
            print IO sprintf(" .DS0\t(1'b0),\n");
            print IO sprintf(" .I\t(1'b0),\n");
            print IO sprintf(" .OEN\t(1'b1),\n");
            print IO sprintf(" .SL\t(1'b0),\n");
            print IO sprintf(" .PAD\t(%s_pad)\n", $port{"package_signal"});
            print IO sprintf(");\n\n");
        }
        elsif ($port{"direction"} eq "Out") {
            print IO sprintf("input\t%s_o;\n", $port{"package_signal"});
            print IO sprintf("inout\t%s_pad;\n", $port{"package_signal"});
            print IO sprintf("PRWDWUWHWSWDGE_H_G %s (\n", $port{"instance"});
            print IO sprintf(" .HE\t(1'b0),\n");
            print IO sprintf(" .ST1\t(1'b0),\n");
            print IO sprintf(" .ST0\t(1'b0),\n");
            print IO sprintf(" .IE\t(1'b0),\n");
            print IO sprintf(" .C\t(),\n");
            print IO sprintf(" .PE\t(1'b1),\n");
            print IO sprintf(" .PS\t(1'b0),\n");
            if ($port{"package_signal"} =~ /prb_data_/) {
                print IO sprintf(" .DS1\t(mis_io_prb_ds[1]),\n");
                print IO sprintf(" .DS0\t(mis_io_prb_ds[0]),\n");
            }
            else {
                print IO sprintf(" .DS1\t(mis_io_glb_ds[1]),\n");
                print IO sprintf(" .DS0\t(mis_io_glb_ds[0]),\n");
            }
            print IO sprintf(" .I\t(%s_o),\n", $port{"package_signal"});
            print IO sprintf(" .OEN\t(1'b0),\n");
            if ($port{"package_signal"} =~ /prb_data_/) {
                print IO sprintf(" .SL\t(mis_io_prb_sl),\n");
            }
            else {
                print IO sprintf(" .SL\t(mis_io_glb_sl),\n");
            }                
            print IO sprintf(" .PAD\t(%s_pad)\n", $port{"package_signal"});
            print IO sprintf(");\n\n");
        }
        else { # BiDir
            print IO sprintf("output\t%s_i;\n", $port{"package_signal"});
            print IO sprintf("input\t%s_o;\n", $port{"package_signal"});
            print IO sprintf("inout\t%s_pad;\n", $port{"package_signal"});
            print IO sprintf("PRWDWUWHWSWDGE_H_G %s (\n", $port{"instance"});
            print IO sprintf(" .HE\t(1'b0),\n");
            print IO sprintf(" .ST1\t(1'b0),\n");
            print IO sprintf(" .ST0\t(1'b0),\n");
            print IO sprintf(" .IE\t(~%s_oe),\n", $port{"package_signal"});
            print IO sprintf(" .C\t(%s_i),\n", $port{"package_signal"});
            print IO sprintf(" .PE\t(1'b1),\n");
            print IO sprintf(" .PS\t(1'b0),\n");
            if ($port{"package_signal"} =~ /_gpio_/) {
                print IO sprintf(" .DS1\t(mis_io_gpio_ds[1]),\n");
                print IO sprintf(" .DS0\t(mis_io_gpio_ds[0]),\n");
            }
            else {
                print IO sprintf(" .DS1\t(mis_io_glb_ds[1]),\n");
                print IO sprintf(" .DS0\t(mis_io_glb_ds[0]),\n");
            }
            print IO sprintf(" .I\t(%s_o),\n", $port{"package_signal"});
            print IO sprintf(" .OEN\t(~%s_oe),\n", $port{"package_signal"});
            if ($port{"package_signal"} =~ /_gpio_/) {
                print IO sprintf(" .SL\t(mis_io_gpio_sl),\n");
            }
            else {
                print IO sprintf(" .SL\t(mis_io_glb_sl),\n");
            }                
            print IO sprintf(" .PAD\t(%s_pad)\n", $port{"package_signal"});
            print IO sprintf(");\n\n");
        }
    }
}
