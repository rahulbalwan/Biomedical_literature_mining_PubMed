#!/usr/bin/env Rscript

library(tidyverse)

# Read the CSV created earlier
articles <- read_csv("data/articles.csv", show_col_types = FALSE)

# Clean and filter:
#    - remove NA titles
#    - remove empty titles ("")
#    - squash extra spaces
articles_clean <- articles %>%
  mutate(
    title = stringr::str_squish(title),
    year = as.character(year)   # keep year as text
  ) %>%
  filter(!is.na(title), title != "")

# Keep exactly 3 columns in the required order:
#    PMID, year, title
articles_tsv <- articles_clean %>%
  transmute(
    PMID = pmid,
    year = year,
    title = title
  )

# Write as TAB-separated file
output_path <- "data/articles.tsv"
write_tsv(articles_tsv, output_path)

cat("Saved tab-separated file to", output_path, "\n")
cat("Rows:", nrow(articles_tsv), "\n")
