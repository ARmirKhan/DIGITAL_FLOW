#!/bin/sh

mkdir -p rpt
echo "cell,count" > rpt/cell_statistic.csv
egrep '^[A-Z_0-9]+ ' $1 | sed -r -e 's/ +/ /g' | cut -d' ' -f 1,4 | sed -r -e 's/_X[0-9]N_[A-Z0-9]+ /,/' >> rpt/cell_statistic.csv

