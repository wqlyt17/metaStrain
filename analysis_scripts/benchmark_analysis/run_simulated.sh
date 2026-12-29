#!/usr/bin/bash

cd ./simulated_data


# 遍历 1~5
for i in {1..5}; do
    NEW_FASTQ="new_${i}.fastq"
	NEW_abundance="new_real_abundance_${i}.txt"
    READS_FILE="new_reads_${i}.txt"

    # 删除已有 fastq 文件
    [ -f "$NEW_FASTQ" ] && rm "$NEW_FASTQ"
	[ -f "$NEW_abundance" ] && rm "$NEW_abundance"

    # 遍历 new_reads_i.txt 中的每个文件
    for file in $(cat "$READS_FILE"); do
        echo "Processing $file for $NEW_FASTQ"
        
		grep "^>" ../reference_genomes/${file} | awk '{print $1}' | sed 's/^>//' >> "$NEW_abundance"
		
		pbsim --data-type CLR --depth 10 --model_qc ../pbsim/data/model_qc_clr ../reference_genomes/${file}
        
        # 合并生成的 fastq
        cat sd_0001.fastq >> "$NEW_FASTQ"

        # 删除临时文件
        rm sd_0001.fastq sd_0001.maf sd_0001.ref
    done

    echo "$NEW_FASTQ generated successfully."
done