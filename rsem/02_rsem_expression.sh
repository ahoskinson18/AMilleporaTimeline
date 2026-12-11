#!/bin/bash
#SBATCH --job-name=rsem_expression
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --time=12:00:00
#SBATCH --output=logs/%x_%A_%a.out

set -euo pipefail

export PATH="$HOME/bin:$PATH"

PROJECT=/home/jd168612/AMilleporaTimeline
SAMPLES="$PROJECT/rsem/samples.csv"
RSEM_REF=$PROJECT/rsem_reference/amil_v2.1/rsem_ref
OUTDIR=$PROJECT/rsem/rsem_results
mkdir -p "$OUTDIR"

#checks - presence in path
for t in rsem-calculate-expression bowtie2 samtools; do
  command -v "$t" >/dev/null || { echo "$t not on PATH" >&2; exit 1; }
done
#Which task is being handled
IFS=, read -r sample r1 r2 < <(sed -n "$((SLURM_ARRAY_TASK_ID + 1))p" "$SAMPLES") || true
[ -n "${sample:-}" ] || { echo "No row for array task $SLURM_ARRAY_TASK_ID" >&2; exit 1; }
[ -f "$r1" ] && [ -f "$r2" ] || { echo "Missing read files for $sample" >&2; exit 1; }
#skip finished taks
if [ -s "$OUTDIR/$sample.genes.results" ]; then
  echo "$sample already finished, skipping"; exit 0
fi
#match error logs
echo "Sample $sample (task $SLURM_ARRAY_TASK_ID)"
#calculation
rsem-calculate-expression \
    --paired-end \
    --bowtie2 \
    --strandedness "$STRAND" \
    --num-threads "$SLURM_CPUS_PER_TASK" \
    --no-bam-output \
    "$r1" "$r2" \
    "$RSEM_REF" \
    "$OUTDIR/$sample"

