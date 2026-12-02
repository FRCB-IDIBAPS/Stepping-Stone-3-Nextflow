process TRIM_GALORE {

    container "${ workflow.containerEngine in ['singularity', 'apptainer'] &&
        (file("${workflow.launchDir}/Singularity/trim_galore.sif").exists() || !params.download_images.toBoolean()) ?
        "${workflow.launchDir}/Singularity/trim_galore.sif" :
        'https://depot.galaxyproject.org/singularity/trim-galore:2.1.0--h9ee0642_0' }"

    tag "${sample}"

    input:
    tuple val(sample), path(reads)

    output:
    tuple val(sample), path("${sample}_val_*.fq.gz"), emit: reads
    path '*_trimming_report.txt', emit: report

    script:
    """
    trim_galore --paired --cores ${task.cpus} --basename ${sample} -o . ${reads}
    """
}
