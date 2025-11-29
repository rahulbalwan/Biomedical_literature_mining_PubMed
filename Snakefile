configfile: "config/pipeline.yaml"

# Final target: the plot in clean/
rule all:
    input:
        "clean/word_trends_titles.png"

# Step 1: download PMIDs and article XMLs into raw/
rule download_pubmed:
    output:
        "raw/pmids.xml",
        "raw/pmids.txt"
    params:
        # pass "true"/"false" to the bash script based on config.test
        test = lambda wildcards: "true" if config.get("test", False) else "false"
    shell:
        """
        bash scripts/00_download_pubmed.sh {params.test}
        """

# Step 2: parse XML in raw/ into articles.csv in clean/
rule parse_xml:
    input:
        "raw/pmids.txt"
    output:
        "clean/articles.csv"
    shell:
        """
        Rscript scripts/01_parse_pubmed_xml.R raw clean
        """

# Step 3: make tab-separated PMID-year-title file in clean/
rule make_articles_tsv:
    input:
        "clean/articles.csv"
    output:
        "clean/articles.tsv"
    shell:
        """
        Rscript scripts/02_make_articles_tsv.R clean
        """

# Step 4: tidytext processing of titles into clean/title_tokens.tsv
rule process_titles:
    input:
        "clean/articles.tsv"
    output:
        "clean/title_tokens.tsv"
    shell:
        """
        Rscript scripts/03_process_titles_tidytext.R clean
        """

# Step 5: visualisation into clean/word_trends_titles.png
rule visualise_trends:
    input:
        "clean/title_tokens.tsv"
    output:
        "clean/word_trends_titles.png"
    shell:
        """
        Rscript scripts/04_visualise_word_trends.R clean
        """
