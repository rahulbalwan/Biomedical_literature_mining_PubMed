#!/usr/bin/env Rscript

library(xml2)
library(tidyverse)

# extract a publication year
extract_year <- function(doc) {

  year <- xml_text(xml_find_first(doc, ".//PubDate/Year"))
  
  if (length(year) == 0) {
    year <- NA_character_
  }
  
  if (is.na(year) || year == "") {
    medline_date <- xml_text(xml_find_first(doc, ".//PubDate/MedlineDate"))
    if (length(medline_date) == 0) {
      medline_date <- NA_character_
    }
    
    if (is.na(medline_date) || medline_date == "") {
      return(NA_character_)
    } else {
      
      yr <- stringr::str_extract(medline_date, "\\d{4}")
      return(yr)
    }
  }
  
  return(year)
}

# Function to parse a single XML file safely
parse_one_article <- function(path) {
  if (file.size(path) == 0) {
    message("Skipping empty file: ", path)
    return(NULL)
  }
  
  # Try reading XML
  doc <- tryCatch(
    read_xml(path),
    error = function(e) {
      message("Failed to read XML in ", path, ": ", e$message)
      return(NULL)
    }
  )
  
  if (is.null(doc)) {
    return(NULL)
  }
  
  pmid <- xml_text(xml_find_first(doc, ".//PMID"))
  if (length(pmid) == 0) pmid <- NA_character_
  
  title <- xml_text(xml_find_first(doc, ".//ArticleTitle"))
  if (length(title) == 0) title <- NA_character_
  
  # Abstract can have multiple pieces and paste them together
  abstract_nodes <- xml_find_all(doc, ".//AbstractText")
  abstract <- paste(xml_text(abstract_nodes), collapse = " ")
  if (abstract == "") abstract <- NA_character_
  
  year <- extract_year(doc)
  
  tibble(
    pmid = pmid,
    title = title,
    abstract = abstract,
    year = year
  )
}

# List all article XML files
xml_files <- list.files("data", pattern = "^article-.*\\.xml$", full.names = TRUE)

cat("Found", length(xml_files), "XML files.\n")

# Apply to all files and combine, skipping NULLs
cat("Parsing XML files...\n")
articles_list <- lapply(xml_files, parse_one_article)
articles_list <- articles_list[!vapply(articles_list, is.null, logical(1))]

articles <- bind_rows(articles_list)

cat("Parsed", nrow(articles), "articles.\n")

# Save to CSV
output_path <- "data/articles.csv"
write_csv(articles, output_path)
cat("Saved tidy data to", output_path, "\n")
