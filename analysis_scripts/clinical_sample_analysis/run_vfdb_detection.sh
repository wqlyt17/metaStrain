#!/bin/bash

mkdir -p ./results/vfdb

data_dir="./sample_data"

for fq in "${data_dir}"/*.fastq
do
    sample=$(basename "$fq" .fastq)
    out_dir="./results/vfdb/${sample}"
    mkdir -p "$out_dir"

    prodigal -i "./results/assembly/${sample}/assembly.fasta" \
        -a "${out_dir}/proteins.faa" \
        -d "${out_dir}/genes.fna" -p meta

    diamond blastp --query "${out_dir}/proteins.faa" \
        --db ./database/vfdb/VFDB_core \
        --out "${out_dir}/vfdb_raw.txt" \
        --outfmt 6 --evalue 1e-5 --threads 32
done
