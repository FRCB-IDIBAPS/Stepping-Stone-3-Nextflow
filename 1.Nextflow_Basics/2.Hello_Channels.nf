#!/usr/bin/env nextflow

// Run: nextflow run 2.Hello_Channels.nf
// Adapted from Seqera's "Hello Nextflow" training (CC BY-NC-SA 4.0)

params.input = 'data/greetings.csv'

process sayHello {

    input:
    val greeting

    output:
    path "${greeting}.txt"

    script:
    """
    echo '${greeting}' > '${greeting}.txt'
    """
}

workflow HELLO {

    take:
    greeting_ch

    main:
    // One task per greeting, in parallel
    sayHello(greeting_ch)

    emit:
    greeting_files = sayHello.out
}

workflow {
    // A channel with one greeting per line of the CSV file
    greeting_ch = channel.fromPath(params.input)
        .splitCsv()
        .map { line -> line[0] }
        // .view()

    HELLO(greeting_ch)
}
