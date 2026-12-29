BENCHMARK ANALYSIS
==================

1. Overview
-----------
These scripts simulate long-read sequencing datasets, run MetaMaps, Centrifuge and StrainScan, and evaluate strain identification and relative abundance estimation.

2. Requirements
---------------
- Bash and standard Unix utilities (grep, awk, sed, sort).
- PBSIM with the CLR quality model, MetaMaps, Centrifuge (including centrifuge-kreport), and StrainScan with its dependencies.
- Conda environment named metamaps_env for MetaMaps.
- Python with NumPy and SciPy for abundance evaluation.
- g++ for C++ compilation.
- Reference genomes, prepared tool-specific databases, and centrifuge_translate.cc (required by the Centrifuge script; not included among these six scripts).

3. Directory structure
----------------------
Run all commands from the benchmark_analysis directory. The following layout uses repository filenames without upload suffixes such as (1).

benchmark_analysis/
  run_simulated.sh
  run_metamaps.sh
  run_centrifuge.sh
  run_strainscan.sh
  evaluate_JS-MAE.py
  evaluate_precision_recall.cc
  centrifuge_translate.cc
  reference_genomes/
  simulated_data/
    new_reads_1.txt ... new_reads_5.txt
    data1.fastq
    SP/SP1.fastq
  pbsim/data/model_qc_clr
  database/
    name                 (Centrifuge index prefix or StrainScan database path; configure separately)
    miniSeq+H/DB.fa      (with the remaining MetaMaps database files)
  StrainScan/StrainScan.py
  results/              (created by classification scripts)

4. Usage and outputs
--------------------

4.1 Read simulation (run_simulated.sh)

  bash run_simulated.sh

Prepare new_reads_1.txt through new_reads_5.txt in simulated_data/, each listing reference FASTA filenames relative to reference_genomes/. The script generates five datasets using PBSIM CLR reads at depth 10 per reference and the model_qc_clr quality model.

Outputs in simulated_data/:
  new_<i>.fastq                 Combined simulated reads.
  new_real_abundance_<i>.txt    Reference FASTA header identifiers (not numerical abundances).

Existing files with these output names are replaced. The script concatenates only sd_0001.fastq from each PBSIM run; use compatible single-record reference inputs or verify that no additional simulated read files are omitted. Equal simulation depth does not necessarily imply equal relative read abundance.

4.2 MetaMaps (run_metamaps.sh)

  bash run_metamaps.sh

Activates metamaps_env, maps simulated_data/SP/SP1.fastq against database/miniSeq+H/DB.fa using mapDirectly --all, and performs classification using the corresponding database. Output prefix: results/SPclassification_results.

4.3 Centrifuge (run_centrifuge.sh)

  bash run_centrifuge.sh

Classifies simulated_data/data1.fastq using the index prefix database/name, generates a Kraken-style report, removes spaces from the reports, compiles and runs centrifuge_translate.cc, and sorts the translated output numerically by its first column in descending order.

Main outputs in results/set7/:
  mutil_1, classfy_2              Report and classification output.
  classfy_2_krakenoutput          Kraken-style report.
  mutil_1_1, classfy_2_krakenoutput_1  Processed reports.
  centrifuge_output.txt          Translated output.
  centrifuge_output_sort.txt     Sorted translated output.

4.4 StrainScan (run_strainscan.sh)

  bash run_strainscan.sh

Processes all .fastq files directly under simulated_data/ using StrainScan.py with -b 1 and the database path database/name. Outputs are stored in results/Running_<sample>/, where the sample name is the filename before its first period. Nested FASTQ files are not processed.

Before running the classification scripts, adjust input filenames and database paths to match the intended datasets and tool-specific databases. The example input paths are not automatically linked to the simulation outputs. The Centrifuge and StrainScan database formats are different.

4.5 Relative abundance evaluation (evaluate_JS-MAE.py)

  python evaluate_JS-MAE.py abundance.csv

Input: a headerless CSV containing two rows of numeric relative abundances, with predictions in the first row and ground truth in the second row. Columns must represent the same strains in the same order. Use nonnegative normalized abundances with positive row sums and at least two columns.

Example:
  0.30,0.40,0.30
  0.333333,0.333334,0.333333

Outputs to standard output: Jensen-Shannon divergence (JS, natural logarithms) and mean absolute error (MAE).

4.6 Strain identification evaluation (evaluate_precision_recall.cc)

  g++ evaluate_precision_recall.cc -o evaluate_PR
  ./evaluate_PR ground_truth.txt prediction.txt result.txt 3

Arguments: ground-truth file, prediction file, output file, and positive integer top_n. Both input files must contain strain identifiers in the first whitespace-separated column, without headers, blank lines or duplicate identifiers. Predictions must be ranked by decreasing abundance before evaluation.

The program counts matching strain identifiers among the first top_n prediction rows and divides the count by top_n for both precision and recall. Use this fixed-top-N evaluation only when the number of true strains equals top_n and at least top_n distinct predictions are available. Precision and recall are equal under this design.

Output: one tab-separated line containing the prediction filename, precision and recall, appended to result.txt.

5. Reproducibility notes
------------------------
Prepare the required reference genomes, database indexes, input files and auxiliary code before running the scripts. Record the actual software versions, database versions and reference genome accessions used in the benchmark. These versions are not specified in the supplied scripts. Tool outputs may require additional processing to produce the evaluation input formats; that processing is not included in these six scripts.
