# =====================================================================
# inti/kalibrasi.R  -  Kalibrasi IRT instrumen CBT dengan mirt (JANGAN DIUBAH)
#
# Alur CBT berbasis IRT:
#  1. Instrumen tetap dikerjakan peserta (parameter boleh belum ada).
#  2. Administrator menjalankan kalibrasi: mirt::mirt() dengan estimasi
#     marginal maximum likelihood (algoritma EM; Bock & Aitkin, 1981)
#     pada matriks 0/1 peserta x butir.
#  3. Parameter a, b, c disimpan ke instrumen_cbt.xlsx (skala theta
#     rerata 0, SD 1), lalu SEMUA sesi CBT diskor ulang dengan
#     mirt::fscores() pada model berparameter tetap (inti/skor.R),
#     sama persis dengan cara peserta berikutnya diskor.
#
# Rujukan fungsi mirt: mirt(), coef(IRTpars = TRUE), itemfit() (S-X2;
# Orlando & Thissen, 2000), M2() (Maydeu-Olivares & Joe, 2006),
# marginal_rxx().
# =====================================================================

MODEL_KALIBRASI <- c("Rasch" = "1PL (Rasch)", "2PL" = "2PL", "3PL" = "3PL")
# Pedoman kasar ukuran sampel (De Ayala, 2022; Linacre, 1994)
SAMPEL_MINIMUM    <- c("Rasch" = 30,  "2PL" = 100, "3PL" = 300)
SAMPEL_DISARANKAN <- c("Rasch" = 100, "2PL" = 500, "3PL" = 1000)
BERKAS_KALIBRASI      <- "hasil/kalibrasi_cbt.csv"
BERKAS_KALIBRASI_INFO <- "hasil/kalibrasi_cbt_info.yml"
BERKAS_PERSONFIT      <- "hasil/personfit_cbt.csv"
# Q3 (Yen, 1984) dinilai relatif terhadap rerata korelasi residual, bukan nilai
# tetap (Christensen, Makransky, & Horton, 2017): pasangan dengan
# Q3 - rerata(Q3) > BATAS_Q3 ditandai sebagai dugaan dependensi lokal.
BATAS_Q3 <- 0.20
BATAS_ZH <- -2      # Zh di bawah nilai ini ditandai sebagai pola jawaban tidak wajar

# Matriks 0/1 (baris = sesi, kolom = butir instrumen) dari respons rinci
matriks_01 <- function(rinci, ids) {
  sesi <- unique(rinci$id_sesi)
  m <- matrix(NA_integer_, length(sesi), length(ids), dimnames = list(sesi, ids))
  i <- match(rinci$id_sesi, sesi); j <- match(rinci$id_butir, ids); ok <- !is.na(j)
  m[cbind(i[ok], j[ok])] <- as.integer(rinci$benar[ok])
  m
}

# Pemeriksaan data sebelum model IRT diestimasi
periksa_data_kalibrasi <- function(m, model = "Rasch") {
  if (!requireNamespace("mirt", quietly = TRUE))
    stop("Paket mirt belum terpasang. Jalankan: source(\"pasang_paket.R\")", call. = FALSE)
  n <- nrow(m)
  if (n < SAMPEL_MINIMUM[[model]])
    stop(sprintf("Model %s memerlukan minimal %d peserta; saat ini baru %d sesi CBT selesai.",
                 MODEL_KALIBRASI[[model]], SAMPEL_MINIMUM[[model]], n), call. = FALSE)
  kosong <- colnames(m)[colSums(!is.na(m)) == 0]
  if (length(kosong))
    stop("Butir berikut belum pernah dikerjakan peserta: ", paste(kosong, collapse = ", "), call. = FALSE)
  konstan <- colnames(m)[apply(m, 2, function(x) length(unique(stats::na.omit(x))) < 2)]
  if (length(konstan))
    stop("Butir berikut dijawab benar oleh semua peserta atau salah oleh semua peserta, sehingga parameternya ",
         "tidak dapat diestimasi: ", paste(konstan, collapse = ", "),
         ". Tambah peserta, atau revisi butir tersebut.", call. = FALSE)
  invisible(TRUE)
}

