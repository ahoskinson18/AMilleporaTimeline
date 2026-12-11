#!/bin/bash

mkdir -p /home/jd168612/AMilleporaTimeline/genome
cd /home/jd168612/AMilleporaTimeline/genome

ASSEMBLY=GCF_013753865.1_Amil_v2.1
URL=https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/013/753/865/${ASSEMBLY}

#download appropriate files

curl -fsSLO "$URL/${ASSEMBLY}_genomic.fna.gz"
curl -fsSLO "$URL/${ASSEMBLY}_genomic.gtf.gz"
curl -fsSLO "$URL/md5checksums.txt"

#unzip fna genome and generate exon reference for rsem

gunzip -c "${ASSEMBLY}_genomic.fna.gz" > "${ASSEMBLY}_genomic.fna"
gunzip -c "${ASSEMBLY}_genomic.gtf.gz" | awk -F'\t' '$3 == "exon"' > "${ASSEMBLY}_exons.gtf"

#generate annotation table

gunzip -c "${ASSEMBLY}_genomic.gtf.gz" \
    | awk -F'\t' '$3 == "transcript"' \
    | perl -ne 'my ($t) = /transcript_id "([^"]+)"/; my ($g) = /gene_id "([^"]+)"/;
                my ($p) = /product "([^"]+)"/; print join("\t", $t, $g, $p // ""), "\n";' \
    | sort -u \
    | { printf "transcript_id\tgene_id\tproduct\n"; cat; } > "${ASSEMBLY}_tx2gene.tsv"

echo "Exons: $(wc -l < "${ASSEMBLY}_exons.gtf")  Transcripts: $(($(wc -l < "${ASSEMBLY}_tx2gene.tsv") - 1))"
