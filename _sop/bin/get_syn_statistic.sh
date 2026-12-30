#!/bin/sh

pushd .

cd /regress/sp_regress/xinmeng/wd/deliver/

printf "module,MUX,DFF,cell,net,register,area\n"

for d in no_mux infer_mux force_mux mb_no_mux mb_infer_mux mb_force_mux 
do
    mux_style=`echo $d | sed -r -e 's/^mb_//'`
    if [[ $d =~ '^mb_' ]]; then
        dff_style='multibit'
    else
        dff_style='single'
    fi

    cd $d/signoff/syn/

    for m in `ls`
    do
        if [[ -e $m/rpt/all_register.rpt ]] && [[ -e $m/rpt/report_area.rpt ]]; then
            cell_net_reg=`tail -n 1 $m/rpt/all_register.rpt |sed -r -e 's/ //g' `
            cell=`echo $cell_net_reg|cut -d',' -f 1`
            net=`echo $cell_net_reg|cut -d',' -f 2`
            reg=`echo $cell_net_reg|cut -d',' -f 3`

            area=`grep 'Total cell area:' $m/rpt/report_area.rpt | sed -r -e 's/.*: +//'`

            printf "%s,%s,%s,%d,%d,%d,%s\n" $m $mux_style $dff_style $cell $net $reg $area
        fi
    done

    cd ../../..
done

popd
        
