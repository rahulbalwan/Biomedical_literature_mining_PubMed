#!/usr/bin/env Rscript

library(tidyverse)
library(tidytext)
library(SnowballC)

# Arg: clean_dir
args <- commandArgs(trailingOnly = TRUE)
clean_dir <- ifelse(length(args) >= 1, args[1], "clean")
dir.create(clean_dir, showWarnings = FALSE, recursive = TRUE)

articles <- read_tsv(file.path(clean_dir, "articles.tsv"), show_col_types = FALSE)
cat("Read", nrow(articles), "articles from articles.tsv\n")

title_tokens <- articles %>%
  select(PMID, year, title) %>%
  unnest_tokens(word, title)

data("stop_words")

title_tokens <- title_tokens %>%
  anti_join(stop_words, by = "word") %>%
  filter(!str_detect(word, "\\d")) %>%
  mutate(
    word_stem = wordStem(word, language = "en")
  )

output_path <- file.path(clean_dir, "title_tokens.tsv")
write_tsv(title_tokens, output_path)

cat("Saved", nrow(title_tokens), "rows to", output_path, "\n")
