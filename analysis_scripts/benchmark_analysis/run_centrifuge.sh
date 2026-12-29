#!/usr/bin/bash


mkdir -p ./results/set7
cd ./results/set7 || exit 1


centrifuge -x ../../database/name --report-file mutil_1 -S classfy_2 -q ../../simulated_data/data1.fastq

sed "s/ //g" mutil_1 > mutil_1_1

centrifuge-kreport -x ../../database/name classfy_2 > classfy_2_krakenoutput

sed "s/ //g" classfy_2_krakenoutput > classfy_2_krakenoutput_1

g++ ../../centrifuge_translate.cc
./a.out mutil_1_1 classfy_2_krakenoutput_1 centrifuge_output.txt

sort -n -k 1 -r centrifuge_output.txt > centrifuge_output_sort.txt

