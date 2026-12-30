#!/bin/sh

module=$1
fm_tcl=$2
bsub_resource=$3
verbose=$4

# if [[ $verbose != 0 ]]; then 
#     echo -ne "\033]0;$module\007"
#     op='|tee -a'
# else
#     op='>>'
# fi

set -o pipefail
hostname=`hostname`

cd signoff/fm/$module

log=log/fm.log

if [[ $hostname =~ eu95t ]]; then
#    bsub="bsub -Is -oo $log -R \"$bsub_resource\""
    bsub="bsub -P m-m1 -q mbe_short.q -K -oo $log -R \"$bsub_resource\""
else
    bsub=""
fi



echo -e "[`date +'%Y-%m-%d %a %H:%M:%S'` $module on Host: $hostname]\n" | tee -a log/fm.log
echo $bsub fm_shell -f $fm_tcl
eval $bsub fm_shell -f $fm_tcl


# check dc_shell exit status
if [[ $? == 0 ]]; then 
    echo -e "\n[`date +'%Y-%m-%d %a %H:%M:%S'` signoff/fm/$module] Formality Done on $hostname" | tee -a log/fm.log
    mv *.log log/
    echo ""
else
    exit 1
fi
