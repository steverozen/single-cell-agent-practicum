#!/usr/bin/env Rscript
# Stage 1: Load all 16 CITE-seq samples, harmonize ADT features, compute QC metrics,
# run per-donor doublet detection, filter low-quality cells, and save Seurat object.

Sys.setenv(
  OMP_NUM_THREADS = "1",
  OPENBLAS_NUM_THREADS = "1",
  MKL_NUM_THREADS = "1"
)

suppressPackageStartupMessages({
  library(Seurat)
  library(hdf5r)
  library(Matrix)
  library(parallel)
  library(ggplot2)
  library(patchwork)
})

dir.create("results", showWarnings = FALSE, recursive = TRUE)
dir.create("reports", showWarnings = FALSE, recursive = TRUE)

samples <- read.csv("samples.csv", stringsAsFactors = FALSE)
stopifnot(all(c("sample_id", "condition", "file") %in% colnames(samples)))

# Fixed biological / technical floor & ceiling thresholds (justified in reports/stage1.md)
MIN_RNA_GENES <- 250
MIN_RNA_UMI   <- 500
MAX_PCT_MT    <- 15
MAX_PCT_HB    <- 5
MIN_ADT_UMI   <- 100
MIN_ADT_FEAT  <- 10
MIN_ISO_FLOOR <- 50
MAD_K         <- 3

process_one_donor <- function(i, samples_df, params) {
  sid   <- samples_df$sample_id[i]
  cond  <- samples_df$condition[i]
  fpath <- samples_df$file[i]

  mats <- suppressWarnings(Read10X_h5(fpath, use.names = TRUE))
  hf <- H5File$new(fpath, mode = "r")
  ft <- hf[["matrix/features/feature_type"]][]
  fid <- hf[["matrix/features/id"]][]
  attrs <- h5attributes(hf)
  hf$close_all()

  cr_ver <- if (!is.null(attrs$software_version)) as.character(attrs$software_version) else NA_character_

  rna <- mats[["Gene Expression"]]
  adt <- mats[["Antibody Capture"]]
  adt_ids <- fid[ft == "Antibody Capture"]
  stopifnot(nrow(adt) == length(adt_ids))
  rownames(adt) <- adt_ids

  # Ensure globally unique cell barcodes across donors
  colnames(rna) <- paste0(sid, "_", colnames(rna))
  colnames(adt) <- paste0(sid, "_", colnames(adt))

  n_rna_umi  <- Matrix::colSums(rna)
  n_rna_gene <- Matrix::colSums(rna > 0)
  mt_genes   <- grep("^MT-", rownames(rna), value = TRUE)
  pct_mt     <- 100 * Matrix::colSums(rna[mt_genes, , drop = FALSE]) / pmax(n_rna_umi, 1)
  rb_genes   <- grep("^RP[SL]", rownames(rna), value = TRUE)
  pct_rb     <- 100 * Matrix::colSums(rna[rb_genes, , drop = FALSE]) / pmax(n_rna_umi, 1)
  hb_genes   <- intersect(c("HBA1", "HBA2", "HBB", "HBD", "HBM"), rownames(rna))
  pct_hb     <- 100 * Matrix::colSums(rna[hb_genes, , drop = FALSE]) / pmax(n_rna_umi, 1)

  n_adt_umi  <- Matrix::colSums(adt)
  n_adt_feat <- Matrix::colSums(adt > 0)
  adt_iso    <- as.numeric(adt["mIgG1_k_MOPC-21", ])

  # Pre-filter clearly empty, erythrocyte, or lysed barcodes before doublet detection
  pre_keep <- (n_rna_gene >= params$MIN_RNA_GENES) &
              (n_rna_umi  >= params$MIN_RNA_UMI)   &
              (pct_mt     <= params$MAX_PCT_MT)    &
              (pct_hb     <= params$MAX_PCT_HB)

  # Run scDblFinder per donor on viable cells (dropping all-zero genes for speed)
  rna_pre <- rna[, pre_keep, drop = FALSE]
  rna_pre <- rna_pre[Matrix::rowSums(rna_pre) > 0, , drop = FALSE]
  sce <- SingleCellExperiment(assays = list(counts = rna_pre))
  set.seed(42 + i)
  sce <- scDblFinder(sce, verbose = FALSE, BPPARAM = SerialParam())

  dbl_class <- rep("untested", ncol(rna))
  dbl_score <- rep(NA_real_, ncol(rna))
  dbl_class[pre_keep] <- as.character(sce$scDblFinder.class)
  dbl_score[pre_keep] <- as.numeric(sce$scDblFinder.score)
  rm(rna_pre, sce)

  mad_upper_log1p <- function(x, k) {
    lx <- log1p(x)
    expm1(median(lx) + k * mad(lx))
  }

  # Donor-specific upper MAD bounds computed on viable pre-filtered cells
  rna_umi_max  <- mad_upper_log1p(n_rna_umi[pre_keep],  params$MAD_K)
  rna_gene_max <- mad_upper_log1p(n_rna_gene[pre_keep], params$MAD_K)
  adt_umi_max  <- mad_upper_log1p(n_adt_umi[pre_keep],  params$MAD_K)
  adt_iso_max  <- max(mad_upper_log1p(adt_iso[pre_keep], params$MAD_K), params$MIN_ISO_FLOOR)

  keep_final <- pre_keep &
    (n_rna_umi  <= rna_umi_max)  &
    (n_rna_gene <= rna_gene_max) &
    (n_adt_umi  >= params$MIN_ADT_UMI)  &
    (n_adt_umi  <= adt_umi_max)  &
    (n_adt_feat >= params$MIN_ADT_FEAT) &
    (adt_iso    <= adt_iso_max)  &
    (dbl_class  == "singlet")

  meta <- data.frame(
    row.names = colnames(rna),
    orig.ident = sid,
    donor = sid,
    condition = cond,
    cellranger_version = cr_ver,
    nCount_RNA = n_rna_umi,
    nFeature_RNA = n_rna_gene,
    percent.mt = pct_mt,
    percent.rb = pct_rb,
    percent.hb = pct_hb,
    nCount_ADT = n_adt_umi,
    nFeature_ADT = n_adt_feat,
    adt_isotype = adt_iso,
    scDblFinder_class = dbl_class,
    scDblFinder_score = dbl_score,
    keep_qc = keep_final,
    stringsAsFactors = FALSE
  )

  summary_row <- data.frame(
    donor = sid,
    condition = cond,
    cellranger_version = cr_ver,
    raw_cells = ncol(rna),
    fail_low_rna = sum(n_rna_gene < params$MIN_RNA_GENES | n_rna_umi < params$MIN_RNA_UMI),
    fail_high_hb = sum(pct_hb > params$MAX_PCT_HB),
    fail_high_mt = sum(pct_mt > params$MAX_PCT_MT),
    fail_doublet = sum(pre_keep & dbl_class == "doublet"),
    fail_high_rna_outlier = sum(pre_keep & (n_rna_umi > rna_umi_max | n_rna_gene > rna_gene_max)),
    fail_adt_qc = sum(pre_keep & (n_adt_umi < params$MIN_ADT_UMI | n_adt_umi > adt_umi_max |
                                  n_adt_feat < params$MIN_ADT_FEAT | adt_iso > adt_iso_max)),
    rna_umi_max = round(rna_umi_max, 1),
    rna_gene_max = round(rna_gene_max, 1),
    adt_umi_max = round(adt_umi_max, 1),
    adt_iso_max = round(adt_iso_max, 1),
    filtered_cells = sum(keep_final),
    pct_retained = round(100 * sum(keep_final) / ncol(rna), 2),
    stringsAsFactors = FALSE
  )

  out <- list(
    rna_filt = rna[, keep_final, drop = FALSE],
    adt_filt = adt[, keep_final, drop = FALSE],
    meta_all = meta,
    summary_row = summary_row
  )
  rm(rna, adt, mats)
  gc(verbose = FALSE)
  out
}

