Mini README (Wendy Bui)
This folder contains all deliverables required for BF528 Project 3.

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

# Project 3 Nextflow Template

For this project, remember to keep in a few things:

1. Most of the required references and files can be found in your `nextflow.config`

2. Make sure you give each process a label to request an appropriate amount of resources

3. Use the singularity containers provided on the website directions for the project

4. I have given you valid stub commands that will let you troubleshoot your workflow logic using the `-stub-run` command
- The stub-run commands assume that the first element in the tuple from the initial channel is named `sample_id` in processes
- Ensure that the appropriate inputs for certain processes are a tuple with the first element being the name from the initial channel
- The findPeaks stub will not be the same as `sample_id`. Remember that you will need to run findPeaks using the paired samples
(IP_rep1 + INPUT_rep1) and (IP_rep2 + INPUT_rep2). You should name the peak outputs using the replicate (i.e. rep1_peaks.txt and rep2_peaks.txt)
- You may alter the names used in the stub-run if it's easier for you

The stub runs assume that you have something like below so that it can name the fake files using the sample names - this will ensure
that your stub runs execute the same number of processes as the full pipeline should.
```
input:
tuple val(sample_id), path(file)
```

5. Use the subsampled data to start out with - you may need to eventually switch to the full data before your
pipeline is technically complete as sometimes peak calling may fail if not given enough input reads. 
- When the pipeline is working, change the `params` value in the original channel to the params encoding the
location of the full_samplesheet.csv

6. To remove regions using the blacklist, there are optional flags available in the `bedtools intersect` command

7. Create a single jupyter notebook that contains all of the results / figures and your write-up
