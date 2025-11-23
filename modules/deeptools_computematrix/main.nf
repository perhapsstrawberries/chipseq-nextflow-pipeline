#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process COMPUTEMATRIX {
    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/gene_profile", mode: 'copy'

    // list of IP bigWig paths + genes BED
    input:
        val bw_list
        path genes_bed

    output:
        path("ip_gene_matrix.gz")

    stub:
    """
    touch ip_gene_matrix.gz
    """

    script:
    """
    computeMatrix scale-regions \
        -S ${bw_list.join(' ')} \
        -R $genes_bed \
        -b ${params.window} \
        -a ${params.window} \
        -o ip_gene_matrix.gz
    """
}
