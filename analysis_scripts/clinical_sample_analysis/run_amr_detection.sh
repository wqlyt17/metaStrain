#!/bin/bash

mkdir -p ./results/amr ./results/assembly

data_dir="./sample_data"

for fq in "${data_dir}"/*.fastq
do
    sample=$(basename "$fq" .fastq)

    flye --nano-raw "$fq" --meta --threads 32 \
        --out-dir "./results/assembly/${sample}"

    amrfinder -n "./results/assembly/${sample}/assembly.fasta" \
        -o "./results/amr/${sample}_AMR.tsv" \
        --database ./database/amrfinder/2026-05-15.1
done
