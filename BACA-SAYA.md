# Template Aplikasi CBT/CAT Berbasis IRT dengan R Shiny

Aplikasi tes berbasis komputer siap pakai, bertampilan profesional, **tanpa perlu menulis kode**.

- **CBT** (Computer-Based Testing): soal tetap (boleh diacak), peserta bebas berpindah soal, ada tanda ragu-ragu.
- **CAT** (Computerized Adaptive Testing): soal menyesuaikan kemampuan peserta berdasarkan IRT 1PL/2PL/3PL.
- Kemampuan (theta) diestimasi dengan `mirt::fscores()` pada model berparameter tetap.
- Panel Administrator dengan menu samping: dasbor, pemantauan langsung, token, data peserta,
  bank soal, pengaturan, dan seluruh laporan hasil (respons mentah, skor 0/1, theta, skor 0-100, Excel).

Panduan lengkap ada di **Buku Panduan** yang menyertai template ini.

---

## Mulai dalam 3 langkah

1. Pasang **R** (https://cran.r-project.org) dan **RStudio** (https://posit.co/download/rstudio-desktop/).
2. Klik dua kali berkas **`cat-template.Rproj`** (RStudio akan terbuka di folder ini).
3. Buka berkas **`MULAI.R`**, lalu klik tombol **Source** (kanan atas editor).

Pertama kali, paket R akan dipasang otomatis (perlu internet, beberapa menit).
Setelah itu browser terbuka menampilkan halaman masuk peserta.

| Halaman | Alamat | Untuk latihan |
| --- | --- | --- |
| Peserta | `http://127.0.0.1:5588` | nomor dan nama bebas, token `MATH26` |
| Administrator | `http://127.0.0.1:5588/?admin` | kata sandi `admin123` |

Untuk menghentikan aplikasi, klik tombol merah **Stop** di Console.

---

## Hampir semua hal diatur dari Panel Administrator

| Menu | Kegunaan |
| --- | --- |
| Dasbor | Ringkasan: peserta yang sedang mengerjakan, rata-rata skor, distribusi skor, peringatan persiapan |
| Pemantauan Langsung | Status tiap peserta, soal dijawab, theta sementara, sisa waktu |
| Token Ujian | Buat token acak, atur masa berlaku, tampilkan layar penuh untuk proyektor |
| Data Peserta | Tambah atau impor peserta dari Excel, kata sandi otomatis, cetak kartu peserta, izinkan mengulang |
| Bank Soal | Tambah, ubah, hapus, impor soal; unggah gambar; pratinjau soal dan kurva butir |
| Pengaturan Tes | Identitas, logo, mode CBT/CAT, durasi, aturan CAT, metode estimasi, skala skor, kata sandi |
| Rekap Hasil, Respons Mentah, Skor 0/1, Detail Peserta, Analisis Butir | Laporan hasil; semua bisa diunduh lewat **Unduh Excel** |

Perubahan dari panel langsung berlaku untuk peserta berikutnya (tidak perlu menjalankan ulang aplikasi).
Peserta yang sedang mengerjakan tidak terganggu.

---

## Peta folder

```
cat-template/
├── MULAI.R              ← buka dan klik Source untuk menjalankan
├── ubah-di-sini/        ← SATU-SATUNYA folder yang perlu Anda ubah (bisa juga lewat Panel Admin)
│   ├── pengaturan.yml       pengaturan tes (berkomentar, mudah dibaca)
│   ├── bank_soal.xlsx       bank soal + parameter IRT (lihat lembar "petunjuk")
│   └── gambar/              logo dan gambar soal
├── hasil/               ← hasil tes (CSV), terisi otomatis
├── data/                ← token, daftar peserta, cadangan; terisi otomatis
├── simulasi/            ← uji kinerja CAT sebelum tes sungguhan
├── uji/                 ← pemeriksaan kesiapan template
├── alat/                ← bank soal kosong dan pembuat bank contoh
├── inti/                ← mesin aplikasi (JANGAN DIUBAH)
└── www/                 ← tampilan (warna dapat diubah di bagian :root pada gaya.css)
```

---

## Sebelum tes sungguhan (daftar periksa)

- [ ] Ganti bank soal contoh dengan soal dan **parameter hasil kalibrasi Anda sendiri**
      (bank contoh 268 butir memakai parameter simulasi, hanya untuk latihan).
- [ ] Ganti kata sandi administrator (Pengaturan Tes > Keamanan).
- [ ] Atur token dan, bila perlu, daftar peserta.
- [ ] Untuk CAT: jalankan `source("simulasi/jalankan_simulasi.R")`. Disarankan korelasi di atas 0,90
      dan paparan butir maksimum tidak lebih dari 30%.
- [ ] Jalankan `source("uji/cek_template.R")`; semua baris sebaiknya **[LULUS]**.
- [ ] Lakukan uji coba kecil, lalu **Arsipkan & Kosongkan Hasil Tes** (Pengaturan Tes, paling bawah).

---

## Hasil tes tersimpan di folder `hasil/`

- `hasil_tes.csv`: satu baris per sesi (total skor, theta, SE, skor 0-100, durasi).
- `respons_rinci.csv`: jawaban per butir, termasuk perkembangan theta pada CAT.
- `paparan_butir.csv`: catatan kemunculan butir (untuk batas paparan CAT).

Setiap perubahan bank soal, pengaturan, dan daftar peserta dari panel membuat cadangan otomatis di `data/cadangan/`.

---

## Catatan teknis

- Paket: shiny, yaml, readxl, writexl, DT, jsonlite, base64enc, mirt, mirtCAT.
- Skor: `mirtCAT::generate.mirt_object()` membuat model 3PL dengan parameter tetap
  (a1 = D·a, d = −D·a·b, g = c), lalu `mirt::fscores()` mengestimasi theta (lihat `inti/skor.R`).
  Bandingkan dengan estimasi manual memakai `source("uji/bandingkan_mirt.R")`.
- Pemilihan butir CAT: informasi Fisher maksimum, randomesque, batas paparan, dan keseimbangan konten (`inti/irt.R`).
