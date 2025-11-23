#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

/*
 * Project 3 ChIP-seq pipeline
 * Week 1: QC → trim → align → sort/index → flagstat → bigWig → MultiQC
 * Week 2: correlation + HOMER peaks + reproducible filtered peaks + annotation
 * Week 3: computeMatrix/plotProfile for IP samples + HOMER motif finding
 */

include { FASTQC             } from './modules/fastqc'
include { TRIM               } from './modules/trimmomatic'
include { BOWTIE2_BUILD      } from './modules/bowtie2_build'
include { BOWTIE2_ALIGN      } from './modules/bowtie2_align'
include { SAMTOOLS_SORT      } from './modules/samtools_sort'
include { SAMTOOLS_IDX       } from './modules/samtools_idx'
include { SAMTOOLS_FLAGSTAT  } from './modules/samtools_flagstat'
include { BAMCOVERAGE        } from './modules/deeptools_bamcoverage'
include { MULTIQC            } from './modules/multiqc'
include { MULTIBWSUMMARY     } from './modules/deeptools_multibwsummary'
include { PLOTCORRELATION    } from './modules/deeptools_plotcorrelation'
include { TAGDIR             } from './modules/homer_maketagdir'
include { FINDPEAKS          } from './modules/homer_findpeaks'
include { POS2BED            } from './modules/homer_pos2bed'
include { BEDTOOLS_INTERSECT } from './modules/bedtools_intersect'
include { BEDTOOLS_REMOVE    } from './modules/bedtools_remove'
include { ANNOTATE           } from './modules/homer_annotatepeaks'
include { COMPUTEMATRIX      } from './modules/deeptools_computematrix'
include { PLOTPROFILE        } from './modules/deeptools_plotprofile'
include { FINDMOTIFSGENOME   } from './modules/homer_findmotifsgenome'

workflow {

    /*
     * Input from samplesheet (columns: name,path)
     * Produces: read_ch → (sample_id, fastq)
     */
    Channel
        .fromPath(params.samplesheet)
        .splitCsv(header: true)
        .map { row -> tuple(row.name, file(row.path)) }
        .set { read_ch }

    // -------- Week 1: QC, trim, align, sort/index, flagstat, bigWigs --------

    // FastQC on raw reads
    raw_fastqc_ch = FASTQC(read_ch)

    // Trimming (single-end) → trimmed fastq + trim log
    (trimmed_ch, trimlog_ch) = TRIM(read_ch)

    // Bowtie2 index from reference genome fasta (params.genome)
    genome_fa_ch = Channel.value( file(params.genome) )
    bt2_index_ch  = BOWTIE2_BUILD(genome_fa_ch)

    // Alignment with Bowtie2 → unsorted BAM
    aligned_bam_ch = BOWTIE2_ALIGN(trimmed_ch, bt2_index_ch)

    // Sort and index BAMs
    sorted_bam_ch   = SAMTOOLS_SORT(aligned_bam_ch)
    indexed_bam_ch  = SAMTOOLS_IDX(sorted_bam_ch)

    // Alignment statistics
    flagstat_ch = SAMTOOLS_FLAGSTAT(sorted_bam_ch)

    // bigWig coverage tracks
    bigwig_ch = BAMCOVERAGE(indexed_bam_ch)

    // -------- Week 2: bigWig correlation --------

    bw_list_ch = bigwig_ch
        .map { sample_id, bw -> bw }
        .collect()

    matrix_ch = MULTIBWSUMMARY(bw_list_ch)
    correlation_plot_ch = PLOTCORRELATION(matrix_ch)

    // -------- Week 2: HOMER tag directories and peak calling --------

    // Tag directories per sample from sorted BAMs → (sample_id, tags_dir)
    tagdir_ch = TAGDIR(sorted_bam_ch)

    // IP tagdirs: (rep, ip_tags)
    ip_tagdir_ch = tagdir_ch
        .filter { sample_id, tags_dir -> sample_id.startsWith('IP_') }
        .map { sample_id, tags_dir ->
            def m   = (sample_id =~ /(rep[0-9]+)/)
            def rep = m ? m[0][1] : sample_id       // "rep1" / "rep2"
            tuple(rep, tags_dir)
        }

    // INPUT tagdirs: (rep, input_tags)
    input_tagdir_ch = tagdir_ch
        .filter { sample_id, tags_dir -> sample_id.startsWith('INPUT_') }
        .map { sample_id, tags_dir ->
            def m   = (sample_id =~ /(rep[0-9]+)/)
            def rep = m ? m[0][1] : sample_id
            tuple(rep, tags_dir)
        }

    // Join IP and INPUT tagdirs by replicate ID → (rep, ip_tags, input_tags)
    paired_tagdir_ch = ip_tagdir_ch.join(input_tagdir_ch)

    // HOMER findPeaks for each replicate pair
    peaks_txt_ch = FINDPEAKS(paired_tagdir_ch)

    // Convert HOMER peaks txt → BED
    peaks_bed_ch = POS2BED(peaks_txt_ch)

    // Reproducible peaks across replicates with bedtools intersect
    peaks_bed_list_ch = peaks_bed_ch.collect()
    repr_peaks_ch = BEDTOOLS_INTERSECT(peaks_bed_list_ch)  // repr_peaks.bed

    // Remove blacklist regions
    blacklist_ch = Channel.value( file(params.blacklist) )
    repr_peaks_filtered_ch = BEDTOOLS_REMOVE(repr_peaks_ch, blacklist_ch)

    // Annotate filtered peaks
    annotated_peaks_ch = ANNOTATE(repr_peaks_filtered_ch)

    // -------- Week 3: gene-body signal profile for IP samples only --------

    ip_bigwig_ch = bigwig_ch.filter { sample_id, bw ->
        sample_id.startsWith('IP_')
    }

    ip_bw_list_ch = ip_bigwig_ch
        .map { sample_id, bw -> bw }
        .collect()

    genes_bed_ch = Channel.value( file(params.ucsc_genes) )

    gene_matrix_ch = COMPUTEMATRIX(ip_bw_list_ch, genes_bed_ch)
    gene_profile_plot_ch = PLOTPROFILE(gene_matrix_ch)

    // -------- Week 3: motif enrichment on reproducible filtered peaks --------

    motifs_ch = FINDMOTIFSGENOME(repr_peaks_filtered_ch)

    // -------- MultiQC: run after QC outputs exist --------

    flagstat_list_ch = flagstat_ch
        .map { sample_id, flagstat_file -> flagstat_file }
        .collect()

    multiqc_report_ch = MULTIQC(flagstat_list_ch)
}
