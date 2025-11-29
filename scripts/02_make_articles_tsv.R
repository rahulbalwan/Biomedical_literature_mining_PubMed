#!/usr/bin/env Rscript

library(tidyverse)

# Arg: clean_dir
args <- commandArgs(trailingOnly = TRUE)
clean_dir <- ifelse(length(args) >= 1, args[1], "clean")
dir.create(clean_dir, showWarnings = FALSE, recursive = TRUE)

articles <- read_csv(file.path(clean_dir, "articles.csv"), show_col_types = FALSE)

articles_clean <- articles %>%
  mutate(
    title = stringr::str_squish(title),
    year  = as.character(year)
  ) %>%
  filter(!is.na(title), title != "")

articles_tsv <- articles_clean %>%
  transmute(
    PMID  = pmid,
    year  = year,
    title = title
  )

output_path <- file.path(clean_dir, "articles.tsv")
write_tsv(articles_tsv, output_path)

cat("Saved", nrow(articles_tsv), "rows to", output_path, "\n")
