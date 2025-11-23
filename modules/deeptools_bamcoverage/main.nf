#!/usr/bin/env nextflow
nextflow.enable.dsl=2

process BAMCOVERAGE {
    tag "$sample_id"
    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/bigwig", mode: 'copy'

    input:
        // from SAMTOOLS_IDX: (sample_id, bam, bai)
        tuple val(sample_id), path(bam), path(bai)

    output:
        tuple val(sample_id), path("${sample_id}.bw")

    script:
    """
    bamCoverage -b ${bam} -o ${sample_id}.bw -p 8
    """
}
