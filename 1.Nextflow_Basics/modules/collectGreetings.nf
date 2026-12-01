process collectGreetings {

    input:
    path input_files, arity: '1..*'
    val batch_name

    output:
    path "COLLECTED-${batch_name}.txt", emit: outfile
    path "${batch_name}-report.txt", emit: report

    script:
    def count_greetings = input_files.size()
    """
    cat ${input_files} > 'COLLECTED-${batch_name}.txt'
    echo 'There were ${count_greetings} greetings in this batch.' > '${batch_name}-report.txt'
    """
}
