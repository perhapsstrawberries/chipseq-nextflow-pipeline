#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process TRIM {
    tag "$sample_id"
    label 'process_low'
    container 'ghcr.io/bf528/trimmomatic:latest'
    publishDir "${params.outdir}/trim", mode: 'copy'

    input:
        tuple val(sample_id), path(fq)

    output:
        // trimmed reads
        tuple val(sample_id), path("${sample_id}_trimmed.fastq.gz")
        // trim log
        path("${sample_id}_trim.log")

    stub:
    """
    touch ${sample_id}_trimmed.fastq.gz
    touch ${sample_id}_trim.log
    """

    script:
    """
    trimmomatic SE -threads ${task.cpus} \
        $fq ${sample_id}_trimmed.fastq.gz \
        ILLUMINACLIP:${params.adapter_fa}:2:30:10 \
        LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36 \
        2> ${sample_id}_trim.log
    """
}
