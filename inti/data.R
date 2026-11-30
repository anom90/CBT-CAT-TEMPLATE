# =====================================================================
# inti/data.R  -  Penyimpanan data yang dikelola dari Panel Administrator
# (JANGAN DIUBAH). Token, daftar peserta, bank soal, dan pengaturan.
# Semua berkas data administrasi disimpan di folder data/.
# =====================================================================

BERKAS_TOKEN   <- "data/token.csv"
BERKAS_PESERTA <- "data/peserta.csv"
BERKAS_RESET   <- "data/reset_peserta.csv"
FOLDER_CADANGAN <- "data/cadangan"

baca_csv_aman <- function(f, kolom) {
  kosong <- as.data.frame(stats::setNames(replicate(length(kolom), character(0), simplify = FALSE), kolom),
                          stringsAsFactors = FALSE)
  if (!file.exists(f)) return(kosong)
  d <- tryCatch(utils::read.csv(f, stringsAsFactors = FALSE, colClasses = "character",
                                encoding = "UTF-8", check.names = FALSE), error = function(e) NULL)
  if (is.null(d)) return(kosong)
  for (k in setdiff(kolom, names(d))) d[[k]] <- rep("", nrow(d))
  d[is.na(d)] <- ""
  d[, kolom, drop = FALSE]
}
tulis_csv_penuh <- function(d, f) {
  dir.create(dirname(f), showWarnings = FALSE, recursive = TRUE)
  utils::write.csv(d, f, row.names = FALSE, fileEncoding = "UTF-8")
}
cadangkan <- function(f) {
  if (!file.exists(f)) return(invisible(NULL))
  dir.create(FOLDER_CADANGAN, showWarnings = FALSE, recursive = TRUE)
  tujuan <- file.path(FOLDER_CADANGAN, sub("(\\.[A-Za-z]+)$", format(Sys.time(), "_%Y%m%d_%H%M%S\\1"), basename(f)))
  file.copy(f, tujuan, overwrite = TRUE)
  invisible(tujuan)
}
waktu_teks <- function(t = Sys.time()) format(t, "%Y-%m-%d %H:%M:%S")

# ---------------------------------------------------------------- Token
KOLOM_TOKEN <- c("token", "keterangan", "dibuat", "berlaku_sampai", "aktif")

acak_token <- function(n = 6) {
  # tanpa huruf/angka yang mudah tertukar (0/O, 1/I/L)
  paste(sample(strsplit("ABCDEFGHJKMNPQRSTUVWXYZ23456789", "")[[1]], n, TRUE), collapse = "")
}
baca_token <- function() baca_csv_aman(BERKAS_TOKEN, KOLOM_TOKEN)
simpan_token <- function(d) tulis_csv_penuh(d[, KOLOM_TOKEN, drop = FALSE], BERKAS_TOKEN)

# Bila belum ada data/token.csv, token di pengaturan.yml dipakai sebagai token awal
siapkan_token <- function(cfg) {
  if (file.exists(BERKAS_TOKEN)) return(invisible())
  t <- toupper(trimws(cfg$tes$token %||% ""))
  d <- baca_token()
  if (nzchar(t)) d <- data.frame(token = t, keterangan = "Token awal dari pengaturan.yml",
                                 dibuat = waktu_teks(), berlaku_sampai = "", aktif = "ya")
  simpan_token(d)
}
token_berlaku <- function(d = baca_token(), sekarang = Sys.time()) {
  if (!nrow(d)) return(d)
  batas <- suppressWarnings(as.POSIXct(d$berlaku_sampai, format = "%Y-%m-%d %H:%M:%S"))
  d[d$aktif == "ya" & (is.na(batas) | batas > sekarang), , drop = FALSE]
}
buat_token_baru <- function(keterangan = "", menit = 0, nonaktifkan_lama = FALSE) {
  d <- baca_token()
  if (nonaktifkan_lama && nrow(d)) d$aktif <- "tidak"
  repeat { t <- acak_token(); if (!t %in% d$token) break }
  baru <- data.frame(token = t, keterangan = keterangan, dibuat = waktu_teks(),
                     berlaku_sampai = if (menit > 0) waktu_teks(Sys.time() + menit * 60) else "",
                     aktif = "ya")
  simpan_token(rbind(baru, d))
  t
}

# -------------------------------------------------------------- Peserta
KOLOM_PESERTA <- c("nomor", "nama", "kelompok", "sandi")

baca_peserta <- function() baca_csv_aman(BERKAS_PESERTA, KOLOM_PESERTA)
simpan_peserta <- function(d) {
  d$sandi[d$sandi == ""] <- vapply(seq_len(sum(d$sandi == "")), function(i) tolower(acak_token(6)), "")
  tulis_csv_penuh(d[, KOLOM_PESERTA, drop = FALSE], BERKAS_PESERTA)
}
# membaca daftar peserta dari Excel/CSV yang diunggah administrator
impor_peserta <- function(path) {
  d <- if (grepl("\\.csv$", path, ignore.case = TRUE)) utils::read.csv(path, stringsAsFactors = FALSE, colClasses = "character")
       else as.data.frame(readxl::read_excel(path, col_types = "text"))
  names(d) <- tolower(trimws(names(d)))
  if (!all(c("nomor", "nama") %in% names(d)))
    stop("Berkas harus memiliki kolom 'nomor' dan 'nama' (boleh ditambah 'kelompok' dan 'sandi').")
  for (k in setdiff(KOLOM_PESERTA, names(d))) d[[k]] <- ""
  d <- d[, KOLOM_PESERTA]; d[is.na(d)] <- ""
  d[] <- lapply(d, function(x) trimws(as.character(x)))
  d <- d[d$nomor != "", , drop = FALSE]
  if (any(duplicated(d$nomor))) stop("Nomor peserta ganda: ", paste(unique(d$nomor[duplicated(d$nomor)]), collapse = ", "))
  d
}
baca_reset <- function() baca_csv_aman(BERKAS_RESET, c("nomor", "waktu"))
catat_reset <- function(nomor) {
  d <- rbind(baca_reset(), data.frame(nomor = nomor, waktu = waktu_teks()))
  tulis_csv_penuh(d, BERKAS_RESET)
}

