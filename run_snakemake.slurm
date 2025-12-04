#!/usr/bin/env bash

#SBATCH --account=SSCM037184
#SBATCH --job-name=ahds_snakemake
#SBATCH --partition=teach_cpu
#SBATCH --nodes=1
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G


# Go to directory
cd "$SLURM_SUBMIT_DIR"

# Activate project Environment
conda activate env_2759006

# Run the snakemake pipeline
snakemake --profile .

