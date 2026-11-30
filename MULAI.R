# =====================================================================
#  MULAI.R  -  Satu klik untuk menjalankan aplikasi tes
#
#  Cara pakai (RStudio atau Positron):
#    1. Buka berkas ini.
#    2. Klik tombol "Source" di kanan atas editor
#       (atau tekan Ctrl+Shift+S, di Mac Cmd+Shift+S).
#
#  Yang dilakukan berkas ini:
#    - memasang paket yang belum ada (hanya pertama kali, perlu internet),
#    - memeriksa pengaturan dan bank soal,
#    - menjalankan aplikasi dan membukanya di browser.
#  Untuk menghentikan aplikasi: klik tombol merah "Stop" di Console.
# =====================================================================

# Pastikan R bekerja di folder template ini
if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
  f <- tryCatch(rstudioapi::getSourceEditorContext()$path, error = function(e) "")
  if (nzchar(f) && basename(f) == "MULAI.R") setwd(dirname(f))
}
if (!file.exists("app.R")) stop("Buka proyek cat-template.Rproj terlebih dahulu, lalu jalankan ulang MULAI.R.")

# 1. Paket
source("pasang_paket.R", encoding = "UTF-8")

# 2. Pemeriksaan singkat
pesan <- tryCatch({
  library(shiny)
  source("inti/irt.R", encoding = "UTF-8"); source("inti/muat.R", encoding = "UTF-8")
  cfg <- muat_pengaturan("ubah-di-sini/pengaturan.yml")
  bank <- muat_soal(cfg)
  NULL
}, error = function(e) conditionMessage(e))
if (!is.null(pesan)) {
  message("\n==== APLIKASI BELUM DAPAT DIJALANKAN ====\n", pesan,
          "\n\nPerbaiki hal di atas pada folder ubah-di-sini/, simpan, lalu klik Source lagi.")
} else {
  # 3. Jalankan
  port <- 5588
  message("\n==== APLIKASI SIAP ====",
          "\nMode tes      : ", cfg$tes$mode, " (", nrow(bank), " butir di ", nama_soal(cfg), ")",
          "\nHalaman peserta: http://127.0.0.1:", port,
          "\nPanel admin    : http://127.0.0.1:", port, "/?admin",
          if (identical(cfg$admin$kata_sandi, "admin123")) "\nPERINGATAN     : kata sandi admin masih bawaan (admin123). Ganti di menu Pengaturan Tes." else "",
          "\nPeserta di komputer lain dalam satu jaringan: ganti 127.0.0.1 dengan alamat IP komputer ini.",
          "\nTekan tombol Stop (merah) di Console untuk menghentikan aplikasi.\n")
  shiny::runApp(".", port = port, host = "0.0.0.0", launch.browser = function(url) utils::browseURL(paste0("http://127.0.0.1:", port)))
}
