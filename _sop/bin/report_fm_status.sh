#!/bin/sh


source $PROJECT_SRC/scripts/bin/bash_fancy_printf.sh


earliest_sec=`date +%s`
earliest_time=`date`
latest_sec=0
latest_time=`date`

function rpt_fm_status {
    log=$1
    module_name=$2
    max_length=$3
    
    hostname=`egrep -o 'Host: [^] ]+' $log | head -n 1 | cut -d' ' -f 2`

    done_status=`egrep 'Formality Done' $log`

    start_time=`egrep '[0-9]{4}-[0-9]{2}-[0-9]{2}.*[0-9]{2}:[0-9]{2}:[0-9]{2}' $log -o | head -n 1 `
    start_sec=`date -d "$start_time" +%s`

    if [[ $start_sec -lt $earliest_sec ]]; then
        earliest_sec=$start_sec
        earliest_time=$start_time
    fi

    curr_time=`date +'%Y-%m-%d %a %H:%M:%S'`
    curr_sec=`date -d "$curr_time" +%s`

    if [ "$done_status" == "" ]; then
        latest_sec=`date +%s`
        latest_time="(now) `date`"

        elapsed_sec=$(($curr_sec-$start_sec))
        last_status=`egrep 'Status: ' $log | tail -n 1 | sed -r -e 's/Status: +//' | cut -d' ' -f 1,2`
        last_result=`egrep -o '[0-9]+F/[0-9]+A/[0-9]+P/[0-9]+U' $log | tail -n 1`
        if [[ "$last_result" == "" ]]; then
            last_result=$last_status
        fi

        print_red
        printf "%-*s %8s [%24s]" $max_length $module_name $hostname "$last_result"
        printf "   Time %02d:%02d:%02d    $start_time\n" $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60)) 
        print_default
    else
        end_time=`echo $done_status | egrep '[0-9]{4}-[0-9]{2}-[0-9]{2}.*[0-9]{2}:[0-9]{2}:[0-9]{2}' -o`
        end_sec=`date -d "$end_time" +%s`

        if [[ $end_sec -gt $latest_sec ]]; then
            latest_sec=$end_sec
            latest_time=$end_time
        fi

        elapsed_sec=$(($end_sec-$start_sec))

        fail_status=`egrep 'Verification FAILED' $log`
        pass_status=`egrep 'Verification SUCCEEDED' $log`

        if [[ "$pass_status" != "" ]]; then
            print_green
            printf "%-*s %8s [%-24s]" $max_length $module_name $hostname "Pass"
            printf "   Time %02d:%02d:%02d    $start_time $end_time \n" $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60))
        elif [[ "$fail_status" != "" ]]; then
            pass_pt=`egrep '[0-9]+ Passing compare points' $log | cut -d' ' -f 2`
            if [[ "$pass_pt" == "" ]]; then
                pass_pt=0;
            fi
            
            fail_pt=`egrep '[0-9]+ Failing compare points' $log | cut -d' ' -f 2`
            if [[ "$fail_pt" == "" ]]; then
                fail_pt=0;
            fi

            abort_pt=`egrep '[0-9]+ Aborted compare points' $log | cut -d' ' -f 2`
            if [[ "$abort_pt" == "" ]]; then
                abort_pt=0;
            fi

            unverif_pt=`egrep '[0-9]+ Unverified compare points' $log | cut -d' ' -f 2`
            if [[ "$unverif_pt" == "" ]]; then
                unverif_pt=0;
            fi

            printf -v last_result "%0dF/%0dA/%0dP/%0dU" $fail_pt $abort_pt $pass_pt $unverif_pt

            print_red
            printf "%-*s %8s [%s: %21s]" $max_length $module_name $hostname "F" $last_result
            printf "   Time %02d:%02d:%02d    $start_time $end_time\n" $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60))

        else
            last_result=`egrep -o '[0-9]+F/[0-9]+A/[0-9]+P/[0-9]+U' $log | tail -n 1`
            print_red
            printf "%-*s %8s [%s: %21s]" $max_length $module_name $hostname "I" $last_result
            printf "   Time %02d:%02d:%02d    $start_time $end_time\n" $(($elapsed_sec/3600)) $(($elapsed_sec%3600/60)) $(($elapsed_sec%3600%60))
        fi
        print_default
    fi
    
}



if [ "$1" == "" ]; then 
    dir=$PROJECT_TEST/signoff/fm
else
    dir=$1
fi


#modules=`find $dir -maxdepth 1 -type d -name "*.*__VS__*.*" | sort | sed -r -e 's/.*\/([a-z._A-Z0-9]+)$/\1/'`

# Extract module name from path
dirlevel=`echo $dir | cut -d'/' --output-delimiter=' ' -f 2- | wc -w`
modname_pos=$[ $dirlevel +2 ]
modules=`find $dir -maxdepth 1 -type d | sort | cut -d'/' -f $modname_pos`

num_of_mod=`echo $modules | wc -w`
#sleep_time=$[ $num_of_mod *3 ]
sleep_time=40


max_length=0
for m in $modules
do
    if [[ ${#m} -gt $max_length ]]; then
        max_length=${#m}
    fi
done


while [ 1 ];
do
    clear 

    echo "--------------------------------------------------"
    for m in $modules
    do 
        log=$dir/$m/log/fm.log
        if [ -f $log ]; then 
            rpt_fm_status $log $m $max_length
        fi
    done

    sleep $sleep_time
done

total_elapsed_sec=$(($latest_sec-$earliest_sec))
#printf "Total Time: %02d:%02d:%0d   %s %s\n" $(($total_elapsed_sec/3600)) $(($total_elapsed_sec%3600/60)) $(($total_elapsed_sec%3600%60)) "$earliest_time" "$latest_time" 
