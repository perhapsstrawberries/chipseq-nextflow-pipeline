#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process ANNOTATE {
    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/annotated_peaks", mode: 'copy'

    input:
        path(peaks_bed)

    output:
        path("annotated_peaks.txt")

    stub:
    """
    touch annotated_peaks.txt
    """

    script:
    """
    annotatePeaks.pl $peaks_bed \
        hg38 \
        -gtf ${params.gtf} \
        -fa ${params.genome} \
        > annotated_peaks.txt
    """
}