# Kalibrasi instrumen. m = matriks 0/1; model = "Rasch", "2PL", atau "3PL"
kalibrasi_cbt <- function(m, model = "2PL", D = 1) {
  if (!model %in% names(MODEL_KALIBRASI)) stop("Model kalibrasi harus Rasch, 2PL, atau 3PL.", call. = FALSE)
  n <- nrow(m)
  periksa_data_kalibrasi(m, model)

  mod <- mirt::mirt(as.data.frame(m), 1, itemtype = model, verbose = FALSE,
                    technical = list(NCYCLES = 2000))
  if (!isTRUE(mirt::extract.mirt(mod, "converged")))
    stop(sprintf("Estimasi model %s belum konvergen dengan %d peserta, sehingga parameternya tidak disimpan. ",
                 MODEL_KALIBRASI[[model]], n),
         "Pilih model yang lebih sederhana (2PL atau 1PL) atau tambah jumlah peserta.", call. = FALSE)
  cf <- mirt::coef(mod, IRTpars = TRUE, simplify = TRUE)
  it <- cf$items
  # Model Rasch pada mirt menaksir varians theta; skala distandarkan ke SD 1
  # (a = SD, b = b / SD) agar sama dengan model berparameter tetap N(0, 1).
  # coef(simplify = TRUE) mengembalikan list(items, means, cov)
  s <- if (model == "Rasch") sqrt(unname(cf$cov[1, 1])) else 1
  par <- data.frame(id = colnames(m),
                    a = round(unname(it[, "a"]) * s / D, 4),
                    b = round(unname(it[, "b"]) / s, 4),
                    c = if (model == "3PL") round(unname(it[, "g"]), 4) else 0)

  fit <- tryCatch(as.data.frame(mirt::itemfit(mod, fit_stats = "S_X2")), error = function(e) NULL)
  if (!is.null(fit)) {
    par$S_X2 <- round(fit$S_X2[match(par$id, fit$item)], 3)
    par$df_S_X2 <- fit$df.S_X2[match(par$id, fit$item)]
    par$p_S_X2 <- round(fit$p.S_X2[match(par$id, fit$item)], 4)
  } else par$S_X2 <- par$df_S_X2 <- par$p_S_X2 <- NA
  m2 <- tryCatch(as.data.frame(mirt::M2(mod)), error = function(e) NULL)
  ambil <- function(k) if (!is.null(m2) && k %in% names(m2)) round(unname(m2[[k]][1]), 4) else NA
  info <- list(model = model, label_model = MODEL_KALIBRASI[[model]], n = n, k = ncol(m), D = D,
               waktu = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
               konvergen = isTRUE(mirt::extract.mirt(mod, "converged")),
               reliabilitas_marginal = round(tryCatch(mirt::marginal_rxx(mod), error = function(e) NA), 4),
               M2 = ambil("M2"), df_M2 = ambil("df"), p_M2 = ambil("p"), RMSEA = ambil("RMSEA"),
               CFI = ambil("CFI"), TLI = ambil("TLI"),
               versi_mirt = as.character(utils::packageVersion("mirt")))
  orang <- kecocokan_orang(mod, m)
  info <- c(info, orang$info)
  list(param = par, info = info, orang = orang$orang)
}

# Kecocokan orang (person fit) setelah kalibrasi (Magis dkk., 2017, Subbab 2.4.3):
# indeks Zh (Drasgow, Levine, & Williams, 1985) dari mirt::personfit().
# Hanya untuk ditelaah; tidak mengubah parameter maupun skor.
kecocokan_orang <- function(mod, m) {
  pf <- tryCatch(as.data.frame(mirt::personfit(mod)), error = function(e) NULL)
  orang <- if (!is.null(pf) && "Zh" %in% names(pf))
    data.frame(id_sesi = rownames(m), Zh = round(pf$Zh, 3), stringsAsFactors = FALSE) else NULL
  list(info = list(Zh_rendah = if (is.null(orang)) NA else sum(orang$Zh < BATAS_ZH, na.rm = TRUE)), orang = orang)
}

# ---------------------------------------------------------------------
# Tahap analisis sebelum parameter disimpan (alur pengembangan instrumen):
#  (a) fairness: DIF Mantel-Haenszel antara dua kelompok peserta
#  (b) asumsi IRT: unidimensionalitas dan independensi lokal
#  (c) pemilihan model: 1PL, 2PL, 3PL dibandingkan (AIC, BIC, M2, uji LR)
# Rujukan: Magis, Yan, & von Davier (2017), Subbab 2.4; Holland & Thayer (1988);
# Zwick (2012); Christensen dkk. (2017); De Ayala (2022)
# ---------------------------------------------------------------------

