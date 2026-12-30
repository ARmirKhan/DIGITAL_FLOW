#!/usr/bin/bash

tmux set-option -s renumber-window off

win_id=30

declare -A task

date=`date +%m%d`

task[fm8_vcs]="rm -rf intel_fm8/vcs_sim_rtl/* intem_fm8/vericom/avs_top; "
task[fm8_vcs]+="make vlogan_elab encrypt_rtl module=avs_top flow_cfg=intel_fm8 output_dir=intel_fm8/vcs_sim_rtl bsub_mode=sync -j 2; "
task[fm8_vcs]+="cp -r intel_fm8/vcs_sim_rtl fm8_vcs_sim_rtl_$date; "
task[fm8_vcs]+="tar zcvf fm8_vcs_sim_rtl_${date}.tar.gz fm8_vcs_sim_rtl_$date; "
task[fm8_vcs]+="rm -rf fm8_vcs_sim_rtl_$date; "

task[fm8_quartus]="make quartus_syn module=avs_top flow_cfg=intel_fm8; "
task[fm8_quartus]+="gzip intel_fm8/quartus/avs_top/resynthesis/avs_top.root_partition.vqm -c > avs_top_${date}.root_partition.vqm.gz; "

task[fm8_vcst]="make vc_lint vc_rdc module=avs_top flow_cfg=intel_fm8 -j 100 bsub_mode=sync; "



task[dm6_vcs]="rm -rf intel_dm6/vcs_sim_rtl/* intem_dm6/vericom/avs_top; "
task[dm6_vcs]+="make vlogan_elab encrypt_rtl module=avs_top flow_cfg=intel_dm6 output_dir=intel_dm6/vcs_sim_rtl bsub_mode=sync; "
task[dm6_vcs]+="cp -r intel_dm6/vcs_sim_rtl dm6_vcs_sim_rtl_$date; "
task[dm6_vcs]+="tar zcvf dm6_vcs_sim_rtl_${date}.tar.gz dm6_vcs_sim_rtl_$date; "
task[dm6_vcs]+="rm -rf dm6_vcs_sim_rtl_$date; "

task[dm6_etools]="make etools_syn module=avs_top flow_cfg=intel_dm6; "

task[dm6_vcst]="make vc_lint vc_rdc module=avs_top flow_cfg=intel_dm6 -j 100 bsub_mode=sync; "

task[dm6_synenc]="make synenc_rtl module=avs_top flow_cfg=intel_dm6 output_dir=intel_dm6/synenc_rtl -j 3 bsub_mode=sync; "
task[dm6_synenc]+="cp -r intel_dm6/synenc_rtl synenc_rtl_$date; "
task[dm6_synenc]+="tar zcvf synenc_rtl_${date}.tar.gz synenc_rtl_${date}; "
task[dm6_synenc]+="rm -rf synenc_rtl_${date}; "




task[vu5p_vcs]="rm -rf xilinx_vu5p/vericom/avs_top; "
task[vu5p_vcs]+="make vlogan_elab module=avs_top flow_cfg=xilinx_vu5p; "

task[vu5p_vcst]="make vc_lint vc_rdc module=avs_top flow_cfg=xilinx_vu5p -j 100 bsub_mode=sync; "


for t in `echo ${!task[@]} | xargs -n1 | sort | xargs`
do
    target_pane=`tmux new-window -d -t :$win_id -n $t -k -P`
    echo "-- $t $target_pane: ${task[$t]}"
    tmux set-option -t $target_pane pane-border-format "${task[$t]}"
    tmux send-key -t $target_pane "source setup.csh" Enter
    tmux send-key -t $target_pane cdt Enter
    tmux send-key -t $target_pane "${task[$t]}" Enter
    win_id=$(( $win_id + 1))
done