# ------------------------------------------------------------ Bank soal
KOLOM_BANK <- c("id", "domain", "teks", "gambar", "opsi_a", "opsi_b", "opsi_c", "opsi_d", "opsi_e",
                "kunci", "a", "b", "c")

simpan_bank <- function(bank, path = "ubah-di-sini/bank_soal.xlsx") {
  petunjuk <- tryCatch(as.data.frame(readxl::read_excel(path, sheet = "petunjuk")), error = function(e) NULL)
  cadangkan(path)
  lembar <- list(bank[, KOLOM_BANK])
  names(lembar) <- if (grepl("instrumen", basename(path))) "instrumen_cbt" else "bank_soal"
  if (!is.null(petunjuk)) lembar$petunjuk <- petunjuk
  writexl::write_xlsx(lembar, path)
}

# ----------------------------------------------------------- Pengaturan
# Mengubah nilai di pengaturan.yml TANPA menghapus komentar penjelas.
format_yaml <- function(v) {
  if (is.null(v) || !length(v) || (length(v) == 1 && is.na(v))) return("null")
  if (is.logical(v)) return(if (isTRUE(v)) "true" else "false")
  if (is.numeric(v)) return(format(v, scientific = FALSE, trim = TRUE))
  paste0("\"", gsub("\"", "'", as.character(v)), "\"")
}
cari_kunci_yaml <- function(baris, bagian, kunci) {
  awal <- which(baris == paste0(bagian, ":") | grepl(paste0("^", bagian, ":\\s*(#.*)?$"), baris))
  if (!length(awal)) return(list(bagian = NA, kunci = NA))
  akhir <- awal[1] + which(grepl("^[^[:space:]#]", baris[-(1:awal[1])]))[1] - 1
  if (is.na(akhir)) akhir <- length(baris)
  idx <- awal[1] + which(grepl(paste0("^  ", kunci, ":"), baris[(awal[1] + 1):akhir]))
  list(bagian = awal[1], akhir = akhir, kunci = if (length(idx)) idx[1] else NA)
}
yaml_ganti <- function(baris, bagian, kunci, nilai) {
  pos <- cari_kunci_yaml(baris, bagian, kunci)
  teks <- format_yaml(nilai)
  if (is.na(pos$bagian)) return(c(baris, "", paste0(bagian, ":"), paste0("  ", kunci, ": ", teks)))
  if (is.na(pos$kunci)) return(append(baris, paste0("  ", kunci, ": ", teks), after = pos$bagian))
  b <- baris[pos$kunci]
  awal <- paste0("  ", kunci, ": ", teks)
  sisa <- sub("^\\s*[^:]+:\\s*", "", b)          # nilai lama + komentar
  akhir <- if (startsWith(sisa, "\"")) { j <- regexpr("\"", substring(sisa, 2)); if (j > 0) j + 1 else nchar(sisa) }
           else { j <- regexpr("\\s#", sisa); if (j > 0) j - 1 else nchar(sisa) }
  komentar <- trimws(substring(sisa, akhir + 1))
  if (startsWith(komentar, "#")) {
    kolom <- nchar(b) - nchar(substring(sisa, akhir + 1)) + nchar(substring(sisa, akhir + 1)) - nchar(sub("^\\s*", "", substring(sisa, akhir + 1)))
    awal <- paste0(formatC(awal, width = -max(kolom, nchar(awal) + 1)), komentar)
  }
  baris[pos$kunci] <- awal
  baris
}
# mengganti blok daftar/peta di bawah sebuah kunci (misalnya petunjuk atau keseimbangan_konten)
yaml_ganti_blok <- function(baris, bagian, kunci, isi_baru) {
  pos <- cari_kunci_yaml(baris, bagian, kunci)
  if (is.na(pos$bagian)) return(baris)
  if (is.na(pos$kunci)) {
    if (!length(isi_baru)) return(baris)
    return(append(baris, c(paste0("  ", kunci, ":"), isi_baru), after = pos$bagian))
  }
  j <- pos$kunci
  while (j + 1 <= length(baris) && grepl("^    ", baris[j + 1])) j <- j + 1
  komentar <- regmatches(baris[pos$kunci], regexpr("\\s+#.*$", baris[pos$kunci]))
  kepala <- if (length(isi_baru)) paste0("  ", kunci, ":", if (length(komentar)) komentar else "") else character(0)
  c(baris[seq_len(pos$kunci - 1)], kepala, isi_baru, baris[-seq_len(j)])
}