# (a) DIF Mantel-Haenszel. grup = kelompok tiap baris m; acuan dan fokal = dua nilai grup.
# Delta MH = -2,35 ln(alpha MH); kategori ETS: A (diabaikan), B (sedang), C (besar).
dif_mh <- function(m, grup, acuan, fokal) {
  ok <- !is.na(grup) & grup %in% c(acuan, fokal)
  m <- m[ok, , drop = FALSE]; g <- factor(grup[ok], levels = c(acuan, fokal))
  if (min(table(g)) < 20) stop("Setiap kelompok DIF memerlukan minimal 20 peserta.", call. = FALSE)
  total <- rowSums(m, na.rm = TRUE)
  hasil <- lapply(colnames(m), function(j) {
    y <- m[, j]; ada <- !is.na(y)
    tb <- table(factor(y[ada], levels = c(1, 0)), g[ada], factor(total[ada]))
    pakai <- apply(tb, 3, function(t) sum(t) >= 2 && all(colSums(t) > 0))
    tb <- tb[, , pakai, drop = FALSE]
    uji <- if (dim(tb)[3] >= 2) tryCatch(suppressWarnings(stats::mantelhaen.test(tb, exact = FALSE)), error = function(e) NULL) else NULL
    if (is.null(uji) || !is.finite(uji$estimate) || uji$estimate <= 0)
      return(data.frame(id = j, alpha_MH = NA, delta_MH = NA, se_delta = NA, p = NA))
    al <- unname(uji$estimate)
    # galat baku delta dari selang kepercayaan 95% rasio odds MH (varians Robins-Breslow-Greenland)
    se <- 2.35 * diff(log(as.numeric(uji$conf.int))) / (2 * stats::qnorm(0.975))
    data.frame(id = j, alpha_MH = round(al, 3), delta_MH = round(-2.35 * log(al), 3),
               se_delta = round(se, 3), p = round(uji$p.value, 4))
  })
  d <- do.call(rbind, hasil)
  # Aturan kategori ETS (Zwick, 2012): A bila |delta| < 1 atau tidak berbeda nyata dari 0;
  # C bila |delta| >= 1,5 dan nyata lebih besar dari 1; selain itu B.
  besar <- !is.na(d$delta_MH) & abs(d$delta_MH) >= 1.5 & (abs(d$delta_MH) - 1) / d$se_delta > stats::qnorm(0.95)
  kecil <- is.na(d$p) | abs(d$delta_MH) < 1 | d$p >= 0.05
  d$kategori <- ifelse(is.na(d$delta_MH), "–", ifelse(besar, "C (besar)", ifelse(kecil, "A (diabaikan)", "B (sedang)")))
  d$menguntungkan <- ifelse(d$kategori %in% c("B (sedang)", "C (besar)"), ifelse(d$delta_MH < 0, acuan, fokal), "")
  attr(d, "kelompok") <- c(acuan = acuan, fokal = fokal, n_acuan = sum(g == acuan), n_fokal = sum(g == fokal))
  d
}

