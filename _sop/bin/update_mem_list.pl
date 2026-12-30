#!/usr/bin/perl

use IO::File;
use Getopt::Long;
use strict;


my ($sp_mem_csv, $base_csv, $simlog, $debug, $output_file, $operation);
my $mem_lib_home = '/regress/sp_regress/backend/memory';

GetOptions("csv=s" => \$sp_mem_csv, 
           "base-csv=s" => \$base_csv,
           "simlog=s" => \$simlog, 
           "operation=s" => \$operation,
           "debug!"   => \$debug, 
           "output=s" => \$output_file, 
           "mem-lib-home=s" => \$mem_lib_home);

my $timestamp = `date +%Y%m%d`;
chomp $timestamp;

my %memory_base;
my %memory_simlog;
my %memory_lib;
my %missing_lib;
my %memory;

if ($operation =~ /simlog/i ) {
    &extract_memory_list_from_simlog($simlog);
}

if ($operation =~ /check_missing/i) {
    &load_base_csv($base_csv);
    &check_missing_lib;
}


if ($sp_mem_csv) {
    &extract_memory_list_from_csv($sp_mem_csv);
}

sub check_missing_lib {
    foreach my $type ('1prf', '2prf', 'dpsram', 'spsram', 'rom') {
        chdir ("$mem_lib_home/$type");
        my @a = <*>;
        foreach (@a) {
            $memory_lib{$_} = 0;
        }
    }

    foreach my $name (sort keys %memory_base) {
        if (exists $memory_lib{$name}) {
            $memory_lib{$name}++;
        }
        else {
            $missing_lib{$name} = 1;
        }
        
    }

    print "Missing lib: ";
    foreach (sort keys  %missing_lib) {
        print "$_ ";
    }
    print "\n";

    # print "Memory not used: ";
    # foreach (sort keys %memory_lib) {
    #     print "$_ " if $memory_lib{$_} == 0;
    # }
    # print "\n";

    &gen_case_stmt;
    
}


sub gen_case_stmt {
    my %stmt_fh;
    my $stmt_filename;
    foreach ('ram_1p', 'ram_2p', 'ram_dp', 'rom_1p') {
        $stmt_filename = sprintf("%s/design/rtl/common/memory/case_%s.vh", 
                                 $ENV{PROJECT_SRC}, $_);;
        $stmt_fh{$_} = IO::File->new;
        $stmt_fh{$_}->open("> $stmt_filename") or 
            die "Error:Cannot open $stmt_filename for write:$!\n";
    }

    foreach my $name (sort keys %memory_base) {
        my %h = %{$memory_base{$name}};

        my $fh = $stmt_fh{$h{type} . "_" . $h{port}};
        print $fh sprintf("{%d, %d}:\twrp_%s\twrp_%s\t`wrp_%s_%s_conn;\n",  
                          $h{words}, 
                          $h{bits}, 
                          $name, 
                          $name, 
                          $h{type}, 
                          $h{port});
    }
}


sub load_base_csv {
    my ($base_csv) = @_;

    open FH, "$base_csv" or die "Error:Can't open $base_csv for read:$!";
    my $line_no=0;
    my @field_name;
    while (<FH>) {
        chomp;
        $line_no++;
        my @line = split(/, */, $_);
        if ($line_no==1) {
            @field_name = @line;
        }
        else {
            my %mem;
            for (my $i=0; $i<=$#field_name; $i++) {
                $mem{$field_name[$i]} = $line[$i];
            }
            $memory_base{$line[0]} = \%mem;
        }
    }
    close FH;
}

sub extract_memory_list_from_simlog {
    my ($simlog) = @_;

    open FH, "$simlog" or die "Error:Can't open $simlog for read:$!";
    while (<FH>) {
        if (/\[ram automation\]:/) {
            chomp;
            my ($header, $instance, $apperance, $name) = split(/:/, $_);
            my ($type, $port, $dimension) = split(/_/, $name);
            my ($words, $bits) = split(/x/, $dimension);
            $memory_simlog{$name}{name} = $name;
            $memory_simlog{$name}{type}  = $type;
            $memory_simlog{$name}{port}  = $port;
            $memory_simlog{$name}{words} = $words;
            $memory_simlog{$name}{bits}  = $bits;
            $memory_simlog{$name}{apperance} = $apperance;
            push @{$memory_simlog{$name}{instances}}, $instance;
        }
    }
    close FH;

    my $simlog_csv = sprintf"%s/doc/memory/simlog.csv", $ENV{PROJECT_SRC};
    my $simlog_txt = sprintf"%s/doc/memory/simlog.txt", $ENV{PROJECT_SRC};
    open TXT, ">$simlog_txt" or die "Error:Can't open $simlog_txt for write:$!\n";
    open CSV, ">$simlog_csv" or die "Error:Can't open $simlog_csv for write:$!\n";
    print CSV "name,type,port,words,bits,bit write mask,number of instances\n";
    foreach my $name (sort keys %memory_simlog) {
        my %h = %{$memory_simlog{$name}};
        printf CSV ("tsmc_%s,%s,%s,%d,%d,0,%d\n", 
                    $name,$h{type},$h{port},$h{words},$h{bits},scalar @{$h{instances}});
        printf TXT ("%s\t%s\t%d\n", 
                    $name, $h{apperance}, scalar @{$h{instances}});
        foreach (@{$h{instances}}) {
            print TXT "\t$_\n";
        }
        print TXT "\n";
    }
    close TXT;
    close CSV;
}

