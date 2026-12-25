# Run once in the RStudio console; requires internet access.
required <- c("quantmod", "TTR", "xts", "zoo")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) install.packages(missing, repos = "https://cloud.r-project.org")
for (pkg in required) {
  stopifnot(requireNamespace(pkg, quietly = TRUE))
  cat(pkg, as.character(packageVersion(pkg)), "installed\n")
}
cat("R version:", R.version.string, "\n")
