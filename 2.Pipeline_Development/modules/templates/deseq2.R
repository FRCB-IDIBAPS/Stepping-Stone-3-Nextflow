#!/usr/bin/env Rscript
# Differential expression with DESeq2: treated samples against WT
suppressPackageStartupMessages(library(DESeq2))

# One Salmon folder per sample: the folder name is the sample name
samples <- strsplit("${quant_dirs}", " ")[[1]]
quant <- lapply(samples, function(s) read.delim(file.path(s, "quant.sf"), row.names = 1))
counts <- sapply(quant, function(q) round(q[, "NumReads"]))
dimnames(counts) <- list(rownames(quant[[1]]), samples)

# The design: one condition per sample, WT is the reference
design <- read.csv("${design}", row.names = 1)
samples <- intersect(rownames(design), samples)
design <- design[samples, , drop = FALSE]
counts <- counts[, samples]
design[, "condition"] <- relevel(factor(design[, "condition"]), ref = "WT")
treated <- setdiff(levels(design[, "condition"]), "WT")[1]

dds <- DESeq(DESeqDataSetFromMatrix(counts, design, ~ condition))
res <- as.data.frame(results(dds, contrast = c("condition", treated, "WT")))

# All genes
all <- data.frame(gene_id = rownames(res), res[, c("baseMean", "log2FoldChange", "pvalue", "padj")])
write.table(all, "deseq2_results.tsv", sep = "\t", quote = FALSE, row.names = FALSE)

# The expected genes: normalized counts, log2 fold change and adjusted p-value
genes <- read.csv("${genes}")
norm <- round(counts(dds, normalized = TRUE)[genes[, "gene_id"], , drop = FALSE], 1)
stats <- res[genes[, "gene_id"], c("log2FoldChange", "padj")]
expected <- data.frame(genes, norm, signif(stats, 3), check.names = FALSE)
write.table(expected, "expected_genes.tsv", sep = "\t", quote = FALSE, row.names = FALSE)

# One bar plot per expected gene, coloured by condition
colours <- c("grey60", "tomato")[as.integer(design[, "condition"])]
pdf("expected_genes.pdf", width = 3.5 * nrow(genes), height = 4.5)
par(mfrow = c(1, nrow(genes)), mar = c(10, 4, 3, 1))
for (i in seq_len(nrow(genes))) {
    barplot(norm[i, ], col = colours, las = 2, ylab = "normalized counts",
            main = paste(genes[i, "gene_id"], genes[i, "gene_name"]))
}
legend("topright", legend = levels(design[, "condition"]), fill = c("grey60", "tomato"), cex = 0.8)
invisible(dev.off())
