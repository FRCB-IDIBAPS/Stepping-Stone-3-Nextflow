#!/usr/bin/env nextflow

// Run: nextflow run main.nf -profile apptainer
// Inspired by Seqera's "Nextflow for RNAseq" training (CC BY-NC-SA 4.0)

// The modules
include { TRIM_GALORE } from './modules/trim_galore.nf'
// TODO 2: include FASTQC
// TODO 3: include SALMON
// TODO 4: include MULTIQC

workflow RNASEQ {

    take:
    reads_ch
    index

    main:
    reads_ch.view { sample, reads -> "${sample} ${reads*.name}" }

    // TODO 1: trim the reads with TRIM_GALORE

    // TODO 2: quality control of the trimmed reads with FASTQC

    // TODO 3: quantify the trimmed reads with SALMON (it also needs the index)

    // TODO 4: gather all the reports in one channel, and run MULTIQC once

    // TODO 5: emit the results of SALMON and the report of MULTIQC
}

workflow {
    // One element per line of the samplesheet: [ sample, [ fastq_1, fastq_2 ] ]
    reads_ch = channel.fromPath(params.input)
        .splitCsv(header: true)
        .map { row -> tuple(row.sample, [file(row.fastq_1), file(row.fastq_2)]) }

    index = file(params.salmon_index)

    RNASEQ(reads_ch, index)
}
