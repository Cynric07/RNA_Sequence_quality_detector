# Data Quality Recommendations

**Project:** Sequence Quality Assessment and Analysis **Date:** February 20, 2026 **Dataset:** PRJNA304652 — *Pseudomonas aeruginosa* PAO1 under Elevated Temperature

------------------------------------------------------------------------

## 1. Primary Recommendation: PROCEED WITH CLEANED DATA (WITH CAVEATS)

### Decision: USE THIS DATA ⚠️

**Rationale:**

This dataset is unusual in that its quality problems are **not fixable by read trimming** as they are rooted in library preparation. However, the data is still potentially usable for exploratory analysis, because:

-   99.3% of reads were retained after cleaning (excellent)
-   Base quality is genuinely excellent (mean Q37–38), meaning the sequencer ran well
-   The rRNA reads that dominate the library will be **naturally filtered at the alignment step** — reads mapping to rRNA loci will not contribute to gene expression counts
-   All 6 replicates are affected equally, so the data is internally consistent

**Conditions for use:**

-   Use cleaned reads from `results/cleaned_reads/`
-   Align to the *P. aeruginosa* PAO1 reference genome (GCF_000006765.1)
-   Use annotation that includes rRNA loci — confirm rRNA reads are being discarded at the counting step
-   Report mapping rates and the fraction of reads mapping to CDS vs rRNA regions
-   Treat biological conclusions conservatively given low unique read complexity

------------------------------------------------------------------------

## 2. Sample-Specific Recommendations

| Sample | SRA | Total Reads | Unique Reads (est.) | Verdict | Reason |
|----|----|----|----|----|----|
| sample1 | SRX1491239 | 2.19M | \~89K | ⚠️ Use with caution | 95.9% duplication; adequate read count |
| sample2 | SRX1491238 | 1.75M | \~57K | ⚠️ Use with caution | 96.7% duplication; lowest unique reads |
| sample3 | SRX1491237 | 1.32M | \~60K | ⚠️ Use with caution | Lowest total reads; may be underpowered |
| sample4 | SRX1491236 | 1.90M | \~51K | ⚠️ Use with caution | 97.3% duplication |
| sample5 | SRX1491235 | 2.05M | \~110K | ✅ Best sample | Lowest duplication (94.6%); most unique reads |
| sample6 | SRX1491234 | 3.26M | \~69K | ⚠️ Use with caution | Most reads but highest duplication (97.9%) |

> Unique read estimates based on the non-duplicate fraction reported by FastQC.

**Best sample:** sample5 — consistently lowest duplication and overrepresentation across both R1 and R2. **Most at-risk sample:** sample4 — highest duplication (97.3% R1) combined with moderate read count.

------------------------------------------------------------------------

## 3. Should They Resequence?

### Answer: YES — if publication-quality results are needed

**For a real research scenario:** Resequencing is strongly recommended.

| Option | Cost | Timeline | Expected Outcome |
|----|----|----|----|
| Use cleaned data as-is | \$0 | Ready now | Exploratory results only; low statistical power |
| Resequence with validated ribo-depletion | \~\$1,500–2,000 | 2–3 weeks | Publication-quality differential expression |
| Supplement with public PAO1 RNA-seq data | \$0 | 1–2 days | Useful for comparison; different conditions |

**Why resequencing is warranted:**

After rRNA filtering at alignment, the effective unique read depth is estimated at only **51,000–110,000 reads per sample**. Standard RNA-seq differential expression analysis requires **1–5 million mapped reads per sample** for adequate statistical power, especially in organisms like *P. aeruginosa* with \~5,500 genes. The current data is approximately 10–100× below the recommended depth.

------------------------------------------------------------------------

## 4. QC Checkpoints for Future Runs

### Before Library Preparation

1.  **Assess RNA quality** — run RNA on Bioanalyzer or TapeStation; target RIN \> 7.0 for bacterial samples
2.  **Quantify accurately** — use Qubit fluorometric quantification (not NanoDrop, which overestimates)
3.  **Plan ribo-depletion carefully** — for *P. aeruginosa*, use a kit validated for Gram-negative bacteria (e.g., RiboZero Bacteria kit or RNase H-based depletion)

### During Library Preparation

4.  **Validate ribo-depletion efficiency** — after depletion, run a qPCR targeting 16S rRNA; expect \>95% reduction
5.  **Check insert size** — run post-ligation library on Bioanalyzer; target 200–400 bp insert size to prevent adapter read-through
6.  **Minimize PCR cycles** — aim for 12–15 cycles maximum; over-amplification directly drives duplication rates up
7.  **Include a no-template negative control** per batch to detect systematic rRNA carry-through

### After Sequencing (Pre-Analysis)

8.  **Run FastQC immediately** on raw reads — catch problems before investing time in downstream analysis
9.  **Aggregate with MultiQC** — compare all samples together; identify outliers before proceeding
10. **Check duplication rates** — if \>50% across all samples, investigate rRNA depletion before proceeding
11. **BLAST overrepresented sequences** — always identify what they are before dismissing or proceeding

### Thresholds for Go / No-Go Decision

