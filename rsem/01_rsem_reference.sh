#!/bin/bash
#SBATCH --job-name=rsem_reference
#SBATCH --cpus-per-task=4
#SBATCH --mem=7G
#SBATCH --time=04:00:00
#SBATCH --output=logs/%x_%j.out

set -euo pipefail

export PATH="$HOME/bin:$PATH"

cd /home/jd168612/AMilleporaTimeline/rsem

ASSEMBLY=GCF_013753865.1_Amil_v2.1
REF_DIR=/home/jd168612/AMilleporaTimeline/genome
GENOME="$REF_DIR/${ASSEMBLY}_genomic.fna"
GTF="$REF_DIR/${ASSEMBLY}_exons.gtf"

RSEM_REF=/home/jd168612/AMilleporaTimeline/rsem_reference/amil_v2.1
mkdir -p "$RSEM_REF"

rsem-prepare-reference \
  --gtf "$GTF" \
  --bowtie2 \
  --num-threads 4 \
  "$GENOME" \
  "$RSEM_REF/rsem_ref"