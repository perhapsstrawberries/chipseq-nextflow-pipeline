#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process POS2BED {
    label 'process_low'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/peaks_bed", mode: 'copy'

    input:
        path(homer_txt)

    output:
        path("${homer_txt.baseName}.bed")

    stub:
    """
    touch ${homer_txt.baseName}.bed
    """

    script:
    """
    pos2bed.pl $homer_txt > ${homer_txt.baseName}.bed
    """
}
