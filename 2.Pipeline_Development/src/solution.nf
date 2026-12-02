#!/usr/bin/env nextflow

// Run: nextflow run src/solution.nf -profile apptainer
// Inspired by Seqera's "Nextflow for RNAseq" training (CC BY-NC-SA 4.0)

// The modules
include { TRIM_GALORE } from '../modules/trim_galore.nf'
include { FASTQC } from '../modules/fastqc.nf'
include { SALMON } from '../modules/salmon.nf'
include { MULTIQC } from '../modules/multiqc.nf'
include { DESEQ2 } from '../modules/deseq2.nf'

workflow RNASEQ {

    take:
    reads_ch
    index

    main:
    TRIM_GALORE(reads_ch)

    // The trimmed reads go to two processes
    FASTQC(TRIM_GALORE.out.reads)
    SALMON(TRIM_GALORE.out.reads, index)

    // All the reports, in one list
    reports_ch = TRIM_GALORE.out.report
        .mix(FASTQC.out.zip)
        .mix(SALMON.out.results)
        .collect()

    MULTIQC(reports_ch)

    // All the Salmon folders together, compared with DESeq2
    DESEQ2(SALMON.out.results.collect(), file(params.design), file(params.expected_genes))

    emit:
    quant = SALMON.out.results
    report = MULTIQC.out.report
    deseq2 = DESEQ2.out.expected
}

workflow {
    // One element per line of the samplesheet: [ sample, [ fastq_1, fastq_2 ] ]
    reads_ch = channel.fromPath(params.input)
        .splitCsv(header: true)
        .map { row -> tuple(row.sample, [file(row.fastq_1), file(row.fastq_2)]) }

    index = file(params.salmon_index)

    RNASEQ(reads_ch, index)
}
