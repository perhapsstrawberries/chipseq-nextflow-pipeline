#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process SAMTOOLS_SORT {
    tag "$sample_id"
    label 'process_medium'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir "${params.outdir}/bam_sorted", mode: 'copy'

    input:
        tuple val(sample_id), path(bam)

    output:
        tuple val(sample_id), path("${sample_id}.sorted.bam")

    stub:
    """
    touch ${sample_id}.sorted.bam
    """

    script:
    """
    samtools sort -@ ${task.cpus} -o ${sample_id}.sorted.bam $bam
    """
}
