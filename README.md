# Visual Rhymes

This repository contains the data and analysis scripts for the "Visual Rhymes" project. The project explores language use, word frequencies, and semantic associations across different experimental groups (artists, scientists, controls, etc.) when describing visual rhymes.

## Project Structure

- `data/`
  - `raw/`: Raw datasets (`dataset_visual_rhyme.csv`, `visual_rhymes_rows.csv`, etc.)
  - `external/`: External resources such as GloVe word embeddings.
- `src/`
  - `python/`: Python scripts for computing basic word frequencies, preprocessing, and generating exploratory word clouds.
  - `R/`: R scripts for td-idf analysis, text vector space modeling, and semantic similarity computation using `quanteda`, `text2vec`, etc.
- `results/`
  - `figures/`: Visualizations (e.g., word clouds, matrices heatmaps).
  - `tables/`: Generated CSV data with computed word frequencies.
  - `statistics/`: R workspaces, execution histories, and JASP statistical files.
- `docs/`: Relevant manuscripts, reports, and papers.
- `resources/`: NLP tutorials and additional resource materials.

## Setup & Requirements

### Python Requirements
The Python scripts depend on `pandas`, `nltk`, `matplotlib`, and `wordcloud`. You can install them with:
```bash
pip install -r requirements.txt
```
*(Note: some NLTK dictionaries might be downloaded at runtime in the scripts).*

### R Requirements
The R scripts require the following packages:
- `tidyverse`, `dplyr`, `ggplot2`, `stringr`, `readr`
- `quanteda`, `quanteda.textplots`
- `text2vec`
- `textstem`
- `ggpubr`

## Usage Instructions

**Note on working directories:** 
- **Python scripts**: You can run them from anywhere. They use `pathlib` relative paths and will locate files relative to the project root.
- **R Scripts**: Set your R working directory to the **project root** before running these scripts. They rely on relative paths like `data/raw/dataset_visual_rhyme.csv`.

#### Example - Running a Python script
```bash
# from the repository root:
python src/python/compute_wordfrequency.py
```

#### Example - Running an R script
```R
# in R console at repository root:
source("src/R/word_embedding.R")
```
