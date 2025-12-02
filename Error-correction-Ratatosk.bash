##Downloading long and short reads from SRA database and error correction prior sensitive BLASTN search##

#!/bin/bash
#configure to your HPC requirements

#Required tools
#BLAST+, BWA, SAMtools, SPAdes, SRA-Toolkit, fastqc

#Download short reads
wget https://sra-SHORT-READS 

#Download long reads
wget https://sra-long-READS 
#Convert SRR to fastq
fastq-dump --split-e SHORT-READS
fastq-dump SRR-LONG-READS

#Run fastqc on data
fastqc SHORT-READS_1.fastq SHORT-READS_2.fastq
fastqc LONG-READS.fasta

#Concatanate long reads
cat *.fastq > LONG-READS.fastq

#Create a list file containing short read headers named short_reads.lst

#Error correct long reads with short reads with Ratatosk
Ratatosk correct -v -c 32 -s short_reads.lst -l LONG-READS.fastq -o corrected_LONG-READS

#Convert fastq to fasta
seqtk seq -a lONG-READS.fastq > lONG-READS.fasta

#Make blast database using error-corrected long reads
makeblastdb -in lONG-READS.fasta -dbtype nucl -out LONG-READS_db
#Sensitive blast search using R2 query sequences
blastn -query R2-QuerySeqs.fasta -db LONG-READS_db -word_size 7 -outfmt "6 qseqid sseqid sseq pident length mismatch gapopen qstart qend sstart send evalue bitscore" > LONG-READS_best_matches
 
#Extract best hits as fasta file
awk '{print ">"$2"\n"$3}' LONG-READS_best_matches > seqs.fasta

