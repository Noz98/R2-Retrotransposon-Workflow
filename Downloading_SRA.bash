##Downloading long reads from SRA database and sensitive BLASTN search##

#!/bin/bash
#configure to your HPC requirements
#Required tools
#BLAST+, SRA-Toolkit, seqtk, fastqc

#Download long reads
wget https://sra-LONG-READS 
#Convert SRR to fastq
fastq-dump SRR-LONG-READS

#Convert fastq to fasta
seqtk seq -a lONG-READS.fastq > lONG-READS.fasta

#Run fastqc on data
#fastqc lONG-READS.fasta
#Concatanate fasta if there are multiple
#cat *lONG-READS.fasta  > LONG-READS-COMBINED.fasta

#Make blast database using long reads
makeblastdb -in lONG-READS.fasta -dbtype nucl -out LONG-READS_db
#Sensitive blast search using R2 query sequences
blastn -query R2-QuerySeqs.fasta -db LONG-READS_db -word_size 7 -outfmt "6 qseqid sseqid sseq pident length mismatch gapopen qstart qend sstart send evalue bitscore" > LONG-READS_best_matches
 
#Extract best hits as fasta file
awk '{print ">"$2"\n"$3}' LONG-READS_best_matches > seqs.fasta
