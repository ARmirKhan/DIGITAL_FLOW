#!/bin/sh


source $PROJECT_SRC/scripts/bin/bash_fancy_printf.sh

uncons_only=$2
if [[ $3 == "" ]]; then
    iwns_thre="0.00"
else
    iwns_thre=$3
fi

earliest_sec=`date +%s`
earliest_time=`date`
latest_sec=0
latest_time=`date`

function print_title {
    max_length=$1

    printf "%-*s  %8s  %10s %5s %5s %9s %11s    %8s  %8s    %23s %23s\n" $max_length 'Module' 'Host' 'Area' 'WNS' 'IWNS' 'No-IDLY' 'Uncons-EP' 'Tot-Time' 'Opt-Time' 'Start-Time' 'End-Time'
    printf "%-$(($max_length+129))s\n" '-' | sed 's/ /-/g'
}

function rpt_syn_status {
    log=$1
    module_name=$2
    max_length=$3
    draw_file=$4
    chkt_rpt=$5
    dir=$6

    hostname=`egrep -o 'Host: [^] ]+' $log | head -n 1 | cut -d' ' -f 2`

    done_status=`egrep 'Synthesis Done' $log`

    pending_status=`grep 'Synthesis Pending' $log`

    start_time=`egrep '[0-9]{4}-[0-9]{2}-[0-9]{2}.*[0-9]{2}:[0-9]{2}:[0-9]{2}' $log -o | head -n 1 `
    start_sec=`date -d "$start_time" +%s`

    if [[ $start_sec -lt $earliest_sec ]]; then
        earliest_sec=$start_sec
        earliest_time=$start_time
    fi

    curr_time=`date +'%Y-%m-%d %a %H:%M:%S'`
    curr_sec=`date -d "$curr_time" +%s`

    if [[ "$done_status" == "" && $pending_status == "" ]]; then
        latest_sec=`date +%s`
        latest_time="(now) `date`"

        elapsed_sec=$(($curr_sec-$start_sec))
        ude_timestamp=`egrep '^ude_time' $log | tail -n 1 | sed -r -e 's/ +/ /g' | cut -d' ' -f 7- | sed -r -e 's/^ +//'`
        last_status=`egrep '^ +[0-9]+:[0-9]+:[0-9]+' $log | tail -n 1 | sed -r -e 's/^ +//' | sed -r -e 's/ +/ /g' | cut -d' ' -f 1-4`

        opt_time=`echo $last_status | cut -d' ' -f 1`
        area=`echo $last_status | cut -d' ' -f 2`
        slack=`echo $last_status | cut -d' ' -f 3`
        total_slack=`echo $last_status | cut -d' ' -f 4`

        #printf "\"$module_name\" [penwidth=10,color=red,label=\"$module_name\\\\n$ude_timestamp\\\\n%02d:%02d:%02d\"]\n' $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) >> aa.gv
        printf '"%s" [penwidth=10,color=red,label="%s\\n' $module_name $module_name  >> $draw_file

        print_red
        printf "%-*s  %8s " $max_length $module_name $hostname #[%-16s]   Time %02d:%02d:%02d (%s)    $start_time " $module_name " still running" $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) $opt_time
        if [[ "$last_status" != "" ]]; then
            printf "[%16s]" $slack
            printf '%s\\n' $slack >> $draw_file
        else
            printf "[%16s]" "$ude_timestamp"
            printf '%s\\n' $ude_timestamp >> $draw_file
        fi

        printf "   %02d:%02d:%02d %-9s    $start_time \n" $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) "($opt_time)"
        printf '%02d:%02d:%02d"];\n' $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) >> $draw_file
        printf ""
        print_default

    else
        end_time=`echo $done_status | egrep '[0-9]{4}-[0-9]{2}-[0-9]{2}.*[0-9]{2}:[0-9]{2}:[0-9]{2}' -o`
        end_sec=`date -d "$end_time" +%s`

        if [[ $end_sec -gt $latest_sec ]]; then
            latest_sec=$end_sec
            latest_time=$end_time
        fi

        elapsed_sec=$(($end_sec-$start_sec))

        last_status=`egrep '^ +[0-9]+:[0-9]+:[0-9]+' $log | tail -n 1 | sed -r -e 's/^ +//' | sed -r -e 's/ +/ /g' | cut -d' ' -f 1-3 `
        opt_time=`echo $last_status | cut -d' ' -f 1`
        area=`echo $last_status | cut -d' ' -f 2`
        slack=`echo $last_status | cut -d' ' -f 3`
        int_timing_rpt=`ls $dir/$module_name/rpt/ -I timing.input_to_output -I timing.input_to_reg -I timing.reg_to_output -I timing.overall.rpt | grep "^timing" | sed "s:^:$dir/$m/rpt/:"`
        if [[ $int_timing_rpt == "" ]]; then
            int_slack=""
        else
            int_slack=`grep '(VIOLATED)' $int_timing_rpt | sed 's/^.*(VIOLATED)\s\+//g' | sort | tail -n 1 | sed 's/^-//g'`
        fi

        if [[ $int_slack == "" ]]; then
            int_slack="0.00"
        fi

        if [[ $uncons_only == 1 ]] || [[ $iwns_thre != "0.00" ]]; then
            is_opt_blk=`make -f project/Makefile signoff_macro/is_opt_blk module=$module_name`

            if [[ $is_opt_blk == 1 ]]; then
                skip_timing=0
            else
                skip_timing=1
            fi
        fi

        if [[ -f $chkt_rpt ]]; then
            if [[ `egrep 'Warning: The following input ports have no clock_relative delay specified' $chkt_rpt` ]]; then
                no_idly=2
            else
                no_idly=0
            fi

            if [[ `egrep 'Warning: The following end-points are not constrained for maximum delay' $chkt_rpt` ]]; then
                uncons_ep_err=2
            else
                uncons_ep_err=0
            fi
        else
            no_idly=1
            uncons_ep_err=1
        fi

        need_print=1

        if [[ $uncons_only == 1 ]] && [[ $iwns_thre != "0.00" ]]; then
            if [[ $no_idly == 0 ]] && [[ $uncons_ep_err == 0 ]] && [[ `expr $int_slack \<= $iwns_thre` == 1 ]] || [[ $skip_timing == 1 ]]; then
                need_print=0
            fi
        else 
            if [[ $uncons_only == 1 ]]; then
                if [[ $no_idly == 0 ]] && [[ $uncons_ep_err == 0 ]] || [[ $skip_timing == 1 ]]; then
                    need_print=0
                fi
            else 
                if [[ $iwns_thre != "0.00" ]]; then
                    if [[ `expr $int_slack \<= $iwns_thre` == 1 ]] || [[ $skip_timing == 1 ]]; then
                        need_print=0
                    fi
                fi
            fi
        fi

        if [[ $need_print == 1 ]]; then
            printf '"%s" [penwidth=10,' $module_name  >> $draw_file

            if [[ $pending_status == "" ]]; then
                print_green
                printf 'color=darkgreen,' >> $draw_file
            else
                print_yellow
                printf 'color=yellow,' >> $draw_file
            fi

            printf "%-*s  %8s " $max_length $module_name $hostname
            if [[ "$last_status" == "" ]]; then
                printf "[%10s %5s %5s %9s %11s ]  " "--" "--" "--" "--" "--"
                printf 'label="%s\\n%s\\n' $module_name "--" >> $draw_file
            else
                printf "[%10s " $area
                if [[ "$slack" != "0.00" ]]; then
                    print_red
                    printf "%5s " $slack
                    printf 'fontcolor=red,' >> $draw_file
                else
                    printf "%5s " $slack
                fi
                printf 'label="%s\\n%s\\n' $module_name $slack >> $draw_file
                
                if [[ `expr $int_slack \> $iwns_thre` == 1 ]]; then
                    print_red
                    printf "%5s " $int_slack
                else
                    print_green
                    printf "%5s " "0.00"
                fi

                if [[ $no_idly == 2 ]]; then
                    print_red
                    printf "%9s " "Yes"
                else
                    if [[ $no_idly == 1 ]]; then
                        print_yellow
                        printf "%9s " "N/A"
                    else
                        print_green
                        printf "%9s " "No"
                    fi
                fi

                if [[ $uncons_ep_err == 2 ]]; then
                    print_red
                    printf "%11s " "Yes"
                else
                    if [[ $uncons_ep_err == 1 ]]; then
                        print_yellow
                        printf "%11s " "N/A"
                    else
                        print_green
                        printf "%11s " "No"
                    fi
                fi

                if [[ $pending_status == "" ]]; then
                    print_green
                else
                    print_yellow
                fi

                printf "]  "
            fi

            printf " %02d:%02d:%02d %-9s    $start_time $end_time\n" $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) "($opt_time)"
            printf '%02d:%02d:%02d"];\n' $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) >> $draw_file

        fi
    fi

    print_default
}


