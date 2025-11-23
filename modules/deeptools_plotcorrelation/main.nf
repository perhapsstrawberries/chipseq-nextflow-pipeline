#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process PLOTCORRELATION {
    label 'process_low'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/correlation", mode: 'copy'

    input:
        path(matrix)

    output:
        path("correlation_plot.png")

    stub:
    """
    touch correlation_plot.png
    """

    script:
    """
    plotCorrelation \
        -in $matrix \
        -o correlation_plot.png \
        --corMethod ${params.corrtype ?: 'pearson'} \
        --whatToPlot heatmap \
        --skipZeros
    """
}
