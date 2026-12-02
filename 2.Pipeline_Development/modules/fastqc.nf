process FASTQC {

    container "${ workflow.containerEngine in ['singularity', 'apptainer'] &&
        (file("${workflow.launchDir}/Singularity/fastqc.sif").exists() || !params.download_images.toBoolean()) ?
        "${workflow.launchDir}/Singularity/fastqc.sif" :
        'https://depot.galaxyproject.org/singularity/fastqc:0.12.1--hdfd78af_0' }"

    tag "${sample}"

    input:
    tuple val(sample), path(reads)

    output:
    path '*_fastqc.html', emit: html
    path '*_fastqc.zip', emit: zip

    script:
    """
    fastqc --threads ${task.cpus} ${reads}
    """
}
