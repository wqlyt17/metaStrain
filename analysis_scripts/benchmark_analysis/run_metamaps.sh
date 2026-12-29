#!/bin/bash

source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate metamaps_env

export LD_LIBRARY_PATH=$CONDA_PREFIX/lib:$LD_LIBRARY_PATH

mkdir -p ./results

metamaps mapDirectly --all \
    -r ./database/miniSeq+H/DB.fa \
    -q ./simulated_data/SP/SP1.fastq \
    -o ./results/SPclassification_results

metamaps classify \
    --mappings ./results/SPclassification_results \
    --DB ./database/miniSeq+H
