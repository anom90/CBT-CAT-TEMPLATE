# =====================================================================
# inti/irt.R  -  Mesin IRT dan CAT (JANGAN DIUBAH)
# Model logistik 1PL/2PL/3PL dikotomus. Estimasi kemampuan EAP,
# pemilihan butir Maximum Fisher Information dengan kontrol paparan
# randomesque, keseimbangan konten opsional, aturan berhenti SE/panjang.
# =====================================================================

# Peluang menjawab benar untuk vektor butir pada satu atau banyak theta
irt_p <- function(theta, a, b, c, D = 1) {
  # hasil: matriks length(theta) x length(a)
  z <- outer(theta, b, "-") * rep(a, each = length(theta)) * D
  cc <- matrix(rep(c, each = length(theta)), nrow = length(theta))
  cc + (1 - cc) / (1 + exp(-z))
}

# Informasi Fisher butir pada theta tertentu
irt_info <- function(theta, a, b, c, D = 1) {
  P <- as.vector(irt_p(theta, a, b, c, D))
  Q <- 1 - P
  (D * a)^2 * ((P - c)^2 / (1 - c)^2) * (Q / P)
}

# Estimasi EAP (expected a posteriori) dengan prior normal
# resp: vektor 0/1, a,b,c: parameter butir yang sudah dijawab
irt_eap <- function(resp, a, b, c, D = 1, prior_mean = 0, prior_sd = 1,
                    titik = seq(-4, 4, length.out = 81)) {
  prior <- dnorm(titik, prior_mean, prior_sd)
  if (length(resp) == 0) {
    post <- prior / sum(prior)
  } else {
    P <- irt_p(titik, a, b, c, D)
    R <- matrix(rep(resp, each = length(titik)), nrow = length(titik))
    lik <- exp(rowSums(R * log(P) + (1 - R) * log(1 - P)))
    post <- lik * prior
    post <- post / sum(post)
  }
  th <- sum(titik * post)
  se <- sqrt(sum((titik - th)^2 * post))
  list(theta = th, se = se)
}

# Memilih butir berikutnya
# bank: data.frame berisi kolom a,b,c,domain; terpakai: indeks butir terpakai
# n_acak: kontrol paparan randomesque (pilih acak dari n butir terbaik)
# target_domain: proporsi domain (named numeric) atau NULL
# terlarang: indeks butir yang sementara tidak boleh dipakai (batas paparan)
cat_pilih_butir <- function(theta, bank, terpakai, D = 1, n_acak = 5,
                            target_domain = NULL, terlarang = integer(0)) {
  sisa <- setdiff(seq_len(nrow(bank)), terpakai)
  if (length(setdiff(sisa, terlarang)) >= 5) sisa <- setdiff(sisa, terlarang)
  if (length(sisa) == 0) return(NA_integer_)
  if (!is.null(target_domain) && length(target_domain) > 0) {
    # pilih domain yang paling tertinggal dari target proporsinya
    jml <- table(factor(bank$domain[terpakai], levels = names(target_domain)))
    total <- max(1, length(terpakai))
    selisih <- target_domain - as.numeric(jml) / total
    urut <- names(target_domain)[order(-selisih, runif(length(selisih)))]  # seri diundi
    for (dm in urut) {
      kandidat <- sisa[bank$domain[sisa] == dm]
      if (length(kandidat) > 0) { sisa <- kandidat; break }
    }
  }
  info <- irt_info(theta, bank$a[sisa], bank$b[sisa], bank$c[sisa], D)
  urutan <- sisa[order(info, decreasing = TRUE)]
  k <- min(n_acak, length(urutan))
  if (k <= 1) return(urutan[1])
  urutan[sample.int(k, 1)]
}

# Butir pertama: theta awal digeser acak +-0.5 agar butir pembuka bervariasi
cat_butir_awal <- function(theta_awal, bank, D = 1, n_acak = 5, target_domain = NULL,
                           terlarang = integer(0)) {
  cat_pilih_butir(theta_awal + runif(1, -0.5, 0.5), bank, integer(0), D, n_acak, target_domain, terlarang)
}

