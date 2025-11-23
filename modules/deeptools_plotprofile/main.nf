#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process PLOTPROFILE {
    label 'process_low'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/gene_profile", mode: 'copy'

    input:
        path(matrix)

    output:
        path("gene_signal_profile.png")

    stub:
    """
    touch gene_signal_profile.png
    """

    script:
    """
    plotProfile \
        -m $matrix \
        -o gene_signal_profile.png
    """
}
