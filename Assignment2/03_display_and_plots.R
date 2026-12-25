# Run from the Assignment2 working directory after installing packages.
source("02_stock_functions.R")
stocks <- load_stock_data("portfolio.txt")
analysis <- analyze_portfolio(stocks, ma_period = 20)

# Tabular outputs in console
for (sym in names(stocks)) {
  cat("\n=========", sym, "=========\n")
  print(utils::head(analysis$by_symbol[[sym]]$data, 6))
  cat("Latest observations:\n")
  print(utils::tail(analysis$by_symbol[[sym]]$data, 6))
}
cat("\nPortfolio statistics:\n")
print(analysis$statistics, row.names = FALSE, digits = 4)

# Export data and summary to CSV.
dir.create("outputs", showWarnings = FALSE)
utils::write.csv(analysis$statistics, "outputs/portfolio_statistics.csv", row.names = FALSE)
for (sym in names(analysis$by_symbol)) {
  utils::write.csv(analysis$by_symbol[[sym]]$data,
                   file.path("outputs", paste0(sym, "_prices.csv")), row.names = FALSE)
}

# Side-by-side charts for each stock: close/SMA and daily trading volume.
for (sym in names(analysis$by_symbol)) {
  x <- analysis$by_symbol[[sym]]$data
  png(file.path("outputs", paste0(sym, "_chart.png")), width = 1100, height = 800)
  oldpar <- par(mfrow = c(2,1), mar = c(4, 4, 3, 1))
  plot(x$Date, x$Close, type = "l", col = "steelblue", lwd = 2,
       main = paste(sym, "Closing price and 20-day SMA"),
       xlab = "Date", ylab = "Price (USD)")
  lines(x$Date, x$SMA20, col = "firebrick", lwd = 2)
  legend("topleft", legend = c("Close", "SMA20"),
         col = c("steelblue", "firebrick"), lty = 1, bty = "n")
  plot(x$Date, x$Volume, type = "h", col = "gray45", main = paste(sym, "Volume"),
       xlab = "Date", ylab = "Shares")
  par(oldpar)
  dev.off()
}
cat("\nSaved CSV files and PNG charts to outputs/\n")
