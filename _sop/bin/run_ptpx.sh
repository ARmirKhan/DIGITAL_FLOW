#!/bin/sh

wdir=$1
module=$2
ptpx_tcl=$3
verbose=$4

if [[ $verbose != 0 ]]; then 
    echo -ne "\033]0;$module\007"
    op='|tee -a'
else
    op='>>'
fi

cd signoff/ptpx/$wdir


set -o pipefail
eval pt_shell -f $ptpx_tcl $op log/ptpx.log
status=$?

# check dc_shell exit status
if [[ $status == 0 ]]; then 
    echo -e "\n[`date +'%Y-%m-%d %a %H:%M:%S'` $wdir] PTPX Done" | tee -a log/ptpx.log
    echo ""
else
    exit 1
fi
