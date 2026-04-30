# Initial QC Observations

**Project:** Sequence Quality Assessment and Analysis **Date:** February 18, 2026. **Dataset:** PRJNA304652 — *Pseudomonas aeruginosa* PAO1 under Elevated Temperature Stress.\
**Tools:** FastQC v0.12.1 + MultiQC v1.33. **Files analyzed:** 12 FASTQ files (6 samples × paired-end R1/R2).

------------------------------------------------------------------------

## Summary Statistics

| Sample | Total Reads (R1) | Total Reads (R2) | Mean Q (R1) | Mean Q (R2) | Duplication (R1) | Duplication (R2) | Mean GC (R1) | Mean GC (R2) |
|--------|--------|--------|--------|--------|--------|--------|--------|--------|
| sample1 | 2.19M | 2.19M | 37.1 | 36.9 | 95.9% | 94.9% | 52.7% | 53.0% |
| sample2 | 1.75M | 1.73M | 37.2 | 36.8 | 96.7% | 95.5% | 52.5% | 52.8% |
| sample3 | 1.32M | 1.32M | 37.1 | 36.8 | 95.5% | 94.0% | 52.5% | 52.8% |
| sample4 | 1.90M | 1.88M | 37.2 | 36.8 | 97.3% | 95.6% | 52.8% | 52.9% |
| sample5 | 2.05M | 2.05M | 37.2 | 36.8 | 94.6% | 92.7% | 52.2% | 52.4% |
| sample6 | 3.26M | 3.22M | 37.2 | 36.9 | 97.9% | 96.5% | 52.9% | 53.0% |

------------------------------------------------------------------------

## FastQC Module Status (All Samples)

> All 12 files showed identical pass/fail/warn patterns — issues are systematic, not sample-specific.

| Module                       | Status  | Notes                    |
|------------------------------|---------|--------------------------|
| Basic Statistics             | ✅ PASS | All files valid          |
| Per Base Sequence Quality    | ✅ PASS | Q33–Q38 throughout       |
| Per Sequence Quality Scores  | ✅ PASS | Peak at Q38              |
| Per Base Sequence Content    | ❌ FAIL | Bias at positions 1–15   |
| Per Sequence GC Content      | ❌ FAIL | Shifted peak at \~52–53% |
| Per Base N Content           | ✅ PASS | No uncalled bases        |
| Sequence Length Distribution | ⚠️ WARN | Mixed 70–150 bp          |
| Sequence Duplication Levels  | ❌ FAIL | 93–98% duplication       |
| Overrepresented Sequences    | ❌ FAIL | 54–76% of reads          |
| Adapter Content              | ✅ PASS | \<0.5% — excellent       |

------------------------------------------------------------------------

## Issues Identified

### 1. Extreme Sequence Duplication

-   **Severity:** 🔴 CRITICAL
-   **Affected samples:** ALL samples (R1 and R2)
-   **Evidence:** Duplication rates range from 92.7% (sample5_R2) to 97.9% (sample6_R1) which means fewer than 8% of reads are unique in any sample
-   **Screenshot:** `figures/duplication_levels.png`

### 2. Massive Overrepresented Sequences

-   **Severity:** 🔴 CRITICAL
-   **Affected samples:** ALL samples — R1 reads far worse than R2
-   **Evidence:** 54–76% of reads per sample flagged as overrepresented; top single sequence accounts for 13.5–17.8% of R1 reads alone; strong R1 \> R2 asymmetry suggests rRNA contamination
-   **Screenshot:** `figures/overrepresented_sequences.png`

**Overrepresented sequence breakdown:**

