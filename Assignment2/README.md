# TechnicalAnalysis / Assignment2

BDA400 Assignment 2: Technical Analysis using R, Preliminary Stage.

## Project structure
- `portfolio.txt`: four illustrative stock ticker symbols, one per line. Replace with your own portfolio if required.
- `01_setup_packages.R`: install and verify packages.
- `02_stock_functions.R`: portfolio reader, Yahoo downloader, descriptive statistics and 20-day SMA.
- `03_display_and_plots.R`: console display, CSV exports and chart PNGs.
- `BDA400_Assignment2_Report.docx`: editable report with marked evidence slots.

## Run
1. Install R from https://cran.r-project.org and RStudio Desktop from https://posit.co/download/rstudio-desktop/.
2. In RStudio, open `Assignment2` as your working directory (Session > Set Working Directory > Choose Directory).
3. Run `source("01_setup_packages.R")` in the R console.
4. Run `source("03_display_and_plots.R")`. Internet access and Yahoo Finance availability are necessary.
5. Inspect printed tables and the newly generated `outputs/` CSV and PNG files.
6. Capture your own screenshots of GitHub, R installation, RStudio, package install, data tables and rendered charts; paste in report evidence slots.
7. In GitHub create repository `TechnicalAnalysis`, create subfolder `Assignment2`, upload all deliverables and replace the repository-link field in the report.

**Note:** This package does not claim the GitHub repository, RStudio installation, package installation, Yahoo download or screenshots have been completed. Runtime testing of R files was not available in the authoring environment.
