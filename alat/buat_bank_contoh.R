# =====================================================================
# alat/buat_bank_contoh.R
# Membuat bank soal CONTOH (matematika SMP) dengan parameter IRT SIMULASI.
# PERINGATAN: parameter di bank ini SIMULASI, bukan hasil kalibrasi data
# nyata; gunakan hanya untuk latihan dan demonstrasi. Jalankan dari folder proyek: source("alat/buat_bank_contoh.R")
# =====================================================================
set.seed(2026)
rupiah <- function(x) paste0("Rp", gsub(",", ".", formatC(x, format = "d", big.mark = ",")))
acak_opsi <- function(benar, pengecoh) {
  pengecoh <- unique(setdiff(pengecoh, benar))
  k <- 1
  while (length(pengecoh) < 3) {  # cadangan bila pengecoh kembar
    nb <- suppressWarnings(as.numeric(gsub("[^0-9.-]", "", benar)))
    cad <- if (is.na(nb)) paste0(benar, " ", k) else sub(gsub("[^0-9.-]", "", benar), nb + k * 2, benar, fixed = TRUE)
    pengecoh <- unique(setdiff(c(pengecoh, cad), benar)); k <- k + 1
  }
  pengecoh <- pengecoh[1:3]
  opsi <- sample(c(benar, pengecoh))
  list(opsi = opsi, kunci = LETTERS[which(opsi == benar)])
}
soal <- list()
tambah <- function(domain, teks, benar, pengecoh, b_pusat, gambar = "") {
  o <- acak_opsi(as.character(benar), as.character(pengecoh))
  soal[[length(soal) + 1]] <<- data.frame(
    domain = domain, teks = teks, gambar = gambar,
    opsi_a = o$opsi[1], opsi_b = o$opsi[2], opsi_c = o$opsi[3], opsi_d = o$opsi[4],
    opsi_e = "", kunci = o$kunci,
    a = round(runif(1, 0.8, 2.0), 3),
    b = round(b_pusat + rnorm(1, 0, 0.25), 3),
    c = round(runif(1, 0.10, 0.25), 3),
    stringsAsFactors = FALSE)
}

