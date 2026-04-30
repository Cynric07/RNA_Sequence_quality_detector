#!/bin/bash
# Clean RNA-seq reads using fastp
# Author: Cynric Joshua Muller  
# Date: 18th February 2026

# Activate environment
source /opt/anaconda3/etc/profile.d/conda.sh
conda activate qc_detective

# Create output directory
mkdir -p results/cleaned_reads

# Define sample names
samples=("sample1" "sample2" "sample3" "sample4" "sample5" "sample6")

# Clean each sample
for sample in "${samples[@]}"; do
  echo "Cleaning ${sample}..."
  
  fastp \
    -i data/raw_fastq/${sample}_R1.fastq.gz \
    -I data/raw_fastq/${sample}_R2.fastq.gz \
    -o results/cleaned_reads/${sample}_clean_R1.fastq.gz \
    -O results/cleaned_reads/${sample}_clean_R2.fastq.gz \
    --detect_adapter_for_pe \
    --qualified_quality_phred 20 \
    --unqualified_percent_limit 30 \
    --length_required 50 \
    --cut_front \
    --cut_tail \
    --cut_window_size 4 \
    --cut_mean_quality 20 \
    --html results/cleaned_reads/${sample}_fastp.html \
    --json results/cleaned_reads/${sample}_fastp.json \
    --thread 4 \
    2>&1 | tee results/cleaned_reads/${sample}_fastp.log
  
  echo "${sample} cleaning complete!"
  echo "---"
done

echo "All samples cleaned!"
echo "Check results/cleaned_reads/ for output files."