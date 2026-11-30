# =====================================================================
# simulasi/jalankan_simulasi.R
# Menguji kinerja CAT dengan bank soal dan pengaturan Anda SEBELUM tes
# dipakai. Jalankan dari folder proyek:  source("simulasi/jalankan_simulasi.R")
# Hasil: simulasi/laporan_simulasi.png dan simulasi/hasil_simulasi.csv
# =====================================================================
source("inti/irt.R", encoding = "UTF-8")
source("inti/muat.R", encoding = "UTF-8")
source("inti/skor.R", encoding = "UTF-8")

JUMLAH_PESERTA_SIMULASI <- 500    # boleh diubah, makin banyak makin lama (sekitar 1 sampai 3 menit)
set.seed(123)

cfg  <- muat_pengaturan("ubah-di-sini/pengaturan.yml")
bank <- muat_bank("ubah-di-sini/bank_soal.xlsx", cfg)
D <- cfg$irt$konstanta_D %||% 1
target <- unlist(cfg$cat$keseimbangan_konten)
SKOR <- buat_penskor(bank, cfg)   # penskoran sama persis dengan aplikasi
SKOR_AKHIR <- buat_penskor(bank, cfg, metode_akhir(cfg))   # tahap akhir (Magis dkk., 2017, Subbab 3.6.5)
BL <- batas_lulus(cfg$cat)
mulai_waktu <- Sys.time()

cat("Menjalankan simulasi", JUMLAH_PESERTA_SIMULASI, "peserta... ")
theta_benar <- rnorm(JUMLAH_PESERTA_SIMULASI)
hasil <- vector("list", JUMLAH_PESERTA_SIMULASI)
paparan <- integer(nrow(bank))
pencatat <- buat_pencatat_paparan(nrow(bank), cfg$cat$batas_paparan %||% 1)
for (s in seq_along(theta_benar)) {
  th <- cfg$cat$theta_awal %||% 0; se <- 1; pakai <- integer(0); resp <- integer(0)
  repeat {
    larang <- pencatat$terlarang()
    i <- if (length(pakai) == 0) cat_butir_awal(th, bank, D, cfg$cat$kontrol_paparan %||% 1, target, larang)
         else cat_pilih_butir(th, bank, pakai, D, cfg$cat$kontrol_paparan %||% 1, target, larang)
    if (is.na(i)) break
    p <- irt_p(theta_benar[s], bank$a[i], bank$b[i], bank$c[i], D)
    resp <- c(resp, as.integer(runif(1) < p)); pakai <- c(pakai, i)
    est <- SKOR(pakai, resp)
    th <- est$theta; se <- est$se
    if (cat_berhenti(length(pakai), se, cfg$cat, nrow(bank), th)) break
  }
  if (length(pakai)) { akhir <- SKOR_AKHIR(pakai, resp); th <- akhir$theta; se <- akhir$se }
  paparan[pakai] <- paparan[pakai] + 1L
  pencatat$catat(pakai)
  hasil[[s]] <- data.frame(theta_benar = theta_benar[s], theta_est = th, se = se, panjang = length(pakai))
  if (s %% 100 == 0) cat(s, "")
}
hasil <- do.call(rbind, hasil)
laju_paparan <- paparan / JUMLAH_PESERTA_SIMULASI
utils::write.csv(hasil, "simulasi/hasil_simulasi.csv", row.names = FALSE)

bias <- mean(hasil$theta_est - hasil$theta_benar)
rmse <- sqrt(mean((hasil$theta_est - hasil$theta_benar)^2))
korelasi <- cor(hasil$theta_est, hasil$theta_benar)
# Laju tumpang-tindih butir (item overlap rate): jumlah kuadrat laju paparan
# dibagi rata-rata panjang tes, seperti simulateRespondents() pada catR
# (Magis dkk., 2017, Subbab 4.8)
overlap <- sum(laju_paparan^2) / mean(hasil$panjang)
# Hasil bersyarat per desil kemampuan sebenarnya
hasil$desil <- cut(hasil$theta_benar, unique(stats::quantile(hasil$theta_benar, 0:10 / 10)), include.lowest = TRUE, labels = FALSE)
bersyarat <- do.call(rbind, lapply(split(hasil, hasil$desil), function(d) data.frame(
  desil = d$desil[1], theta_tengah = round(mean(d$theta_benar), 2),
  bias = round(mean(d$theta_est - d$theta_benar), 3), rmse = round(sqrt(mean((d$theta_est - d$theta_benar)^2)), 3),
  se_rata = round(mean(d$se), 3), panjang_rata = round(mean(d$panjang), 1))))
utils::write.csv(bersyarat, "simulasi/hasil_bersyarat.csv", row.names = FALSE)
if (!is.na(BL)) akurasi_klas <- mean((hasil$theta_est >= BL) == (hasil$theta_benar >= BL))

