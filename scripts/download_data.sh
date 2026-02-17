#!/bin/bash

# Script to download RNA-seq data from SRA
# Author: Cynric Joshua Muller
# Date: February 17th, 2026

source ~/miniconda3/etc/profile.d/conda.sh
conda activate qc-detective

mkdir -p data/raw_fastq
cd data/raw_fastq

echo "Downloading PAO1 Sample 1 (SRX1491239)..."
fasterq-dump SRR3032168 --split-files --progress

echo "Downloading PAO1 Sample 2 (SRX1491238)..."
fasterq-dump SRR3032167 --split-files --progress

echo "Downloading PAO1 Sample 3 (SRX1491237)..."
fasterq-dump SRR3032166 --split-files --progress

echo "Downloading PAO1 Sample 4 (SRX1491236)..."
fasterq-dump SRR3032165 --split-files --progress

echo "Downloading PAO1 Sample 5 (SRX1491235)..."
fasterq-dump SRR3032164 --split-files --progress

echo "Downloading PAO1 Sample 6 (SRX1491234)..."
fasterq-dump SRR3032163 --split-files --progress

echo "All downloads complete!"
ls -lh
