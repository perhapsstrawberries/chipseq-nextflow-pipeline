#!/usr/bin/env nextflow
nextflow.enable.dsl=2

process SAMTOOLS_IDX {
    tag "$sample_id"
    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir "${params.outdir}/bam", mode: 'copy'

    input:
        // from SAMTOOLS_SORT: (sample_id, bam)
        tuple val(sample_id), path(bam)

    output:
        // pass along BOTH the bam and its index
        tuple val(sample_id), path(bam), path("${bam}.bai")

    script:
    """
    samtools index ${bam}
    """
}
