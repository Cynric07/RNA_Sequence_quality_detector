#!/bin/bash

# Run QC on cleaned reads
# Author: Cynric Joshua Muller
# Date: 18th February 2026

# Activate environment
source /opt/anaconda3/etc/profile.d/conda.sh
conda activate qc_detective

# Create output directory
mkdir -p results/cleaned_qc

# Run FastQC on cleaned files
echo "Running FastQC on cleaned reads..."
fastqc results/cleaned_reads/*_clean_*.fastq.gz -o results/cleaned_qc/ -t 4

echo "FastQC complete!"

# Run MultiQC
echo "Running MultiQC..."
multiqc results/cleaned_qc/ -o results/cleaned_qc/ -n cleaned_multiqc_report

echo "Post-cleaning QC complete!"
echo "Compare with raw QC: results/raw_qc/raw_multiqc_report.html"