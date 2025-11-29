#!/usr/bin/env Rscript

library(tidyverse)

# Read the processed title tokens
tokens <- read_tsv("data/title_tokens.tsv", show_col_types = FALSE)

cat("Loaded", nrow(tokens), "token rows from data/title_tokens.tsv\n")

# Clean year and drop rows with missing / non-numeric year
tokens <- tokens %>%
  mutate(year = as.integer(year)) %>%
  filter(!is.na(year))

cat("After filtering to numeric years:", length(unique(tokens$year)), "unique years\n")

# Choose word stems of interest (technology-addiction-related)
stems_of_interest <- c("game", "internet", "smartphon", "social", "media", "addict")

tokens_interest <- tokens %>%
  filter(word_stem %in% stems_of_interest)

cat("Tokens with stems of interest:", nrow(tokens_interest), "\n")

# Count how many TITLES per year contain each stem

titles_per_stem_year <- tokens_interest %>%
  distinct(PMID, year, word_stem) %>%   # one row per (PMID, year, stem)
  count(year, word_stem, name = "n_titles")

cat("Rows in titles_per_stem_year:", nrow(titles_per_stem_year), "\n")

titles_per_year <- tokens %>%
  distinct(PMID, year) %>%
  count(year, name = "total_titles")

# Join to get proportion of titles mentioning each stem
stem_trends <- titles_per_stem_year %>%
  left_join(titles_per_year, by = "year") %>%
  mutate(
    prop_titles = n_titles / total_titles
  )

# Make a line plot of proportion of titles mentioning each stem over time
p <- stem_trends %>%
  ggplot(aes(x = year, y = prop_titles, colour = word_stem)) +
  geom_line(linewidth = 1) +
  geom_point(size = 1.5) +
  labs(
    title = "Trends in key technology-addiction-related words in article titles over time",
    x = "Publication year",
    y = "Proportion of titles mentioning word stem",
    colour = "Word stem"
  ) +
  theme_minimal()

# Save the plot
output_plot <- "data/word_trends_titles.png"
ggsave(output_plot, p, width = 8, height = 5, dpi = 300)

cat("Saved plot to", output_plot, "\n")
