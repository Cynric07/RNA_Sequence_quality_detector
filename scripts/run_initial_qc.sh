#!/bin/bash

# Run FastQC on raw sequencing data
# Author: Cynric Joshua Muller
# Date: 17 February 2026

# Activate environment
source /opt/anaconda3/etc/profile.d/conda.sh
conda activate qc_detective

# Create output directory
mkdir -p results/raw_qc

# Run FastQC on all raw FASTQ files
echo "Running FastQC on raw data..."
fastqc data/raw_fastq/*.fastq.gz -o results/raw_qc/ -t 4

echo "FastQC complete!"

# Run MultiQC to aggregate reports
echo "Running MultiQC..."
multiqc results/raw_qc/ -o results/raw_qc/ -n raw_multiqc_report

echo "QC analysis complete! Check results/raw_qc/ for reports."
