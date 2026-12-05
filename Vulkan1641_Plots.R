###############################################################################
## Plakat Vulkanausbruch 1641 (Mount Parker, Philippinen)
## ModE-RA ensmean + Antriebsreihen (VOLC, TSI)

library(ncdf4)
library(maps)

## ---- 0. Einstellungen ---------------------------------------
setwd("C:/Users/emili/OneDrive - Universitaet Bern/Master 1. Semester/Climatology")

file_temp <- "ModE-RA_ensmean_temp2_abs_1420-2009nc.sec"
file_slp  <- "ModE-RA_ensmean_slp_abs_1420-2009nc.sec"
file_prec <- "ModE-RA_ensmean_totprec_abs_1420-2009nc.sec"
file_pred <- "exercise3_predictors.txt"

first_year <- 1421
ref_years  <- 1606:1635
sd_units   <- FALSE       # TRUE = Kartenanomalien in Standardabweichungen
n_events   <- 8           # Anzahl Ereignisse inkl. 1641
save_plots <- TRUE

eruption_year <- 1641
response_years <- 1641:1645
map_years <- 1640:1645     # 1640 = Vergleich vor dem Ausbruch

## ---- 1. Hilfsfunktionen -----------------------------------------------------
open_var <- function(file, varname) {
  f <- nc_open(file)
  v <- f$var[[varname]]
  if (is.null(v)) stop("Variable '", varname, "' nicht gefunden. Vorhanden: ",
                       paste(names(f$var), collapse = ", "))
  dn <- sapply(v$dim, function(d) d$name)
  i_lon  <- grep("^lon",  dn, ignore.case = TRUE)
  i_lat  <- grep("^lat",  dn, ignore.case = TRUE)
  i_time <- grep("^time", dn, ignore.case = TRUE)
  if (length(i_lon) != 1 || length(i_lat) != 1 || length(i_time) != 1)
    stop("Konnte lon/lat/time-Dimensionen fuer ", varname, " nicht eindeutig finden.")
  lon <- v$dim[[i_lon]]$vals
  lat <- v$dim[[i_lat]]$vals
  lon[lon > 180] <- lon[lon > 180] - 360
  ntime <- length(v$dim[[i_time]]$vals)
  cat(varname, ": ", ntime / 12, " Jahre, angenommen ", first_year, "-",
      first_year + ntime / 12 - 1, "\n", sep = "")
  if (ntime == 588 * 12 && first_year != 1421)
    warning("588 Jahre = ModE-RA 1421-2008: first_year sollte 1421 sein!")
  list(f = f, var = varname, nd = length(dn),
       i_lon = i_lon, i_lat = i_lat, i_time = i_time,
       o_lon = order(lon), o_lat = order(lat),
       lon = sort(lon), lat = sort(lat), ntime = ntime)
}

read_month <- function(o, year, month) {
  t_idx <- (year - first_year) * 12 + month
  if (t_idx < 1 || t_idx > o$ntime)
    stop("Zeitpunkt ausserhalb der Daten: ", year, "-", month)
  start <- rep(1, o$nd)
  count <- rep(-1, o$nd)
  start[o$i_time] <- t_idx
  count[o$i_time] <- 1
  x <- ncvar_get(o$f, o$var, start = start, count = count)
  if (o$i_lon > o$i_lat) x <- t(x)
  x[o$o_lon, o$o_lat]
}

JJA <- data.frame(dy = c(0, 0, 0), m = 6:8)
DJF <- data.frame(dy = c(0, 1, 1), m = c(12, 1, 2))

read_season <- function(o, year, season) {
  acc <- 0
  for (i in seq_len(nrow(season)))
    acc <- acc + read_month(o, year + season$dy[i], season$m[i])
  acc / nrow(season)
}

season_clim <- function(o, years, season) {
  arr <- array(NA_real_, dim = c(length(o$lon), length(o$lat), length(years)))
  for (k in seq_along(years))
    arr[, , k] <- read_season(o, years[k], season)
  list(mean = apply(arr, c(1, 2), mean, na.rm = TRUE),
       sd   = apply(arr, c(1, 2), sd, na.rm = TRUE))
}

anom_field <- function(o, year, season, clim, scale = 1) {
  a <- (read_season(o, year, season) - clim$mean) * scale
  if (sd_units) a <- a / (clim$sd * scale)
  a
}

