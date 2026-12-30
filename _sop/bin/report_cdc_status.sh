#!/bin/sh

source $PROJECT_SRC/scripts/bin/bash_fancy_printf.sh

dir=$1
fail_only=$2

if [[ "$dir" == "" ]]; then
    dir=$PROJECT_TEST/signoff/cdc
fi

if [[ "$fail_only" == "" ]]; then
    fail_only='no'
fi

modules=`find $dir -maxdepth 1 -type d | sed -r -e 's#.*/([^ /]+)$#\1#'`

max_length=0
for m in $modules
do
    if [[ ${#m} -gt $max_length ]]; then
        max_length=${#m}
    fi
done

function rpt_cdc_status {
    module=$1
    log=$2

    start_time=`grep 'cdc start' $log | tail -n 1 | cut -d' ' -f 1-3`
    host=`grep 'cdc start' $log | tail -n 1 | cut -d' ' -f 8`
    if [[ "$host" == '' ]]; then
        host='--'
    fi

    start_sec=`date -d "$start_time" +%s`
    curr_time=`date +'%Y-%m-%d %a %H:%M:%S'`
    curr_sec=`date +%s`


    
    result=`grep 'Number of Reported Messages' $log | tail -n 1 | sed -r -e 's/[ (),]+/:/g' | cut -d':' -f 9,11,13`
    error=`echo $result | cut -d':' -f 1`
    warn=`echo $result | cut -d':' -f 2`
    info=`echo $result | cut -d':' -f 3`

    curr_result=`tail -n 1 $log`

    if [[ `grep 'cdc Done' $log | tail -n 1` ]]; then
        done_time=`grep 'cdc Done' $log | tail -n 1 | cut -d' ' -f 1-3`
        done_sec=`date -d "$done_time" +%s`

        elapsed_sec=$(($done_sec-$start_sec))

        if [[ "$fail_only" == 'no' ]] || [[ $error > 0 ]]; then
           print_green
           printf "%-*s: %-8s Time %02d:%02d:%02d   (%s)  " $max_length $module $host $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) "$done_time"
           if [[ $error > 0 ]]; then
               print_red
           fi
           printf "E:%-6d " $error
           print_green

           printf "W:%-6d " $warn
           print_green

           printf "I:%-6d\n" $info
           print_default
        fi
    else
        elapsed_sec=$(($curr_sec-$start_sec))

        print_yellow
        printf "%-*s: %-8s Time %02d:%02d:%02d   (%s)  " $max_length $module $host $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) "$curr_time"

        printf "Still running: `tail -n 1 $log`\n"
    fi
}
    
for m in $modules
do
    log=$dir/$m/$m.log
    if [[ -f $log ]]; then
        rpt_cdc_status $m $log
    fi
done
