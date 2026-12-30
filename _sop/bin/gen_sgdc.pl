#! /usr/bin/perl

open FH1, $seedsgdc_file or die "Can't open $seedsgdc_file for read!\n";

while (<FH1>) {
  chomp;

  # cat $sdc2sgdc_file
  if (/^sdc2sgdc$/) {
    open FH2, $sdc2sgdc_file or die "Can't open $sdc2sgdc_file for read!\n";

    while(<FH2>) {
      print $_;
    }

    close FH2;
  # substitue param_keys with param_values for sgdc_proc in $comsgdc_file
  } elsif (/^common_sgdc:\s+(\w+)\s+([\d\D]+)$/) {
    my $sgdc_proc = $1;
    my @param_values = split /\s+/, $2;
    my $subst = 0;
    my $sync_mux_clk = 0;
    my $sync_mux_clk_dom = 0;
    my @new_clk_lst = ();
    my @clk_lst = ();

    open FH2, $comsgdc_file or die "Can't open $seedsgdc_file for read!\n";

    while (<FH2>) {
      chomp;
      if (/^Start: $sgdc_proc\s+{([\s\S]+)}$/) {
        $subst = 1;
        @param_keys = split /\s+/, $1;
        if (@param_keys != @param_values) {
          die "param_keys has different length with param_values!\nparam_keys: @param_keys\nparam_values: @param_values\n";
        }
      } elsif (/^End: $sgdc_proc$/) {
        $subst = 0;
      }

      if ($subst) {
        s/^\s+|\s+$//g;

        # sync_mux_clk: space-seperated-clock-list
        # will be substituted as:
        # clock -name $last-clock-in-the-list
        # cdc_false_path -from_type clock -from $every-clock-in-the-list -to_type -to $last-clock-in-the-list
        # cdc_false_path -from_type clock -from $last-clock-in-the-list -to_type -to $every-clock-in-the-list
        if (/^sync_mux_clk:\s+([\w\W]+)$/ || $sync_mux_clk) {
          if ($sync_mux_clk) {
            @new_clk_lst = split /\s+/, $_;
          } else {
            @new_clk_lst = split /\s+/, $1;
          }

          if ($new_clk_lst[-1] eq '\\') {
            pop @new_clk_lst;
            push @clk_lst, @new_clk_lst;
            $sync_mux_clk = 1;
          } else {
            $sync_mux_clk = 0;
            push @clk_lst, @new_clk_lst;
            $_ = "clock -name $clk_lst[-1]\n";
            for (my $i=0; $i < @clk_lst-1; $i++) {
              $_ .= "cdc_false_path -from_type clock -from $clk_lst[$i] -to_type clock -to $clk_lst[-1]\n";
              $_ .= "cdc_false_path -from_type clock -from $clk_lst[-1] -to_type clock -to $clk_lst[$i]\n";
            }
            @clk_lst = ();
          }
        }

        # sync_mux_clk: space-seperated-clock-list mux-clock-domain
        if (/^sync_mux_clk_dom:\s+([\w\W]+)$/ || $sync_mux_clk_dom) {
          if ($sync_mux_clk_dom) {
            @new_clk_lst = split /\s+/, $_;
          } else {
            @new_clk_lst = split /\s+/, $1;
          }
          if ($new_clk_lst[-1] eq '\\') {
            pop @new_clk_lst;
            push @clk_lst, @new_clk_lst;
            $sync_mux_clk_dom = 1;
          } else {
            $sync_mux_clk_dom = 0;
            push @clk_lst, @new_clk_lst;
            $_ = "clock -name $clk_lst[-2] -domain $clk_lst[-1]\n";
            for (my $i=0; $i < @clk_lst-2; $i++) {
              $_ .= "cdc_false_path -from_type clock -from $clk_lst[$i] -to_type clock -to $clk_lst[-2]\n";
              $_ .= "cdc_false_path -from_type clock -from $clk_lst[-2] -to_type clock -to $clk_lst[$i]\n";
            }
            @clk_lst = ();
          }
        }

        if (!$sync_mux_clk && !$sync_mux_clk_dom) {
          my $i = 0;
          foreach my $key (@param_keys) {
            s/\${$key}/$param_values[$i]/g;
            $i = $i+1;
          }

          if (!(/^Start:/ || /^End:/)) {
            print "$_\n";
          }
        }
      }
    }

    close FH2;
  # copy the line in $seedsgdc_file
  } else {
    print "$_\n";
  }
}