sub extract_memory_list_from_csv {
    my ($csv) = @_;
    open FH, "$csv" or die "Error:Can't open $csv for read:$!";

    my @column_name;
    my $line_no = 0;

    while (<FH>) {
        chomp;
        $line_no++;
        if ($line_no == 1) {
            @column_name = split(/, */, $_);
        }
        else {
            my %h;
            my @a = split(/, */, $_);
            for (my $i=0; $i<=$#column_name; $i++) {
                $h{$column_name[$i]} = $a[$i];
            }
            my ($valid, %formatted) = &format_sp_mem(\%h);
            if ($valid) {
                &add_memory(\%formatted);
            }
            else {
                print "Bad line got:$line_no:$_\n";
            }
        }
    }
    close FH;

    if (!$output_file) {
        $output_file = $timestamp . "_batch.csv";
    }
    
    open FH, ">$output_file" or die "Error:Can't open $output_file for write:$!";
    print FH "name,type,port,words,bits,bit write size,number of instance,max freq,write toggle,read toggle,power on\n";
    foreach (sort keys %memory){
        my %h = %{$memory{$_}};
        printf FH "%s,%s,%s,%d,%d,%d,%d,%f,%f,%f,90\n",
        $h{name}, $h{type}, $h{port}, $h{words}, $h{bits}, $h{bws}, $h{tn}, $h{freq}, $h{wt}, $h{rt};
    }
    close FH;
}

sub format_sp_mem {
    my ($h_ref) = @_;
    my %h = %{$h_ref};
    my $valid = 1;

    my %formated;

    if ($h{'Ports'} =~ /rom/i) {
        $formated{type} = "rom";
    }
    else {
        $formated{type} = "ram";
    }
    
    if ($h{'Ports'} =~ /^(1p|sp|rf)/i) {
        $formated{port} = '1p';
    }
    elsif ($h{'Ports'} =~ /^2p/i) {
        $formated{port} = '2p';
    }
    elsif ($h{'Ports'} =~ /dp/i) {
        $formated{port} = 'dp';
    }
    else {
        $valid = 0;
    }

    if ($h{'Mem words'} =~ /^[0-9]+$/ &&  $h{'Mem  Word Size'} =~ /^[0-9]+$/) {
        $formated{words} = $h{'Mem words'};
        $formated{bits}  = $h{'Mem  Word Size'};
    }
    else {
        $valid = 0;
    }

    if ($h{'Bit write size (blank for no bit write)'} =~ /^[0-9]+$/ ||
        $h{'Bit write size (blank for no bit write)'} eq "") {
        $formated{bws}  = $h{'Bit write size (blank for no bit write)'};
    }
    else {
        $valid = 0;
    }

    $formated{domain} = $h{'Module'};

    $formated{wt} = $h{'write toggle (%)'};
    $formated{rt} = $h{'read toggle (%)'};
    $formated{npm} = $h{'Mem instances per module'}; # number per module
    $formated{npb} = $h{'Module instances per block'}; # number per block
    $formated{bn}  = $h{'Block number'};               # number of blocks
    $formated{tn}  = $formated{bn} * $formated{npb} * $formated{npm}; # total instances 
    $formated{freq} = $h{'Freq (Mhz)'};
    
    $formated{name} = sprintf("%s_%s_%dx%d", 
                              $formated{type}, $formated{port},
                              $formated{words}, $formated{bits});

    if ($formated{bws} =~ /[0-9]+/) {
        $formated{name} .= "_$formated{bws}";
    }


    return ($valid, %formated);
}


sub add_memory {
    my ($h_ref) = @_;
    my %h = %{$h_ref};

    if (defined $memory{$h{name}}) {
        print "Merge $h{name}: ";

        if (index($memory{$h{name}}{domain}, $h{domain}) == -1) {
            printf "Add domain '%s' to '%s', ", $h{domain}, $memory{$h{name}}{domain};
            $memory{$h{name}}{domain} .= " $h{domain}";
        }
        if ($memory{$h{name}}{freq} < $h{freq}) {
            printf "Update Freq from %d to %d, ", $memory{$h{name}}{freq}, $h{freq};
            $memory{$h{name}}{freq} = $h{freq};
        }

        printf "Total instance incremented from %d to %d\n", $memory{$h{name}}{tn}, $memory{$h{name}}{tn}+$h{tn};
        $memory{$h{name}}{tn} += $h{tn};
        
    }
    else {
        $memory{$h{name}} = \%h;
    }

}
