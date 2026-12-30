#!/bin/sh
syn_base=$1
bsub_resource=$2
module=$3
dc_shell=$4
dc_tcl=$5
log=$6
verbose=$7

# echo $syn_base
# echo $module
# echo $dc_shell
# echo $dc_tcl
# echo $verbose

if [[ $verbose == 1 ]]; then 
    echo -ne "\033]0;$module\007"
    op='|tee -a'
else
    op='>>'
fi

wdir=$syn_base/$module
cd $wdir

set -o pipefail

hostname=`hostname`

# if [[ $hostname =~ alimocsh ]]; then
#     bsub="bsub -Is -R \"$bsub_resource\""
# else
#     bsub=""
# fi

#bsub="bsub -Is -R \"$bsub_resource\""
bsub="bsub -Is"

echo -e "[`date +'%Y-%m-%d %a %H:%M:%S'` $module on Host: $hostname]\n" | tee -a $log
#echo $bsub $dc_shell -f $dc_tcl $op $log
#eval $bsub $dc_shell -f $dc_tcl $op $log
echo $bsub -oo $log $dc_shell -f $dc_tcl 
eval $bsub -oo $log $dc_shell -f $dc_tcl


status=$?




# check dc_shell exit status
if [[ $status == 0 ]]; then 
    echo -e "\n[`date +'%Y-%m-%d %a %H:%M:%S'` $wdir] $dc_tcl Done on $hostname" | tee -a $log
    mv command.log log/
    mv filenames.log log/
    echo ""
else
    exit 1
fi
