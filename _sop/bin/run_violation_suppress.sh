#!/bin/sh

if [ "$1" == "" ]; then
  base_dir=$PROJECT_TEST/signoff/syn
else
  base_dir=$1
fi

if [ "$2" == "" ]; then
  modules='tdb rdm rdb tdm'
else
  modules=$2
fi

if [ "$3" == "" ]; then
  nworst=2
else
  nworst=$3
fi

if [ "$4" == "" ]; then
  verbose=1
else
  verbose=$4
fi

if [[ $verbose != 0 ]]; then 
    op='| tee -a'
else
    op='>>'
fi

for m in $modules
do
  echo -ne "\033]0;$m\007"

  cd $PROJECT_TEST
  # change to synthesis directory and check execution pemission
  if [ ! -x "$base_dir/$m" ]; then
    echo "Error: need write pemission to directory $base_dir/$m!"
    exit 1
  fi
  cd $base_dir/$m

  # use auto path group script to run an increamental compile
  echo -e "\n+++++ [`date +'%Y-%m-%d %a %H:%M:%S'`] DC increamental compile started +++++" | tee -a $PROJECT_TEST/signoff/timing_violation_rpt/$m/run.log
  eval dc_shell -f $PROJECT_SRC/verif/common/UVE/signoff_flow/tcl/dc_autopg_inc_compile.tcl $op $PROJECT_TEST/signoff/timing_violation_rpt/$m/run.log
  echo -e "\n+++++ [`date +'%Y-%m-%d %a %H:%M:%S'`] DC increamental compile finished +++++" | tee -a $PROJECT_TEST/signoff/timing_violation_rpt/$m/run.log

  cp .synopsys_dc.setup .synopsys_pt.setup
  # to set clock uncertainty in pt_shell as well
  sed -i 's/\( \+if {\$::synopsys_program_name eq \)"dc_shell"}/\1"pt_shell"\}/g' .synopsys_pt.setup

  # re-new log directory for current module
  rm -rf $PROJECT_TEST/signoff/timing_violation_rpt/$m
  mkdir -p $PROJECT_TEST/signoff/timing_violation_rpt/$m
  
  echo -e "\n+++++ [`date +'%Y-%m-%d %a %H:%M:%S'`] PT violation report started +++++" | tee -a $PROJECT_TEST/signoff/timing_violation_rpt/$m/run.log

  log_dir_opt="set log_dir $PROJECT_TEST/signoff/timing_violation_rpt/$m"
  nworst_opt="set nworst $nworst"

  eval pt_shell -x '"$log_dir_opt; $nworst_opt"' -f $PROJECT_SRC/verif/common/UVE/signoff_flow/tcl/pt_rpt_vio_path.tcl $op $PROJECT_TEST/signoff/timing_violation_rpt/$m/run.log

  echo -e "\n+++++ [`date +'%Y-%m-%d %a %H:%M:%S'` $m] PT violation report finished +++++" | tee -a $PROJECT_TEST/signoff/timing_violation_rpt/$m/run.log
done
