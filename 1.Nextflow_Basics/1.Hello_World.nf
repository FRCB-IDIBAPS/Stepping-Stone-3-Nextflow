#!/usr/bin/env nextflow

// Run: nextflow run 1.Hello_World.nf
// Adapted from Seqera's "Hello Nextflow" training (CC BY-NC-SA 4.0)

params.greeting = 'Hello World!'

// A process describes one task
process sayHello {

    input:
    val greeting

    output:
    path 'output.txt'

    script:
    """
    echo '${greeting}' > output.txt
    """
}

// A workflow says which processes run
workflow HELLO {

    take:
    greeting

    main:
    sayHello(greeting)

    emit:
    greeting_file = sayHello.out
}

// The script starts here
workflow {
    HELLO(params.greeting)
}
