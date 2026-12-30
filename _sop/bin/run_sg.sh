#!/bin/sh

module=$1
verbose=$2
type=$3
lib_name=$4
sglib_name=$5

echo -ne "\033]0;$module $type\007"
if [ $verbose != 0 ]; then 
    op='| tee -a $module.log'
else
    op='>> $module.log'
fi

hostname=`hostname`

if [ $type == lint ]; then
    cd signoff/lint
    echo `date +'%Y-%m-%d %a %H:%M:%S'` $module lint start on $hostname | tee -a $module.log
elif [ $type == cdc ] || [ $type == sdc2sgdc ]; then
    cd signoff/cdc/$module
    echo `date +'%Y-%m-%d %a %H:%M:%S'` $module cdc start on $hostname | tee -a $module.log
    ln -sf $PROJECT_SRC project
elif [ $type == sglib ]; then
    cd project/cdc/sglib/wdir
    ln -sf $PROJECT_SRC project
else
    echo "ERROR: unknown Spyglass run type '$type'" | tee -a $module.log
    exit 1
fi

if [[ $hostname =~ alimocsh ]]; then
    bsub="bsub -Is "
else
    bsub=""
fi


if [ $type == sglib ]; then
    eval $bsub spyglass_lc -gateslib $4 -outsglib $5 $op
elif [ $type == cdc ]; then
    eval $bsub sg_shell < .$module.cdc.tcl $op
elif [ $type == sdc2sgdc ]; then
    eval $bsub sg_shell < .$module.sdc2sgdc.tcl $op
else
    eval $bsub sg_shell < .$module.tcl $op
fi

# check sg_shell exit status
if [ $? == 0 ]; then
    if [ $type == sglib ]; then
        echo -e "\n*** SGLIB $5 has been created/updated ***" | tee -a $module.log
    else
      echo -e "\n`date +'%Y-%m-%d %a %H:%M:%S'` $module $type Done" | tee -a $module.log
      if [ $type == lint ]; then
          mv $module.log $module/
          #mkdir -p ../lint/$module > /dev/null
          #rsync -arv $module/consolidated_reports/ ../lint/$module/consolidated_reports/ > /dev/null
          #rsync -arv $module/$module.log ../lint/$module/$module.log > /dev/null
          err_cnt=$((`egrep -o '[0-9]+ Fatals, +[0-9]+ Errors, +[0-9]+ Warnings' $module/$module.log | tail -1 | sed -r -e 's/, +/ /g' | cut -d' ' -f "1 3 5" --output-delimiter '+'`))
          err_cnt_wo_warning=$((`egrep -o '[0-9]+ Fatals, +[0-9]+ Errors' $module/$module.log | tail -1 | sed -r -e 's/, +/ /g' | cut -d' ' -f "1 3" --output-delimiter '+'`))
          if [ $err_cnt_wo_warning != 0 ]; then
              exit 1
          fi
      fi
    fi
else
    exit 1
fi
