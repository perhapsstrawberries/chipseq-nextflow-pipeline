#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process FASTQC {
    tag "$sample_id"
    label 'process_low'
    container 'ghcr.io/bf528/fastqc:latest'
    publishDir "${params.outdir}/fastqc", mode: 'copy'

    input:
        tuple val(sample_id), path(fq)

    output:
        tuple val(sample_id), path("*.zip"), path("*.html")

    stub:
    """
    touch ${sample_id}_fastqc.zip
    touch ${sample_id}_fastqc.html
    """

    script:
    """
    fastqc -o . $fq
    """
}
