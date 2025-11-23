#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process TAGDIR {
    tag "$sample_id"
    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/tagdirs", mode: 'copy'

    input:
        tuple val(sample_id), path(sorted_bam)

    output:
        tuple val(sample_id), path("${sample_id}_tags")

    stub:
    """
    mkdir ${sample_id}_tags
    """

    script:
    """
    makeTagDirectory ${sample_id}_tags $sorted_bam
    """
}
