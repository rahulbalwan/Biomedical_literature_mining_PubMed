#!/usr/bin/env Rscript

library(tidyverse)
library(tidytext)
library(SnowballC) 

# Read the tab-separated articles file (from Step 2)
articles <- read_tsv("data/articles.tsv", show_col_types = FALSE)

# We expect columns: PMID, year, title
cat("Read", nrow(articles), "articles from data/articles.tsv\n")

# Tokenise titles into words (one word per row)
title_tokens <- articles %>%
  # keep only what we need
  select(PMID, year, title) %>%
  # unnest_tokens:
  # - lowercases
  # - removes punctuation
  unnest_tokens(word, title)

cat("After tokenisation:", nrow(title_tokens), "rows (PMID-year-word combinations)\n")

# Remove stopwords (using tidytext's built-in stop_words)
data("stop_words")  # loads the stop_words tibble

title_tokens <- title_tokens %>%
  anti_join(stop_words, by = "word")

cat("After removing stopwords:", nrow(title_tokens), "rows\n")

# Remove tokens containing digits (like '2020', '5g', etc.)
title_tokens <- title_tokens %>%
  filter(!str_detect(word, "\\d"))

cat("After removing tokens with digits:", nrow(title_tokens), "rows\n")

# add a stemmed version of the word
title_tokens <- title_tokens %>%
  mutate(
    word_stem = wordStem(word, language = "en")
  )

# Save the processed tokens as a tab-separated file
output_path <- "data/title_tokens.tsv"

write_tsv(title_tokens, output_path)

cat("Saved processed title tokens to", output_path, "\n")
