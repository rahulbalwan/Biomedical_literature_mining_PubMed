# Technology Addiction Mini Project (AHDS Project)

This repository contains a reproducible data science pipeline to explore research trends
on "technology addiction" using PubMed data.

# Tools and languages

- Language: R 
- Workflow manager : Snakemake
- Package manager : Conda
- Target systems :  macOS and BluePebble (HPC)

# Project structure

- scripts/ – Bash and R scripts for data download, processing, and visualisation  
- raw/ – directory where raw PubMed XML files are stored after download  
- clean/ – directory for cleaned data (CSV/TSV) and the final plot  
- config/ – Snakemake configuration, including pipeline.yaml with the test flag  
- Snakefile – Snakemake workflow 
- environment.yml – cross-platform Conda environment file (creates `env_2759006`)
- .gitignore – ensures raw/clean data and Snakemake internals are not tracked in git  
- run_snakemake.slurm - bash script to submit snakemake job to compute node (HPC, Bluepebble)


 # Execution (Test Mode: Latest 20 articles)

 - conda env create -f environment.yml 
 - conda activate env_2759006
 - snakemake --profile .