params <- list(
  MIN_RNA_GENES = MIN_RNA_GENES,
  MIN_RNA_UMI   = MIN_RNA_UMI,
  MAX_PCT_MT    = MAX_PCT_MT,
  MAX_PCT_HB    = MAX_PCT_HB,
  MIN_ADT_UMI   = MIN_ADT_UMI,
  MIN_ADT_FEAT  = MIN_ADT_FEAT,
  MIN_ISO_FLOOR = MIN_ISO_FLOOR,
  MAD_K         = MAD_K
)

# Use 6 PSOCK workers to stay well below the 16 GiB container memory cap
n_cores <- 6L
message(sprintf("Processing %d donors across %d PSOCK worker(s)...", nrow(samples), n_cores))
cl <- makePSOCKcluster(n_cores)
on.exit(try(stopCluster(cl), silent = TRUE), add = TRUE)
invisible(clusterEvalQ(cl, {
  Sys.setenv(OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1", MKL_NUM_THREADS = "1")
  suppressPackageStartupMessages({
    library(Seurat)
    library(hdf5r)
    library(Matrix)
    library(SingleCellExperiment)
    library(scDblFinder)
    library(BiocParallel)
  })
}))

per_sample <- parLapply(cl, seq_len(nrow(samples)), process_one_donor,
                        samples_df = samples, params = params)
stopCluster(cl)

stopifnot(length(per_sample) == nrow(samples))

summary_df <- do.call(rbind, lapply(per_sample, `[[`, "summary_row"))
write.csv(summary_df, "results/stage1_qc_summary.csv", row.names = FALSE)
print(summary_df)

meta_all <- do.call(rbind, lapply(per_sample, `[[`, "meta_all"))
meta_all$donor <- factor(meta_all$donor, levels = samples$sample_id)
meta_all$condition <- factor(meta_all$condition, levels = c("healthy", "MS"))

# Verify identical feature ordering across all 16 filtered matrices before cbind
rna_names_ref <- rownames(per_sample[[1]]$rna_filt)
adt_names_ref <- rownames(per_sample[[1]]$adt_filt)
for (idx in seq_along(per_sample)) {
  stopifnot(identical(rownames(per_sample[[idx]]$rna_filt), rna_names_ref))
  stopifnot(identical(rownames(per_sample[[idx]]$adt_filt), adt_names_ref))
}

rna_filt <- do.call(cbind, lapply(per_sample, `[[`, "rna_filt"))
adt_filt <- do.call(cbind, lapply(per_sample, `[[`, "adt_filt"))
rm(per_sample)
gc(verbose = FALSE)

meta_filt <- meta_all[colnames(rna_filt), c("donor", "condition", "cellranger_version",
                                           "percent.mt", "percent.rb", "percent.hb",
                                           "adt_isotype", "scDblFinder_class",
                                           "scDblFinder_score"), drop = FALSE]

# Build unified Seurat object with joined RNA and ADT counts layers
seurat_obj <- CreateSeuratObject(
  counts = rna_filt,
  assay = "RNA",
  project = "MS_PBMC_CITEseq",
  meta.data = meta_filt,
  min.cells = 0,
  min.features = 0
)
seurat_obj$orig.ident <- seurat_obj$donor
seurat_obj[["ADT"]] <- CreateAssay5Object(counts = adt_filt)

saveRDS(seurat_obj, "results/stage1_filtered.rds")
message(sprintf(
  "Saved results/stage1_filtered.rds: %d cells (%d raw -> %d retained, %.2f%%).",
  ncol(seurat_obj), nrow(meta_all), ncol(seurat_obj),
  100 * ncol(seurat_obj) / nrow(meta_all)
))

# Diagnostic before/after QC plots
meta_plot <- rbind(
  transform(meta_all, stage = "Before QC"),
  transform(meta_all[meta_all$keep_qc, ], stage = "After QC")
)
meta_plot$stage <- factor(meta_plot$stage, levels = c("Before QC", "After QC"))
meta_plot$nCount_ADT_p1 <- meta_plot$nCount_ADT + 1
meta_plot$adt_isotype_p1 <- meta_plot$adt_isotype + 1

qc_violin <- function(df, yvar, ylab, log_y = FALSE) {
  p <- ggplot(df, aes(x = donor, y = .data[[yvar]], fill = condition)) +
    geom_violin(scale = "width", trim = TRUE, linewidth = 0.25) +
    facet_wrap(~stage, ncol = 1, scales = "free_y") +
    scale_fill_manual(values = c(healthy = "#4C72B0", MS = "#DD8452")) +
    labs(x = NULL, y = ylab) +
    theme_bw(base_size = 9) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1),
          legend.position = "top")
  if (log_y) p <- p + scale_y_log10()
  p
}

