# =====================================================================
# uji/bandingkan_mirt.R  -  Bukti kebenaran penskoran
# Membandingkan theta dari mirt::fscores() (model berparameter tetap,
# dipakai aplikasi) dengan perhitungan EAP manual (rumus 3PL langsung).
# Jalankan dari folder proyek: source("uji/bandingkan_mirt.R")
# =====================================================================
source("inti/irt.R", encoding = "UTF-8")
source("inti/muat.R", encoding = "UTF-8")
source("inti/skor.R", encoding = "UTF-8")
cfg <- muat_pengaturan(); bank <- muat_bank(cfg = cfg)
D <- cfg$irt$konstanta_D %||% 1
cfg$irt$metode_estimasi <- "EAP"
SKOR <- buat_penskor(bank, cfg)
set.seed(7)
hasil <- t(sapply(1:200, function(k) {
  th <- rnorm(1); idx <- sample(nrow(bank), sample(10:30, 1))
  r <- as.integer(runif(length(idx)) < irt_p(th, bank$a[idx], bank$b[idx], bank$c[idx], D))
  m <- SKOR(idx, r)
  e <- irt_eap(r, bank$a[idx], bank$b[idx], bank$c[idx], D, titik = seq(-6, 6, length.out = 121))
  c(mirt = m$theta, manual = e$theta, se_mirt = m$se, se_manual = e$se)
}))
cat("Perbandingan 200 pola respons acak\n")
cat(sprintf("Korelasi theta mirt vs manual : %.6f\n", cor(hasil[, "mirt"], hasil[, "manual"])))
cat(sprintf("Selisih theta maksimum         : %.4f\n", max(abs(hasil[, "mirt"] - hasil[, "manual"]))))
cat(sprintf("Selisih SE maksimum            : %.4f\n", max(abs(hasil[, "se_mirt"] - hasil[, "se_manual"]))))
cat("Selisih di bawah 0,01 berarti parameter bank diterjemahkan ke mirt dengan benar.\n")
