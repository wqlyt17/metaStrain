#!/usr/bin/bash

mkdir -p ./results
cd ./results || exit 1


for file in ../simulated_data/*.fastq
do
    filename=$(basename "$file")
    data=${filename%%.*}

    python ../StrainScan/StrainScan.py \
        -i "$file" \
        -d ../database/name \
        -b 1 \
        -o "./Running_${data}"
done