png("simulasi/laporan_simulasi.png", width = 2000, height = 1000, res = 130)
op <- par(mfrow = c(2, 3), mar = c(4.5, 4.5, 3, 1))
plot(hasil$theta_benar, hasil$theta_est, pch = 16, col = rgb(0.12, 0.23, 0.45, 0.35),
     xlab = "Kemampuan sebenarnya", ylab = "Kemampuan hasil CAT",
     main = sprintf("Ketepatan estimasi (r = %.3f)", korelasi)); abline(0, 1, col = "#C8382E", lwd = 2)
hist(hasil$panjang, breaks = seq(min(hasil$panjang) - 0.5, max(hasil$panjang) + 0.5, 1),
     col = "#1F3B73", border = "white", xlab = "Jumlah soal yang dikerjakan", ylab = "Jumlah peserta",
     main = sprintf("Panjang tes (rata-rata %.1f soal)", mean(hasil$panjang)))
plot(hasil$theta_benar, hasil$se, pch = 16, col = rgb(0.12, 0.62, 0.42, 0.35),
     xlab = "Kemampuan sebenarnya", ylab = "Galat baku akhir", main = "Ketelitian menurut tingkat kemampuan")
abline(h = cfg$cat$se_maks, col = "#C8382E", lty = 2, lwd = 2)
barplot(sort(laju_paparan, decreasing = TRUE), col = "#F2A900", border = NA, xlab = "Butir (diurutkan)",
        ylab = "Proporsi peserta", main = sprintf("Paparan butir (%d dari %d butir tidak pernah muncul)",
                                                  sum(paparan == 0), nrow(bank)))
abline(h = 0.3, col = "#C8382E", lty = 2)
yl <- range(c(0, bersyarat$rmse, bersyarat$bias))
plot(bersyarat$theta_tengah, bersyarat$rmse, type = "b", pch = 16, lwd = 2, col = "#1F3B73", ylim = yl,
     xlab = "Kemampuan sebenarnya (rata-rata per desil)", ylab = "Nilai", main = "Bias dan RMSE bersyarat per desil")
lines(bersyarat$theta_tengah, bersyarat$bias, type = "b", pch = 17, lwd = 2, col = "#B5651D"); abline(h = 0, col = "grey60", lty = 3)
legend("top", c("RMSE", "Bias"), col = c("#1F3B73", "#B5651D"), pch = c(16, 17), lwd = 2, bty = "n", horiz = TRUE)
barplot(bersyarat$panjang_rata, names.arg = bersyarat$desil, col = "#1E9E6A", border = NA,
        xlab = "Desil kemampuan sebenarnya (1 = terendah)", ylab = "Rata-rata jumlah soal", main = "Panjang tes bersyarat per desil")
par(op); dev.off()

cat("\n\n================ RINGKASAN SIMULASI ================\n")
cat(sprintf("Peserta simulasi            : %d (%.0f detik)\n", JUMLAH_PESERTA_SIMULASI, as.numeric(difftime(Sys.time(), mulai_waktu, units = "secs"))))
cat(sprintf("Metode estimasi             : %s selama tes, %s untuk skor akhir, via mirt::fscores()\n", toupper(cfg$irt$metode_estimasi %||% "EAP"), metode_akhir(cfg)))
cat(sprintf("Rata-rata panjang tes       : %.1f soal (min %d, maks %d)\n", mean(hasil$panjang), min(hasil$panjang), max(hasil$panjang)))
cat(sprintf("Bias estimasi               : %.3f  (ideal mendekati 0)\n", bias))
cat(sprintf("RMSE                        : %.3f  (makin kecil makin teliti)\n", rmse))
cat(sprintf("Korelasi estimasi-sebenarnya: %.3f  (ideal di atas 0,90)\n", korelasi))
cat(sprintf("Mencapai SE target          : %.1f%% peserta\n", 100 * mean(hasil$se <= cfg$cat$se_maks)))
cat(sprintf("Paparan butir maksimum      : %.1f%%  (disarankan di bawah 30%%)\n", 100 * max(laju_paparan)))
cat(sprintf("Laju tumpang-tindih butir   : %.3f  (makin kecil makin aman; tes linear = 1)\n", overlap))
if (!is.na(BL)) cat(sprintf("Ketepatan klasifikasi       : %.1f%% peserta (batas lulus theta = %.2f)\n", 100 * akurasi_klas, BL))
cat("Hasil bersyarat per desil   : simulasi/hasil_bersyarat.csv\n")
print(bersyarat, row.names = FALSE)
cat("Grafik disimpan di simulasi/laporan_simulasi.png\n")
if (korelasi < 0.9) cat("PERHATIAN: korelasi di bawah 0,90. Pertimbangkan menambah butir_maks atau memperbanyak butir.\n")
if (max(laju_paparan) > 0.3) cat("PERHATIAN: ada butir yang muncul pada lebih dari 30% peserta. Naikkan kontrol_paparan atau tambah butir.\n")
