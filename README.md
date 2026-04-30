# Sequence Quality Assessment and Analysis

**Dataset:** PRJNA304652 — *Pseudomonas aeruginosa* PAO1 under Elevated Temperature

------------------------------------------------------------------------

## Summary

During the analysis of RNA-seq data from *Pseudomonas aeruginosa* stress response experiments, several issues were identified during the initial processing stages. Quality control assessment indicated that the sequencing itself performed well, with no major problems in read quality or instrument performance. However, further inspection revealed substantial issues related to library preparation. In particular, the datasets exhibited extremely high duplication levels (approximately 93–98%), which are consistent with heavy ribosomal RNA (rRNA) contamination. This suggests that the rRNA depletion step during library preparation was largely unsuccessful, resulting in a large proportion of reads originating from rRNA rather than messenger RNA. Despite this limitation, the reads were cleaned and quality-checked, and the dataset remains suitable for alignment-based analysis, with the caveat that the high rRNA content may reduce the effective coverage of protein-coding transcripts.

------------------------------------------------------------------------

## Repository Structure

```         
project/
├── data/
│   └── dataset_info.md.                         ← Information about the dataset
└── presentation/
├── README.md
├── reports/
│   ├── before_after_comparison.md               ← Visual comparison
│   ├── cleaning_summary.md                      ← Before/after statistics
│   ├── diagnosis_report.md                      ← Full diagnosis report
│   ├── inital_qc_observatoins.md                ← Initial QC findings
│   └── recommendations.md                       ← Actionable recommendations
├── scripts/
│   ├── clean_reads.sh                           ← fastp cleaning
│   ├── data/
│   │   └── raw_fastq/
│   ├── download_data.sh                         ← Download from NCBI SRA
│   ├── post_cleaning_qc.sh                      ← FastQC + MultiQC on cleaned reads
│   ├── results/
│   │   ├── cleaned_qc/
│   │   │   ├── cleaned_multiqc_report.html.     ← Post-cleaning QC report
│   │   │   └── ... (FastQC reports for cleaned reads)
│   │   ├── cleaned_reads/                       ← fastp-cleaned FASTQ files
│   │   └── figures/.                            ← Screenshots from MultiQC report
│   │   ├── raw_qc/
│   │   │   ├── raw_multiqc_report.html          ← Raw data QC report
│   │   │   └── ... (FastQC reports for all samples)
│   ├── run_initial_qc.sh                        ← FastQC + MultiQC on raw reads
│   └── version.txt
│   ├── tool/
```

------------------------------------------------------------------------

## Dataset Information

| Title | Info |
|----|----|
| BioProject | [PRJNA304652](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA304652) |
| Study Title | Transcriptomics analysis of *Pseudomonas aeruginosa* PAO1 under Elevated Temperature |
| Organism | *Pseudomonas aeruginosa* PAO1 |
| Platform | Illumina MiSeq |
| Strategy | RNA-Seq |
| Layout | Paired-end (2×150 bp) |

| Sample (local) | SRA Accession | Total Reads | Description      |
|----------------|---------------|-------------|------------------|
| sample1        | SRX1491239    | 2.19M       | PAO1 replicate 1 |
| sample2        | SRX1491238    | 1.75M       | PAO1 replicate 2 |
| sample3        | SRX1491237    | 1.32M       | PAO1 replicate 3 |
| sample4        | SRX1491236    | 1.90M       | PAO1 replicate 4 |
| sample5        | SRX1491235    | 2.05M       | PAO1 replicate 5 |
| sample6        | SRX1491234    | 3.26M       | PAO1 replicate 6 |

## Key Findings

### Critical Issues Found

| Issue | Severity | Before | After Cleaning |
|----|----|----|----|
| Sequence Duplication | 🔴 CRITICAL | 93–98% | 93–98% (unchanged) |
| Overrepresented Sequences | 🔴 CRITICAL | 54–76% | 54–76% (unchanged) |
| Per Base Sequence Content | 🟡 MODERATE | FAIL | FAIL (hexamer bias — expected) |
| GC Content Deviation | 🟡 MODERATE | FAIL | FAIL (rRNA-driven) |
| Adapter Content | ✅ NONE | \<0.5% | \<0.5% |
| Base Quality | ✅ EXCELLENT | Q37–38 | Q37–38 |

### Root Cause

**Incomplete rRNA depletion during library preparation.** *P. aeruginosa* total RNA is \~95% ribosomal RNA. Without effective depletion, rRNA dominates the library and produces extreme duplication and overrepresentation. The sequencer itself ran perfectly — this is a library prep failure, not a sequencing failure.

### Cleaning Result

-   **99.3% of reads retained** after fastp cleaning
-   Duplication and overrepresentation unchanged (expected — not addressable by trimming)
-   rRNA filtering will occur naturally at the alignment step

## Tools & Versions

| Tool        | Version   | Purpose              |
|-------------|-----------|----------------------|
| FastQC      | v0.12.1   | Per-sample QC        |
| MultiQC     | v1.33     | Aggregate QC reports |
| fastp       | v1.1.0    | Read cleaning        |
| seqtk       | v1.5-r133 | Read subsampling     |
| SRA Toolkit | v3.1.1    | Data download        |

------------------------------------------------------------------------

## How to Reproduce This Analysis

### 1. Set up the environment

``` bash
conda create -n qc_detective -c bioconda fastqc multiqc fastp seqtk sra-tools
conda activate qc_detective
```

### 2. Download the data

``` bash
bash scripts/download_data.sh
```

### 3. Run initial QC on raw reads

``` bash
bash scripts/run_initial_qc.sh
# Output: results/raw_qc/raw_multiqc_report.html
```

### 4. Clean the reads

``` bash
bash scripts/clean_reads.sh
# Output: results/cleaned_reads/
```

### 5. Run post-cleaning QC

``` bash
bash scripts/post_cleaning_qc.sh
# Output: results/cleaned_qc/cleaned_multiqc_report.html
```

------------------------------------------------------------------------

## Recommendation

**PROCEED with cleaned data for exploratory analysis; RESEQUENCE for publication.**

The cleaned reads are aligned to the *P. aeruginosa* PAO1 reference genome (GCF_000006765.1). rRNA reads will fail to map to coding sequence regions and will be naturally discarded at the featureCounts step. With 6 biological replicates and alignment-based rRNA filtering, detection of strongly differentially expressed stress-response genes may still be possible.

See [`reports/recommendations.md`](reports/recommendations.md) for full details.

------------------------------------------------------------------------

## License

This analysis was conducted as part of a personal bioinformatics project focused on investigating RNA-seq data from *Pseudomonas aeruginosa*. The dataset used in this study is publicly available through the NCBI Sequence Read Archive (SRA) under BioProject **PRJNA304652**.

## Why This Project?

The challenge scenario presented a practical bioinformatics consulting problem: the RNA-seq pipeline in a microbiology lab had malfunctioned due to unexpected mistakes, and so the job given was to identify the underlying reason, clean up the data, and assess whether the experiment could be saved.

The task was selected because it reflects real-world scenarios in genomics research, where pipeline problems can be challenging to identify and where data quality is frequently assumed rather than confirmed. Examining Pseudomonas aeruginosa, a clinically significant opportunistic organism, gave the technical exercise biological significance because knowledge of its stress-response transcriptome directly affects studies on antibiotic resistance.

In addition to running tools, the objective was to develop the analytical thinking required to understand QC results, differentiate between problems that may be fixed and basic library preparation errors, and effectively convey findings to a non-bioinformatics audience.
