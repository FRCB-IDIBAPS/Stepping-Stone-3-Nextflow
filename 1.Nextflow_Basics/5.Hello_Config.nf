#!/usr/bin/env nextflow

// Run: nextflow run 5.Hello_Config.nf -profile laptop,singularity
// Adapted from Seqera's "Hello Nextflow" training (CC BY-NC-SA 4.0)

include { sayHello } from './modules/sayHello.nf'
include { convertToUpper } from './modules/convertToUpper.nf'
include { collectGreetings } from './modules/collectGreetings.nf'
include { cowpy } from './modules/cowpy.nf'

// The parameters are now in the config file

workflow HELLO {

    take:
    greeting_ch
    batch
    character

    main:
    sayHello(greeting_ch)
    convertToUpper(sayHello.out)
    collectGreetings(convertToUpper.out.collect(), batch)
    cowpy(collectGreetings.out.outfile, character)

    emit:
    collected = collectGreetings.out.outfile
    report = collectGreetings.out.report
    art = cowpy.out
}

workflow {
    greeting_ch = channel.fromPath(params.input)
        .splitCsv()
        .map { line -> line[0] }

    HELLO(greeting_ch, params.batch, params.character)
}
