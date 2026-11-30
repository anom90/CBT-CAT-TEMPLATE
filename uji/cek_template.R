# =====================================================================
# uji/cek_template.R  -  Pemeriksaan cepat sebelum tes dipakai
# Jalankan dari folder proyek:  source("uji/cek_template.R")
# Semua baris harus berstatus [LULUS].
# =====================================================================
source("inti/irt.R", encoding = "UTF-8")
source("inti/muat.R", encoding = "UTF-8")
source("inti/skor.R", encoding = "UTF-8")
source("inti/data.R", encoding = "UTF-8")
lulus <- 0; gagal <- 0
cek <- function(nama, kondisi, saran = "") {
  ok <- isTRUE(tryCatch(kondisi, error = function(e) { message("   ", conditionMessage(e)); FALSE }))
  cat(if (ok) "[LULUS] " else "[GAGAL] ", nama, if (!ok && nzchar(saran)) paste0("\n        Saran: ", saran), "\n", sep = "")
  if (ok) lulus <<- lulus + 1 else gagal <<- gagal + 1
}
cat("Memeriksa template CBT/CAT...\n\n")
for (p in c("shiny", "yaml", "readxl", "writexl", "DT", "jsonlite", "base64enc", "mirt", "mirtCAT")) cek(paste("Paket", p, "terpasang"), requireNamespace(p, quietly = TRUE),
                                         "jalankan source(\"pasang_paket.R\")")
cfg <- NULL; bank <- NULL
cek("pengaturan.yml terbaca dan valid", { cfg <- muat_pengaturan(); TRUE })
cek(paste0(basename(berkas_soal(cfg %||% list(tes = list(mode = "CAT")))), " terbaca dan valid (mode ", cfg$tes$mode %||% "?", ")"),
    { bank <- muat_soal(cfg); TRUE })
if (!is.null(bank) && cfg$tes$mode == "CBT") {
  cek(sprintf("Instrumen CBT berisi %d butir", nrow(bank)), nrow(bank) >= 10, "instrumen sebaiknya berisi minimal 10 butir")
  cat(if (punya_parameter(bank)) "        Semua butir berparameter IRT: theta dihitung dengan mirt::fscores().\n"
      else "        Butir belum dikalibrasi: jalankan Kalibrasi IRT (mirt) di Analisis Butir setelah tes.\n")
}
if (!is.null(bank) && cfg$tes$mode == "CAT") {
  cek(sprintf("Jumlah butir memadai (%d butir)", nrow(bank)),
      cfg$tes$mode == "CBT" || nrow(bank) >= 5 * cfg$cat$butir_maks,
      "untuk CAT, bank soal sebaiknya minimal 5 kali butir_maks")
  cek("Sebaran kesukaran (b) mencakup -1,5 sampai +1,5",
      sum(bank$b < -1.5) >= 3 && sum(bank$b > 1.5) >= 3,
      "tambahkan butir yang sangat mudah dan sangat sukar")
  set.seed(1); D <- cfg$irt$konstanta_D %||% 1
  benar <- rnorm(150); est <- numeric(150)
  for (k in seq_along(benar)) {
    i <- order(abs(bank$b - benar[k]))[1:min(25, nrow(bank))]
    r <- as.integer(runif(length(i)) < irt_p(benar[k], bank$a[i], bank$b[i], bank$c[i], D))
    est[k] <- irt_eap(r, bank$a[i], bank$b[i], bank$c[i], D)$theta
  }
  cek(sprintf("Mesin estimasi bekerja (korelasi %.2f)", cor(benar, est)), cor(benar, est) > 0.85)
  if (cfg$tes$mode == "CBT" && (cfg$cbt$jumlah_soal %||% 0) > nrow(bank))
    cek("jumlah_soal CBT tidak melebihi bank", FALSE, "kurangi cbt > jumlah_soal")
}
if (!is.null(bank) && punya_parameter(bank)) cek("Model mirt berparameter tetap dapat dibuat dan menskor",
  { sk <- buat_penskor(bank, cfg); e <- sk(1:20, rep(c(1, 0), 10)); is.finite(e$theta) && e$se < 1 },
  "pastikan paket mirt terpasang dan parameter a, b, c wajar")
cek("Folder hasil dan data dapat ditulisi", { for (d in c("hasil", "data")) dir.create(d, showWarnings = FALSE)
  all(file.access(c("hasil", "data"), 2) == 0) })
if (!is.null(cfg)) cek("Kata sandi administrator sudah diganti", !identical(cfg$admin$kata_sandi, "admin123"),
  "ganti di Panel Administrator > Pengaturan Tes > Keamanan (boleh diabaikan saat latihan)")
cat(sprintf("\nSelesai: %d lulus, %d gagal.\n", lulus, gagal))
if (gagal == 0) cat("Template siap. Untuk CAT, jalankan juga source(\"simulasi/jalankan_simulasi.R\").\n")
