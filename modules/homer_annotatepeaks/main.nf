#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process ANNOTATE {
    tag "annotated_peaks"
    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/annotated_peaks", mode: 'copy'

    input:
      path repr_peaks          // this should be repr_peaks_filtered.bed

    output:
      path "annotated_peaks.txt"

    script:
    """
    annotatePeaks.pl \
        ${repr_peaks} \
        /projectnb/bf528/materials/project-3-chipseq/refs/hg38_genes.bed \
        -gtf /projectnb/bf528/materials/project-3-chipseq/refs/gencode.v45.primary_assembly.annotation.gtf \
        > annotated_peaks.txt
    """

}
