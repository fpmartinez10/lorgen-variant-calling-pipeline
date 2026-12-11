#!/usr/bin/env bash
# Download the small public nf-core test data set into a directory laid out
# the way lorgen expects (two lanes per sample). Usage: fetch_test_data.sh DIR
set -euo pipefail

dest="${1:?usage: fetch_test_data.sh DIR}"
base="https://github.com/nf-core/test-datasets/raw/refs/heads/modules/data/genomics/homo_sapiens"

mkdir -p "$dest/reads"
fetch() { curl -fsSL --retry 3 -o "$2" "$1"; }

fetch "$base/genome/genome.fasta"               "$dest/genome.fasta"
fetch "$base/genome/genome.bed"                 "$dest/genome.bed"
fetch "$base/genome/vcf/gnomAD.r2.1.1.vcf.gz"     "$dest/gnomad.vcf.gz"
fetch "$base/genome/vcf/gnomAD.r2.1.1.vcf.gz.tbi" "$dest/gnomad.vcf.gz.tbi"

fetch "$base/illumina/fastq/test_1.fastq.gz" "$dest/reads/sample1_S1_L001_R1_001.fastq.gz"
fetch "$base/illumina/fastq/test_2.fastq.gz" "$dest/reads/sample1_S1_L001_R2_001.fastq.gz"
# The pipeline merges two lanes per sample; reuse the same reads for lane 2.
cp "$dest/reads/sample1_S1_L001_R1_001.fastq.gz" "$dest/reads/sample1_S1_L002_R1_001.fastq.gz"
cp "$dest/reads/sample1_S1_L001_R2_001.fastq.gz" "$dest/reads/sample1_S1_L002_R2_001.fastq.gz"
echo "Test data ready in $dest"