| Sample     | Top Seq % | Remaining % | Total Overrep % |
|------------|-----------|-------------|-----------------|
| sample1_R1 | 16.7%     | 51.6%       | **68.4%**       |
| sample1_R2 | 1.7%      | 55.3%       | **57.0%**       |
| sample2_R1 | 13.5%     | 54.6%       | **68.1%**       |
| sample2_R2 | 1.3%      | 55.5%       | **56.8%**       |
| sample3_R1 | 15.9%     | 53.0%       | **68.9%**       |
| sample3_R2 | 1.5%      | 55.6%       | **57.1%**       |
| sample4_R1 | 15.8%     | 56.7%       | **72.5%**       |
| sample4_R2 | 1.5%      | 54.4%       | **55.8%**       |
| sample5_R1 | 16.8%     | 53.9%       | **70.7%**       |
| sample5_R2 | 1.2%      | 53.1%       | **54.2%**       |
| sample6_R1 | 17.8%     | 57.8%       | **75.6%**       |
| sample6_R2 | 1.9%      | 57.6%       | **59.5%**       |

### 3. Per Base Sequence Content Failure

-   **Severity:** 🟡 MODERATE
-   **Affected samples:** ALL samples
-   **Evidence:** Unequal base composition at positions 1–15; stabilizes after \~position 15
-   **Screenshot:** `figures/per_base_sequence_content.png`
-   **Note:** Expected artifact of random hexamer priming in RNA-seq and not a true error

### 4. Per Sequence GC Content Deviation

-   **Severity:** 🟡 MODERATE
-   **Affected samples:** ALL samples
-   **Evidence:** GC distribution peaks at \~52–53%, deviating from theoretical normal; likely driven by dominant rRNA sequences rather than true GC bias
-   **Screenshot:** `figures/gc_content.png`

### 5. Sequence Length Distribution Warning

-   **Severity:** 🟢 MINOR
-   **Affected samples:** ALL samples
-   **Evidence:** Reads range 70–150 bp; majority at 150 bp (expected for MiSeq 2×150)
-   **Note:** Normal variation — not a concern

### 6. R2 Quality Marginally Lower Than R1

-   **Severity:** 🟢 MINOR
-   **Affected samples:** ALL samples
-   **Evidence:** R1 starts at Q33.5–33.6 at position 1; R2 starts at Q32.2–32.7; both maintain mean Q\>36 throughout
-   **Note:** Universal Illumina paired-end characteristic — not a concern

------------------------------------------------------------------------

## Key Observations

-   **Adapter contamination is NOT an issue** — \<0.5% across all samples, all PASS.
-   **Base quality is excellent** — mean Q37–38 across all samples. The sequencer ran well; the problem is in library preparation, not the sequencing run itself.
-   **All issues are systematic** — every sample and every file shows the same pattern, pointing to a protocol-level failure (most likely rRNA depletion) rather than a bad sample.
-   **sample5 is the "best" sample** — lowest duplication (94.6% R1) and lowest over representation (70.7% R1), though still critical.
-   **sample6 is the "worst" sample** — highest duplication (97.9% R1) and over representation (75.6% R1), despite having the most reads (3.26M).

------------------------------------------------------------------------

## Suspected Root Cause

The combination of extreme duplication, \>50% overrepresented sequences with R1 \> R2 asymmetry, and \~52–53% GC content is a textbook signature of **rRNA contamination from failed or incomplete ribosomal depletion**. *P. aeruginosa* rRNA constitutes \~95% of total bacterial RNA; without effective depletion, rRNA dominates the library.

------------------------------------------------------------------------

## Next Steps

1.  BLAST the top overrepresented sequences to confirm rRNA identity
2.  Run `fastp` on all 6 samples to trim residual adapters and low-quality bases
3.  Re-run FastQC + MultiQC on cleaned reads (`cleaned_multiqc_report.html`)
4.  Compare before/after statistics in a summary table
5.  Align cleaned reads to *P. aeruginosa* PAO1 reference that is the rRNA reads will fail to align to coding regions and be naturally filtered

------------------------------------------------------------------------

*Generated from: `results/raw_qc/raw_multiqc_report.html`*
