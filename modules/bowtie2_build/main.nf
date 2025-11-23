#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process BOWTIE2_BUILD {
    tag "$genome_fa"
    label 'process_medium'
    container 'ghcr.io/bf528/bowtie2:latest'
    publishDir "${params.outdir}/bowtie2_index", mode: 'copy'

    input:
        path genome_fa

    output:
        // directory containing index files (bt2_index.*.bt2)
        path "bowtie2_index"

    script:
    """
    mkdir -p bowtie2_index

    # Build Bowtie2 index into bowtie2_index/ with basename 'bt2_index'
    bowtie2-build "${genome_fa}" bowtie2_index/bt2_index
    """
}
