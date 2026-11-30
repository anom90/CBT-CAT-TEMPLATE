# CBT-CAT-TEMPLATE

**Template aplikasi CBT dan CAT berbasis teori respons butir (IRT) dengan R Shiny, tanpa menulis kode.**
*A no-code R Shiny template for IRT-based computer-based testing (CBT) and computerized adaptive testing (CAT).*

[Bahasa Indonesia](#bahasa-indonesia) · [English](#english)

---

## Bahasa Indonesia

Template ini menyertai buku panduan *Membangun Tes Berbasis Komputer dan Tes Adaptif Berbasis IRT dengan R Shiny* (Heri Retnawati dan Kartianom). Pengguna cukup mengisi soal di Excel, mengatur tes dari Panel Administrator, lalu membagikan alamat aplikasi kepada peserta.

### Fitur utama

- **Mode CBT**: instrumen tetap, daftar soal berwarna, tanda ragu-ragu, acak soal dan opsi.
- **Mode CAT**: pemilihan butir informasi maksimum dengan *randomesque*, keseimbangan konten, batas paparan, aturan berhenti SE, jumlah soal, dan batas lulus (klasifikasi).
- **Penskoran IRT** dengan `mirt::fscores()` pada model berparameter tetap (EAP, MAP, ML, WLE).
- **Analisis instrumen CBT bertahap** dari Panel Administrator:
  1. analisis awal, reliabilitas KR-20, dan DIF Mantel-Haenszel (kategori ETS);
  2. uji unidimensionalitas, independensi lokal ($Q_3$), dan perbandingan model 1PL/2PL/3PL (AIC, BIC, $M_2$, RMSEA, uji LR);
  3. estimasi parameter dengan `mirt::mirt()`, kecocokan butir S-X2, kecocokan peserta $Z_h$, reliabilitas marginal, dan kurva informasi.
- **Panel Administrator**: dasbor, pemantauan langsung, token ujian, data peserta, bank soal, pengaturan, dan laporan (respons mentah, skor 0/1, theta, skor 0–100, Unduh Excel).
- **Simulasi CAT** (`simulasi/jalankan_simulasi.R`) dengan bias dan RMSE bersyarat, laju tumpang tindih, dan ketepatan klasifikasi.

### Mulai cepat

1. Pasang [R](https://cran.r-project.org) dan [RStudio](https://posit.co/download/rstudio-desktop/).
2. Unduh repositori ini (**Code → Download ZIP**), lalu ekstrak.
3. Klik dua kali `cat-template.Rproj`, buka `MULAI.R`, lalu klik **Source**.

| Halaman | Alamat | Untuk latihan |
|---|---|---|
| Peserta | `http://127.0.0.1:5588` | token `MATH26` |
| Administrator | `http://127.0.0.1:5588/?admin` | kata sandi `admin123` |

> **Penting:** kata sandi `admin123` dan token contoh diketahui publik. **Ganti keduanya** di menu Pengaturan Tes sebelum tes sungguhan.

Petunjuk lengkap ada di [`BACA-SAYA.md`](BACA-SAYA.md) dan buku panduan.

### Data peserta

Hasil tes tersimpan di folder `hasil/` dan data peserta di `data/`. Kedua folder ini **sengaja diabaikan** oleh `.gitignore` agar data peserta tidak ikut terunggah bila Anda menyimpan salinan template di GitHub. Bank soal dan instrumen contoh berisi butir dan parameter simulasi.

---

## English

This template accompanies the Indonesian guidebook *Building IRT-Based Computer-Based and Adaptive Tests with R Shiny* (Heri Retnawati and Kartianom). Items are entered in Excel, the test is configured from an admin panel, and participants open the app in a browser. No programming is required.

### Main features

- **CBT mode**: fixed forms with item navigation, flag-for-review, and item/option shuffling.
- **CAT mode**: maximum-information selection with randomesque exposure control, content balancing, an exposure cap, and SE, length, and classification (cut score) stopping rules.
- **IRT scoring** via `mirt::fscores()` on a fixed-parameter model (EAP, MAP, ML, WLE).
- **Staged CBT instrument analysis** in the admin panel: classical statistics, KR-20 and Mantel-Haenszel DIF; unidimensionality, local independence ($Q_3$) and 1PL/2PL/3PL model comparison; then calibration with `mirt::mirt()`, S-X2 item fit, $Z_h$ person fit, marginal reliability and test information.
- **CAT simulation** with conditional bias/RMSE, item overlap rate, and classification accuracy.

### Quick start

Install R and RStudio, download this repository, open `cat-template.Rproj`, then source `MULAI.R`. The participant page runs at `http://127.0.0.1:5588` and the admin panel at `http://127.0.0.1:5588/?admin` (default password `admin123`; **change it before any real test**).

Test results (`hasil/`) and participant data (`data/`) are excluded by `.gitignore`. The sample item bank uses simulated parameters.

---

## Sitasi / Citation

Lihat [`CITATION.cff`](CITATION.cff), atau tombol **Cite this repository** di GitHub.

Template ini memakai paket R antara lain *shiny*, *mirt* (Chalmers, 2012), dan *mirtCAT* (Chalmers, 2016).

## Lisensi / License

[GPL-3.0-or-later](LICENSE). Anda boleh memakai, mengubah, dan membagikan template ini; versi turunan yang dibagikan harus tetap berlisensi GPL-3. / You may use, modify, and share this template; distributed derivatives must remain under GPL-3.
