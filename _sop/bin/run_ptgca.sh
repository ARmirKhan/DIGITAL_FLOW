#!/bin/sh

wdir=$1
bsub_resource=$2
module=$3
gca_check_tcl=$4
verbose=$5

if [[ $verbose != 0 ]]; then 
    echo -ne "\033]0;$module\007"
    op='|tee -a'
else
    op='>>'
fi

hostname=`hostname`

cd signoff/ptgca/$wdir


set -o pipefail

if [[ $hostname =~ eu95t ]]; then
    bsub="bsub -P m-m1 -q interactive.q -Is  -J \"PT:$1\" -R \"$bsub_resource\"  -oo log/ptgca.log "
else
    bsub=""
fi

echo "[`date +'%Y-%m-%d %a %H:%M:%S'` ptshell $module on Host: $hostname]" | tee -a log/ptgca.log
eval $bsub pt_shell -constraints -f $gca_check_tcl

# check dc_shell exit status
if [[ -f log/ptgca.log && -f rpt/check_timing.rpt ]]; then 
#    sed -i '/^.*\/CDN$/d'                          rpt/check_timing.rpt
#    sed -i '/^.*\/SDN$/d'                          rpt/check_timing.rpt
#    sed -i '/^.*\/SE$/d'                           rpt/check_timing.rpt
    sed -i '/^.*x_cdc_synczr_1bit\/x_DFDx_0\/D$/d' rpt/check_timing.rpt
    echo -e "\n[`date +'%Y-%m-%d %a %H:%M:%S'` $wdir $hostname] PTGCA Done" | tee -a log/ptgca.log
else
    exit 1
fi
