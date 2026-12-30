#!/bin/sh

wdir=$1
module=$2
dc_shell=$3
dc_tcl=$4
verbose=$5

if [[ $verbose != 0 ]]; then 
    echo -ne "\033]0;$module\007"
    op='|tee -a'
else
    op='>>'
fi

cd $wdir

hostname=`hostname`


set -o pipefail
echo -e "[`date +'%Y-%m-%d %a %H:%M:%S'` vg_stat $module on Host: $hostname]\n" | tee log/statistic.log
eval $dc_shell -f $dc_tcl $op log/statistic.log
status=$?




# check dc_shell exit status
if [[ $status == 0 ]]; then 
    echo -e "\n[`date +'%Y-%m-%d %a %H:%M:%S'` $wdir] Statistics Done" | tee -a log/statistic.log
    rm -rf .DC_log_snapshot_*
    rm -rf $module*.html*
    rm -f command.log
    rm -f filenames.log
    echo ""
else
    rm -f rpt/report_area.rpt
    exit 1
fi
