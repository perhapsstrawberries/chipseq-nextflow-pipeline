#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process BOWTIE2_ALIGN {
    tag "$sample_id"
    label 'process_medium'                     // still requests 8 cores
    container 'ghcr.io/bf528/bowtie2:latest'
    publishDir "${params.outdir}/bam", mode: 'copy'

    input:
        tuple val(sample_id), path(trimmed_fastq)
        path bt2_index_dir                     // "bowtie2_index" from BOWTIE2_BUILD

    output:
        tuple val(sample_id), path("${sample_id}.bam")

    script:
    """
    bowtie2 \
      -x "${bt2_index_dir}/bt2_index" \
      -U "${trimmed_fastq}" \
      -p 6 \
    | samtools view -bS - > "${sample_id}.bam"
    """
}
