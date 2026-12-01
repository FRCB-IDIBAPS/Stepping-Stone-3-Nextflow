#!/usr/bin/env nextflow

// Run: nextflow run 3.Hello_Modules.nf
// Adapted from Seqera's "Hello Nextflow" training (CC BY-NC-SA 4.0)

// Each process is in its own file
include { sayHello } from './modules/sayHello.nf'
include { convertToUpper } from './modules/convertToUpper.nf'
include { collectGreetings } from './modules/collectGreetings.nf'

params.input = 'data/greetings.csv'
params.batch = 'batch'

workflow HELLO {

    take:
    greeting_ch
    batch

    main:
    // The output of one process is the input of the next one
    sayHello(greeting_ch)
    convertToUpper(sayHello.out)

    // collect() gathers all the files for a single task
    collectGreetings(convertToUpper.out.collect(), batch)

    emit:
    collected = collectGreetings.out.outfile
    report = collectGreetings.out.report
}

workflow {
    greeting_ch = channel.fromPath(params.input)
        .splitCsv()
        .map { line -> line[0] }

    HELLO(greeting_ch, params.batch)
}
