#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process MULTIQC {
    label 'process_low'
    container 'ghcr.io/bf528/multiqc:latest'
    publishDir "${params.outdir}/multiqc", mode: 'copy'

    input:
        path qc_files

    output:
        path "multiqc_report.html"

    script:
    """
    multiqc -o . ${params.outdir}
    """
}