## Flaechengewichteter Regionsmittelwert (Gewicht cos(Breite))
region_mean <- function(x, o, lat_rng, lon_rng) {
  li <- o$lat >= lat_rng[1] & o$lat <= lat_rng[2]
  lo <- o$lon >= lon_rng[1] & o$lon <= lon_rng[2]
  sub <- x[lo, li, drop = FALSE]
  w <- matrix(rep(cos(o$lat[li] * pi / 180), each = sum(lo)),
              nrow = sum(lo))
  ok <- is.finite(sub)
  if (!any(ok)) return(NA_real_)
  sum(sub[ok] * w[ok]) / sum(w[ok])
}

plot_anom_maps <- function(fields, titles, o, zmax, pal, unit,
                           hts = c(10, 3), mar_p = c(4, 4, 3, 1),
                           mar_b = c(3, 8, 0.3, 8), mgp_p = c(3, 1, 0),
                           cex_main = 0.9, cex_lab = 1, cex_axis = 1,
                           cex_bar_lab = 0.9, bar_line = 2,
                           main_line = NULL) {
  ## Die Defaults entsprechen den urspruenglichen Werten - Fig2 groessere Schrift fuer das A0-Plakat.
  n <- length(fields)
  layout(rbind(seq_len(n), rep(n + 1, n)), heights = hts)
  cols <- pal(20)
  for (k in seq_len(n)) {
    z <- pmax(pmin(fields[[k]], zmax), -zmax)
    par(mar = mar_p, mgp = mgp_p)
    image(o$lon, o$lat, z, col = cols, zlim = c(-zmax, zmax), asp = 1,
          xlab = "Longitude", ylab = "Latitude",
          main = if (is.null(main_line)) titles[k] else "",
          cex.main = cex_main, cex.lab = cex_lab, cex.axis = cex_axis)
    if (!is.null(main_line))
      title(main = titles[k], line = main_line, cex.main = cex_main)
    map("world", interior = FALSE, add = TRUE)
    box()
  }
  par(mar = mar_b, mgp = mgp_p)
  s <- seq(-zmax, zmax, length.out = 100)
  image(s, 1, matrix(s, ncol = 1), col = cols, axes = FALSE, xlab = "", ylab = "")
  axis(1, cex.axis = cex_axis)
  box()
  title(xlab = unit, line = bar_line, cex.lab = cex_bar_lab)
  layout(1)
}

zmax_of <- function(fields) {
  z <- signif(quantile(abs(unlist(lapply(fields, as.vector))),
                       0.99, na.rm = TRUE), 2)
  if (!is.finite(z) || z == 0) z <- 1
  z
}

plot_format <- "pdf"
bg_col <- "#F5F4EF"   # Hintergrundfarbe der Plots

out <- function(name, w, h, fun, pt = 12) {
  if (save_plots) {

    # Dateiendung automatisch ersetzen
    name <- sub("\\.(png|jpg|jpeg|pdf|svg|eps)$", "",
                 name, ignore.case = TRUE)
    filename <- paste0(name, ".", plot_format)

    if (plot_format == "pdf") {
      pdf(filename, width = w / 200, height = h / 200,
          onefile = TRUE, useDingbats = FALSE, pointsize = pt,
          bg = bg_col)

    } else if (plot_format == "svg") {
      svg(filename, width = w / 200, height = h / 200, pointsize = pt,
          bg = bg_col)

    } else if (plot_format == "eps") {
      postscript(filename, width = w / 200, height = h / 200,
                 horizontal = FALSE, onefile = FALSE,
                 paper = "special", pointsize = pt, bg = bg_col)

    } else {
      stop("Unbekanntes Plotformat!")
    }

    on.exit(dev.off(), add = TRUE)
    fun()

  } else {
    fun()
  }
}

pal_temp <- colorRampPalette(c("navy", "blue", "cornflowerblue", "white",
                               "lightsalmon", "red", "darkred"))
pal_prec <- colorRampPalette(c("saddlebrown", "burlywood", "white",
                               "lightgreen", "darkgreen"))
unit_t <- if (sd_units) "Anomaly (standard deviations)" else "Temperature anomaly"
unit_p <- if (sd_units) "Anomaly (standard deviations)" else "Precipitation anomaly (data units)"

## ---- 2. Daten oeffnen -------------------------------------------------------
oT <- open_var(file_temp, "temp2")
oS <- open_var(file_slp, "slp")
oP <- open_var(file_prec, "totprec")

## ---- 3. Fig1: JJA-Temperatur Nordhemisphaere und Europa ---------------------
years_all <- 1600:2000
nh <- eu <- rep(NA_real_, length(years_all))

