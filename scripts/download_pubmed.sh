#!/usr/bin/env bash

mkdir -p data
#Note, under data we will be having two different data pmids.xml and pmids.txt

# 1) Download list of PMIDs (article IDs) into data/pmids.xml
curl "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi?db=pubmed&term=%22gaming+disorder%22+OR+%22smartphone+addiction%22+OR+%22internet+addiction%22+OR+%22social+media+addiction%22&retmax=10000" \
  > data/pmids.xml

# 2) Extract just the PMIDs into data/pmids.txt (one ID per line)
grep -o '<Id>[0-9]\+</Id>' data/pmids.xml | sed 's/<Id>//; s/<\/Id>//' > data/pmids.txt

# 3) For each PMID, download the article XML with a 1 second pause
while read -r pmid; do
  echo "Downloading article for PMID: $pmid"
  curl "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=pubmed&id=${pmid}" \
    > "data/article-${pmid}.xml"
  sleep 1    
done < data/pmids.txt
