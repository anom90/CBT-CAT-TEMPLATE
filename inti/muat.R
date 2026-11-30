# =====================================================================
# inti/muat.R  -  Membaca dan memeriksa pengaturan serta bank soal
# (JANGAN DIUBAH). Semua pesan galat ditulis dalam bahasa Indonesia.
# =====================================================================

muat_pengaturan <- function(path = "ubah-di-sini/pengaturan.yml") {
  if (!file.exists(path)) stop("Berkas pengaturan tidak ditemukan: ", path)
  cfg <- tryCatch(yaml::read_yaml(path), error = function(e)
    stop("Berkas pengaturan.yml tidak dapat dibaca. Periksa tanda titik dua, ",
         "spasi di awal baris, dan tanda petik. Rincian: ", conditionMessage(e)))
  galat <- character(0)
  mode <- toupper(cfg$tes$mode %||% "CAT")
  if (!mode %in% c("CAT", "CBT")) galat <- c(galat, "tes > mode harus \"CAT\" atau \"CBT\".")
  cfg$tes$mode <- mode
  cfg$tes$pakai_token <- isTRUE(cfg$tes$pakai_token %||% nzchar(cfg$tes$token %||% ""))
  cfg$tes$peserta_terdaftar <- isTRUE(cfg$tes$peserta_terdaftar)
  cfg$tes$satu_kali <- isTRUE(cfg$tes$satu_kali)
  cfg$tes$alamat_keluar <- trimws(as.character(cfg$tes$alamat_keluar %||% ""))[1]
  if (is.na(cfg$tes$alamat_keluar)) cfg$tes$alamat_keluar <- ""
  if (nzchar(cfg$tes$alamat_keluar) && !grepl("^https?://", cfg$tes$alamat_keluar))
    galat <- c(galat, "tes > alamat_keluar harus diawali http:// atau https://, atau dikosongkan (\"\").")
  if (!is.numeric(cfg$tes$durasi_menit) || cfg$tes$durasi_menit <= 0)
    galat <- c(galat, "tes > durasi_menit harus angka lebih dari 0.")
  if (mode == "CAT") {
    a <- cfg$cat
    if (is.null(a$butir_min) || is.null(a$butir_maks) || a$butir_min > a$butir_maks)
      galat <- c(galat, "cat > butir_min harus lebih kecil atau sama dengan butir_maks.")
    if (is.null(a$se_maks) || a$se_maks <= 0)
      galat <- c(galat, "cat > se_maks harus angka lebih dari 0 (disarankan 0.25 sampai 0.40).")
    if (!is.null(a$batas_lulus) && !is.na(suppressWarnings(as.numeric(a$batas_lulus)[1])) &&
        abs(as.numeric(a$batas_lulus)[1]) > 4)
      galat <- c(galat, "cat > batas_lulus adalah nilai theta, biasanya antara -3 dan 3 (kosongkan atau null bila tidak dipakai).")
    k <- a$keyakinan_klasifikasi %||% 0.95
    if (!is.numeric(k) || k <= 0.5 || k >= 1)
      galat <- c(galat, "cat > keyakinan_klasifikasi harus antara 0.5 dan 1 (disarankan 0.90 atau 0.95).")
    if (!is.null(a$keseimbangan_konten)) {
      s <- sum(unlist(a$keseimbangan_konten))
      if (abs(s - 1) > 0.01)
        galat <- c(galat, sprintf("cat > keseimbangan_konten harus berjumlah 1 (sekarang %.2f).", s))
    }
  }
  if (length(galat)) stop(paste(c("Ada kesalahan pada pengaturan.yml:", paste("-", galat)), collapse = "\n"))
  cfg
}

# Berkas soal menurut mode: CAT memakai bank soal berparameter IRT,
# CBT memakai instrumen tetap; parameter IRT boleh kosong sebelum kalibrasi mirt.
BERKAS_SOAL <- c(CAT = "ubah-di-sini/bank_soal.xlsx", CBT = "ubah-di-sini/instrumen_cbt.xlsx")
berkas_soal <- function(cfg) unname(BERKAS_SOAL[[cfg$tes$mode %||% "CAT"]])
nama_soal <- function(cfg) if (identical(cfg$tes$mode, "CBT")) "instrumen CBT" else "bank soal"
muat_soal <- function(cfg) muat_bank(berkas_soal(cfg), cfg)
# TRUE bila setiap butir memiliki parameter a dan b
punya_parameter <- function(bank) nrow(bank) > 0 && all(!is.na(bank$a) & !is.na(bank$b))

muat_bank <- function(path = "ubah-di-sini/bank_soal.xlsx", cfg = NULL) {
  if (!file.exists(path)) stop("Berkas soal tidak ditemukan: ", path,
    if (grepl("instrumen_cbt", path)) ". Mode CBT memakai berkas instrumen_cbt.xlsx di folder ubah-di-sini." else "")
  bank <- if (grepl("\\.csv$", path, ignore.case = TRUE)) {
    utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  } else {
    as.data.frame(readxl::read_excel(path, sheet = 1))
  }
  bank <- rapikan_bank(bank)
  galat <- periksa_bank(bank, cfg)
  if (length(galat)) {
    stop(paste(c(sprintf("Berkas %s memiliki %d masalah:", basename(path), length(galat)),
                 paste("-", head(galat, 30)),
                 if (length(galat) > 30) sprintf("... dan %d masalah lain.", length(galat) - 30)),
               collapse = "\n"), call. = FALSE)
  }
  bank
}

