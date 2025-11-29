#!/usr/bin/env bash
set -euo pipefail

#bash scripts/download_pubmed.sh [true|false]
TEST_MODE="${1:-false}"   # default false if not given

RAW_DIR="raw"
mkdir -p "${RAW_DIR}"

# Download list of PMIDs (article IDs)
ESEARCH_URL="https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi?db=pubmed&term=%22gaming+disorder%22+OR+%22smartphone+addiction%22+OR+%22internet+addiction%22+OR+%22social+media+addiction%22&retmax=10000"

echo "Downloading list of PMIDs..."
curl -s "${ESEARCH_URL}" > "${RAW_DIR}/pmids.xml"

# Extract PMIDs into pmids.txt
echo "Extracting PMIDs..."
grep -o '<Id>[0-9]\+</Id>' "${RAW_DIR}/pmids.xml" | sed 's/<Id>//; s/<\/Id>//' > "${RAW_DIR}/pmids.txt"

# If test mode is on, keep only first 20 PMIDs
if [ "${TEST_MODE}" = "true" ]; then
  echo "TEST MODE: keeping only first 20 PMIDs"
  head -n 20 "${RAW_DIR}/pmids.txt" > "${RAW_DIR}/pmids_20.txt"
  mv "${RAW_DIR}/pmids_20.txt" "${RAW_DIR}/pmids.txt"
fi

PMID_COUNT=$(wc -l < "${RAW_DIR}/pmids.txt" | tr -d ' ')
echo "Will download ${PMID_COUNT} articles."

# Download each article XML
while read -r pmid; do
  echo "Fetching PMID ${pmid} ..."
  curl -s "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=pubmed&id=${pmid}&retmode=xml" \
    > "${RAW_DIR}/article-${pmid}.xml"
  sleep 1
done < "${RAW_DIR}/pmids.txt"

echo "Download complete."
