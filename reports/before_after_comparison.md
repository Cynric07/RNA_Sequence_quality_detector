# Before vs After Cleaning — Visual Comparison

**Project:** Sequence Quality Assessment and Analysis **Dataset:** PRJNA304652 — *Pseudomonas aeruginosa* PAO1 **Date:** February 19, 2026

------------------------------------------------------------------------

## FastQC Module Status: Before vs After

| Module                       | Before Cleaning | After Cleaning | Changed? |
|------------------------------|-----------------|----------------|----------|
| Basic Statistics             | ✅ PASS         | ✅ PASS        | No       |
| Per Base Sequence Quality    | ✅ PASS         | ✅ PASS        | No       |
| Per Sequence Quality Scores  | ✅ PASS         | ✅ PASS        | No       |
| Per Base Sequence Content    | ❌ FAIL         | ❌ FAIL        | No       |
| Per Sequence GC Content      | ❌ FAIL         | ❌ FAIL        | No       |
| Per Base N Content           | ✅ PASS         | ✅ PASS        | No       |
| Sequence Length Distribution | ⚠️ WARN         | ⚠️ WARN        | No       |
| Sequence Duplication Levels  | ❌ FAIL         | ❌ FAIL        | No       |
| Overrepresented Sequences    | ❌ FAIL         | ❌ FAIL        | No       |
| Adapter Content              | ✅ PASS         | ✅ PASS        | No       |

> **Key finding:** The FastQC status heatmap is identical before and after cleaning. This is not a failure of fastp — it confirms that the dataset's issues are rooted in library preparation (rRNA contamination), which read trimming cannot address.

------------------------------------------------------------------------

## Quality Score Comparison

### Before Cleaning

-   R1 mean quality: **Q37.1–37.2** across all samples
-   R2 mean quality: **Q36.8–36.9** across all samples
-   All samples: PASS

### After Cleaning

-   R1 mean quality: **Q37.1–37.2** — unchanged
-   R2 mean quality: **Q36.8–36.9** — unchanged
-   All samples: PASS

**Screenshot:** `figures/before_quality.png` vs `figures/after_quality.png`

> Quality was already excellent before cleaning. No measurable improvement was possible or needed.

------------------------------------------------------------------------

## Adapter Content Comparison

### Before Cleaning

-   Maximum adapter content across all samples: **\<0.5%**
-   All samples: PASS

### After Cleaning

-   Maximum adapter content: **\<0.5%** — unchanged
-   All samples: PASS

**Screenshot:** `figures/before_adapters.png` vs `figures/after_adapters.png`

> Adapter contamination was not a problem in this dataset before or after cleaning. This distinguishes PRJNA304652 from typical datasets described in the challenge template.

------------------------------------------------------------------------

## Duplication Levels Comparison

### Before Cleaning

| Sample  | R1 Duplication | R2 Duplication |
|---------|----------------|----------------|
| sample1 | 95.9%          | 94.9%          |
| sample2 | 96.7%          | 95.5%          |
| sample3 | 95.5%          | 94.0%          |
| sample4 | 97.3%          | 95.6%          |
| sample5 | 94.6%          | 92.7%          |
| sample6 | 97.9%          | 96.5%          |

### After Cleaning

| Sample  | R1 Duplication | R2 Duplication | Change |
|---------|----------------|----------------|--------|
| sample1 | 95.9%          | 94.9%          | 0%     |
| sample2 | 96.7%          | 95.5%          | 0%     |
| sample3 | 95.5%          | 94.0%          | 0%     |
| sample4 | 97.3%          | 95.6%          | 0%     |
| sample5 | 94.6%          | 92.7%          | 0%     |
| sample6 | 97.9%          | 96.5%          | 0%     |

**Screenshot:** `figures/before_duplication.png` vs `figures/after_duplication.png`

> Duplication is completely unchanged. fastp does not perform deduplication and even if it did, the root cause (rRNA molecules) would remain. This is expected and consistent with the diagnosis.

------------------------------------------------------------------------

## Overrepresented Sequences Comparison

### Before Cleaning (R1 totals)

-   Range: **68.1% – 75.6%** of reads per sample

### After Cleaning (R1 totals)

-   Range: **68.1% – 75.6%** — completely unchanged

**Screenshot:** `figures/before_overrep.png` vs `figures/after_overrep.png`

> The overrepresented sequences are the rRNA molecules themselves. fastp has no mechanism to remove sequences based on their identity. They will be addressed at the alignment stage.

------------------------------------------------------------------------

## Read Length Distribution Comparison

### Before Cleaning

-   Range: **70–150 bp**, peak at 150 bp

### After Cleaning

-   Range: **50–150 bp**, peak at 150 bp

> The minimum read length floor dropped from 70 bp to 50 bp — this reflects the `--length_required 50` parameter allowing shorter reads through. The vast majority of reads remain at 150 bp in both cases.

------------------------------------------------------------------------

## Read Count Comparison

| Sample    | Before (R1) | After (R1)  | Retained  |
|-----------|-------------|-------------|-----------|
| sample1   | 2.190M      | 2.193M      | \~100%    |
| sample2   | 1.750M      | 1.730M      | 98.9%     |
| sample3   | 1.320M      | 1.311M      | 99.3%     |
| sample4   | 1.900M      | 1.876M      | 98.7%     |
| sample5   | 2.050M      | 2.047M      | 99.9%     |
| sample6   | 3.260M      | 3.217M      | 98.7%     |
| **Total** | **13.470M** | **13.374M** | **99.3%** |

------------------------------------------------------------------------

## Summary Table

| Metric            | Before     | After      | Improvement    |
|-------------------|------------|------------|----------------|
| Mean Quality (R1) | Q37.1–37.2 | Q37.1–37.2 | None needed ✅ |
| Mean Quality (R2) | Q36.8–36.9 | Q36.8–36.9 | None needed ✅ |
| Adapter Content   | \<0.5%     | \<0.5%     | None needed ✅ |
| Duplication       | 93–98%     | 93–98%     | Unchanged ⚠️   |
| Overrep Sequences | 54–76%     | 54–76%     | Unchanged ⚠️   |
| Reads Retained    | —          | 99.3%      | Excellent ✅   |

------------------------------------------------------------------------

## Key Conclusion

This before/after comparison reveals an important insight: **the dataset was already at peak sequencing quality before cleaning**. fastp successfully completed without errors and retained 99.3% of reads, confirming there was nothing technically wrong with the base quality or adapter levels.

The unchanged duplication and overrepresentation metrics are **not a failure** instead they are the expected and correct outcome. These issues originate from the library preparation stage (rRNA contamination), and the appropriate remediation is:

1.  **At alignment:** Map reads to the *P. aeruginosa* PAO1 genome; rRNA reads will not align to coding sequences and will be naturally excluded from gene counts.
2.  **For future experiments:** Validate rRNA depletion efficiency before sequencing.

**All 6 cleaned samples proceed to alignment.**

------------------------------------------------------------------------

*Raw QC: `results/raw_qc/raw_multiqc_report.html`*

*Post-cleaning QC: `results/cleaned_qc/cleaned_multiqc_report.html`*
