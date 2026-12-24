# Stage 1 Quality Control Report

## Overview
All 16 Cell Ranger filtered `.h5` matrices were loaded into a unified Seurat object (`results/stage1_filtered.rds`) containing an `RNA` assay (`36,601` GRCh38 genes) and a harmonized `ADT` assay (`42` TotalSeq Antibody Capture features), annotated with `donor` and `condition` from `samples.csv` (plus `cellranger_version` provenance). On load, ADT feature names were harmonized using HDF5 `matrix/features/id` (resolving display-name formatting differences for 15 antibodies in `MS_5`–`MS_12`; `CreateAssay5Object()` converts underscores in `mIgG1_k_MOPC-21` to `mIgG1-k-MOPC-21`).

Across the cohort, **74,140 raw filtered barcodes** were evaluated and **57,015 high-quality singlets (76.90%)** were retained (`18,006` healthy; `39,009` MS). Diagnostic violin and bar plots are saved in `results/stage1_qc_plots.pdf`, and the full numeric summary is in `results/stage1_qc_summary.csv`.

---

## 1. QC Thresholds Used & Rationale for These 16 Donors

Inspection of per-donor metric distributions revealed three major donor/batch-specific artifacts in this dataset that guided a hybrid **fixed biological floor/ceiling + per-donor MAD outlier + per-donor doublet** filtering strategy (`scripts/stage1_qc.R`):

| Metric | Threshold | Scope | Rationale for these 16 donors |
|---|---|---|---|
| **Genes detected (`nFeature_RNA`)** | `>= 250` | Global floor | Removes empty/broken droplets and low-complexity erythrocyte remnants (1st percentile `nFeature_RNA` was `26–85` in `Healthy_2`–`Healthy_4` and `75–157` in `MS_5`/`MS_6`/`MS_9`/`MS_10`) while preserving smaller resting lymphocytes even in lower-depth `MS_11` (5th pct `400`). |
| **RNA UMIs (`nCount_RNA`)** | `>= 500` | Global floor | Matches Cell Ranger's filtered barcode floor (1st pct `515–666` across all 16 donors) and prevents low-UMI fragments from inflating downstream normalization. |
| **Hemoglobin % (`percent.hb`)** | `<= 5%` (`HBA1`, `HBA2`, `HBB`, `HBD`, `HBM`) | Global ceiling | `Healthy_1`–`Healthy_4` contain substantial erythrocyte/reticulocyte contamination (`40`, `383`, `435`, and `360` cells with `>5%` hemoglobin, vs. `0` in `MS_1`–`MS_10`/`MS_12` and `1` in `MS_11`). Many of these RBCs—and ~70 RBC–leukocyte doublets/ambient droplets per donor in `Healthy_2`–`Healthy_4`—pass a gene-count floor (`>= 200` genes) and are cleanly removed by `percent.hb <= 5%`. |
| **Mitochondrial % (`percent.mt`)** | `<= 15%` (`^MT-`) | Global ceiling | Healthy controls have low mitochondrial content (median `2.6%–3.3%`), whereas MS samples show broader stressed/dying tails (median `3.8%–10.9%`; e.g., `MS_11` median `10.9%`, `MS_4` 75th pct `20.1%`). A strict `10%` cutoff would discard >50% of `MS_11`, while a per-donor `median + 3*MAD` rule would over-filter Healthy (`5.9%–7.8%`) and under-filter `MS_4`/`MS_5`/`MS_10`/`MS_11` (`27.0%–30.7%`). Above `15%`, median gene counts drop sharply (`474–800` genes in `15%–20%` MT vs. `768–1,044` in `10%–15%` MT) and dead cells non-specifically bind antibodies. |
| **Upper RNA UMIs & genes** | `<= exp(median(log1p) + 3 * MAD(log1p)) - 1` | Per-donor (viable cells) | Median RNA depth varies >3-fold across batches (`1,544` UMIs in `MS_11` vs. `4,848` in `MS_7`). Per-donor `+3 MAD` bounds (`8,120–21,016` UMIs; `2,121–4,826` genes) remove extreme homotypic/large-cell outliers without penalizing high-depth batches (`MS_6`–`MS_9`). |
| **ADT UMIs (`nCount_ADT`) & features (`nFeature_ADT`)** | `nCount_ADT >= 100`, `nFeature_ADT >= 10`, upper `nCount_ADT <= +3 MAD` | Global floor + per-donor upper bound | `MS_1`–`MS_4` (`cellranger-6.1.2`) have ~2–3× lower median ADT depth (`1,446–1,754` UMIs) than `Healthy_1`–`Healthy_4` (`3,362–4,279`) and `MS_5`–`MS_12` (`2,950–5,326`). Per-donor `+3 MAD` upper bounds (`6,906–9,185` in `MS_1`–`MS_4` vs. `11,306–28,208` in the higher-depth donors) catch antibody aggregates in each batch without trimming bright cells in high-depth samples. |
| **Isotype control (`mIgG1-k-MOPC-21`)** | `<= max(+3 MAD, 50)` | Per-donor (floor `50`) | Cells with extreme isotype counts (`>100`) in `MS_5`–`MS_12` are predominantly dying/sticky cells (median MT `18%–29%`, median genes `408–661`, median ADT UMIs `8,170–11,087`) or antibody aggregates. Setting `max(exp(median(log1p) + 3 * MAD(log1p)) - 1, 50)` yields `50.0` in Healthy controls (where 99th pct is `21–28`) and `50.0–110.3` in MS samples. |
| **Doublets (`scDblFinder`)** | `scDblFinder_class == "singlet"` | Per-donor on pre-filtered cells | Run independently per donor (after removing empty/RBC/high-MT cells) to remove heterotypic T+B / T+monocyte doublets (`~3.7%–7.0%` of raw barcodes per donor), preventing spurious mixed-lineage activation clusters. |