cat("Lese JJA-Temperatur 1600-2000 ...\n")
for (k in seq_along(years_all)) {
  x <- read_season(oT, years_all[k], JJA)
  nh[k] <- region_mean(x, oT, c(0, 90), c(-180, 180))
  eu[k] <- region_mean(x, oT, c(35, 70), c(-10, 40))
}

ref_idx <- years_all %in% ref_years
if (!all(ref_years %in% years_all)) stop("Referenzjahre fehlen in years_all.")

nh_ref_mean <- mean(nh[ref_idx], na.rm = TRUE)
eu_ref_mean <- mean(eu[ref_idx], na.rm = TRUE)
nh_ref_sd <- sd(nh[ref_idx], na.rm = TRUE)
eu_ref_sd <- sd(eu[ref_idx], na.rm = TRUE)

nh_a <- nh - nh_ref_mean
eu_a <- eu - eu_ref_mean

## Standardisierte Anomalien fuer das Ausbruchsjahr
i1641 <- match(eruption_year, years_all)
cat("\nTemperaturwerte fuer ", eruption_year, " (JJA):\n", sep = "")
cat("NH: Temperatur = ", round(nh[i1641], 3),
    "; Anomalie = ", round(nh_a[i1641], 3),
    "; SD Referenz = ", round(nh_ref_sd, 3),
    "; standardisierte Anomalie = ", round(nh_a[i1641] / nh_ref_sd, 3), " SD\n", sep = "")
cat("Europa: Temperatur = ", round(eu[i1641], 3),
    "; Anomalie = ", round(eu_a[i1641], 3),
    "; SD Referenz = ", round(eu_ref_sd, 3),
    "; standardisierte Anomalie = ", round(eu_a[i1641] / eu_ref_sd, 3), " SD\n", sep = "")

runmean <- function(x, n = 11) {
  as.numeric(stats::filter(x, rep(1 / n, n), sides = 2))
}

cat("\nJJA-Anomalien 1638-1646 gegen Referenz ", min(ref_years), "-",
    max(ref_years), ":\n", sep = "")
print(round(data.frame(
  year = 1638:1646,
  NH = nh_a[years_all %in% 1638:1646],
  Europe = eu_a[years_all %in% 1638:1646]
), 3))

plot_ts <- function() {
  par(mfrow = c(2, 1), mar = c(4.2, 5, 3.2, 1))
  sel <- years_all >= 1600 & years_all <= 1680
  marks <- c(1600, 1637, 1641, 1642, 1643, 1644, 1645)
  mark_cols <- c("grey60", "grey60", "blue", "blue", "blue", "blue", "blue")
  mark_lty <- c(3, 3, 1, 2, 2, 2, 2)

  for (nm in c("NH", "EU")) {
    a <- if (nm == "NH") nh_a else eu_a
    ttl <- if (nm == "NH")
      "Northern Hemisphere (0-90N), JJA 2m temperature anomaly"
    else
      "Europe (35-70N, 10W-40E), JJA 2m temperature anomaly"

    rm_a <- runmean(a)
    yl <- range(c(a[sel], rm_a[sel]), na.rm = TRUE)

    ## unten wird Platz fuer die Legende freigehalten (kein Ueberlappen mit Daten)
    plot(years_all[sel], a[sel], type = "l", col = "grey40", lwd = 2,
         ylim = c(yl[1] - 0.38 * diff(yl), yl[2]),
         xlab = "Year", ylab = "Anomaly", main = "",
         cex.lab = 1.15, cex.axis = 1)
    title(main = ttl, line = 1.6, cex.main = 1.2)
    lines(years_all[sel], rm_a[sel], col = "red", lwd = 4)
    abline(h = 0, lty = 2, lwd = 2)

    ## senkrechte Linien enden oberhalb des Legendenbereichs
    usr <- par("usr")
    segments(marks, yl[1] - 0.05 * diff(yl), marks, usr[4],
             col = mark_cols, lty = mark_lty, lwd = 2)

    ## Jahreszahlen oben: 1637 rechtsbuendig, 1641-1645 linksbuendig an der
    ## Linie 1641 -> ueberschneiden sich nicht
    text(1600, usr[4], "1600", adj = c(0.5, -0.5), xpd = NA,
         cex = 1, col = "grey60")
    text(1637, usr[4], "1637", adj = c(1, -0.5), xpd = NA,
         cex = 1, col = "grey60")
    text(1641, usr[4], "1641-1645", adj = c(0, -0.5), xpd = NA,
         cex = 1, col = "blue")

    legend("bottom", c("Annual anomaly", "11-year running mean",
                       "eruption / aerosol period"),
           col = c("grey40", "red", "blue"), lty = c(1, 1, 1),
           lwd = c(2, 4, 2), bty = "n", ncol = 2, cex = 1, seg.len = 1.5)
  }
}
out("Fig1_timeseries_JJA.png", 2500, 2100, plot_ts, pt = 18)

