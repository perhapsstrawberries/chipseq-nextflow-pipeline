#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process BEDTOOLS_REMOVE {
    label 'process_low'
    container 'ghcr.io/bf528/bedtools:latest'
    publishDir "${params.outdir}/peaks_filtered", mode: 'copy'

    input:
        path(repr_bed)
        path(blacklist_bed)

    output:
        path("repr_peaks_filtered.bed")

    stub:
    """
    touch repr_peaks_filtered.bed
    """

    script:
    """
    bedtools intersect -a $repr_bed -b $blacklist_bed -v > repr_peaks_filtered.bed
    """
}
