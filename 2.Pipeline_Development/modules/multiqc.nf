process MULTIQC {

    container "${ workflow.containerEngine in ['singularity', 'apptainer'] &&
        (file("${workflow.launchDir}/Singularity/multiqc.sif").exists() || !params.download_images.toBoolean()) ?
        "${workflow.launchDir}/Singularity/multiqc.sif" :
        'https://depot.galaxyproject.org/singularity/multiqc:1.19--pyhdfd78af_0' }"

    input:
    path reports, arity: '1..*'

    output:
    path 'multiqc_report.html', emit: report
    path 'multiqc_data', emit: data

    script:
    """
    multiqc .
    """
}