gthumb_started=0

if [[ "$1" == "" ]]; then
    echo "Must provide module name to report!!"
else
    dir=$PROJECT_TEST/signoff/syn

    # Extract module name from path
    # dirlevel=`echo $dir | cut -d'/' --output-delimiter=' ' -f 2- | wc -w`
    # modname_pos=$[ $dirlevel +2 ]
    # modules=`find $dir -maxdepth 1 -type d | sort | cut -d'/' -f $modname_pos`

    cd $dir/../..

    mkdir -p signoff/draw_synblk/$1
    modules=`make -f project/Makefile signoff_macro/get_all_syn_target module="$1"`
    num_of_mod=`echo $modules | wc -w`
    #sleep_time=$[ $num_of_mod *2 ]
    sleep_time=40

    # Determine the longest module name
    max_length=0
    for m in $modules
    do
        if [[ ${#m} -gt $max_length ]]; then
            max_length=${#m}
        fi
    done

    gv_status_file=signoff/draw_synblk/$1.gv.status 

    make -f project/Makefile draw_synblk module=$1 gen_gv_only=1

    last_time=0

    while [ 1 ];
    do
        rm -f $gv_status_file
        clear
        #echo "--------------------------------------------------"
        print_title $max_length
        rm -f 
        for m in $modules
        do 
            log=$dir/$m/log/compile.log
            chkt_rpt=$dir/$m/rpt/check_timing.mapped.rpt
            if [ -f $log ]; then 
                rpt_syn_status $log $m $max_length $gv_status_file $chkt_rpt $dir
            fi
        done

        rm -f signoff/draw_synblk/$1/$1.gv
        cat signoff/draw_synblk/$1.gv.start >> signoff/draw_synblk/$1/$1.gv
        cat signoff/draw_synblk/$1.gv.body >> signoff/draw_synblk/$1/$1.gv
        cat signoff/draw_synblk/$1.gv.status >> signoff/draw_synblk/$1/$1.gv
        cat signoff/draw_synblk/$1.gv.end >> signoff/draw_synblk/$1/$1.gv
        dot -Tjpeg -O signoff/draw_synblk/$1/$1.gv

        current_time=`date +%s`
        suffix=`date +%Y_%m_%d_%H_%M_%S`
        current_date=`date`
        if [[ $(($last_time+600)) -lt $current_time ]]; then
            convert signoff/draw_synblk/$1/$1.gv.jpeg -annotate +10+20 "$current_date" signoff/draw_synblk/$1/$1.gv.$suffix.jpeg
            last_time=$current_time
        fi
        
        if [[ $gthumb_started == 0 ]]; then
            gthumb signoff/draw_synblk/$1/$1.gv.jpeg &
            gthumb_started=1
        fi
        # total_elapsed_sec=$(($latest_sec-$earliest_sec))
        # printf "Total Time: %02d:%02d:%0d   %s %s\n" $(($total_elapsed_sec/3600)) $(($total_elapsed_sec%3600/60)) $(($total_elapsed_sec%3600%60)) "$earliest_time" "$latest_time" 

        sleep $sleep_time
    done
fi