p1 <- qc_violin(meta_plot, "nFeature_RNA", "Genes detected (RNA)", log_y = TRUE) +
  geom_hline(yintercept = MIN_RNA_GENES, linetype = "dashed", color = "red", linewidth = 0.3)
p2 <- qc_violin(meta_plot, "percent.mt", "Mitochondrial %") +
  geom_hline(yintercept = MAX_PCT_MT, linetype = "dashed", color = "red", linewidth = 0.3)
p3 <- qc_violin(meta_plot, "nCount_ADT_p1", "ADT UMIs (+1)", log_y = TRUE) +
  geom_hline(yintercept = MIN_ADT_UMI + 1, linetype = "dashed", color = "red", linewidth = 0.3)
p4 <- qc_violin(meta_plot, "adt_isotype_p1", "Isotype control (mIgG1 + 1)", log_y = TRUE)

p_bar <- ggplot(summary_df, aes(x = factor(donor, levels = samples$sample_id))) +
  geom_col(aes(y = raw_cells, fill = "Raw"), alpha = 0.45) +
  geom_col(aes(y = filtered_cells, fill = "Retained"), alpha = 0.9) +
  scale_fill_manual(name = NULL, values = c(Raw = "grey60", Retained = "#2B6CB0")) +
  labs(x = NULL, y = "Cell barcodes", title = "Cell counts before vs. after Stage 1 QC") +
  theme_bw(base_size = 9) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "top")

pdf("results/stage1_qc_plots.pdf", width = 12, height = 8)
print(p1)
print(p2)
print(p3)
print(p4)
print(p_bar)
dev.off()
