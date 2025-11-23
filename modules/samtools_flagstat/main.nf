#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process SAMTOOLS_FLAGSTAT {
    tag "$sample_id"
    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir "${params.outdir}/flagstat", mode: 'copy'

    input:
        tuple val(sample_id), path(sorted_bam)

    output:
        tuple val(sample_id), path("${sample_id}_flagstat.txt")

    stub:
    """
    touch ${sample_id}_flagstat.txt
    """

    script:
    """
    samtools flagstat $sorted_bam > ${sample_id}_flagstat.txt
    """
}
