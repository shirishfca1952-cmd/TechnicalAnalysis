# Reusable stock data and statistics utilities.
# Data source: Yahoo Finance via quantmod. Internet access is required.
read_portfolio <- function(path = "portfolio.txt") {
  if (!file.exists(path)) stop("Portfolio file missing: ", path)
  symbols <- trimws(readLines(path, warn = FALSE))
  symbols <- unique(toupper(symbols[nzchar(symbols) & !grepl("^#", symbols)]))
  if (!length(symbols)) stop("Portfolio has no stock symbols")
  if (any(!grepl("^[A-Z0-9.^=-]+$", symbols))) stop("Invalid symbol in portfolio")
  symbols
}

load_stock_data <- function(path = "portfolio.txt", from = Sys.Date() - 365,
                            to = Sys.Date()) {
  if (!requireNamespace("quantmod", quietly = TRUE)) stop("Install quantmod")
  symbols <- read_portfolio(path)
  result <- list()
  for (symbol in symbols) {
    tryCatch({
      raw <- quantmod::getSymbols(symbol, src = "yahoo", from = from,
                                   to = to, auto.assign = FALSE, warnings = FALSE)
      if (NROW(raw) == 0) stop("No rows returned")
      df <- data.frame(Date = as.Date(zoo::index(raw)),
                       zoo::coredata(raw), check.names = FALSE)
      names(df) <- c("Date", "Open", "High", "Low", "Close", "Volume", "Adjusted")[seq_along(df)]
      # Dataset uses an independent data frame per symbol.
      result[[symbol]] <- df
    }, error = function(e) {
      warning(sprintf("Skipping %s: %s", symbol, conditionMessage(e)), call. = FALSE)
    })
  }
  if (!length(result)) stop("No stock data retrieved. Check internet, symbols and dates.")
  result
}

# For continuous closing prices, an exact repeated-value mode might not exist.
# Return NA when there is no unique repeated value or when tied modes occur.
price_mode <- function(x) {
  x <- x[is.finite(x)]
  if (!length(x)) return(NA_real_)
  freq <- table(x)
  if (max(freq) < 2L || sum(freq == max(freq)) != 1L) return(NA_real_)
  as.numeric(names(freq)[which.max(freq)])
}

calculate_statistics <- function(stock_df, symbol = "STOCK", ma_period = 20L) {
  if (!requireNamespace("TTR", quietly = TRUE)) stop("Install TTR")
  if (!is.data.frame(stock_df) || !"Close" %in% names(stock_df))
    stop("Stock must be a data frame with Close column")
  if (length(ma_period) != 1L || is.na(ma_period) || ma_period < 1 ||
      ma_period != as.integer(ma_period)) stop("ma_period must be a positive integer")
  prices <- as.numeric(stock_df$Close)
  valid <- prices[is.finite(prices)]
  if (!length(valid)) stop("No valid closing prices")
  rolling <- rep(NA_real_, length(prices))
  if (length(prices) >= ma_period)
    rolling <- as.numeric(TTR::SMA(prices, n = as.integer(ma_period)))
  enriched <- stock_df
  enriched[[paste0("SMA", ma_period)]] <- rolling
  summary <- data.frame(Symbol = symbol, Observations = length(valid),
                        Mean = mean(valid), Mode = price_mode(valid),
                        Median = median(valid),
                        StdDev = if (length(valid) > 1) stats::sd(valid) else NA_real_,
                        LatestClose = tail(valid, 1),
                        LatestSMA = if (all(is.na(rolling))) NA_real_ else tail(na.omit(rolling), 1),
                        SMA_Period = ma_period, row.names = NULL)
  list(data = enriched, summary = summary)
}

analyze_portfolio <- function(stocks, ma_period = 20L) {
  output <- lapply(names(stocks), function(sym)
    calculate_statistics(stocks[[sym]], symbol = sym, ma_period = ma_period))
  names(output) <- names(stocks)
  list(by_symbol = output, statistics = do.call(rbind, lapply(output, `[[`, "summary")))
}