# (b) dan (c). Mengestimasi ketiga model (sejauh ukuran sampel memadai),
# membandingkannya, lalu memeriksa asumsi pada model 2PL satu dimensi.
uji_asumsi_model <- function(m) {
  periksa_data_kalibrasi(m, "Rasch")
  df <- as.data.frame(m); n <- nrow(m)
  pas <- function(md, nf = 1) tryCatch(mirt::mirt(df, nf, itemtype = md, verbose = FALSE,
                                       technical = list(NCYCLES = 2000)), error = function(e) NULL)
  fit <- list()
  for (md in names(MODEL_KALIBRASI)) fit[[md]] <- if (n >= SAMPEL_MINIMUM[[md]]) pas(md) else NULL
  konv <- function(x) !is.null(x) && isTRUE(mirt::extract.mirt(x, "converged"))
  baris <- lapply(names(MODEL_KALIBRASI), function(md) {
    x <- fit[[md]]
    status <- if (n < SAMPEL_MINIMUM[[md]]) sprintf("Sampel kurang (min. %d)", SAMPEL_MINIMUM[[md]])
              else if (!konv(x)) "Belum konvergen" else "Konvergen"
    if (status != "Konvergen") return(data.frame(model = md, label = MODEL_KALIBRASI[[md]], status = status,
      logLik = NA, AIC = NA, BIC = NA, M2 = NA, df_M2 = NA, p_M2 = NA, RMSEA = NA, CFI = NA))
    m2 <- tryCatch(as.data.frame(mirt::M2(x)), error = function(e) NULL)
    ambil <- function(k) if (!is.null(m2) && k %in% names(m2)) round(unname(m2[[k]][1]), 4) else NA
    data.frame(model = md, label = MODEL_KALIBRASI[[md]], status = status,
      logLik = round(mirt::extract.mirt(x, "logLik"), 2), AIC = round(mirt::extract.mirt(x, "AIC"), 2),
      BIC = round(mirt::extract.mirt(x, "BIC"), 2), M2 = ambil("M2"), df_M2 = ambil("df"), p_M2 = ambil("p"),
      RMSEA = ambil("RMSEA"), CFI = ambil("CFI"))
  })
  tab <- do.call(rbind, baris)
  # uji rasio likelihood antarmodel bersarang (1PL vs 2PL, 2PL vs 3PL)
  tab$LR <- NA; tab$df_LR <- NA; tab$p_LR <- NA
  pasangan <- list(c("Rasch", "2PL"), c("2PL", "3PL"))
  for (pp in pasangan) if (konv(fit[[pp[1]]]) && konv(fit[[pp[2]]])) {
    a <- tryCatch(suppressWarnings(as.data.frame(mirt::anova(fit[[pp[1]]], fit[[pp[2]]], verbose = FALSE))), error = function(e) NULL)
    if (!is.null(a) && all(c("X2", "df", "p") %in% names(a))) {
      k <- tab$model == pp[2]; tab$LR[k] <- round(a$X2[2], 2); tab$df_LR[k] <- a$df[2]; tab$p_LR[k] <- round(a$p[2], 4)
    }
  }
  ok <- tab$status == "Konvergen"
  rekom <- if (any(ok)) tab$model[ok][which.min(tab$BIC[ok])] else NA
  # Asumsi pada model satu dimensi (2PL; Rasch bila 2PL tidak tersedia)
  dasar <- if (konv(fit[["2PL"]])) fit[["2PL"]] else fit[["Rasch"]]
  info <- list(n = n, k = ncol(m), waktu = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
               model_rekomendasi = rekom, versi_mirt = as.character(utils::packageVersion("mirt")))
  q3 <- if (!is.null(dasar)) tryCatch(unclass(mirt::residuals(dasar, type = "Q3", verbose = FALSE)), error = function(e) NULL) else NULL
  if (!is.null(q3)) {
    idx <- which(upper.tri(q3), arr.ind = TRUE); nilai <- q3[idx]
    rerata <- mean(nilai, na.rm = TRUE); relatif <- nilai - rerata
    urut <- order(-relatif); tinggi <- urut[!is.na(relatif[urut]) & relatif[urut] > BATAS_Q3]
    info$Q3_rerata <- round(rerata, 3); info$Q3_maks <- round(max(nilai, na.rm = TRUE), 3)
    info$Q3_relatif_maks <- round(max(relatif, na.rm = TRUE), 3); info$Q3_jumlah_tinggi <- length(tinggi)
    info$Q3_pasangan <- if (length(tinggi)) paste(utils::head(sprintf("%s-%s (%.2f)", colnames(m)[idx[tinggi, 1]],
                          colnames(m)[idx[tinggi, 2]], nilai[tinggi]), 5), collapse = "; ") else ""
  } else { info$Q3_rerata <- NA; info$Q3_maks <- NA; info$Q3_relatif_maks <- NA; info$Q3_jumlah_tinggi <- NA; info$Q3_pasangan <- "" }
  # Model eksploratori dua faktor hanya dipakai untuk membandingkan BIC; toleransi 1e-3 dan
  # 15 titik kuadratur per dimensi membuatnya selesai dalam hitungan detik (nilai BIC
  # praktis sama dengan toleransi baku 1e-4).
  bic2 <- if (n >= SAMPEL_MINIMUM[["2PL"]]) {
    x2 <- tryCatch(mirt::mirt(df, 2, itemtype = "2PL", verbose = FALSE, quadpts = 15, TOL = 1e-3,
                              technical = list(NCYCLES = 3000)), error = function(e) NULL)
    if (konv(x2)) mirt::extract.mirt(x2, "BIC") else NA } else NA
  bic1 <- if (konv(fit[["2PL"]])) mirt::extract.mirt(fit[["2PL"]], "BIC") else NA
  info$BIC_1faktor <- round(bic1, 1); info$BIC_2faktor <- round(bic2, 1)
  info$unidimensional <- if (is.na(bic1) || is.na(bic2)) NA else bic1 <= bic2
  list(model = tab, info = info)
}

