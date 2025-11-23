#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process BEDTOOLS_INTERSECT {
    label 'process_low'
    container 'ghcr.io/bf528/bedtools:latest'
    publishDir "${params.outdir}/peaks_repr", mode: 'copy'

    // list of BED peak files from all replicates
    input:
        val bed_list

    output:
        path("repr_peaks.bed")

    stub:
    """
    touch repr_peaks.bed
    """

    script:
    """
    # assumes exactly two replicate BED files in bed_list[0] and bed_list[1]
    bedtools intersect -a ${bed_list[0]} -b ${bed_list[1]} -u > repr_peaks.bed
    """
}
