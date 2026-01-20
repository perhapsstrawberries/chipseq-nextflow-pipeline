Mini README (Wendy Bui)


1. Final Report (Primary Deliverable)
project3_chipseq_report.ipynb
Full written report with all required sections
All plots included: QC, correlation heatmap, gene body coverage, motif table, Venn diagram, etc.
IGV screenshots for MALAT1 and NEAT1 embedded
project3_chipseq_report.pdf
Exported PDF of the notebook
All figures included

3. Pipeline Code (Nextflow)
main.nf — full DSL2 pipeline
nextflow.config — parameters, profiles (cluster + singularity)
modules/ directory — all process modules, including:
fastqc/
trimmomatic/
bowtie2_build/, bowtie2_align/
samtools_sort/, samtools_flagstat/, samtools_idx/
deeptools_* modules (bamCoverage, computeMatrix, plotCorrelation, plotProfile, multibwsummary)
bedtools_intersect/, bedtools_remove/
homer_* modules (findMotifsGenome, annotatePeaks, findPeaks, pos2bed)

4. Results Directory (results/)
All pipeline outputs stored here, including:
bigwig/ – 4 bigWig tracks (INPUT & IP replicates)
peaks/, peaks_filtered/, peaks_repr/ – peak calling outputs
annotated_peaks/annotated_peaks.txt – HOMER annotation table
motifs/knownResults.txt – placeholder motif file (HG38 not installed in HOMER container)
gene_profile/ – computeMatrix + plotProfile PNG
correlation/ – plotCorrelation heatmap PNG
fastqc/ – FASTQC HTML + zip
multiqc/ – full MultiQC report
Additional submission figures stored as:
MALAT1.png
NEAT1.png

5. Input Data
data/ – fastq files (INPUT + IP replicates)
refs/ – genome FASTA, GTF, blacklist BED, genes BED (provided in course materials)