## ---- 4. Fig2: JJA-Temperaturanomalien 1640-1645 -----------------------------
cat("\nBerechne Klimatologie JJA Temperatur ...\n")
clT_jja <- season_clim(oT, ref_years, JJA)
fT <- lapply(map_years, function(y) anom_field(oT, y, JJA, clT_jja))
## A0-Plakat: Originalgroesse 27 x 5.25 Zoll, Schrift 18-22 pt
out("Fig2_JJA_temp_maps_1640-1645.png", 5400, 1050, function()
  plot_anom_maps(fT, as.character(map_years),
                 oT, zmax_of(fT), pal_temp, "JJA 2m temperature anomaly",
                 hts = c(3.35, 1.9), mar_p = c(3.6, 3.6, 2, 0.5),
                 mar_b = c(4, 8, 0.2, 8), mgp_p = c(2.2, 0.6, 0),
                 cex_main = 1.2, cex_lab = 1.15, cex_axis = 1,
                 cex_bar_lab = 1.15, bar_line = 2.6, main_line = 0.5),
  pt = 18)

## ---- 5. Fig3: Winter nach dem Ausbruch: Temperatur und SLP ------------------
cat("\nBerechne Klimatologie DJF Temperatur und SLP ...\n")
clT_djf <- season_clim(oT, ref_years, DJF)
clS_djf <- season_clim(oS, ref_years, DJF)
slp_scale <- if (median(clS_djf$mean, na.rm = TRUE) > 5000) 0.01 else 1
cat("SLP-Skalierung:", slp_scale, "(0.01 = Daten waren in Pa)\n")

w_years <- c(1641, 1642)
w_lab <- c("DJF 1641/42", "DJF 1642/43")
fTw <- lapply(w_years, function(y) anom_field(oT, y, DJF, clT_djf))
fSw <- lapply(w_years, function(y)
  anom_field(oS, y, DJF, clS_djf, scale = slp_scale))

out("Fig3a_DJF_temp_maps.png", 2000, 900, function()
  plot_anom_maps(fTw, paste(w_lab, "2m temperature anomaly"),
                 oT, zmax_of(fTw), pal_temp, unit_t))
out("Fig3b_DJF_slp_maps.png", 2000, 900, function()
  plot_anom_maps(fSw, paste(w_lab, "SLP anomaly"), oS, zmax_of(fSw),
                 pal_temp,
                 if (sd_units) "Anomaly (standard deviations)" else "SLP anomaly (hPa)"))

## ---- 6. Fig4: JJA-Niederschlagsanomalien (ergänzend) ------------------------
cat("\nBerechne Klimatologie JJA Niederschlag ...\n")
clP_jja <- season_clim(oP, ref_years, JJA)
fP <- lapply(map_years[-1], function(y) anom_field(oP, y, JJA, clP_jja))
out("Fig4_JJA_prec_maps_1641-1645.png", 3200, 900, function()
  plot_anom_maps(fP, paste("JJA precipitation anomaly", response_years),
                 oP, zmax_of(fP), pal_prec, unit_p))

## ---- 7. Antriebsreihen VOLC und TSI einlesen --------------------------------
pred <- read.table(file_pred, header = TRUE)
cat("\nSpalten in ", file_pred, ": ",
    paste(names(pred), collapse = ", "), "\n", sep = "")
print(head(pred, 3))

col_volc <- grep("volc", names(pred), ignore.case = TRUE)[1]
col_tsi <- grep("tsi", names(pred), ignore.case = TRUE)[1]
col_year <- grep("^year|^yr|^time", names(pred), ignore.case = TRUE)[1]

if (length(col_volc) == 0 || is.na(col_volc))
  stop("Keine VOLC-Spalte gefunden - Spaltennamen pruefen.")
pred_years <- if (length(col_year) == 0 || is.na(col_year))
  1600:(1599 + nrow(pred)) else pred[[col_year]]

if (length(pred_years) != nrow(pred))
  stop("Jahre passen nicht zur Zeilenzahl. pred_years manuell setzen.")

volc <- pred[[col_volc]]
tsi <- if (length(col_tsi) == 0 || is.na(col_tsi)) NULL else pred[[col_tsi]]

if (!eruption_year %in% pred_years)
  warning("1641 ist nicht in den VOLC-Daten enthalten.")

