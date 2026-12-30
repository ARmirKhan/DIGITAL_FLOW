#!/bin/sh

wdir=$1
bsub_resource=$2
module=$3
sdc_check_tcl=$4
verbose=$5

if [[ $verbose != 0 ]]; then 
    echo -ne "\033]0;$module\007"
    op='|tee -a'
else
    op='>>'
fi

hostname=`hostname`

cd signoff/ptshell/$wdir


set -o pipefail

if [[ $hostname =~ alimocsh ]]; then
    bsub="bsub -Is -J \"PT:$1\" -R \"$bsub_resource\""
else
    bsub=""
fi

echo "[`date +'%Y-%m-%d %a %H:%M:%S'` ptshell $module on Host: $hostname]" | tee -a log/ptchk.log
eval $bsub $SNPS_DIR/prime/$PT_VER/bin/pt_shell -file $sdc_check_tcl $op log/ptchk.log

# check dc_shell exit status
if [[ -f log/ptchk.log && -f rpt/check_timing.rpt ]]; then 
#    sed -i '/^.*\/CDN$/d'                          rpt/check_timing.rpt
#    sed -i '/^.*\/SDN$/d'                          rpt/check_timing.rpt
#    sed -i '/^.*\/SE$/d'                           rpt/check_timing.rpt
    sed -i '/^.*x_cdc_synczr_1bit\/x_DFDx_0\/D$/d' rpt/check_timing.rpt
    echo -e "\n[`date +'%Y-%m-%d %a %H:%M:%S'` $wdir $hostname] PTCHK Done" | tee -a log/ptchk.log
else
    exit 1
fi
