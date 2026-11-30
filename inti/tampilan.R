# =====================================================================
# inti/tampilan.R  -  Tampilan halaman (JANGAN DIUBAH kecuali Anda paham)
# =====================================================================

logo_tag <- function(cfg, kelas = "logo") {
  lg <- cfg$lembaga$logo %||% ""
  if (nzchar(lg) && file.exists(file.path("ubah-di-sini/gambar", lg)))
    tags$img(src = paste0("gambar/", lg), class = kelas, alt = "Logo")
  else NULL
}

versi_berkas <- function(nama) {
  f <- file.path("www", nama)
  paste0(nama, "?v=", if (file.exists(f)) format(file.mtime(f), "%Y%m%d%H%M%S") else "0")
}

ui_utama <- function(cfg) {
  fluidPage(
    title = paste(cfg$tes$judul, "-", cfg$lembaga$nama),
    theme = NULL,
    tags$head(
      tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
      # ?v=... memaksa browser/RStudio memuat versi terbaru (bukan salinan lama di cache)
      tags$link(rel = "stylesheet", href = versi_berkas("gaya.css")),
      # KaTeX (disertakan di www/katex) untuk rumus matematika, tetap jalan tanpa internet
      tags$link(rel = "stylesheet", href = "katex/katex.min.css"),
      tags$script(src = "katex/katex.min.js"),
      tags$script(src = "katex/auto-render.min.js"),
      tags$script(src = versi_berkas("skrip.js"))
    ),
    uiOutput("halaman")
  )
}

# ---------- Halaman masuk ----------
hal_login <- function(cfg, pesan = NULL) {
  div(class = "latar-login",
    div(class = "kartu-login",
      div(class = "kepala-login", logo_tag(cfg, "logo-besar"),
          div(class = "nama-lembaga", cfg$lembaga$nama),
          div(class = "judul-tes", cfg$tes$judul)),
      div(class = "isi-login",
        h3("Masuk Peserta"),
        if (!is.null(pesan)) div(class = "pesan-galat", pesan),
        textInput("nomor", "Nomor Peserta", placeholder = "contoh: 2026-0001", width = "100%"),
        if (isTRUE(cfg$tes$peserta_terdaftar))
          passwordInput("sandi_peserta", "Kata Sandi", placeholder = "tertera pada kartu peserta", width = "100%")
        else textInput("nama", "Nama Lengkap", placeholder = "sesuai kartu peserta", width = "100%"),
        if (isTRUE(cfg$tes$pakai_token))
          textInput("token", "Token Tes", placeholder = "diberikan oleh pengawas", width = "100%"),
        actionButton("masuk", "Masuk", class = "tombol tombol-utama tombol-lebar"),
        div(class = "tautan-bawah", actionLink("ke_admin", "Masuk sebagai administrator"))
      ),
      div(class = "kaki-login", "Sistem Asesmen Berbasis Komputer \u00b7 ",
          if (cfg$tes$mode == "CAT") "Computerized Adaptive Testing" else "Computer-Based Testing")
    )
  )
}

# ---------- Halaman konfirmasi ----------
hal_konfirmasi <- function(cfg, peserta, n_info) {
  baris <- function(k, v) tags$tr(tags$th(k), tags$td(v))
  div(class = "latar-polos",
    bar_atas(cfg, peserta, timer = FALSE),
    div(class = "wadah-sempit",
      div(class = "kartu",
        h2("Konfirmasi Data Peserta dan Tes"),
        tags$table(class = "tabel-data",
          baris("Nomor Peserta", peserta$nomor),
          baris("Nama Peserta", peserta$nama),
          baris("Mata Uji", cfg$tes$judul),
          baris("Jenis Tes", if (cfg$tes$mode == "CAT") "Adaptif (CAT)" else "Berbasis komputer (CBT)"),
          baris("Jumlah Soal", n_info),
          baris("Alokasi Waktu", paste(cfg$tes$durasi_menit, "menit"))
        ),
        h3("Petunjuk Pengerjaan"),
        tags$ol(class = "petunjuk", lapply(c(cfg$tes$petunjuk,
          if (cfg$tes$mode == "CAT") c(
            "Soal yang muncul menyesuaikan jawaban Anda sebelumnya, sehingga setiap peserta dapat menerima soal yang berbeda.",
            "Jawaban yang sudah disimpan tidak dapat diubah, dan Anda tidak dapat kembali ke soal sebelumnya.")
          else c(
            "Anda dapat berpindah soal melalui tombol navigasi atau Daftar Soal.",
            "Tandai \"Ragu-ragu\" pada soal yang ingin Anda periksa kembali sebelum selesai.")), tags$li)),
        div(class = "baris-cek",
          checkboxInput("setuju", "Saya telah membaca petunjuk dan data saya sudah benar.", FALSE)),
        div(class = "baris-tombol",
          actionButton("kembali_login", "Bukan saya", class = "tombol tombol-garis"),
          actionButton("mulai", "Mulai Tes", class = "tombol tombol-utama"))
      )
    )
  )
}

