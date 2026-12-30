#!/bin/sh

source $PROJECT_SRC/scripts/bin/bash_fancy_printf.sh

dir=$1
fail_only=$2

if [[ "$dir" == "" ]]; then
    dir=$PROJECT_TEST/signoff/lint_wdir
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

total_error=0
total_warning=0

function rpt_lint_status {
    module=$1
    status=$2
    log=$3

    start_time=`grep 'lint start' $log | tail -n 1 | cut -d' ' -f 1-3`
    host=`grep 'lint start' $log | tail -n 1 | cut -d' ' -f 8`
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

    if [[ "$status" == 'done' ]]; then
        if [[ "$fail_only" == 'no' ]] || [[ $(($error+$warn)) > 0 ]]; then
            done_time=`tail -n 1 $log | cut -d' ' -f 1-3`
            done_sec=`date -d "$done_time" +%s`

            elapsed_sec=$(($done_sec-$start_sec))

            print_green
            printf "%-*s: %-8s Time %02d:%02d:%02d   (%s)  " $max_length $module $host $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) "$done_time"
            if [[ $error > 0 ]]; then
                print_red
            fi
            printf "E:%-6d " $error
            print_green

            if [[ $warn > 0 ]]; then
                print_red
            fi
            printf "W:%-6d " $warn
            print_green

            printf "I:%-6d\n" $info
            print_default
        fi
 
        total_error=$(($total_error+$error))
        total_warning=$(($total_warning+$warn))
    else
        elapsed_sec=$(($curr_sec-$start_sec))

        print_red

        printf "%-*s: %-8s Time %02d:%02d:%02d   (%s)  " $max_length $module $host $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) "$start_time"
        print_default
    fi
}
    
for m in $modules
do
    log=$dir/$m.log
    if [[ -f $log ]]; then
        rpt_lint_status $m running $log
    else
        log=$dir/$m/$m.log
        if [[ -f $log ]]; then
            rpt_lint_status $m done $log
        fi
    fi
done

if [[ $total_error -gt 0 ]]; then
    exit 1
fi