| Metric | Green (proceed) | Yellow (proceed with caution) | Red (resequence) |
|----|----|----|----|
| Mean Quality Score | \>Q30 | Q25–Q30 | \<Q25 |
| Adapter Content | \<1% | 1–10% | \>10% |
| Duplication Rate | \<50% | 50–80% | \>80% |
| Overrep Sequences | \<5% | 5–20% | \>20% |
| Reads per sample | \>5M | 2–5M | \<2M |

> This dataset falls in the **Red zone for duplication** and **Red zone for overrepresented sequences** — but Green for quality and adapter content. The correct decision is informed caution, not blanket rejection.

------------------------------------------------------------------------

## 5. Recommended Next Steps in the Analysis Pipeline

Once cleaned reads are confirmed, the logical continuation is: Once the cleaned reads are verified to be of acceptable quality, the next step is to perform reference-based alignment and gene quantification. First, the reference genome and gene annotation for Pseudomonas aeruginosa PAO1 are obtained from the NCBI database. An index of the reference genome is then created to allow efficient alignment. The cleaned paired-end reads from each sample are aligned to the reference genome using an aligner configured for bacterial genomes, which do not contain introns. The resulting alignment files are converted into compressed BAM format, sorted, and indexed to prepare them for downstream analysis. Finally, the number of reads mapping to each gene is quantified using the genome annotation, producing a gene-level count matrix for subsequent differential expression analysis.

**Expected mapping rates for this dataset:**

Given the rRNA contamination, expect overall alignment rates of 85–95% (rRNA maps to the genome too), but only **5–15% of reads mapping to CDS regions** after featureCounts filtering. This low CDS mapping rate will confirm the rRNA contamination diagnosis.

------------------------------------------------------------------------

## 6. Methods Section (for Report / Submission)

*Raw RNA-seq reads from PRJNA304652 (6 paired-end samples, Illumina MiSeq 2×150 bp) were assessed for quality using FastQC v0.12.1 and MultiQC v1.14. Initial QC revealed excellent base quality (mean Q37–38) and minimal adapter contamination (\<0.5%), but critically high sequence duplication rates (93–98%) and overrepresented sequences comprising 54–76% of reads per sample. These findings are consistent with incomplete ribosomal RNA depletion during library preparation. Reads were cleaned using fastp v0.23.4 (parameters: --detect_adapter_for_pe, --qualified_quality_phred 20, --unqualified_percent_limit 30, --length_required 50, --cut_front, --cut_tail, --cut_window_size 4, --cut_mean_quality 20, --thread 8). Post-cleaning QC confirmed 99.3% read retention with no change in duplication or overrepresentation metrics, consistent with library-preparation-origin issues that are not addressable by read trimming. Cleaned reads are suitable for alignment-based rRNA filtering and downstream differential expression analysis with appropriate caution regarding statistical power.*

------------------------------------------------------------------------

## 7. Lessons Learned

### What went wrong in this dataset

1.  **rRNA depletion was likely incomplete or absent** — the dominant cause of all critical QC failures
2.  **PCR over-amplification** — compounded duplication of already-dominant rRNA molecules
3.  **No pre-sequencing QC validation** — a post-depletion qPCR check would have caught this before costly sequencing

### What this dataset does well

1.  **Excellent sequencing quality** — the MiSeq run itself was technically sound; Q37–38 is outstanding
2.  **Six replicates** — having 6 biological replicates provides strong statistical foundation *if* the underlying data quality is adequate
3.  **Minimal adapter contamination** — library size selection was appropriate; inserts were not too short
4.  **Consistent across replicates** — the systematic nature of the problem actually makes the dataset internally comparable

### For the research lab (actionable feedback)

1.  Add a **post-depletion rRNA qPCR checkpoint** to the standard protocol before library amplification
2.  Reduce PCR amplification cycles to **≤15** for typical input amounts
3.  Consider switching to **RNase H-based rRNA depletion** (e.g., DASH protocol) which is more efficient for bacterial samples
4.  **Sequence a pilot sample** at low depth before committing full sequencing budget — a quick 1M-read test run would have revealed the rRNA problem for \~\$50 instead of discovering it post-sequencing

------------------------------------------------------------------------

## 8. Final Assessment

### Quality Grade: C+ (Technically sound sequencing; library preparation failure)

| Dimension | Score | Notes |
|----|----|----|
| Sequencing quality | A | Mean Q37–38; excellent |
| Adapter removal | A | \<0.5%; no action needed |
| Library complexity | F | 93–98% duplication; \<8% unique reads |
| Transcript representation | F | 54–76% overrepresented sequences |
| Overall usability | C+ | Usable for exploratory analysis; insufficient for publication |

### Bottom Line

**This data can be used for exploratory analysis of *P. aeruginosa* stress response, but should not be used for publication-quality differential expression without resequencing.** The cleaning step confirmed the data's high sequencing quality and prepared reads for alignment. The rRNA contamination, while severe, does not invalidate the dataset entirely — it simply reduces the effective depth of informative reads. With 6 replicates and alignment-based rRNA filtering, it may still be possible to detect strongly differentially expressed stress-response genes.

------------------------------------------------------------------------

*Sequence Quality Assessment and Analysis scripts: `scripts/` \| Results: `results/` \| Report: `report/`*
