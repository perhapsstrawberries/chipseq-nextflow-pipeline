#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

/*
 * Run HOMER findPeaks on each IP/control pair.
 * Input:  (rep, ip_tags, input_tags)
 * Output: rep-specific peak table repX_peaks.txt
 */

process FINDPEAKS {
    tag "${rep}"
    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/peaks", mode: 'copy'

    input:
        tuple val(rep), path(ip_tags), path(input_tags)

    output:
        path("${rep}_peaks.txt")

    stub:
    """
    echo -e "PeakID\tchr\tstart\tend\tNote" > ${rep}_peaks.txt
    echo -e "NA\tNA\tNA\tNA\tStub peak file created in stub mode." >> ${rep}_peaks.txt
    """

    script:
    """
    findPeaks ${ip_tags} \
        -style factor \
        -o ${rep}_peaks.txt \
        -i ${input_tags}
    """
}
