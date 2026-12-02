process DESEQ2 {

    container "${ workflow.containerEngine in ['singularity', 'apptainer'] &&
        (file("${workflow.launchDir}/Singularity/deseq2.sif").exists() || !params.download_images.toBoolean()) ?
        "${workflow.launchDir}/Singularity/deseq2.sif" :
        'https://depot.galaxyproject.org/singularity/bioconductor-deseq2:1.46.0--r44he5774e6_1' }"

    input:
    path quant_dirs, arity: '1..*'
    path design
    path genes

    output:
    path 'deseq2_results.tsv', emit: results
    path 'expected_genes.tsv', emit: expected
    path 'expected_genes.pdf', emit: plot

    script:
    template 'deseq2.R'
}