---

## 2. Cell Counts Before and After Filtering

Summary totals:
- **Healthy controls (4 donors)**: `21,192` raw → `18,006` retained (`84.97%`)
- **MS patients (12 donors)**: `52,948` raw → `39,009` retained (`73.67%`)
- **Combined (16 donors)**: `74,140` raw → `57,015` retained (`76.90%`)

Per-donor breakdown (note: individual failure columns count cells failing each criterion independently and can overlap; `rna_umi_max`, `rna_gene_max`, `adt_umi_max`, `adt_iso_max` show the donor-specific `+3 MAD` upper bounds):

| Donor | Condition | Cell Ranger | Raw cells | Fail low RNA | Fail HB >5% | Fail MT >15% | Fail doublet | Fail high RNA | Fail ADT QC | Retained cells | % Retained |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `Healthy_1` | healthy | `6.0.2` | 3,715 | 34 | 40 | 23 | 206 | 115 | 17 | **3,370** | 90.71% |
| `Healthy_2` | healthy | `6.0.2` | 5,273 | 319 | 383 | 54 | 312 | 144 | 54 | **4,380** | 83.06% |
| `Healthy_3` | healthy | `6.0.2` | 6,161 | 369 | 435 | 28 | 429 | 142 | 55 | **5,158** | 83.72% |
| `Healthy_4` | healthy | `6.0.2` | 6,043 | 294 | 360 | 104 | 404 | 125 | 47 | **5,098** | 84.36% |
| `MS_1` | MS | `6.1.2` | 5,326 | 15 | 0 | 770 | 330 | 33 | 39 | **4,169** | 78.28% |
| `MS_2` | MS | `6.1.2` | 5,429 | 14 | 0 | 906 | 324 | 22 | 72 | **4,121** | 75.91% |
| `MS_3` | MS | `6.1.2` | 4,520 | 49 | 0 | 975 | 226 | 50 | 40 | **3,258** | 72.08% |
| `MS_4` | MS | `6.1.2` | 5,531 | 15 | 0 | 1,922 | 222 | 24 | 53 | **3,324** | 60.10% |
| `MS_5` | MS | `7.0.1` | 4,315 | 86 | 0 | 1,220 | 169 | 14 | 141 | **2,811** | 65.14% |
| `MS_6` | MS | `7.0.1` | 3,495 | 126 | 0 | 569 | 158 | 11 | 55 | **2,706** | 77.42% |
| `MS_7` | MS | `7.0.1` | 3,792 | 25 | 0 | 220 | 171 | 52 | 103 | **3,285** | 86.63% |
| `MS_8` | MS | `7.0.1` | 3,954 | 22 | 0 | 423 | 193 | 16 | 108 | **3,235** | 81.82% |
| `MS_9` | MS | `7.0.1` | 4,239 | 127 | 0 | 820 | 187 | 37 | 36 | **3,174** | 74.88% |
| `MS_10` | MS | `7.0.1` | 3,710 | 171 | 0 | 935 | 153 | 12 | 110 | **2,526** | 68.09% |
| `MS_11` | MS | `7.0.1` | 4,354 | 60 | 1 | 1,257 | 186 | 14 | 116 | **2,795** | 64.19% |
| `MS_12` | MS | `7.0.1` | 4,283 | 51 | 0 | 292 | 252 | 18 | 139 | **3,605** | 84.17% |
| **Total** | — | — | **74,140** | **1,777** | **1,219** | **10,518** | **3,922** | **829** | **1,185** | **57,015** | **76.90%** |

Post-QC donor medians across all 16 samples are well-behaved (`1,014–1,947` median genes, `2.7%–8.6%` median mitochondrial %, `6–22` median isotype UMIs), with `2,526–5,158` high-quality cells per donor ready for Stage 2 normalization and integration.
