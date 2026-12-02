process SALMON {

    container "${ workflow.containerEngine in ['singularity', 'apptainer'] &&
        (file("${workflow.launchDir}/Singularity/salmon.sif").exists() || !params.download_images.toBoolean()) ?
        "${workflow.launchDir}/Singularity/salmon.sif" :
        'https://depot.galaxyproject.org/singularity/salmon:1.10.3--haf24da9_3' }"

    tag "${sample}"

    input:
    tuple val(sample), path(reads)
    path index

    output:
    path "${sample}", emit: results

    script:
    """
    salmon quant -i ${index} -l A \
        -1 ${reads[0]} -2 ${reads[1]} \
        -p ${task.cpus} -o ${sample}
    """
}