BERKAS_MODEL  <- "hasil/perbandingan_model_cbt.csv"
BERKAS_ASUMSI <- "hasil/asumsi_cbt.yml"
BERKAS_DIF    <- "hasil/dif_cbt.csv"
simpan_asumsi <- function(x) {
  dir.create("hasil", showWarnings = FALSE)
  utils::write.csv(x$model, BERKAS_MODEL, row.names = FALSE, fileEncoding = "UTF-8")
  yaml::write_yaml(x$info, BERKAS_ASUMSI)
}
baca_asumsi <- function() {
  if (!file.exists(BERKAS_MODEL) || !file.exists(BERKAS_ASUMSI)) return(NULL)
  t <- tryCatch(utils::read.csv(BERKAS_MODEL, stringsAsFactors = FALSE), error = function(e) NULL)
  i <- tryCatch(yaml::read_yaml(BERKAS_ASUMSI), error = function(e) NULL)
  if (is.null(t) || is.null(i)) NULL else list(model = t, info = i)
}
simpan_dif <- function(d) {
  dir.create("hasil", showWarnings = FALSE); k <- attr(d, "kelompok")
  d$kelompok_acuan <- k[["acuan"]]; d$kelompok_fokal <- k[["fokal"]]
  utils::write.csv(d, BERKAS_DIF, row.names = FALSE, fileEncoding = "UTF-8")
}
baca_dif <- function() if (file.exists(BERKAS_DIF)) tryCatch(utils::read.csv(BERKAS_DIF, stringsAsFactors = FALSE), error = function(e) NULL) else NULL

simpan_kalibrasi <- function(k) {
  dir.create("hasil", showWarnings = FALSE)
  cadangkan(BERKAS_KALIBRASI); cadangkan(BERKAS_KALIBRASI_INFO)
  utils::write.csv(k$param, BERKAS_KALIBRASI, row.names = FALSE, fileEncoding = "UTF-8")
  if (!is.null(k$orang)) { cadangkan(BERKAS_PERSONFIT); utils::write.csv(k$orang, BERKAS_PERSONFIT, row.names = FALSE, fileEncoding = "UTF-8") }
  yaml::write_yaml(k$info, BERKAS_KALIBRASI_INFO)
}
baca_kalibrasi <- function() {
  if (!file.exists(BERKAS_KALIBRASI) || !file.exists(BERKAS_KALIBRASI_INFO)) return(NULL)
  p <- tryCatch(utils::read.csv(BERKAS_KALIBRASI, stringsAsFactors = FALSE), error = function(e) NULL)
  i <- tryCatch(yaml::read_yaml(BERKAS_KALIBRASI_INFO), error = function(e) NULL)
  o <- if (file.exists(BERKAS_PERSONFIT)) tryCatch(utils::read.csv(BERKAS_PERSONFIT, stringsAsFactors = FALSE,
         colClasses = c(id_sesi = "character")), error = function(e) NULL) else NULL
  if (is.null(p) || is.null(i)) NULL else list(param = p, info = i, orang = o)
}

# Menskor ulang seluruh sesi CBT dengan penskor mirt::fscores() yang sama
# dengan penskor aplikasi (inti/skor.R)
skor_ulang_cbt <- function(hasil, rinci, bank, cfg) {
  skor <- buat_penskor(bank, cfg, metode_akhir(cfg))
  for (k in which(hasil$mode == "CBT")) {
    r <- rinci[rinci$id_sesi == hasil$id_sesi[k], , drop = FALSE]
    i <- match(r$id_butir, bank$id); ok <- !is.na(i)
    est <- skor(i[ok], as.integer(r$benar[ok]))
    hasil$theta[k] <- round(est$theta, 4); hasil$se[k] <- round(est$se, 4)
    hasil$skor_0_100[k] <- skala_laporan(est$theta, list(jenis = "0-100"))
    hasil$skor_laporan[k] <- skala_laporan(est$theta, cfg$skor)
  }
  hasil
}

# Kategori kecocokan butir berdasarkan p-value S-X2
kategori_fit <- function(p) ifelse(is.na(p), "–", ifelse(p < 0.01, "Tidak cocok", ifelse(p < 0.05, "Perlu dicermati", "Cocok")))

# Informasi tes dan SE pada rentang theta (untuk kurva informasi instrumen)
informasi_tes <- function(bank, D = 1, theta = seq(-4, 4, by = 0.05)) {
  info <- vapply(theta, function(t) sum(irt_info(t, bank$a, bank$b, bank$c, D)), numeric(1))
  data.frame(theta = theta, info = info, se = 1 / sqrt(info))
}
