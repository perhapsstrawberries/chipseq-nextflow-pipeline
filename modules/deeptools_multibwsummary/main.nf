#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process MULTIBWSUMMARY {
    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/correlation", mode: 'copy'

    // list of bigWig paths from .collect()
    input:
        val bw_list

    output:
        path("bw_all.npz")

    stub:
    """
    touch bw_all.npz
    """

    script:
    """
    multiBigwigSummary bins \
        -b ${bw_list.join(' ')} \
        -o bw_all.npz
    """
}
