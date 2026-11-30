# =====================================================================
#  pasang_paket.R  -  Memasang paket R yang dibutuhkan template
#  Dipanggil otomatis oleh MULAI.R. Boleh juga dijalankan sendiri:
#    source("pasang_paket.R")
#  Perlu koneksi internet, hanya pada saat pertama kali.
# =====================================================================
paket <- c("shiny", "yaml", "readxl", "writexl", "DT", "jsonlite", "base64enc", "mirt", "mirtCAT")
belum <- paket[!vapply(paket, requireNamespace, logical(1), quietly = TRUE)]
if (length(belum)) {
  message("Memasang paket: ", paste(belum, collapse = ", "), " (beberapa menit)...")
  install.packages(belum, repos = "https://cloud.r-project.org")
  gagal <- belum[!vapply(belum, requireNamespace, logical(1), quietly = TRUE)]
  if (length(gagal)) stop("Paket berikut gagal dipasang: ", paste(gagal, collapse = ", "),
                          ". Periksa koneksi internet, lalu coba lagi.")
}
message("Semua paket sudah terpasang.")
