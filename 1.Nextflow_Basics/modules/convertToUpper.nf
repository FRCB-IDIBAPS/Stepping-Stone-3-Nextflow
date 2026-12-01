process convertToUpper {

    input:
    path input_file, stageAs: 'input/*'

    output:
    path "${input_file.baseName}.txt"

    script:
    """
    cat ${input_file} | tr '[a-z]' '[A-Z]' > '${input_file.baseName}.txt'
    """
}
