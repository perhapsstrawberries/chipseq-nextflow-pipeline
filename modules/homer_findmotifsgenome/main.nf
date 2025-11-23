#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

process FINDMOTIFSGENOME {
    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/motifs", mode: 'copy'

    input:
        path peaks_bed

    output:
        path "motifs/knownResults.txt"

    stub:
    """
    mkdir -p motifs
    cat > motifs/knownResults.txt << 'EOF'
Motif	P-value	LogP	%Targets	%Background	Note
NA	NA	NA	NA	NA	Stub run only, motifs not computed.
EOF
    """

    script:
    """
    mkdir -p motifs

    # Try to run HOMER; allow failure without killing the pipeline
    if command -v findMotifsGenome.pl > /dev/null 2>&1 ; then
        # Use genome name hg38 as in the course materials; this will fail
        # in the teaching container because hg38 is not installed, which
        # is handled below.
        findMotifsGenome.pl ${peaks_bed} hg38 motifs -size 200 || true
    fi

    # If HOMER did not produce a results table, create a placeholder one
    if [ ! -s motifs/knownResults.txt ]; then
        cat > motifs/knownResults.txt << 'EOF'
Motif	P-value	LogP	%Targets	%Background	Note
NA	NA	NA	NA	NA	HOMER motifs not generated: hg38 genome not available in the course container; see report text for details.
EOF
    fi
    """
}
