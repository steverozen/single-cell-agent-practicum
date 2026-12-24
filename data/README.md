# The data

The data are from GEO series GSE345981, "CITE-seq of peripheral blood and cerebrospinal fluid immune cells in multiple sclerosis", https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE345981. They were published with Baier et al. 2026, Proceedings of the National Academy of Sciences, https://doi.org/10.1073/pnas.2605806123.

The practicum uses the 16 blood (PBMC) samples, from 12 MS patients and 4 healthy controls. Each `.h5` file is the filtered Cell Ranger output for one donor, with gene expression and antibody-derived tags. When we checked on 2026-12-02, the series had no cerebrospinal fluid data, despite its title. GEO also has the authors' processed object, 2.5 GB, which is not included here.

## Terms

NCBI places no restrictions on the use or distribution of the data in its molecular databases, which include gene expression data. It does not accept data whose submitters ask for limits on reuse or redistribution. Submitters may still claim patent, copyright, or other rights in their data, and NCBI does not judge such claims. See the GEO Disclaimer, https://www.ncbi.nlm.nih.gov/geo/info/disclaimer.html, and "Molecular Data Usage" in NCBI's Policies and Disclaimers, https://www.ncbi.nlm.nih.gov/home/about/policies/. The summary of GSE345981 claims no such rights (checked 2026-12-24). When you use the data, cite the GEO series and the paper above.

## Changes from GEO

- The file names in `raw/` drop the `GSE345981_` prefix, so that the folder looks like a delivery from a collaborator, not a GEO download. The file contents are unchanged. `md5sums.txt` has their checksums, which are the same as those of the files downloaded from GEO.
- `samples.csv` was written for the practicum. It gives the donor, the condition, and the file for each sample.
- The collaborator and the email in the handouts are fictional.

## The after-QC starting folder

`after-qc/` was made from `raw/` by an agent, Gemini 4 in agy, on 2026-12-22, in a trial of the staged prompts on a free Google account. Its script `scripts/stage1_qc.R`, its report `reports/stage1.md`, and the summary table and plots in `results/` are as the agent wrote them. The script kept 57,015 of 74,140 cells. `../scripts/make-after-qc.sh` reruns the script to build `results/stage1_filtered.rds`. In a test on 2026-12-23, the rebuilt object was identical, byte for byte, to the one the agent made.