bar_atas <- function(cfg, peserta, timer = TRUE) {
  div(class = "bar-atas",
    div(class = "bar-kiri", logo_tag(cfg, "logo-kecil"),
        div(div(class = "bar-lembaga", cfg$lembaga$nama), div(class = "bar-judul", cfg$tes$judul))),
    div(class = "bar-kanan",
      div(class = "bar-peserta", div(class = "bar-nama", peserta$nama), div(class = "bar-nomor", peserta$nomor)),
      if (timer) div(class = "pil-waktu", span(class = "ikon-jam", HTML("&#9201;")),
                     span(id = "sisa_waktu", "--:--:--")))
  )
}

# ---------- Halaman tes ----------
hal_tes <- function(cfg, peserta) {
  div(class = "latar-polos",
    bar_atas(cfg, peserta, timer = TRUE),
    div(class = "wadah-tes",
      div(class = "kolom-soal", uiOutput("panel_soal")),
      div(class = "kolom-samping", uiOutput("panel_samping"))
    )
  )
}

# Nama berkas gambar (png/jpg/gif/svg) di kolom teks atau opsi ditampilkan sebagai gambar
POLA_GAMBAR <- "\\.(png|jpe?g|gif|svg|webp)$"
adalah_gambar <- function(x) grepl(POLA_GAMBAR, trimws(x), ignore.case = TRUE) & !grepl("\\s", trimws(x))
isi_tampil <- function(x, kelas = "gambar-opsi") {
  x <- trimws(x)
  if (adalah_gambar(x)) return(tags$img(src = paste0("gambar/", x), class = kelas, alt = "Gambar"))
  HTML(gsub("\n", "<br>", htmltools::htmlEscape(x)))
}

opsi_ui <- function(huruf_tampil, teks, terpilih, nilai) {
  tags$button(type = "button",
    class = paste("opsi", if (isTRUE(terpilih)) "opsi-terpilih", if (adalah_gambar(teks)) "opsi-bergambar"),
    onclick = sprintf("pilihOpsi('%s')", nilai),
    span(class = "opsi-huruf", huruf_tampil), span(class = "opsi-teks", isi_tampil(teks)))
}

soal_ui <- function(butir, urutan_opsi, terpilih, label_nomor) {
  teks_opsi <- c(butir$opsi_a, butir$opsi_b, butir$opsi_c, butir$opsi_d, butir$opsi_e)
  ada <- urutan_opsi[teks_opsi[urutan_opsi] != ""]
  tagList(
    div(class = "kepala-soal",
      div(class = "label-nomor", label_nomor),
      div(class = "ukuran-huruf", span("Ukuran soal"),
          tags$button(type = "button", class = "tombol-kecil", onclick = "ubahHuruf(-1)", "A\u2212"),
          tags$button(type = "button", class = "tombol-kecil", onclick = "ubahHuruf(1)", "A+"))),
    div(class = "isi-soal", id = "isi_soal",
      if (nzchar(butir$teks)) div(class = "teks-soal", isi_tampil(butir$teks, "gambar-soal-utama")),
      if (nzchar(butir$gambar)) div(class = "gambar-soal", tags$img(src = paste0("gambar/", butir$gambar), alt = "Gambar soal")),
      div(class = paste("daftar-opsi", if (all(adalah_gambar(teks_opsi[ada]))) "opsi-grid"),
        lapply(seq_along(ada), function(k)
          opsi_ui(LETTERS[k], teks_opsi[ada[k]], identical(terpilih, LETTERS[ada[k]]), LETTERS[ada[k]])))
    )
  )
}

hal_selesai <- function(cfg, peserta, ringkas) {
  div(class = "latar-polos",
    bar_atas(cfg, peserta, timer = FALSE),
    div(class = "wadah-sempit",
      div(class = "kartu kartu-tengah",
        div(class = "ikon-selesai", HTML("&#10003;")),
        h2("Tes Selesai"),
        p(class = "teks-redup", ringkas$alasan),
        p(HTML(paste0("Terima kasih, <strong>", htmltools::htmlEscape(peserta$nama), "</strong>. Jawaban Anda telah tersimpan."))),
        if (isTRUE(cfg$skor$tampilkan_ke_peserta) && !is.na(ringkas$skor)) div(class = "kotak-skor",
          div(class = "skor-label", "Skor Anda"),
          div(class = "skor-angka", if (ringkas$n > 0) ringkas$skor else "-"),
          div(class = "skor-rinci", sprintf("%d soal dikerjakan \u00b7 %d benar", ringkas$n, ringkas$benar))),
        if (is.na(ringkas$skor)) div(class = "kotak-skor kotak-skor-tunda",
          div(class = "skor-label", "Skor Anda"),
          div(class = "skor-tunda", "Skor berbasis IRT diumumkan setelah analisis instrumen selesai."),
          div(class = "skor-rinci", sprintf("%d soal dikerjakan", ringkas$n))),
        p(class = "teks-redup", "Silakan kembali ke halaman utama dan melapor kepada pengawas."),
        div(class = "baris-tombol baris-tombol-tengah",
          actionButton("ke_beranda", "Kembali ke Halaman Utama", class = "tombol tombol-utama"),
          if (nzchar(cfg$tes$alamat_keluar %||% ""))
            tags$a(class = "tombol tombol-garis", href = cfg$tes$alamat_keluar, target = "_self", rel = "noopener", "Keluar"))
      )
    )
  )
}
