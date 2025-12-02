##Downloading short reads from SRA database and de novo assembly of R2s##

#!/bin/bash
#configure to your HPC requirements

#Required tools
#BWA, SAMtools, SPAdes, SRA-Toolkit, fastqc

#Download short reads
wget https://sra-SHORT-READS 

#Convert SRR to fastq
fastq-dump --split-e SHORT-READS

#Run fastqc on data
#fastqc SHORT-READS_1.fastq SHORT-READS_2.fastq

#Index R2 query sequence
bwa index R2-QuerySeqs.fasta

#Map short read sequences to query file
bwa mem R2-QuerySeqs.fasta SHORT-READS_1.fastq SHORT-READS_2.fastq > aln.sam

#Convert sam to bam
samtools sort -O BAM -o aln.bam aln.sam

#Index bam file
samtools index aln.bam

#Extract mapped reads
samtools view -F 4 -b -o mapped.bam aln.bam

#Convert mapped reads to fastq file
samtools fastq mapped.bam > mapped.fastq

#Make spades directories
mkdir spades_denovo
makdir spades_ts

#De novo assembly of R2 mapped reads with Spades denovo and with trusted contigs options
spades.py --12 mapped.fastq -o spades_denovo
spades.py --12 mapped.fastq --trusted-contigs R2-QuerySeqs.fasta -o spades_ts
