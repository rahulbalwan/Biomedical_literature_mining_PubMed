# Technology Addiction Mini Project (AHDS Project)

This project implements an analysis pipeline to explore dechnology addiction in a resproducilbe manner. The code uses Conda, Snakemake, Bash and R.
The Pipeline:
- Downloads PubMed IDs and article XMLs via NCBI E-utilities API
- parses and cleans the articles (PMID, year, title)
- tokenises and prpcesses titles using tidytext
- produces a visualisation of word-stem trends over time

# Tools and languages

- Language: R 
- Workflow manager: Snakemake
- Package manager: Conda
- Target systems:  macOS and BluePebble (HPC)
- Reproducibility: Git

# Project structure

- scripts/ – Bash and R scripts for data download, processing, and visualisation  
- raw/ – directory where raw PubMed XML files are stored after download  
- clean/ – directory for cleaned data (CSV/TSV) and the final plot  
- config/ – Snakemake configuration, including pipeline.yaml with the test flag  
- Snakefile – Snakemake workflow 
- config.yaml - Snakemake profile configuration (used by --profile)
- environment.yml – cross-platform Conda environment file (creates `env_2759006`)
- .gitignore – ensures raw/clean data and Snakemake internals are not tracked in git  
- run_snakemake.slurm - bash script to submit snakemake job to compute node (HPC, Bluepebble)


 # Execution 
 
 - conda env create -f environment.yml 
 - config/pipeline.yaml 
    test: true  # process 20 articles
    test: fasle  # process all articles
 - conda activate env_2759006
 - snakemake --profile .

