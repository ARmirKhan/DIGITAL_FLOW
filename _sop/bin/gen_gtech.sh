#!/bin/sh

module=$1
dc_shell=$2
dc_tcl=$3
golden_dc_warning=$4
verbose=$5

if [[ $verbose != 0 ]]; then 
    echo -ne "\033]0;$module\007"
    op='|tee -a'
else
    op='>>'
fi

cd signoff/gtech/$module

eval $dc_shell -f $dc_tcl $op log/compile.log

# check dc_shell exit status
if [[ $? == 0 ]]; then 
    echo -e "\n[`date +'%Y-%m-%d %a %H:%M:%S'` $module] Synthesis Done" | tee -a log/compile.log
    grep -Hn 'LINT-' rpt/check_*.mapped.rpt | egrep -v -f $golden_dc_warning > log/lint_warning.log
    rm -rf log/dc_log_html
    snapshot_dir=`egrep -o '\.DC_log_snapshot_[^/]+' $module.html`
    cp -r $snapshot_dir log/dc_log_html
    sed -r -e "s/$snapshot_dir/dc_log_html/" $module.html > log/$module.html
    rm -rf .DC_log_snapshot_*
    rm -rf $module*.html*
    mv command.log log/
    mv filenames.log log/
    echo ""
else
    exit 1
fi