# Pencatat paparan butir antarpeserta (batas paparan maksimum).
# Butir yang sudah muncul pada lebih dari 'batas' bagian peserta
# disisihkan sementara. Aktif setelah minimal 20 peserta.
# 'ids' = ID butir (atau jumlah butir). Catatan disimpan per ID butir,
# sehingga tetap berlaku walaupun bank soal ditambah atau diubah.
buat_pencatat_paparan <- function(ids, batas = 0.30, berkas = NULL) {
  if (is.numeric(ids) && length(ids) == 1) ids <- as.character(seq_len(ids))
  ids <- as.character(ids)
  hitung <- stats::setNames(integer(length(ids)), ids); n_tes <- 0L
  if (!is.null(berkas) && file.exists(berkas)) {
    lama <- tryCatch(utils::read.csv(berkas, stringsAsFactors = FALSE, colClasses = c(id = "character")),
                     error = function(e) NULL)
    if (!is.null(lama) && all(c("id", "jumlah") %in% names(lama))) {
      n_tes <- as.integer(lama$jumlah[lama$id == ".jumlah_tes"][1] %||% 0L)
      if (is.na(n_tes)) n_tes <- 0L
      ada <- intersect(ids, lama$id)
      hitung[ada] <- as.integer(lama$jumlah[match(ada, lama$id)])
    }
  }
  simpan <- function() {
    if (is.null(berkas)) return()
    lama <- if (file.exists(berkas)) tryCatch(utils::read.csv(berkas, stringsAsFactors = FALSE,
              colClasses = c(id = "character")), error = function(e) NULL) else NULL
    # pertahankan catatan butir yang sudah tidak ada di bank saat ini
    lain <- if (!is.null(lama) && "id" %in% names(lama)) lama[!lama$id %in% c(ids, ".jumlah_tes"), c("id", "jumlah")] else NULL
    d <- rbind(data.frame(id = c(".jumlah_tes", ids), jumlah = c(n_tes, unname(hitung))), lain)
    try(utils::write.csv(d, berkas, row.names = FALSE), silent = TRUE)
  }
  list(
    terlarang = function() {
      if (is.null(batas) || batas >= 1 || n_tes < 20) return(integer(0))
      which(hitung / n_tes > batas)
    },
    terlarang_id = function() {
      if (is.null(batas) || batas >= 1 || n_tes < 20) return(character(0))
      ids[hitung / n_tes > batas]
    },
    catat = function(indeks) {
      hitung[indeks] <<- hitung[indeks] + 1L; n_tes <<- n_tes + 1L
      simpan()
    },
    catat_id = function(id_butir) {
      id_butir <- intersect(as.character(id_butir), ids)
      hitung[id_butir] <<- hitung[id_butir] + 1L; n_tes <<- n_tes + 1L
      simpan()
    },
    laju = function() unname(if (n_tes == 0) hitung else hitung / n_tes)
  )
}

# Aturan berhenti CAT (Magis, Yan, & von Davier, 2017, Subbab 3.6.4):
# kriteria panjang (butir_maks), kriteria ketelitian (se_maks), dan kriteria
# klasifikasi (batas_lulus): tes berhenti bila selang kepercayaan theta
# tidak lagi memuat batas lulus. Beberapa aturan dipakai bersamaan; tes
# berhenti begitu salah satunya terpenuhi (setelah butir_min tercapai).
# Mengembalikan alasan berhenti (teks) atau NULL bila tes berlanjut.
cat_alasan_berhenti <- function(n_dijawab, theta, se, aturan, n_bank) {
  if (n_dijawab >= n_bank) return("Seluruh soal di bank soal telah diberikan.")
  if (n_dijawab >= aturan$butir_maks) return("Jumlah soal maksimum telah tercapai.")
  if (n_dijawab < (aturan$butir_min %||% 1)) return(NULL)
  if (is.finite(se) && se <= (aturan$se_maks %||% 0)) return("Kemampuan Anda telah terukur dengan cukup teliti.")
  bl <- batas_lulus(aturan)
  if (!is.na(bl) && is.finite(theta) && is.finite(se)) {
    z <- stats::qnorm(1 - (1 - (aturan$keyakinan_klasifikasi %||% 0.95)) / 2)
    if (abs(theta - bl) > z * se) return("Kedudukan kemampuan Anda terhadap batas lulus telah dapat ditentukan.")
  }
  NULL
}
cat_berhenti <- function(n_dijawab, se, aturan, n_bank, theta = NA_real_)
  !is.null(cat_alasan_berhenti(n_dijawab, theta, se, aturan, n_bank))