## ---- 8. Fig5: Superposed-Epoch-Analyse --------------------------------------
## 1641 wird immer aufgenommen. Weitere Ereignisse werden anhand grosser
## VOLC-Ausschlaege ausgewaehlt; Mindestabstand 6 Jahre.
## Die Richtung des VOLC-Signals wird anhand des 1641/42-Werts bestimmt.

volc_1641 <- volc[pred_years == eruption_year]
if (length(volc_1641) == 0 || !is.finite(volc_1641[1]))
  stop("Kein gueltiger VOLC-Wert fuer 1641 gefunden.")

volc_ref <- median(volc, na.rm = TRUE)
sgn <- sign(volc_1641[1] - volc_ref)
if (sgn == 0) sgn <- 1

ord <- order(sgn * volc, decreasing = TRUE, na.last = NA)
events <- eruption_year

for (i in ord) {
  y <- pred_years[i]
  if (y < 1605 || y > 1995) next
  if (all(abs(y - events) > 5)) events <- c(events, y)
  if (length(events) >= n_events) break
}
events <- sort(unique(events))

cat("\nAusgewaehlte Ereignisjahre (1641 ist fix enthalten): ",
    paste(events, collapse = ", "), "\n", sep = "")

lags <- -5:5

epoch <- function(series) {
  out_mat <- matrix(NA_real_, nrow = length(events), ncol = length(lags))
  for (i in seq_along(events)) {
    e <- events[i]
    pre_years <- (e - 5):(e - 1)
    pre_vals <- series[match(pre_years, years_all)]
    pre_mean <- mean(pre_vals, na.rm = TRUE)
    event_vals <- series[match(e + lags, years_all)]
    out_mat[i, ] <- event_vals - pre_mean
  }
  rownames(out_mat) <- events
  colnames(out_mat) <- lags
  out_mat
}

EP_nh <- epoch(nh)
EP_eu <- epoch(eu)

plot_sea <- function() {
  par(mfrow = c(1, 2), mar = c(4, 4.5, 3, 1))
  for (nm in c("NH", "EU")) {
    EP <- if (nm == "NH") EP_nh else EP_eu
    ttl <- if (nm == "NH") "Northern Hemisphere JJA temperature"
           else "Europe JJA temperature"

    matplot(lags, t(EP), type = "l", lty = 1, col = "grey70",
            xlab = "Years relative to eruption year",
            ylab = "Anomaly vs. 5 years before",
            main = ttl, cex.main = 0.95)
    abline(h = 0, lty = 2)
    abline(v = 0, lty = 3)

    i41 <- which(events == eruption_year)
    if (length(i41))
      lines(lags, EP[i41, ], col = "blue", lwd = 2.5)

    mean_ep <- apply(EP, 2, mean, na.rm = TRUE)
    lines(lags, mean_ep, col = "red", lwd = 3)
    legend("bottomright",
           c("Other selected events", "1641 event", "Mean of selected events"),
           col = c("grey70", "blue", "red"), lwd = c(1, 2.5, 3),
           bty = "n", cex = 0.7)
  }
}
out("Fig5_superposed_epoch.png", 2400, 1000, plot_sea)

## ---- 9. Fig6: VOLC und TSI 1600-1700 ----------------------------------------
plot_forc <- function() {
  par(mfrow = c(if (is.null(tsi)) 1 else 2, 1),
      mar = c(4, 4.5, 3, 1))
  sel <- pred_years >= 1600 & pred_years <= 1700

  plot(pred_years[sel], volc[sel], type = "h", col = "darkorange3",
       lwd = 2, xlab = "Year", ylab = "VOLC (data units)",
       main = "Volcanic forcing 1600-1700", cex.main = 0.95)
  abline(v = eruption_year, col = "blue", lty = 1, lwd = 2)
  abline(v = response_years, col = "blue", lty = 3)

  if (!is.null(tsi)) {
    plot(pred_years[sel], tsi[sel], type = "l", col = "goldenrod3",
         lwd = 2, xlab = "Year", ylab = "TSI (data units)",
         main = "Solar forcing 1600-1700", cex.main = 0.95)
    abline(v = eruption_year, col = "blue", lty = 1, lwd = 2)
  }
}
out("Fig6_forcings.png", 2000, 1400, plot_forc)

## ---- 10. Daten schliessen ---------------------------------------------------
nc_close(oT$f)
nc_close(oS$f)
nc_close(oP$f)

cat("\nFertig. Plots liegen im Arbeitsverzeichnis:", getwd(), "\n")