# Menyeragamkan nama kolom, mengisi kolom opsional, dan mengubah tipe data
rapikan_bank <- function(bank) {
  names(bank) <- tolower(trimws(names(bank)))
  for (k in names(bank)) if (is.character(bank[[k]])) bank[[k]] <- enc2utf8(bank[[k]])
  wajib <- c("id", "teks", "opsi_a", "opsi_b", "kunci")
  kurang <- setdiff(wajib, names(bank))
  if (length(kurang))
    stop("Kolom berikut tidak ada di bank soal: ", paste(kurang, collapse = ", "),
         ". Samakan judul kolom dengan bank soal contoh.", call. = FALSE)
  for (k in c("domain", "gambar", "opsi_c", "opsi_d", "opsi_e")) if (!k %in% names(bank)) bank[[k]] <- ""
  for (p in c("a", "b", "c")) if (!p %in% names(bank)) bank[[p]] <- NA
  bank$id <- trimws(as.character(bank$id))
  bank <- bank[!(is.na(bank$id) | bank$id == ""), , drop = FALSE]
  for (k in c("gambar", "opsi_a", "opsi_b", "opsi_c", "opsi_d", "opsi_e", "domain", "teks"))
    bank[[k]] <- ifelse(is.na(bank[[k]]), "", trimws(as.character(bank[[k]])))
  bank$kunci <- toupper(trimws(ifelse(is.na(bank$kunci), "", bank$kunci)))
  for (p in c("a", "b", "c")) bank[[p]] <- suppressWarnings(as.numeric(bank[[p]]))
  # c kosong berarti 0 (model 1PL/2PL), hanya untuk butir yang memiliki parameter a
  bank$c[is.na(bank$c) & !is.na(bank$a)] <- 0
  rownames(bank) <- NULL
  bank[, c("id", "domain", "teks", "gambar", "opsi_a", "opsi_b", "opsi_c", "opsi_d", "opsi_e",
           "kunci", "a", "b", "c")]
}

# Memeriksa isi bank soal. Menghasilkan daftar masalah (kosong bila tidak ada).
periksa_bank <- function(bank, cfg = NULL, folder_gambar = "ubah-di-sini/gambar") {
  galat <- character(0)
  mode <- if (is.null(cfg)) "CAT" else cfg$tes$mode %||% "CAT"
  if (!nrow(bank)) return(if (mode == "CBT") "Instrumen CBT tidak berisi butir sama sekali." else "Bank soal tidak berisi butir sama sekali.")
  baris <- function(i) sprintf("butir %s (baris %d)", bank$id[i], i + 1)
  dup <- bank$id[duplicated(bank$id)]
  if (length(dup)) galat <- c(galat, paste("ID ganda:", paste(unique(dup), collapse = ", ")))
  for (i in seq_len(nrow(bank))) {
    if (bank$teks[i] == "" && bank$gambar[i] == "")
      galat <- c(galat, paste0(baris(i), ": kolom teks dan gambar sama-sama kosong (isi salah satu)."))
    berkas <- c(bank$teks[i], bank$opsi_a[i], bank$opsi_b[i], bank$opsi_c[i], bank$opsi_d[i], bank$opsi_e[i])
    berkas <- trimws(berkas[grepl("\\.(png|jpe?g|gif|svg|webp)$", trimws(berkas), ignore.case = TRUE) & !grepl("\\s", trimws(berkas))])
    for (g in berkas) if (!file.exists(file.path(folder_gambar, g)))
      galat <- c(galat, paste0(baris(i), ": gambar \"", g, "\" (di teks/pilihan) tidak ada di folder ubah-di-sini/gambar."))
    if (mode == "CAT" && bank$domain[i] == "") galat <- c(galat, paste0(baris(i), ": kolom domain kosong."))
    if (mode == "CAT") for (p in c("a", "b")) if (is.na(bank[[p]][i]))
      galat <- c(galat, paste0(baris(i), ": kolom ", p, " kosong atau bukan angka (CAT memerlukan parameter IRT)."))
    ok_opsi <- LETTERS[1:5][c(bank$opsi_a[i], bank$opsi_b[i], bank$opsi_c[i], bank$opsi_d[i], bank$opsi_e[i]) != ""]
    if (!bank$kunci[i] %in% ok_opsi)
      galat <- c(galat, paste0(baris(i), ": kunci \"", bank$kunci[i], "\" tidak sesuai pilihan yang terisi (",
                               paste(ok_opsi, collapse = "/"), ")."))
    if (bank$gambar[i] != "" && !file.exists(file.path(folder_gambar, bank$gambar[i])))
      galat <- c(galat, paste0(baris(i), ": gambar \"", bank$gambar[i], "\" tidak ada di folder ubah-di-sini/gambar."))
  }
  if (mode == "CBT") {
    ada <- !is.na(bank$a) & !is.na(bank$b)
    if (any(ada) && !all(ada))
      galat <- c(galat, sprintf(paste("Parameter a dan b baru terisi pada %d dari %d butir instrumen CBT.",
        "Isi parameter untuk semua butir (skor theta), atau kosongkan semuanya (skor jumlah benar)."), sum(ada), length(ada)))
  }
  if (any(bank$a <= 0, na.rm = TRUE)) galat <- c(galat, "Ada parameter a yang <= 0. Parameter daya beda harus positif.")
  if (any(bank$c < 0 | bank$c >= 1, na.rm = TRUE)) galat <- c(galat, "Ada parameter c di luar rentang 0 sampai kurang dari 1.")
  if (!is.null(cfg) && cfg$tes$mode == "CAT" && !is.null(cfg$cat$keseimbangan_konten)) {
    tak_ada <- setdiff(names(cfg$cat$keseimbangan_konten), unique(bank$domain))
    if (length(tak_ada)) galat <- c(galat, paste0("Domain di pengaturan tidak ada di bank soal: ",
                                                 paste(tak_ada, collapse = ", "), ". Periksa ejaannya."))
  }
  galat
}
