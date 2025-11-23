#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process FINDPEAKS {
    tag "$rep"
    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/peaks", mode: 'copy'

    // paired tagdirs: (rep, ip_tags, input_tags)
    input:
        tuple val(rep), path(ip_tags), path(input_tags)

    output:
        path("${rep}_peaks.txt")

    stub:
    """
    touch ${rep}_peaks.txt
    """

    script:
    """
    findPeaks $ip_tags \
        -style factor \
        -o ${rep}_peaks.txt \
        -i $input_tags
    """
}