# Batas lulus pada skala theta (NA bila aturan klasifikasi tidak dipakai)
batas_lulus <- function(aturan) {
  bl <- suppressWarnings(as.numeric(aturan$batas_lulus %||% NA)[1])
  if (length(bl) && is.finite(bl)) bl else NA_real_
}

# Mengubah theta ke skala laporan
skala_laporan <- function(theta, cfg_skor) {
  jenis <- cfg_skor$jenis %||% "0-100"
  if (jenis == "0-100") {
    # theta -3..+3 dipetakan linear ke 0..100, dibatasi
    v <- (theta + 3) / 6 * 100
    return(round(min(100, max(0, v)), 1))
  }
  if (jenis == "T") return(round(50 + 10 * theta, 1))
  if (jenis == "linear") {
    return(round(cfg_skor$rerata + cfg_skor$sd * theta, 1))
  }
  round(theta, 3)
}

`%||%` <- function(x, y) if (is.null(x)) y else x

# ---------------------------------------------------------------------
# Analisis butir klasik untuk instrumen CBT (teori tes klasik)
# r: data respons rinci (kolom id_sesi, id_butir, benar)
# Menghasilkan statistik butir (p, r_it terkoreksi, alpha jika dihapus)
# dan statistik tes (KR-20, rerata, SD, SEM).
# ---------------------------------------------------------------------
alpha_kr20 <- function(m) {
  m <- m[stats::complete.cases(m), , drop = FALSE]
  k <- ncol(m); if (k < 2 || nrow(m) < 2) return(NA_real_)
  vt <- stats::var(rowSums(m)); if (!is.finite(vt) || vt == 0) return(NA_real_)
  p <- colMeans(m)
  k / (k - 1) * (1 - sum(p * (1 - p)) / vt)
}
analisis_klasik <- function(r) {
  sesi <- unique(r$id_sesi); ids <- unique(r$id_butir)
  m <- matrix(NA_real_, length(sesi), length(ids), dimnames = list(sesi, ids))
  m[cbind(match(r$id_sesi, sesi), match(r$id_butir, ids))] <- r$benar
  total <- rowSums(m, na.rm = TRUE)
  r_it <- vapply(seq_along(ids), function(j) {
    x <- m[, j]; sisa <- total - ifelse(is.na(x), 0, x); ok <- !is.na(x)
    if (sum(ok) < 3 || stats::sd(x[ok]) == 0 || stats::sd(sisa[ok]) == 0) NA_real_
    else stats::cor(x[ok], sisa[ok])
  }, 0)
  a_hapus <- vapply(seq_along(ids), function(j) alpha_kr20(m[, -j, drop = FALSE]), 0)
  kr <- alpha_kr20(m); sdv <- if (length(total) > 1) stats::sd(total) else NA_real_
  list(butir = data.frame(id = ids, p = colMeans(m, na.rm = TRUE), r_it = r_it, alpha_hapus = a_hapus),
       tes = list(n = length(sesi), k = length(ids), kr20 = kr, rerata = mean(total), sd = sdv,
                  sem = if (is.na(kr) || is.na(sdv)) NA_real_ else sdv * sqrt(max(0, 1 - kr))),
       matriks = m)
}
kategori_p <- function(p) ifelse(is.na(p), "–", ifelse(p < 0.30, "Sukar", ifelse(p <= 0.70, "Sedang", "Mudah")))
kategori_rit <- function(r) ifelse(is.na(r), "–", ifelse(r >= 0.40, "Sangat baik", ifelse(r >= 0.30, "Baik",
                             ifelse(r >= 0.20, "Cukup, perlu perbaikan", "Kurang, revisi atau buang"))))
kategori_reliabilitas <- function(x) {
  if (is.na(x)) "–" else if (x >= 0.90) "sangat tinggi" else if (x >= 0.80) "tinggi"
  else if (x >= 0.70) "memadai" else "rendah, perlu perbaikan"
}