# 1. Bilangan bulat (mudah)
for (i in rep(1:14, 2)) {
  x <- sample(-20:-3, 1); y <- sample(5:25, 1); z <- sample(-9:-2, 1)
  tambah("Bilangan", sprintf("Hasil dari %d + %d - (%d) adalah ....", x, y, z),
         x + y - z, c(x + y + z, -x + y - z, x - y - z, x + y), -2.0 + i * 0.05)
}
# 2. Pecahan
for (i in rep(1:14, 2)) {
  p <- sample(1:4, 1); q <- sample(c(3, 5, 7), 1); r <- 1; s <- sample(c(2, 4, 6), 1)
  num <- p * s + r * q; den <- q * s; g <- function(a, b) if (b == 0) a else g(b, a %% b)
  k <- g(num, den); benar <- paste0(num / k, "/", den / k)
  tambah("Bilangan", sprintf("Hasil dari %d/%d + %d/%d adalah ....", p, q, r, s),
         benar, c(paste0(p + r, "/", q + s), paste0(p + r, "/", den), paste0(num, "/", q + s),
                  paste0(p * r, "/", den)), -1.0 + i * 0.05)
}
# 3. Persen / diskon
for (i in rep(1:14, 2)) {
  h <- sample(seq(80, 400, 20), 1) * 1000; d <- sample(c(10, 15, 20, 25, 30, 40), 1)
  tambah("Bilangan", sprintf("Harga sebuah tas %s. Toko memberikan diskon %d%%. Harga tas setelah diskon adalah ....", rupiah(h), d),
         rupiah(h * (100 - d) / 100), rupiah(c(h * d / 100, h - d * 100, h * (100 - d / 2) / 100, h * (100 + d) / 100)),
         -0.6 + i * 0.05)
}
# 4. Persamaan linear satu variabel
for (i in rep(1:14, 2)) {
  x <- sample(2:12, 1); m <- sample(2:7, 1); n <- sample(3:20, 1)
  tambah("Aljabar", sprintf("Nilai x yang memenuhi persamaan %dx + %d = %d adalah ....", m, n, m * x + n),
         x, c(x + 1, x - 1, x + 2, m * x), -0.5 + i * 0.05)
}
# 5. SPLDV
for (i in rep(1:14, 2)) {
  x <- sample(1:9, 1); y <- sample(1:9, 1); p <- sample(1:4, 1); q <- sample(2:5, 1)
  tambah("Aljabar", sprintf("Diketahui x + y = %d dan %dx + %dy = %d. Nilai x - y adalah ....", x + y, p, q, p * x + q * y),
         x - y, c(y - x, x + y, x * y, x - y + 2), 0.8 + i * 0.06)
}
# 6. Pola bilangan
for (i in rep(1:12, 2)) {
  a1 <- sample(2:9, 1); d <- sample(3:8, 1); n <- sample(15:40, 1)
  tambah("Aljabar", sprintf("Diketahui barisan bilangan %d, %d, %d, %d, .... Suku ke-%d barisan tersebut adalah ....",
                            a1, a1 + d, a1 + 2 * d, a1 + 3 * d, n),
         a1 + (n - 1) * d, c(a1 + n * d, n * d, a1 * n, a1 + (n - 2) * d), 1.0 + i * 0.08)
}
# 7. Luas persegi panjang dengan gambar
dir.create("ubah-di-sini/gambar", showWarnings = FALSE, recursive = TRUE)
for (i in rep(1:12, 2)) {
  p <- sample(6:20, 1); l <- sample(3:(p - 1), 1)
  f <- sprintf("persegi_panjang_%02d.png", length(soal) + 1)
  png(file.path("ubah-di-sini/gambar", f), width = 520, height = 300, res = 110)
  par(mar = c(0.5, 0.5, 0.5, 0.5)); plot.new(); plot.window(c(0, 1), c(0, 1))
  rect(0.15, 0.2, 0.85, 0.8, border = "#1F3B73", lwd = 3, col = "#EEF3FB")
  text(0.5, 0.1, sprintf("%d cm", p), cex = 1.3); text(0.93, 0.5, sprintf("%d cm", l), cex = 1.3)
  text(0.5, 0.5, "ABCD", col = "#1F3B73", cex = 1.2); dev.off()
  tambah("Geometri", "Perhatikan gambar persegi panjang ABCD berikut. Luas persegi panjang tersebut adalah ....",
         paste(p * l, "cm\u00b2"), paste(c(2 * (p + l), p + l, p * l / 2, p * l + p), "cm\u00b2"), -0.3 + i * 0.05, gambar = f)
}
# 8. Pythagoras
tripel <- list(c(3, 4, 5), c(6, 8, 10), c(5, 12, 13), c(8, 15, 17), c(9, 12, 15), c(12, 16, 20), c(7, 24, 25))
for (i in rep(1:14, 2)) {
  t <- tripel[[(i - 1) %% length(tripel) + 1]] * sample(1:2, 1)
  tambah("Geometri", sprintf("Sebuah segitiga siku-siku memiliki panjang sisi tegak %d cm dan %d cm. Panjang sisi miringnya adalah ....", t[1], t[2]),
         paste(t[3], "cm"), paste(c(t[1] + t[2], t[3] + 1, t[2] - t[1] + t[3], t[3] * 2), "cm"), 0.3 + i * 0.06)
}
# 9. Statistika: rata-rata
for (i in rep(1:14, 2)) {
  repeat { v <- sample(55:95, 6); if (sum(v) %% 6 == 0) break }
  m <- sum(v) / 6
  tambah("Statistika", sprintf("Nilai ulangan enam siswa adalah %s. Rata-rata nilai tersebut adalah ....", paste(v, collapse = ", ")),
         m, c(m + 2, m - 3, median(v) + 0.5, round(sum(v) / 5, 1)), -0.4 + i * 0.07)
}
# 10. Statistika: median dan modus
for (i in rep(1:12, 2)) {
  v <- sort(sample(4:10, 7, replace = TRUE)); md <- v[4]
  tambah("Statistika", sprintf("Median dari data %s adalah ....", paste(sample(v), collapse = ", ")),
         md, c(md + 1, md - 1, round(mean(v), 1) + 0.5, max(v)), 0.2 + i * 0.07)
}

bank <- do.call(rbind, soal)
bank <- cbind(id = sprintf("MTK%03d", seq_len(nrow(bank))), bank)
petunjuk <- data.frame(
  kolom = c("id", "domain", "teks", "gambar", "opsi_a s.d. opsi_e", "kunci", "a", "b", "c"),
  wajib = c("ya", "ya", "ya", "tidak", "opsi_a dan opsi_b wajib", "ya", "ya", "ya", "tidak (kosong = 0)"),
  keterangan = c(
    "Kode unik butir, tidak boleh ganda (contoh: MTK001).",
    "Nama domain/materi. Harus sama persis dengan nama di keseimbangan_konten pada pengaturan.yml.",
    "Teks soal. Untuk pindah baris tekan Alt+Enter di Excel.",
    "Nama berkas gambar di folder ubah-di-sini/gambar (contoh: grafik1.png). Kosongkan bila tanpa gambar.",
    "Teks pilihan jawaban. Kosongkan opsi yang tidak dipakai (misalnya opsi_e).",
    "Huruf kunci jawaban: A, B, C, D, atau E (sesuai kolom opsi, sebelum diacak).",
    "Parameter daya beda IRT (positif, umumnya 0,5 sampai 2,5).",
    "Parameter tingkat kesukaran IRT (umumnya -3 sampai +3).",
    "Parameter tebakan semu IRT (0 sampai 0,35). Isi 0 untuk model 1PL/2PL."))
writexl::write_xlsx(list(bank_soal = bank, petunjuk = petunjuk), "ubah-di-sini/bank_soal.xlsx")
writexl::write_xlsx(list(bank_soal = bank[0, ], petunjuk = petunjuk), "alat/bank_soal_kosong.xlsx")
cat("Bank contoh dibuat:", nrow(bank), "butir\n")
print(table(bank$domain))
