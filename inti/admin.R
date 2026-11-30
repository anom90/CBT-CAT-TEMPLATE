# =====================================================================
# inti/admin.R  -  Panel Administrator (JANGAN DIUBAH)
# Sidebar menu: Dasbor, Pemantauan Langsung, Token Ujian, Data Peserta,
# Bank Soal, Pengaturan Tes, Rekap Hasil, Respons Mentah, Skor 0/1,
# Detail Peserta, Analisis Butir, Unduh Excel.
# =====================================================================

# ---------- Ikon garis sederhana (SVG) ----------
IKON <- c(
  dasbor = '<path d="M3 3h7v7H3zM14 3h7v7h-7zM14 14h7v7h-7zM3 14h7v7H3z"/>',
  pantau = '<path d="M22 12h-4l-3 9L9 3l-3 9H2"/>',
  token = '<circle cx="7.5" cy="15.5" r="4.5"/><path d="M10.7 12.3L21 2M16 7l3 3M19 4l2 2"/>',
  peserta = '<path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2M23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/><circle cx="9" cy="7" r="4"/>',
  bank = '<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/>',
  pengaturan = '<path d="M4 21v-7M4 10V3M12 21v-9M12 8V3M20 21v-5M20 12V3M1 14h6M9 8h6M17 16h6"/>',
  rekap = '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6M16 13H8M16 17H8M10 9H8"/>',
  mentah = '<path d="M3 3h18v18H3zM3 9h18M3 15h18M9 3v18M15 3v18"/>',
  skor01 = '<path d="M9 11l3 3L22 4M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/>',
  detail = '<path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>',
  butir = '<path d="M12 20V10M18 20V4M6 20v-4"/>',
  unduh = '<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M7 10l5 5 5-5M12 15V3"/>',
  unggah = '<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M17 8l-5-5-5 5M12 3v12"/>',
  keluar = '<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9"/>',
  tambah = '<path d="M12 5v14M5 12h14"/>',
  ubah = '<path d="M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z"/>',
  hapus = '<path d="M3 6h18M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6M10 11v6M14 11v6M9 6V4h6v2"/>',
  lihat = '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>',
  segar = '<path d="M1 4v6h6M3.5 15a9 9 0 1 0 2.1-9.4L1 10"/>',
  cetak = '<path d="M6 9V2h12v7M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2M6 14h12v8H6z"/>',
  layar = '<path d="M8 3H5a2 2 0 0 0-2 2v3M21 8V5a2 2 0 0 0-2-2h-3M3 16v3a2 2 0 0 0 2 2h3M16 21h3a2 2 0 0 0 2-2v-3"/>',
  nyala = '<path d="M18.4 6.6a9 9 0 1 1-12.8 0M12 2v10"/>',
  menu = '<path d="M3 12h18M3 6h18M3 18h18"/>',
  cek = '<path d="M20 6 9 17l-5-5"/>'
)
# Ikon diagram alur pengembangan instrumen (gaya garis, 24 x 24)
IKON_ALUR <- c(
  validitas = '<rect x="8" y="2" width="8" height="4" rx="1"/><path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"/><path d="m9 14 2 2 4-4"/>',
  ujicoba   = '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>',
  analisis  = '<path d="M3 3v18h18"/><path d="M18 17V9"/><path d="M13 17V5"/><path d="M8 17v-3"/>',
  fairness  = '<path d="M12 3v18"/><path d="M7 21h10"/><path d="M3 7h2c2 0 5-1 7-2 2 1 5 2 7 2h2"/><path d="m2 16 3-8 3 8c-.87.65-1.92 1-3 1s-2.13-.35-3-1Z"/><path d="m16 16 3-8 3 8c-.87.65-1.92 1-3 1s-2.13-.35-3-1Z"/>',
  asumsi    = '<path d="m12 2 10 5-10 5L2 7l10-5z"/><path d="m2 17 10 5 10-5"/><path d="m2 12 10 5 10-5"/>',
  model     = '<circle cx="18" cy="18" r="3"/><circle cx="6" cy="6" r="3"/><path d="M13 6h3a2 2 0 0 1 2 2v7"/><path d="M11 18H8a2 2 0 0 1-2-2V9"/>',
  estimasi  = '<path d="M3 3v18h18"/><path d="M6.5 17C10 17 10.5 7 15 7h4"/><circle cx="11" cy="12" r="1.2"/>',
  pakai     = '<rect x="2" y="3" width="20" height="14" rx="2"/><path d="M8 21h8"/><path d="M12 17v4"/><path d="m8 10 3 3 5-5"/>')
ikon_alur <- function(nama, ukuran = 26)
  sprintf('<svg width="%d" height="%d" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">%s</svg>',
          ukuran, ukuran, IKON_ALUR[[nama]])

ikon_teks <- function(nama, ukuran = 18)
  sprintf('<svg class="ikon" width="%d" height="%d" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">%s</svg>',
          ukuran, ukuran, IKON[[nama]])
ikon <- function(nama, ukuran = 18) HTML(ikon_teks(nama, ukuran))

# tombol aksi di dalam tabel (mengirim input ke server)
tombol_aksi <- function(input_id, nilai, nama_ikon, judul, kelas = "") {
  js <- vapply(as.character(nilai), function(v)
    htmltools::htmlEscape(as.character(jsonlite::toJSON(v, auto_unbox = TRUE)), attribute = TRUE), "", USE.NAMES = FALSE)
  sprintf('<button type="button" class="aksi %s" title="%s" onclick="Shiny.setInputValue(\'%s\', %s, {priority: \'event\'})">%s</button>',
          kelas, judul, input_id, js, ikon_teks(nama_ikon, 16))
}

MENU_ADMIN <- list(
  list(grup = "Utama", item = list(
    c("dasbor", "Dasbor", "Ringkasan pelaksanaan dan hasil tes"),
    c("pantau", "Pemantauan Langsung", "Peserta yang sedang mengerjakan, diperbarui setiap 3 detik"))),
  list(grup = "Persiapan Tes", item = list(
    c("token", "Token Ujian", "Buat dan kelola token yang diumumkan pengawas"),
    c("peserta", "Data Peserta", "Daftar peserta, kata sandi, kartu peserta, dan izin mengulang"),
    c("bank", "Bank Soal", "Tambah, ubah, hapus, dan impor butir soal beserta parameter IRT"),
    c("pengaturan", "Pengaturan Tes", "Identitas lembaga, mode tes, aturan CAT, dan skor"))),
  list(grup = "Hasil Tes", item = list(
    c("rekap", "Rekap Hasil", "Satu baris per sesi tes: total skor, theta, SE, dan skor 0-100"),
    c("mentah", "Respons Mentah", "Huruf jawaban asli setiap peserta untuk setiap butir"),
    c("skor01", "Skor Terkoreksi (0/1)", "Matriks 0/1 siap dianalisis atau dikalibrasi ulang"),
    c("detail", "Detail Peserta", "Urutan soal, jawaban, dan perkembangan theta per peserta"),
    c("butir", "Analisis Butir", "Analisis bertahap: reliabilitas dan DIF, asumsi IRT dan pemilihan model, kalibrasi mirt, kecocokan butir dan peserta")))
)

# ---------- Halaman masuk administrator ----------
hal_admin_login <- function(cfg, pesan = NULL) {
  div(class = "latar-login latar-admin",
    div(class = "kartu-login",
      div(class = "kepala-login", logo_tag(cfg, "logo-besar"),
          div(class = "nama-lembaga", cfg$lembaga$nama),
          div(class = "judul-tes", "Panel Administrator")),
      div(class = "isi-login",
        h3("Masuk Administrator"),
        if (!is.null(pesan)) div(class = "pesan-galat", pesan),
        passwordInput("admin_sandi", "Kata Sandi", width = "100%"),
        actionButton("admin_masuk", "Masuk", class = "tombol tombol-utama tombol-lebar"),
        div(class = "tautan-bawah", actionLink("admin_batal", HTML("&#8592; Kembali ke halaman peserta")))),
      div(class = "kaki-login", "Akses khusus pengawas dan administrator tes")))
}

# ---------- Kerangka halaman administrator ----------
hal_admin <- function(cfg) {
  MENU <- MENU_ADMIN
  if (identical(cfg$tes$mode, "CBT")) MENU[[2]]$item[[3]] <- c("bank", "Instrumen CBT",
    "Soal instrumen tetap: tambah, ubah, hapus, dan impor. Parameter IRT diisi dari kalibrasi mirt")
  menu <- lapply(MENU, function(g) tagList(
    div(class = "menu-grup", g$grup),
    lapply(g$item, function(it)
      tags$a(href = "#", class = paste("menu-item", if (it[1] == "dasbor") "aktif"),
             `data-menu` = it[1], `data-judul` = it[2], `data-ket` = it[3],
             onclick = "admMenu(this); return false;", ikon(it[1]), span(it[2])))))
  halaman <- function(id, ...) tabPanelBody(value = id, ...)

  div(class = "admin-tata",
    tags$aside(class = "sidebar", id = "sidebar", div(class = "sidebar-dalam",
      div(class = "sidebar-merek", logo_tag(cfg, "logo-kecil"),
          div(div(class = "sm-judul", "Panel Admin"), div(class = "sm-sub", cfg$lembaga$nama))),
      tags$nav(class = "sidebar-menu", menu),
      div(class = "sidebar-bawah",
        downloadButton("unduh_excel", HTML(paste(ikon_teks("unduh"), "Unduh Excel")), icon = NULL, class = "menu-tombol"),
        actionLink("admin_keluar", HTML(paste(ikon_teks("keluar"), "Keluar")), class = "menu-tombol")))),
    div(class = "sidebar-tirai", onclick = "admSidebar(false)"),
    div(class = "admin-utama",
      div(class = "admin-kepala",
        div(class = "ak-kiri",
          tags$button(type = "button", class = "tombol-menu", onclick = "admSidebar(true)", ikon("menu", 22)),
          div(h1(id = "adm_judul", "Dasbor"), div(id = "adm_ket", class = "teks-redup kecil", MENU_ADMIN[[1]]$item[[1]][3]))),
        uiOutput("adm_status", class = "ak-kanan")),
      div(class = "admin-isi",
        tabsetPanel(id = "adm_tab", type = "hidden",

          halaman("dasbor",
            uiOutput("adm_peringatan"),
            uiOutput("adm_kartu"),
            div(class = "grid-2",
              div(class = "kartu", h3(class = "judul-kartu", "Distribusi skor 0-100"),
                  plotOutput("adm_histogram", height = "260px")),
              div(class = "kartu", h3(class = "judul-kartu", "Status pelaksanaan"), uiOutput("adm_ringkas_tes"))),
            div(class = "kartu", h3(class = "judul-kartu", "Tes yang baru selesai"), DT::DTOutput("adm_terbaru"))),

          halaman("pantau",
            div(class = "kartu", DT::DTOutput("adm_aktif"))),

          halaman("token",
            uiOutput("adm_token_info"),
            div(class = "grid-2",
              div(class = "kartu", h3(class = "judul-kartu", "Token aktif"), uiOutput("adm_token_aktif")),
              div(class = "kartu", h3(class = "judul-kartu", "Buat token baru"),
                textInput("tk_ket", "Keterangan (opsional)", placeholder = "contoh: Sesi 1, Ruang A", width = "100%"),
                numericInput("tk_menit", "Berlaku selama (menit, 0 = sampai dinonaktifkan)", 0, min = 0, step = 5, width = "100%"),
                checkboxInput("tk_ganti", "Nonaktifkan semua token lama", TRUE),
                actionButton("tk_buat", HTML(paste(ikon_teks("tambah"), "Buat Token")), class = "tombol tombol-utama"))),
            div(class = "kartu", h3(class = "judul-kartu", "Riwayat token"), DT::DTOutput("adm_token_tabel"))),

          halaman("peserta",
            uiOutput("adm_peserta_info"),
            div(class = "kartu",
              div(class = "bilah-alat",
                actionButton("ps_tambah", HTML(paste(ikon_teks("tambah"), "Tambah Peserta")), class = "tombol tombol-utama tombol-sedang"),
                actionButton("ps_impor", HTML(paste(ikon_teks("unggah"), "Impor Excel")), class = "tombol tombol-garis tombol-sedang"),
                downloadButton("ps_templat", HTML(paste(ikon_teks("unduh"), "Templat Excel")), icon = NULL, class = "tombol tombol-garis tombol-sedang"),
                downloadButton("ps_kartu", HTML(paste(ikon_teks("cetak"), "Kartu Peserta")), icon = NULL, class = "tombol tombol-garis tombol-sedang"),
                actionButton("ps_hapus_semua", HTML(paste(ikon_teks("hapus"), "Hapus Semua")), class = "tombol tombol-bahaya tombol-sedang")),
              DT::DTOutput("adm_peserta"))),

          halaman("bank",
            uiOutput("adm_bank_ringkas"),
            div(class = "kartu",
              div(class = "bilah-alat",
                actionButton("bk_tambah", HTML(paste(ikon_teks("tambah"), "Tambah Soal")), class = "tombol tombol-utama tombol-sedang"),
                actionButton("bk_impor", HTML(paste(ikon_teks("unggah"), "Impor Excel")), class = "tombol tombol-garis tombol-sedang"),
                downloadButton("bk_unduh", HTML(paste(ikon_teks("unduh"), "Unduh Berkas Soal")), icon = NULL, class = "tombol tombol-garis tombol-sedang")),
              DT::DTOutput("adm_bank"))),

          halaman("pengaturan", uiOutput("adm_pengaturan")),

          halaman("rekap",
            div(class = "kartu",
              p(class = "teks-redup kecil", "Total skor = jumlah jawaban benar. Theta dan SE diestimasi dengan mirt::fscores() pada model berparameter tetap; skor 0-100 adalah konversi linear theta dari rentang -3 sampai +3. Pada instrumen CBT yang belum dikalibrasi, theta dan skor terisi setelah Kalibrasi IRT di menu Analisis Butir."),
              DT::DTOutput("adm_rekap"))),
          halaman("mentah",
            div(class = "kartu",
              p(class = "teks-redup kecil", "Huruf jawaban asli (sesuai kolom opsi di bank soal, sebelum diacak). Tanda – berarti soal diberikan tetapi tidak dijawab; sel kosong berarti soal tidak diberikan kepada peserta (CAT)."),
              DT::DTOutput("adm_mentah"))),
          halaman("skor01",
            div(class = "kartu",
              p(class = "teks-redup kecil", "1 = benar, 0 = salah atau tidak dijawab, kosong = soal tidak diberikan."),
              DT::DTOutput("adm_01"))),
          halaman("detail",
            div(class = "kartu",
              div(class = "baris-pilih", uiOutput("adm_pilih_sesi")),
              uiOutput("adm_detail_info"),
              plotOutput("adm_plot_theta", height = "300px"),
              DT::DTOutput("adm_detail"))),
          halaman("butir",
            div(class = "kartu",
              p(class = "teks-redup kecil", "Statistik butir dari seluruh sesi yang selesai pada mode tes yang sedang aktif."),
              uiOutput("adm_alur_cbt"),
              uiOutput("adm_tahap1"),
              uiOutput("adm_tahap2"),
              uiOutput("adm_kalibrasi"),
              uiOutput("adm_butir_ringkas"),
              uiOutput("adm_personfit"),
              uiOutput("adm_info_wadah"),
              DT::DTOutput("adm_butir")))
        )))
  )
}

# ---------- Logika ----------
server_admin <- function(input, output, session, K, AKTIF, aktif_admin) {
  cfgr  <- reactive({ K$versi(); K$cfg })
  bankr <- reactive({ K$versi(); K$bank })
  rv <- reactiveValues(token = 0, peserta = 0, edit_bank = NULL, edit_peserta = NULL)

  observeEvent(input$adm_menu, updateTabsetPanel(session, "adm_tab", selected = input$adm_menu))

  pesan_ok <- function(teks) showNotification(teks, type = "message", duration = 4)
  pesan_galat <- function(teks) showModal(modalDialog(title = "Belum dapat disimpan",
    div(class = "pesan-galat", style = "white-space:pre-wrap", teks), easyClose = TRUE, footer = modalButton("Tutup")))
  konfirmasi <- function(judul, teks, id_ya, label_ya = "Ya, lanjutkan")
    showModal(modalDialog(title = judul, p(teks), easyClose = TRUE,
      footer = tagList(modalButton("Batal"), actionButton(id_ya, label_ya, class = "tombol tombol-bahaya tombol-sedang"))))

  # ================= Data hasil =================
  baca <- function(f, ...) {
    if (!file.exists(f)) return(NULL)
    d <- tryCatch(utils::read.csv(f, stringsAsFactors = FALSE, check.names = FALSE,
                                  na.strings = "NA", encoding = "UTF-8", ...), error = function(e) NULL)
    if (is.null(d) || !nrow(d)) NULL else d
  }
  data_hasil <- reactivePoll(3000, session,
    checkFunc = function() paste(file.exists(c(BERKAS_HASIL, BERKAS_RINCI)), file.mtime(c(BERKAS_HASIL, BERKAS_RINCI)), collapse = "|"),
    valueFunc = function() {
      h <- baca(BERKAS_HASIL, colClasses = c(nomor_peserta = "character", kelompok = "character"))
      r <- baca(BERKAS_RINCI, colClasses = c(jawaban = "character", nomor_peserta = "character"))
      if (!is.null(h) && !"id_sesi" %in% names(h)) h <- NULL   # format lama
      if (!is.null(r) && !"id_sesi" %in% names(r)) r <- NULL
      if (!is.null(h)) { if (is.null(h$kelompok)) h$kelompok <- ""; h$kelompok[is.na(h$kelompok)] <- "" }
      list(hasil = h, rinci = r)
    })
  label_peserta <- function(h) paste0(h$nomor_peserta, " · ", h$nama, " (", h$waktu_selesai, ")")
  durasi_teks <- function(d) sprintf("%02d:%02d", d %/% 60, d %% 60)

  matriks <- function(nilai = c("jawaban", "benar")) {
    nilai <- match.arg(nilai)
    d <- data_hasil(); h <- d$hasil; r <- d$rinci
    if (is.null(h) || is.null(r)) return(NULL)
    ids <- c(bankr()$id, setdiff(unique(r$id_butir), bankr()$id))
    butir <- ids[ids %in% unique(r$id_butir)]
    m <- matrix(NA, nrow(h), length(butir), dimnames = list(NULL, butir))
    i <- match(r$id_sesi, h$id_sesi); j <- match(r$id_butir, butir)
    ok <- !is.na(i) & !is.na(j)
    v <- if (nilai == "jawaban") ifelse(r$jawaban == "" | is.na(r$jawaban), "–", r$jawaban) else r$benar
    m[cbind(i[ok], j[ok])] <- v[ok]
    data.frame(`Nomor Peserta` = h$nomor_peserta, Nama = h$nama, m, check.names = FALSE, stringsAsFactors = FALSE)
  }
  rekap <- reactive({
    h <- data_hasil()$hasil; if (is.null(h)) return(NULL)
    h <- h[order(h$waktu_selesai, decreasing = TRUE), ]
    d <- data.frame(`Nomor Peserta` = h$nomor_peserta, Nama = h$nama, Kelompok = h$kelompok, Mode = h$mode,
               `Waktu Selesai` = h$waktu_selesai, `Jumlah Soal` = h$jumlah_soal,
               `Total Skor` = h$total_skor, Theta = round(h$theta, 3), SE = round(h$se, 3),
               `Skor 0-100` = h$skor_0_100, Durasi = durasi_teks(h$durasi_detik),
               Keterangan = h$alasan_selesai, check.names = FALSE)
    # Status terhadap batas lulus (bila diisi): pasti bila selang kepercayaan theta tidak memuat batas
    bl <- batas_lulus(cfgr()$cat)
    if (!is.na(bl)) {
      z <- stats::qnorm(1 - (1 - (cfgr()$cat$keyakinan_klasifikasi %||% 0.95)) / 2)
      st <- ifelse(h$theta >= bl, "Lulus", "Belum lulus")
      st <- ifelse(abs(h$theta - bl) > z * h$se, st, paste(st, "(belum pasti)"))
      d$`Status Batas Lulus` <- ifelse(is.na(h$theta), "–", st)
      d <- d[, c(setdiff(names(d), c("Durasi", "Keterangan")), "Durasi", "Keterangan")]
    }
    d
  })

  tabel <- function(df, kunci_kolom = 2, html = FALSE, halaman = 25, ...) {
    if (is.null(df) || !nrow(df)) df <- data.frame(Keterangan = "Belum ada data.")
    kunci_kolom <- min(kunci_kolom, ncol(df) - 1)
    DT::datatable(df, rownames = FALSE, escape = !html, selection = "none",
      extensions = if (kunci_kolom > 0) "FixedColumns" else character(0),
      class = "compact stripe hover",
      options = list(pageLength = halaman, scrollX = TRUE, dom = "ftip",
                     fixedColumns = if (kunci_kolom > 0) list(leftColumns = kunci_kolom),
                     language = list(search = "Cari:", info = "_START_–_END_ dari _TOTAL_ baris",
                                     infoEmpty = "Tidak ada data", zeroRecords = "Tidak ditemukan",
                                     infoFiltered = "(disaring dari _MAX_)",
                                     paginate = list(previous = "Sebelumnya", `next` = "Berikutnya"))), ...)
  }
  kartu_angka <- function(judul, nilai, ket = NULL, kelas = "")
    div(class = paste("kartu-angka", kelas), div(class = "ka-judul", judul), div(class = "ka-nilai", nilai),
        if (!is.null(ket)) div(class = "ka-ket", ket))
  n_mengerjakan <- function() sum(vapply(AKTIF(), function(x) identical(x$status, "Mengerjakan"), logical(1)))

  # ================= Kepala & dasbor =================
  output$adm_status <- renderUI({
    req(aktif_admin()); invalidateLater(30000)
    cf <- cfgr()
    tagList(span(class = "lencana", paste("Mode", cf$tes$mode)),
            span(class = "lencana lencana-abu", paste(nrow(bankr()), "butir")),
            span(class = "teks-redup kecil", format(Sys.time(), "%d-%m-%Y %H:%M")))
  })
  output$adm_peringatan <- renderUI({
    cf <- cfgr(); rv$token; p <- character(0)
    if (identical(as.character(cf$admin$kata_sandi), "admin123"))
      p <- c(p, "Kata sandi administrator masih bawaan (admin123). Ganti di menu Pengaturan Tes sebelum tes sungguhan.")
    if (isTRUE(cf$tes$pakai_token) && !nrow(token_berlaku()))
      p <- c(p, "Token diwajibkan tetapi belum ada token yang berlaku. Buat token di menu Token Ujian.")
    if (isTRUE(cf$tes$peserta_terdaftar) && !nrow(baca_peserta()))
      p <- c(p, "Hanya peserta terdaftar yang boleh masuk, tetapi daftar peserta masih kosong.")
    if (length(p)) div(class = "info-kotak", tags$strong("Perlu diperhatikan"), tags$ul(style = "margin:6px 0 0;padding-left:20px", lapply(p, tags$li)))
  })
  output$adm_kartu <- renderUI({
    req(aktif_admin()); invalidateLater(3000)
    h <- data_hasil()$hasil
    div(class = "baris-kartu",
      kartu_angka("Sedang mengerjakan", n_mengerjakan(), "peserta saat ini", "ka-hijau"),
      kartu_angka("Tes selesai", if (is.null(h)) 0 else nrow(h), "sesi tersimpan"),
      kartu_angka("Rata-rata skor 0-100", if (is.null(h) || all(is.na(h$skor_0_100))) "–" else format(round(mean(h$skor_0_100, na.rm = TRUE), 1), nsmall = 1),
                  if (!is.null(h) && any(!is.na(h$skor_0_100))) sprintf("min %s · maks %s", min(h$skor_0_100, na.rm = TRUE), max(h$skor_0_100, na.rm = TRUE))
                  else if (!is.null(h)) "menunggu kalibrasi IRT"),
      kartu_angka("Rata-rata theta", if (is.null(h) || all(is.na(h$theta))) "–" else sprintf("%.2f", mean(h$theta, na.rm = TRUE)),
                  if (!is.null(h) && any(!is.na(h$se))) sprintf("SE rata-rata %.2f", mean(h$se, na.rm = TRUE)) else "menunggu kalibrasi IRT"),
      kartu_angka("Rata-rata jumlah soal", if (is.null(h)) "–" else sprintf("%.1f", mean(h$jumlah_soal)),
                  cfgr()$tes$mode))
  })
  output$adm_histogram <- renderPlot({
    req(aktif_admin()); h <- data_hasil()$hasil
    op <- par(mar = c(4, 4, 1, 1), family = "sans"); on.exit(par(op))
    if (is.null(h) || all(is.na(h$skor_0_100))) { plot.new(); text(.5, .5, if (is.null(h)) "Belum ada data hasil tes" else "Skor tersedia setelah kalibrasi IRT", col = "#5E6A80"); return(invisible()) }
    hist(h$skor_0_100[!is.na(h$skor_0_100)], breaks = seq(0, 100, 10), col = "#1F3B73", border = "white", main = "",
         xlab = "Skor 0-100", ylab = "Jumlah peserta", las = 1)
    abline(v = mean(h$skor_0_100, na.rm = TRUE), col = "#F2A900", lwd = 2, lty = 2)
  }, res = 96)
  output$adm_ringkas_tes <- renderUI({
    req(aktif_admin()); invalidateLater(10000); rv$token; rv$peserta
    cf <- cfgr(); tb <- token_berlaku(); ps <- baca_peserta()
    baris <- function(k, v) tags$tr(tags$th(k), tags$td(v))
    tags$table(class = "tabel-data",
      baris("Mata uji", cf$tes$judul),
      baris("Mode", if (cf$tes$mode == "CAT") sprintf("CAT (%d-%d soal, SE ≤ %s)", cf$cat$butir_min, cf$cat$butir_maks, cf$cat$se_maks)
                    else sprintf("CBT (%s soal)", if ((cf$cbt$jumlah_soal %||% 0) > 0) cf$cbt$jumlah_soal else "semua")),
      baris("Durasi", paste(cf$tes$durasi_menit, "menit")),
      baris("Token", if (!isTRUE(cf$tes$pakai_token)) "Tidak diwajibkan"
                     else if (nrow(tb)) tags$strong(class = "token-kecil", paste(tb$token, collapse = ", "))
                     else span(class = "peringatan", "Wajib, tetapi belum ada token aktif")),
      baris("Peserta", if (isTRUE(cf$tes$peserta_terdaftar)) sprintf("Hanya terdaftar (%d orang)", nrow(ps))
                       else "Bebas (nomor dan nama diisi sendiri)"),
      baris("Bank soal", sprintf("%d butir, %d domain", nrow(bankr()), length(unique(bankr()$domain)))))
  })
  output$adm_terbaru <- DT::renderDT({
    req(aktif_admin()); r <- rekap()
    tabel(if (is.null(r)) NULL else head(r[, c("Nomor Peserta", "Nama", "Kelompok", "Waktu Selesai", "Total Skor", "Theta", "Skor 0-100")], 8),
          kunci_kolom = 0, halaman = 8)
  })

  # ================= Pemantauan langsung =================
  output$adm_aktif <- DT::renderDT({
    req(aktif_admin()); invalidateLater(3000)
    a <- AKTIF()
    if (!length(a)) return(tabel(data.frame(Keterangan = "Belum ada peserta yang memulai tes sejak aplikasi dijalankan.")))
    sekarang <- Sys.time()
    df <- do.call(rbind, lapply(a, function(x) {
      sisa <- max(0, as.numeric(difftime(x$berakhir, sekarang, units = "secs")))
      data.frame(`Nomor Peserta` = x$nomor, Nama = x$nama, Kelompok = x$kelompok %||% "", Status = x$status,
        Mulai = format(x$mulai, "%H:%M:%S"), `Soal Dijawab` = x$dijawab,
        `Theta Sementara` = if (is.na(x$theta %||% NA)) "–" else sprintf("%.2f", x$theta),
        `Sisa Waktu` = if (x$status == "Mengerjakan") sprintf("%02d:%02d", sisa %/% 60, round(sisa %% 60)) else "–",
        `Aktivitas Terakhir` = format(x$terakhir, "%H:%M:%S"), check.names = FALSE)
    }))
    df <- df[order(df$Status != "Mengerjakan", df$Mulai), ]
    tabel(df) |> DT::formatStyle("Status", fontWeight = "600",
      color = DT::styleEqual(c("Mengerjakan", "Selesai", "Terputus"), c("#1E9E6A", "#1F3B73", "#C8382E")))
  })

  # ================= Token =================
  data_token <- reactive({ rv$token; invalidateLater(15000); baca_token() })
  output$adm_token_info <- renderUI({
    if (isTRUE(cfgr()$tes$pakai_token)) return(NULL)
    div(class = "info-kotak", "Token saat ini tidak diwajibkan, sehingga peserta dapat masuk tanpa token. ",
        "Aktifkan “Wajibkan token” di menu Pengaturan Tes bila ingin memakai token.")
  })
  output$adm_token_aktif <- renderUI({
    data_token(); tb <- token_berlaku()
    if (!nrow(tb)) return(div(class = "teks-redup", "Belum ada token aktif. Buat token baru di sebelah kanan."))
    t1 <- tb[1, ]
    tagList(
      div(class = "token-besar", t1$token),
      div(class = "teks-redup kecil", style = "text-align:center",
          if (nzchar(t1$keterangan)) paste0(t1$keterangan, " · "),
          if (nzchar(t1$berlaku_sampai)) paste("berlaku sampai", substr(t1$berlaku_sampai, 12, 16)) else "berlaku sampai dinonaktifkan"),
      if (nrow(tb) > 1) div(class = "teks-redup kecil", style = "text-align:center;margin-top:6px",
                            "Token lain yang juga aktif: ", paste(tb$token[-1], collapse = ", ")),
      div(style = "text-align:center;margin-top:14px",
          actionButton("tk_layar", HTML(paste(ikon_teks("layar"), "Tampilkan Layar Penuh")), class = "tombol tombol-garis tombol-sedang")))
  })
  observeEvent(input$tk_buat, {
    t <- buat_token_baru(trimws(input$tk_ket %||% ""), max(0, input$tk_menit %||% 0, na.rm = TRUE), isTRUE(input$tk_ganti))
    rv$token <- rv$token + 1; updateTextInput(session, "tk_ket", value = "")
    pesan_ok(paste("Token baru dibuat:", t))
  })
  observeEvent(input$tk_layar, {
    showModal(modalDialog(size = "l", easyClose = TRUE, footer = modalButton("Tutup"), class = "modal-token",
      div(class = "layar-token", div(class = "lt-label", "TOKEN TES"), uiOutput("adm_token_layar"),
          div(class = "lt-judul", cfgr()$tes$judul))))
  })
  output$adm_token_layar <- renderUI({ data_token(); tb <- token_berlaku(); div(class = "lt-token", if (nrow(tb)) tb$token[1] else "–") })
  output$adm_token_tabel <- DT::renderDT({
    d <- data_token(); req(aktif_admin())
    if (!nrow(d)) return(tabel(NULL, 0))
    berlaku <- d$token %in% token_berlaku(d)$token
    df <- data.frame(Token = sprintf('<span class="token-kecil">%s</span>', d$token), Keterangan = d$keterangan,
      Dibuat = d$dibuat, `Berlaku Sampai` = ifelse(d$berlaku_sampai == "", "–", d$berlaku_sampai),
      Status = ifelse(berlaku, '<span class="lencana lencana-hijau">Aktif</span>',
                      ifelse(d$aktif == "ya", '<span class="lencana lencana-abu">Kedaluwarsa</span>',
                             '<span class="lencana lencana-abu">Nonaktif</span>')),
      Aksi = paste0(ifelse(d$aktif == "ya", tombol_aksi("tk_matikan", d$token, "nyala", "Nonaktifkan"),
                                            tombol_aksi("tk_nyalakan", d$token, "nyala", "Aktifkan", "aksi-hijau")),
                    tombol_aksi("tk_hapus", d$token, "hapus", "Hapus", "aksi-merah")),
      check.names = FALSE)
    tabel(df, 0, html = TRUE, halaman = 10)
  })
  ubah_token <- function(tkn, fungsi) { d <- baca_token(); i <- which(d$token == tkn); if (length(i)) { d <- fungsi(d, i); simpan_token(d) }; rv$token <- rv$token + 1 }
  observeEvent(input$tk_matikan,  ubah_token(input$tk_matikan,  function(d, i) { d$aktif[i] <- "tidak"; d }))
  observeEvent(input$tk_nyalakan, ubah_token(input$tk_nyalakan, function(d, i) { d$aktif[i] <- "ya"; d$berlaku_sampai[i] <- ""; d }))
  observeEvent(input$tk_hapus,    ubah_token(input$tk_hapus,    function(d, i) d[-i, , drop = FALSE]))

  # ================= Peserta =================
  data_peserta <- reactive({ rv$peserta; baca_peserta() })
  output$adm_peserta_info <- renderUI({
    if (isTRUE(cfgr()$tes$peserta_terdaftar)) return(NULL)
    div(class = "info-kotak", "Saat ini siapa pun dapat masuk dengan mengisi nomor dan nama sendiri. ",
        "Aktifkan “Hanya peserta terdaftar” di menu Pengaturan Tes agar peserta masuk dengan nomor dan kata sandi dari daftar ini.")
  })
  status_peserta <- function(d) {
    h <- data_hasil()$hasil; r <- baca_reset(); a <- AKTIF()
    sedang <- unlist(lapply(a, function(x) if (identical(x$status, "Mengerjakan")) x$nomor))
    vapply(seq_len(nrow(d)), function(i) {
      n <- d$nomor[i]
      if (n %in% sedang) return('<span class="lencana lencana-hijau">Mengerjakan</span>')
      if (is.null(h) || !n %in% h$nomor_peserta) return('<span class="lencana lencana-abu">Belum tes</span>')
      hh <- h[h$nomor_peserta == n, ]; hh <- hh[which.max(hh$waktu_selesai), ]
      rs <- if (n %in% r$nomor) max(r$waktu[r$nomor == n]) else ""
      if (rs > hh$waktu_selesai) return('<span class="lencana lencana-kuning">Boleh mengulang</span>')
      sprintf('<span class="lencana">Selesai · %s</span>', if (is.na(hh$skor_0_100)) "menunggu kalibrasi" else hh$skor_0_100)
    }, "")
  }
  output$adm_peserta <- DT::renderDT({
    req(aktif_admin()); invalidateLater(5000); d <- data_peserta()
    if (!nrow(d)) return(tabel(data.frame(Keterangan = "Belum ada peserta terdaftar. Klik Tambah Peserta atau Impor Excel."), 0))
    df <- data.frame(Nomor = d$nomor, Nama = d$nama, Kelompok = d$kelompok,
      `Kata Sandi` = sprintf('<code>%s</code>', htmltools::htmlEscape(d$sandi)), Status = status_peserta(d),
      Aksi = paste0(tombol_aksi("ps_ubah", d$nomor, "ubah", "Ubah"),
                    tombol_aksi("ps_reset", d$nomor, "segar", "Izinkan mengulang tes"),
                    tombol_aksi("ps_hapus", d$nomor, "hapus", "Hapus", "aksi-merah")),
      check.names = FALSE)
    df$Nama <- htmltools::htmlEscape(df$Nama); df$Kelompok <- htmltools::htmlEscape(df$Kelompok)
    tabel(df, 0, html = TRUE)
  })
  form_peserta <- function(x = NULL) {
    showModal(modalDialog(title = if (is.null(x)) "Tambah Peserta" else "Ubah Data Peserta", easyClose = TRUE,
      textInput("ps_nomor", "Nomor peserta", x$nomor %||% "", width = "100%"),
      textInput("ps_nama", "Nama lengkap", x$nama %||% "", width = "100%"),
      textInput("ps_kelompok", "Kelompok / kelas / ruang (opsional)", x$kelompok %||% "", width = "100%"),
      textInput("ps_sandi", "Kata sandi (kosongkan untuk dibuat otomatis)", x$sandi %||% "", width = "100%"),
      footer = tagList(modalButton("Batal"), actionButton("ps_simpan", "Simpan", class = "tombol tombol-utama tombol-sedang"))))
  }
  observeEvent(input$ps_tambah, { rv$edit_peserta <- NULL; form_peserta() })
  observeEvent(input$ps_ubah, {
    d <- baca_peserta(); i <- match(input$ps_ubah, d$nomor); req(!is.na(i))
    rv$edit_peserta <- d$nomor[i]; form_peserta(as.list(d[i, ]))
  })
  observeEvent(input$ps_simpan, {
    nomor <- trimws(input$ps_nomor); nama <- trimws(input$ps_nama)
    if (nomor == "" || nama == "") { showNotification("Nomor dan nama wajib diisi.", type = "error"); return() }
    d <- baca_peserta(); lama <- rv$edit_peserta
    if (nomor %in% d$nomor && !identical(nomor, lama)) { showNotification("Nomor peserta sudah dipakai.", type = "error"); return() }
    baru <- data.frame(nomor = nomor, nama = nama, kelompok = trimws(input$ps_kelompok), sandi = trimws(input$ps_sandi))
    if (is.null(lama)) d <- rbind(d, baru) else d[d$nomor == lama, ] <- baru
    simpan_peserta(d); rv$peserta <- rv$peserta + 1; removeModal(); pesan_ok("Data peserta tersimpan.")
  })
  observeEvent(input$ps_hapus, { rv$edit_peserta <- input$ps_hapus
    konfirmasi("Hapus peserta?", paste("Peserta", input$ps_hapus, "akan dihapus dari daftar. Hasil tes yang sudah tersimpan tidak ikut terhapus."), "ps_hapus_ya", "Ya, hapus") })
  observeEvent(input$ps_hapus_ya, {
    d <- baca_peserta(); simpan_peserta(d[d$nomor != rv$edit_peserta, , drop = FALSE])
    rv$peserta <- rv$peserta + 1; removeModal(); pesan_ok("Peserta dihapus.")
  })
  observeEvent(input$ps_reset, { rv$edit_peserta <- input$ps_reset
    konfirmasi("Izinkan mengulang tes?", paste("Peserta", input$ps_reset, "akan dapat masuk dan mengerjakan tes sekali lagi. Hasil sebelumnya tetap tersimpan."), "ps_reset_ya", "Ya, izinkan") })
  observeEvent(input$ps_reset_ya, { catat_reset(rv$edit_peserta); rv$peserta <- rv$peserta + 1; removeModal(); pesan_ok("Peserta diizinkan mengulang.") })
  observeEvent(input$ps_hapus_semua, konfirmasi("Hapus semua peserta?", "Seluruh daftar peserta akan dihapus (cadangan disimpan di data/cadangan). Hasil tes tidak ikut terhapus.", "ps_hapus_semua_ya", "Ya, hapus semua"))
  observeEvent(input$ps_hapus_semua_ya, { cadangkan(BERKAS_PESERTA); simpan_peserta(baca_peserta()[0, ]); rv$peserta <- rv$peserta + 1; removeModal() })
  observeEvent(input$ps_impor, showModal(modalDialog(title = "Impor Daftar Peserta", easyClose = TRUE,
    p("Unggah berkas Excel (.xlsx) atau CSV dengan kolom ", tags$code("nomor"), ", ", tags$code("nama"),
      ", dan opsional ", tags$code("kelompok"), ", ", tags$code("sandi"), ". Unduh Templat Excel bila perlu contoh."),
    fileInput("ps_berkas", NULL, accept = c(".xlsx", ".xls", ".csv"), buttonLabel = "Pilih berkas...", placeholder = "belum ada berkas", width = "100%"),
    radioButtons("ps_cara", "Cara impor", c("Tambahkan ke daftar yang ada (nomor sama diperbarui)" = "tambah", "Ganti seluruh daftar" = "ganti")),
    footer = tagList(modalButton("Batal"), actionButton("ps_impor_ya", "Impor", class = "tombol tombol-utama tombol-sedang")))))
  observeEvent(input$ps_impor_ya, {
    req(input$ps_berkas)
    baru <- tryCatch(impor_peserta(input$ps_berkas$datapath), error = function(e) { pesan_galat(conditionMessage(e)); NULL })
    req(baru)
    d <- if (input$ps_cara == "ganti") { cadangkan(BERKAS_PESERTA); baru } else rbind(baca_peserta()[!baca_peserta()$nomor %in% baru$nomor, ], baru)
    simpan_peserta(d); rv$peserta <- rv$peserta + 1; removeModal(); pesan_ok(sprintf("%d peserta diimpor.", nrow(baru)))
  })
  output$ps_templat <- downloadHandler(filename = "templat_peserta.xlsx", content = function(f)
    writexl::write_xlsx(data.frame(nomor = c("2026-0001", "2026-0002"), nama = c("Ahmad Fauzi", "Siti Nurhaliza"),
                                   kelompok = c("IX-A", "IX-A"), sandi = c("", "")), f))
  output$ps_kartu <- downloadHandler(filename = function() paste0("kartu_peserta_", format(Sys.Date()), ".html"),
    content = function(f) writeLines(kartu_peserta_html(baca_peserta(), cfgr()), f, useBytes = TRUE))

  # ================= Bank soal =================
  output$adm_bank_ringkas <- renderUI({
    b <- bankr(); cf <- cfgr(); dm <- ifelse(b$domain == "", "Tanpa domain", b$domain); tb <- table(dm)
    par_ok <- punya_parameter(b)
    div(
      div(class = "info-kotak", tags$strong(if (cf$tes$mode == "CBT") "Mode CBT: instrumen tetap" else "Mode CAT: bank soal adaptif"),
        p(style = "margin:4px 0 0", if (cf$tes$mode == "CBT") paste0("Berkas: ubah-di-sini/instrumen_cbt.xlsx. ",
            if (par_ok) "Semua butir memiliki parameter IRT, sehingga theta setiap peserta langsung dihitung dengan mirt::fscores()."
            else "Butir belum dikalibrasi. Setelah peserta mengerjakan instrumen, jalankan Kalibrasi IRT (mirt) di menu Analisis Butir; parameter a, b, c terisi otomatis dan seluruh peserta diskor ulang dengan mirt::fscores().")
          else "Berkas: ubah-di-sini/bank_soal.xlsx. Setiap butir wajib memiliki parameter a dan b.")),
      div(class = "baris-kartu",
        kartu_angka("Jumlah butir", nrow(b), paste("di", nama_soal(cf))),
        lapply(names(tb), function(d) kartu_angka(d, tb[[d]],
          if (par_ok) sprintf("b rata-rata %.2f", mean(b$b[dm == d])) else "butir"))))
  })
  output$adm_bank <- DT::renderDT({
    req(aktif_admin()); b <- bankr()
    potong <- function(x, n = 90) ifelse(nchar(x) > n, paste0(substr(x, 1, n), "…"), x)
    df <- data.frame(ID = htmltools::htmlEscape(b$id), Domain = htmltools::htmlEscape(b$domain),
      `Teks Soal` = ifelse(b$teks == "" | adalah_gambar(b$teks), "<em class=\"teks-redup\">(soal berupa gambar)</em>",
                           htmltools::htmlEscape(potong(gsub("\n", " ", b$teks)))), Kunci = b$kunci,
      a = round(b$a, 3), b = round(b$b, 3), c = round(b$c, 3),
      Gambar = ifelse(b$gambar != "", "✓", ""),
      Aksi = paste0(tombol_aksi("bk_lihat", b$id, "lihat", "Pratinjau"), tombol_aksi("bk_ubah", b$id, "ubah", "Ubah"),
                    tombol_aksi("bk_hapus", b$id, "hapus", "Hapus", "aksi-merah")),
      check.names = FALSE)
    if (!any(!is.na(b$a))) df$a <- df$b <- df$c <- NULL   # instrumen CBT tanpa parameter IRT
    tabel(df, 0, html = TRUE)
  })
  # menyimpan bank baru: diperiksa, dicadangkan, ditulis, lalu langsung dipakai
  terapkan_bank <- function(baru) {
    galat <- periksa_bank(baru, cfgr())
    if (length(galat)) { pesan_galat(paste(c("Perbaiki hal berikut:", paste("-", head(galat, 20))), collapse = "\n")); return(FALSE) }
    ok <- tryCatch({ K$terapkan(K$cfg, baru); TRUE }, error = function(e) { pesan_galat(conditionMessage(e)); FALSE })
    if (ok) simpan_bank(baru, berkas_soal(cfgr()))
    ok
  }
  form_bank <- function(x = NULL) {
    dom <- sort(unique(bankr()$domain)); dom <- dom[dom != ""]
    tanpa_par <- identical(cfgr()$tes$mode, "CBT") && !punya_parameter(bankr())
    awal_par <- function(v, bawaan) if (is.null(v)) { if (tanpa_par) NA else bawaan } else v
    showModal(modalDialog(title = if (is.null(x)) "Tambah Soal" else paste("Ubah Soal", x$id), size = "l", easyClose = FALSE,
      div(class = "grid-form",
        textInput("bk_id", "ID butir", x$id %||% usul_id(bankr()$id), width = "100%"),
        selectizeInput("bk_domain", "Domain", choices = dom, selected = x$domain %||% dom[1], width = "100%",
                       options = list(create = TRUE, placeholder = "pilih atau ketik domain baru"))),
      textAreaInput("bk_teks", "Teks soal (boleh kosong bila soal berupa gambar)", x$teks %||% "", width = "100%", rows = 4),
      p(class = "teks-redup kecil tanpa-rumus", style = "margin-top:-6px",
        "Rumus: tulis di antara \\( dan \\), misalnya \\(\\frac{3}{4}\\) atau \\(x^2 + 1\\). ",
        "Gambar sebagai pilihan jawaban: unggah di bawah, lalu ketik nama berkasnya (misalnya pilihan_a.png) di kolom pilihan."),
      div(class = "grid-form",
        div(fileInput("bk_gambar_baru", "Gambar (opsional)", accept = c(".png", ".jpg", ".jpeg", ".gif", ".svg"),
                      buttonLabel = "Pilih gambar...", placeholder = if (nzchar(x$gambar %||% "")) x$gambar else "tanpa gambar", width = "100%"),
            if (nzchar(x$gambar %||% "")) checkboxInput("bk_gambar_hapus", "Hapus gambar yang ada", FALSE)),
        if (nzchar(x$gambar %||% "")) tags$img(src = paste0("gambar/", x$gambar), class = "pratinjau-kecil") else div()),
      div(class = "bilah-alat",
        actionButton("bk_jadi_bs", "Jadikan soal Benar/Salah", class = "tombol tombol-garis tombol-sedang"),
        div(style = "flex:1;min-width:240px", fileInput("bk_gambar_opsi", NULL, multiple = TRUE, accept = c(".png", ".jpg", ".jpeg", ".gif", ".svg"),
            buttonLabel = "Unggah gambar pilihan...", placeholder = "boleh beberapa berkas sekaligus", width = "100%"))),
      div(class = "grid-form",
        lapply(c("a", "b", "c", "d", "e"), function(h) textInput(paste0("bk_opsi_", h),
               paste0("Pilihan ", toupper(h), if (h %in% c("a", "b")) " (wajib)" else " (opsional)"),
               x[[paste0("opsi_", h)]] %||% "", width = "100%"))),
      div(class = "grid-param",
        radioButtons("bk_kunci", "Kunci jawaban", LETTERS[1:5], x$kunci %||% "A", inline = TRUE),
        numericInput("bk_a", "a (daya beda)", awal_par(x$a, 1), step = 0.05, width = "100%"),
        numericInput("bk_b", "b (kesukaran)", awal_par(x$b, 0), step = 0.05, width = "100%"),
        numericInput("bk_c", "c (tebakan semu)", awal_par(x$c, 0), min = 0, max = 0.99, step = 0.01, width = "100%")),
      p(class = "teks-redup kecil", if (identical(cfgr()$tes$mode, "CBT"))
        "Instrumen CBT: kosongkan a, b, c bila butir belum dikalibrasi (skor memakai jumlah benar). Bila diisi, isi untuk semua butir."
        else "Parameter a, b, c diisi dari hasil kalibrasi (misalnya mirt). Isi c = 0 untuk model 1PL/2PL."),
      footer = tagList(modalButton("Batal"), actionButton("bk_simpan", "Simpan Soal", class = "tombol tombol-utama tombol-sedang"))))
  }
  usul_id <- function(ids) {
    awal <- sub("[0-9]+$", "", ids[1] %||% "BTR"); angka <- suppressWarnings(as.integer(sub("^\\D*", "", ids)))
    sprintf("%s%03d", if (nzchar(awal)) awal else "BTR", max(c(0, angka), na.rm = TRUE) + 1)
  }
  observeEvent(input$bk_tambah, { rv$edit_bank <- NULL; form_bank() })
  observeEvent(input$bk_jadi_bs, {
    updateTextInput(session, "bk_opsi_a", value = "Benar"); updateTextInput(session, "bk_opsi_b", value = "Salah")
    for (h in c("c", "d", "e")) updateTextInput(session, paste0("bk_opsi_", h), value = "")
    showNotification("Pilihan diisi Benar/Salah. Pilih kuncinya A (Benar) atau B (Salah). Soal dua pilihan tidak diacak.", type = "message")
  })
  observeEvent(input$bk_gambar_opsi, {
    f <- input$bk_gambar_opsi
    nama <- gsub("[^A-Za-z0-9._-]+", "_", f$name)
    file.copy(f$datapath, file.path("ubah-di-sini/gambar", nama), overwrite = TRUE)
    showNotification(HTML(paste0("Gambar tersimpan. Ketik nama berikut di kolom pilihan: <b>", paste(nama, collapse = "</b>, <b>"), "</b>")),
                     type = "message", duration = 12)
  })
  observeEvent(input$bk_ubah, { b <- bankr(); i <- match(input$bk_ubah, b$id); req(!is.na(i)); rv$edit_bank <- b$id[i]; form_bank(as.list(b[i, ])) })
  observeEvent(input$bk_simpan, {
    b <- bankr(); lama <- rv$edit_bank
    gambar <- if (!is.null(lama)) b$gambar[b$id == lama] else ""
    if (isTRUE(input$bk_gambar_hapus)) gambar <- ""
    if (!is.null(input$bk_gambar_baru)) {
      nama <- gsub("[^A-Za-z0-9._-]+", "_", input$bk_gambar_baru$name)
      file.copy(input$bk_gambar_baru$datapath, file.path("ubah-di-sini/gambar", nama), overwrite = TRUE)
      gambar <- nama
    }
    baru <- data.frame(id = trimws(input$bk_id), domain = trimws(input$bk_domain %||% ""), teks = trimws(input$bk_teks),
      gambar = gambar, opsi_a = trimws(input$bk_opsi_a), opsi_b = trimws(input$bk_opsi_b), opsi_c = trimws(input$bk_opsi_c),
      opsi_d = trimws(input$bk_opsi_d), opsi_e = trimws(input$bk_opsi_e), kunci = input$bk_kunci,
      a = input$bk_a %||% NA, b = input$bk_b %||% NA, c = input$bk_c %||% NA, stringsAsFactors = FALSE)
    if (is.na(baru$c) && !is.na(baru$a)) baru$c <- 0
    if (is.na(baru$a)) baru$c <- NA
    if (is.null(lama)) b <- rbind(b, baru) else b[b$id == lama, ] <- baru
    if (terapkan_bank(b)) { removeModal(); pesan_ok(paste("Soal", baru$id, "tersimpan dan langsung dipakai untuk peserta berikutnya.")) }
  })
  observeEvent(input$bk_hapus, { rv$edit_bank <- input$bk_hapus
    konfirmasi("Hapus soal?", paste0("Soal ", input$bk_hapus, " akan dihapus dari ", nama_soal(cfgr()), ". Cadangan berkas lama disimpan di data/cadangan."), "bk_hapus_ya", "Ya, hapus") })
  observeEvent(input$bk_hapus_ya, {
    b <- bankr(); if (terapkan_bank(b[b$id != rv$edit_bank, , drop = FALSE])) { removeModal(); pesan_ok("Soal dihapus.") }
  })
  observeEvent(input$bk_lihat, {
    b <- bankr(); i <- match(input$bk_lihat, b$id); req(!is.na(i)); x <- b[i, ]; rv$lihat <- x
    showModal(modalDialog(title = paste("Pratinjau", x$id, "·", x$domain), size = "l", easyClose = TRUE,
      div(class = "pratinjau-soal", soal_ui(x, 1:5, x$kunci, "Pratinjau (kunci disorot)")),
      if (is.na(x$a) || is.na(x$b)) p(class = "teks-redup", style = "margin-top:10px",
        sprintf("Kunci: %s. Butir ini belum memiliki parameter IRT; kesukaran dan daya beda klasiknya tersedia di menu Analisis Butir setelah tes dilaksanakan.", x$kunci))
      else div(class = "grid-2 rapat",
        plotOutput("bk_kurva", height = "220px"),
        tags$table(class = "tabel-data",
          tags$tr(tags$th("Kunci"), tags$td(x$kunci)), tags$tr(tags$th("a (daya beda)"), tags$td(x$a)),
          tags$tr(tags$th("b (kesukaran)"), tags$td(x$b)), tags$tr(tags$th("c (tebakan semu)"), tags$td(x$c)))),
      footer = modalButton("Tutup")))
  })
  output$bk_kurva <- renderPlot({
    x <- rv$lihat; req(x, !is.na(x$a), !is.na(x$b)); D <- cfgr()$irt$konstanta_D %||% 1
    th <- seq(-4, 4, length.out = 200)
    op <- par(mar = c(4, 4, 2, 4), family = "sans"); on.exit(par(op))
    plot(th, irt_p(th, x$a, x$b, x$c, D), type = "l", lwd = 2.5, col = "#1F3B73", ylim = c(0, 1), las = 1, bty = "l",
         xlab = "Kemampuan (theta)", ylab = "Peluang benar", main = "Kurva karakteristik & informasi butir", cex.main = .95)
    inf <- irt_info(th, x$a, x$b, x$c, D); par(new = TRUE)
    plot(th, inf, type = "l", lwd = 2, lty = 2, col = "#F2A900", axes = FALSE, xlab = "", ylab = "")
    axis(4, las = 1, col.axis = "#8A6100"); mtext("Informasi", 4, line = 2.6, cex = .85, col = "#8A6100")
  }, res = 96)
  observeEvent(input$bk_impor, showModal(modalDialog(title = paste("Impor", tools::toTitleCase(nama_soal(cfgr())), "dari Excel"), easyClose = TRUE,
    p("Gunakan format kolom yang sama dengan berkas contoh (lembar pertama berkas). Untuk instrumen CBT, kolom a, b, c boleh kosong. Gambar soal diunggah lewat formulir Ubah Soal atau disalin ke folder ubah-di-sini/gambar."),
    fileInput("bk_berkas", NULL, accept = c(".xlsx", ".xls", ".csv"), buttonLabel = "Pilih berkas...", placeholder = "belum ada berkas", width = "100%"),
    radioButtons("bk_cara", "Cara impor", c("Tambahkan butir (ID sama diperbarui)" = "tambah", "Ganti seluruh isi berkas" = "ganti")),
    footer = tagList(modalButton("Batal"), actionButton("bk_impor_ya", "Impor", class = "tombol tombol-utama tombol-sedang")))))
  observeEvent(input$bk_impor_ya, {
    req(input$bk_berkas); f <- input$bk_berkas$datapath
    baru <- tryCatch(rapikan_bank(if (grepl("\\.csv$", input$bk_berkas$name, ignore.case = TRUE))
                       utils::read.csv(f, stringsAsFactors = FALSE) else as.data.frame(readxl::read_excel(f, sheet = 1))),
                     error = function(e) { pesan_galat(conditionMessage(e)); NULL })
    req(baru)
    b <- if (input$bk_cara == "ganti") baru else rbind(bankr()[!bankr()$id %in% baru$id, ], baru)
    if (terapkan_bank(b)) { removeModal(); pesan_ok(sprintf("%d butir diimpor. %s sekarang berisi %d butir.", nrow(baru), tools::toTitleCase(nama_soal(cfgr())), nrow(b))) }
  })
  output$bk_unduh <- downloadHandler(filename = function() paste0(if (identical(cfgr()$tes$mode, "CBT")) "instrumen_cbt_" else "bank_soal_", format(Sys.Date()), ".xlsx"),
    content = function(f) writexl::write_xlsx(list(bank_soal = bankr()[, KOLOM_BANK]), f))

  # ================= Pengaturan =================
  output$adm_pengaturan <- renderUI({
    cf <- cfgr(); dom <- sort(unique(bankr()$domain)); kk <- cf$cat$keseimbangan_konten
    pil <- function(id, label, nilai) checkboxInput(id, label, isTRUE(nilai))
    tagList(
      div(class = "grid-2",
        div(class = "kartu", h3(class = "judul-kartu", "Identitas"),
          textInput("pg_lembaga", "Nama lembaga", cf$lembaga$nama, width = "100%"),
          textInput("pg_judul", "Judul / mata uji", cf$tes$judul, width = "100%"),
          div(class = "grid-form",
            fileInput("pg_logo", "Logo lembaga (PNG/JPG)", accept = c(".png", ".jpg", ".jpeg"), buttonLabel = "Ganti logo...",
                      placeholder = cf$lembaga$logo %||% "", width = "100%"),
            logo_tag(cf, "pratinjau-logo"))),
        div(class = "kartu", h3(class = "judul-kartu", "Pelaksanaan"),
          div(class = "grid-form",
            radioButtons("pg_mode", "Mode tes", c("CAT (adaptif)" = "CAT", "CBT (soal tetap)" = "CBT"), cf$tes$mode, inline = TRUE),
            numericInput("pg_durasi", "Durasi (menit)", cf$tes$durasi_menit, min = 1, width = "100%")),
          pil("pg_pakai_token", "Wajibkan token (dikelola di menu Token Ujian)", cf$tes$pakai_token),
          pil("pg_terdaftar", "Hanya peserta terdaftar (masuk dengan nomor dan kata sandi)", cf$tes$peserta_terdaftar),
          pil("pg_satu_kali", "Setiap peserta hanya boleh mengerjakan satu kali", cf$tes$satu_kali),
          pil("pg_acak_opsi", "Acak urutan pilihan jawaban", cf$tes$acak_opsi),
          pil("pg_tampil_skor", "Tampilkan skor kepada peserta di akhir tes", cf$skor$tampilkan_ke_peserta),
          textInput("pg_alamat_keluar", "Alamat tombol Keluar di halaman akhir (kosongkan bila tidak perlu)", cf$tes$alamat_keluar %||% "",
                    placeholder = "https://www.iain-bone.ac.id", width = "100%"))),
      div(class = "kartu", h3(class = "judul-kartu", "Petunjuk pengerjaan"),
        textAreaInput("pg_petunjuk", "Satu petunjuk per baris", paste(unlist(cf$tes$petunjuk), collapse = "\n"), width = "100%", rows = 5)),
      div(class = "grid-2",
        div(class = "kartu", h3(class = "judul-kartu", "Aturan CAT"),
          div(class = "grid-form",
            numericInput("pg_theta_awal", "Theta awal", cf$cat$theta_awal %||% 0, step = 0.1, width = "100%"),
            numericInput("pg_se_maks", "Berhenti bila SE ≤", cf$cat$se_maks, step = 0.01, min = 0.05, width = "100%"),
            numericInput("pg_butir_min", "Jumlah soal minimum", cf$cat$butir_min, min = 1, width = "100%"),
            numericInput("pg_butir_maks", "Jumlah soal maksimum", cf$cat$butir_maks, min = 1, width = "100%"),
            numericInput("pg_kontrol", "Kontrol paparan (randomesque)", cf$cat$kontrol_paparan %||% 1, min = 1, width = "100%"),
            numericInput("pg_batas", "Batas paparan (0-1)", cf$cat$batas_paparan %||% 1, min = 0.05, max = 1, step = 0.05, width = "100%"),
            numericInput("pg_batas_lulus", "Batas lulus (theta; kosongkan bila tidak dipakai)", batas_lulus(cf$cat), step = 0.1, width = "100%"),
            selectInput("pg_keyakinan", "Keyakinan klasifikasi", c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"),
                        as.character(cf$cat$keyakinan_klasifikasi %||% 0.95), width = "100%")),
          pil("pg_kk_pakai", "Gunakan keseimbangan konten (proporsi per domain, jumlah = 1)", !is.null(kk)),
          div(class = "grid-form",
            lapply(seq_along(dom), function(j) numericInput(paste0("pg_kk_", j), dom[j],
                   if (!is.null(kk[[dom[j]]])) kk[[dom[j]]] else round(1 / length(dom), 2), min = 0, max = 1, step = 0.05, width = "100%")))),
        div(class = "kartu", h3(class = "judul-kartu", "CBT, estimasi, dan skor"),
          div(class = "grid-form",
            numericInput("pg_cbt_jumlah", "CBT: jumlah soal dari instrumen (0 = semua)", cf$cbt$jumlah_soal %||% 0, min = 0, width = "100%"),
            div(style = "padding-top:24px", pil("pg_cbt_acak", "CBT: acak urutan soal", cf$cbt$acak_soal)),
            selectInput("pg_metode", "Metode estimasi (mirt::fscores)", c("EAP", "MAP", "ML", "WLE"), cf$irt$metode_estimasi %||% "EAP", width = "100%"),
            selectInput("pg_metode_akhir", "Metode estimasi skor akhir", c("Sama dengan selama tes" = "sama", "EAP", "MAP", "ML", "WLE"),
                        cf$irt$metode_akhir %||% "sama", width = "100%"),
            selectInput("pg_D", "Konstanta D", c("1 (logistik)" = "1", "1.702 (skala normal)" = "1.702"), as.character(cf$irt$konstanta_D %||% 1), width = "100%"),
            selectInput("pg_skor", "Skala skor laporan", c("0-100" = "0-100", "Skor T (50, 10)" = "T", "Linear (rerata, SD)" = "linear"), cf$skor$jenis %||% "0-100", width = "100%"),
            div(),
            numericInput("pg_rerata", "Linear: rerata", cf$skor$rerata %||% 500, width = "100%"),
            numericInput("pg_sd", "Linear: SD", cf$skor$sd %||% 100, width = "100%")),
          h3(class = "judul-kartu", style = "margin-top:16px", "Keamanan"),
          passwordInput("pg_sandi", "Kata sandi administrator baru (kosongkan bila tidak diganti)", width = "100%"))),
      div(class = "bilah-simpan",
        span(class = "teks-redup kecil", "Perubahan disimpan ke ubah-di-sini/pengaturan.yml (komentar penjelas tetap utuh) dan berlaku untuk peserta yang masuk berikutnya."),
        actionButton("pg_simpan", "Simpan Pengaturan", class = "tombol tombol-utama")),
      div(class = "kartu kartu-bahaya", h3(class = "judul-kartu", "Data hasil"),
        p(class = "teks-redup", "Setelah uji coba, Anda dapat mengarsipkan seluruh hasil tes agar tes sungguhan dimulai dari data kosong. Berkas lama dipindahkan ke data/cadangan, tidak dihapus."),
        actionButton("pg_arsip", HTML(paste(ikon_teks("hapus"), "Arsipkan & Kosongkan Hasil Tes")), class = "tombol tombol-bahaya tombol-sedang")))
  })
  observeEvent(input$pg_simpan, {
    f <- "ubah-di-sini/pengaturan.yml"; baris <- readLines(f, encoding = "UTF-8", warn = FALSE)
    dom <- sort(unique(bankr()$domain))
    g <- function(b, k, v) baris <<- yaml_ganti(baris, b, k, v)
    if (!is.null(input$pg_logo)) {
      nama <- paste0("logo.", tolower(tools::file_ext(input$pg_logo$name)))
      file.copy(input$pg_logo$datapath, file.path("ubah-di-sini/gambar", nama), overwrite = TRUE); g("lembaga", "logo", nama)
    }
    g("lembaga", "nama", trimws(input$pg_lembaga)); g("tes", "judul", trimws(input$pg_judul))
    g("tes", "mode", input$pg_mode); g("tes", "durasi_menit", input$pg_durasi)
    g("tes", "pakai_token", isTRUE(input$pg_pakai_token)); g("tes", "peserta_terdaftar", isTRUE(input$pg_terdaftar))
    g("tes", "satu_kali", isTRUE(input$pg_satu_kali)); g("tes", "acak_opsi", isTRUE(input$pg_acak_opsi))
    g("tes", "alamat_keluar", trimws(input$pg_alamat_keluar %||% ""))
    pet <- trimws(strsplit(input$pg_petunjuk %||% "", "\n")[[1]]); pet <- pet[pet != ""]
    baris <- yaml_ganti_blok(baris, "tes", "petunjuk", paste0("    - ", vapply(pet, format_yaml, "")))
    if (nzchar(input$pg_sandi %||% "")) g("admin", "kata_sandi", input$pg_sandi)
    g("cbt", "acak_soal", isTRUE(input$pg_cbt_acak)); g("cbt", "jumlah_soal", input$pg_cbt_jumlah)
    g("cat", "theta_awal", input$pg_theta_awal); g("cat", "butir_min", input$pg_butir_min); g("cat", "butir_maks", input$pg_butir_maks)
    g("cat", "se_maks", input$pg_se_maks); g("cat", "kontrol_paparan", input$pg_kontrol); g("cat", "batas_paparan", input$pg_batas)
    g("cat", "batas_lulus", if (is.numeric(input$pg_batas_lulus) && is.finite(input$pg_batas_lulus)) input$pg_batas_lulus else NA)
    g("cat", "keyakinan_klasifikasi", as.numeric(input$pg_keyakinan %||% 0.95))
    kk <- if (isTRUE(input$pg_kk_pakai)) vapply(seq_along(dom), function(j) input[[paste0("pg_kk_", j)]] %||% 0, 0) else numeric(0)
    kk_baris <- if (length(kk)) paste0("    ", ifelse(grepl("^[A-Za-z0-9_]+$", dom), dom, paste0("\"", dom, "\"")), ": ", kk)[kk > 0] else character(0)
    baris <- yaml_ganti_blok(baris, "cat", "keseimbangan_konten", kk_baris)
    g("irt", "metode_estimasi", input$pg_metode); g("irt", "metode_akhir", input$pg_metode_akhir %||% "sama"); g("irt", "konstanta_D", as.numeric(input$pg_D))
    g("skor", "jenis", input$pg_skor); g("skor", "rerata", input$pg_rerata); g("skor", "sd", input$pg_sd)
    g("skor", "tampilkan_ke_peserta", isTRUE(input$pg_tampil_skor))

    # simpan sementara, periksa, baru diterapkan; bila gagal berkas lama dikembalikan
    cadangan <- cadangkan(f)
    writeLines(baris, f, useBytes = TRUE)
    hasil <- tryCatch({
      cf <- muat_pengaturan(f)
      bank_baru <- if (!identical(cf$tes$mode, K$cfg$tes$mode)) muat_soal(cf) else K$bank
      galat <- periksa_bank(bank_baru, cf)
      if (length(galat)) stop(paste(galat, collapse = "\n"))
      K$terapkan(cf, bank_baru); NULL
    }, error = function(e) conditionMessage(e))
    if (!is.null(hasil)) { file.copy(cadangan, f, overwrite = TRUE); pesan_galat(hasil) }
    else pesan_ok("Pengaturan tersimpan dan sudah berlaku.")
  })
  observeEvent(input$pg_arsip, konfirmasi("Arsipkan hasil tes?", "Semua hasil tes, respons, dan catatan paparan butir dipindahkan ke data/cadangan. Panel hasil akan kosong kembali.", "pg_arsip_ya", "Ya, arsipkan"))
  observeEvent(input$pg_arsip_ya, {
    for (f in c(BERKAS_HASIL, BERKAS_RINCI, "hasil/paparan_butir.csv")) if (file.exists(f)) { cadangkan(f); file.remove(f) }
    K$terapkan(); removeModal(); pesan_ok("Hasil tes telah diarsipkan.")
  })

  # ================= Hasil =================
  output$adm_rekap  <- DT::renderDT({ req(aktif_admin()); tabel(rekap()) })
  output$adm_mentah <- DT::renderDT({ req(aktif_admin()); tabel(matriks("jawaban")) })
  output$adm_01 <- DT::renderDT({
    req(aktif_admin()); m <- matriks("benar"); h <- data_hasil()$hasil
    if (!is.null(m)) { m[["Total Skor"]] <- h$total_skor; m[["Theta"]] <- round(h$theta, 3); m[["Skor 0-100"]] <- h$skor_0_100 }
    tabel(m)
  })
  output$adm_pilih_sesi <- renderUI({
    req(aktif_admin()); h <- data_hasil()$hasil
    if (is.null(h)) return(p(class = "teks-redup", "Belum ada data."))
    h <- h[order(h$waktu_selesai, decreasing = TRUE), ]
    selectInput("adm_sesi", "Pilih peserta", choices = stats::setNames(h$id_sesi, label_peserta(h)),
                selected = isolate(input$adm_sesi), width = "100%")
  })
  sesi_terpilih <- reactive({
    d <- data_hasil(); req(d$hasil, d$rinci, input$adm_sesi)
    list(h = d$hasil[d$hasil$id_sesi == input$adm_sesi, ][1, ], r = d$rinci[d$rinci$id_sesi == input$adm_sesi, ])
  })
  output$adm_detail_info <- renderUI({
    x <- sesi_terpilih()$h
    div(class = "baris-kartu kecil-kartu",
      lapply(list(c("Total Skor", sprintf("%d / %d", x$total_skor, x$jumlah_soal)),
                  c("Theta (SE)", if (is.na(x$theta)) "–" else sprintf("%.3f (%.3f)", x$theta, x$se)), c("Skor 0-100", if (is.na(x$skor_0_100)) "menunggu kalibrasi IRT" else x$skor_0_100),
                  c("Durasi", durasi_teks(x$durasi_detik)), c("Keterangan", x$alasan_selesai)),
             function(k) div(class = "kartu-angka", div(class = "ka-judul", k[1]), div(class = "ka-nilai kecil", k[2]))))
  })
  output$adm_plot_theta <- renderPlot({
    r <- sesi_terpilih()$r; req(nrow(r))
    op <- par(mar = c(4.2, 4.2, 2.2, 1), family = "sans"); on.exit(par(op))
    if (all(is.na(r$theta_setelah))) {
      plot(r$urutan, cumsum(r$benar), type = "s", lwd = 2, col = "#1F3B73", xlab = "Urutan soal",
           ylab = "Skor kumulatif", main = "Perkembangan skor (CBT)", las = 1, bty = "l")
      return(invisible())
    }
    th <- r$theta_setelah; se <- r$se_setelah; x <- r$urutan
    yl <- range(c(th - 2 * se, th + 2 * se), na.rm = TRUE)
    plot(x, th, type = "n", ylim = yl, xlab = "Urutan soal", ylab = "Theta", las = 1, bty = "l",
         main = "Perkembangan estimasi kemampuan (theta ± 2 SE)")
    polygon(c(x, rev(x)), c(th - 2 * se, rev(th + 2 * se)), col = "#EAF0FA", border = NA)
    abline(h = 0, col = "#D9DFEA", lty = 2)
    lines(x, th, lwd = 2, col = "#1F3B73")
    points(x, th, pch = 21, cex = 1.4, bg = ifelse(r$benar == 1, "#1E9E6A", "#C8382E"), col = "white")
    legend("topleft", c("Benar", "Salah"), pt.bg = c("#1E9E6A", "#C8382E"), pch = 21, col = "white",
           pt.cex = 1.4, bty = "n", horiz = TRUE)
  }, res = 96)
  output$adm_detail <- DT::renderDT({
    r <- sesi_terpilih()$r
    df <- data.frame(Urutan = r$urutan, `ID Butir` = r$id_butir, Domain = r$domain,
      `Respons Mentah` = ifelse(r$jawaban == "" | is.na(r$jawaban), "–", r$jawaban),
      Kunci = r$kunci, `Skor (0/1)` = r$benar,
      `Theta Setelah` = round(r$theta_setelah, 3), `SE Setelah` = round(r$se_setelah, 3),
      `Waktu (detik)` = r$waktu_detik, check.names = FALSE)
    if (all(is.na(df$`Theta Setelah`))) df$`Theta Setelah` <- df$`SE Setelah` <- NULL
    tabel(df) |> DT::formatStyle("Skor (0/1)", color = DT::styleEqual(c(0, 1), c("#C8382E", "#1E9E6A")), fontWeight = "700")
  })
  # Data hasil pada mode tes yang sedang aktif (CBT dan CAT tidak dicampur)
  rinci_mode <- reactive({
    d <- data_hasil(); if (is.null(d$rinci) || is.null(d$hasil)) return(NULL)
    sesi <- d$hasil$id_sesi[d$hasil$mode == cfgr()$tes$mode]
    r <- d$rinci[d$rinci$id_sesi %in% sesi, ]; if (!nrow(r)) NULL else r
  })
  # Analisis klasik (CBT): matriks peserta x butir berisi 0/1
  klasik <- reactive({
    r <- rinci_mode(); if (is.null(r) || cfgr()$tes$mode != "CBT") return(NULL)
    analisis_klasik(r)
  })
  # ---- Analisis instrumen CBT bertahap (inti/kalibrasi.R) ----
  # Urutan mengikuti alur pengembangan instrumen: validitas isi (di luar aplikasi),
  # uji coba, analisis awal + reliabilitas + fairness, asumsi IRT, pemilihan model,
  # estimasi parameter, lalu pemakaian pada CBT/CAT.
  kalib <- reactiveVal(baca_kalibrasi())
  asumsi <- reactiveVal(baca_asumsi())
  difr <- reactiveVal(baca_dif())
  n_sesi_mode <- reactive({ r <- rinci_mode(); if (is.null(r)) 0L else length(unique(r$id_sesi)) })
  matriks_cbt <- reactive({ r <- rinci_mode(); if (is.null(r)) NULL else matriks_01(r, bankr()$id) })
  angka <- function(x) suppressWarnings(as.numeric(x %||% NA))[1]
  kepala_tahap <- function(no, judul, ket, lencana = NULL)
    div(class = "kalibrasi-kepala",
      div(class = "tahap-judul", span(class = "tahap-no", no), div(h3(judul), p(class = "teks-redup kecil", ket))),
      lencana)

  # Diagram alur pengembangan instrumen (status tiap langkah diperbarui otomatis)
  output$adm_alur_cbt <- renderUI({
    req(aktif_admin()); if (!identical(cfgr()$tes$mode, "CBT")) return(NULL)
    n <- n_sesi_mode(); kl <- klasik(); dif <- difr(); a <- asumsi(); k <- kalib()
    rek <- a$info$model_rekomendasi %||% NA
    ada_par <- !is.null(k) && punya_parameter(bankr())
    langkah <- list(
      list("validitas", "Validitas isi", "telaah ahli, V Aiken", "luar"),
      list("ujicoba", "Uji coba", if (n > 0) sprintf("%d peserta", n) else "belum ada peserta", n > 0),
      list("analisis", "Analisis awal", if (!is.null(kl) && !is.na(kl$tes$kr20)) sprintf("KR-20 %.2f", kl$tes$kr20) else "kesukaran, daya beda, reliabilitas", !is.null(kl)),
      list("fairness", "Keadilan butir", if (!is.null(dif)) sprintf("DIF: %d butir C", sum(dif$kategori == "C (besar)")) else "DIF Mantel-Haenszel", !is.null(dif)),
      list("asumsi", "Asumsi IRT", if (!is.null(a)) "dimensi dan Q3 diperiksa" else "dimensi, independensi lokal", !is.null(a)),
      list("model", "Pilih model", if (!is.na(rek)) paste("disarankan", MODEL_KALIBRASI[[rek]]) else "1PL, 2PL, 3PL", !is.na(rek)),
      list("estimasi", "Estimasi parameter", if (!is.null(k)) paste("model", k$info$label_model) else "kalibrasi mirt", !is.null(k)),
      list("pakai", "CBT dan CAT", if (ada_par) "skor theta aktif" else "skor dan bank soal", ada_par))
    selesai <- vapply(langkah, function(x) isTRUE(x[[4]]), logical(1))
    luar <- vapply(langkah, function(x) identical(x[[4]], "luar"), logical(1))
    kini <- which(!selesai & !luar)[1]
    kartu <- lapply(seq_along(langkah), function(j) {
      x <- langkah[[j]]
      st <- if (luar[j]) "luar" else if (selesai[j]) "selesai" else if (isTRUE(j == kini)) "kini" else "belum"
      lencana <- switch(st, selesai = ikon_teks("cek", 12), kini = "", luar = "", belum = "")
      div(class = paste("langkah", paste0("langkah-", st)),
        div(class = "langkah-lingkar", HTML(ikon_alur(x[[1]])), if (nzchar(lencana)) span(class = "langkah-cek", HTML(lencana))),
        div(class = "langkah-no", j),
        div(class = "langkah-judul", x[[2]]),
        div(class = "langkah-ket", x[[3]]))
    })
    div(class = "alur-langkah-wadah",
      div(class = "alur-fase",
        span(class = "fase fase-1", "Sebelum aplikasi"), span(class = "fase fase-2", "Langkah 1"),
        span(class = "fase fase-3", "Langkah 2"), span(class = "fase fase-4", "Langkah 3 dan pemakaian")),
      div(class = "alur-langkah", kartu))
  })

  # Langkah 1: statistik klasik, reliabilitas, DIF Mantel-Haenszel
  grup_cbt <- reactive({
    d <- data_hasil(); m <- matriks_cbt()
    if (is.null(d$hasil) || is.null(m)) return(character())
    d$hasil$kelompok[match(rownames(m), d$hasil$id_sesi)]
  })
  output$adm_tahap1 <- renderUI({
    req(aktif_admin()); if (!identical(cfgr()$tes$mode, "CBT")) return(NULL)
    kl <- klasik(); if (is.null(kl)) return(NULL); t <- kl$tes
    g <- grup_cbt(); grp <- sort(unique(g[!is.na(g) & nzchar(g)]))
    dif <- difr()
    rendah <- sum(kl$butir$r_it < 0.20, na.rm = TRUE)
    ringkas_dif <- if (!is.null(dif) && nrow(dif)) {
      bc <- dif[dif$kategori %in% c("B (sedang)", "C (besar)"), ]
      tagList(
        p(class = "kecil", style = "margin:10px 0 4px",
          sprintf("DIF terakhir: acuan %s, fokal %s. Kategori A: %d butir, B: %d butir, C: %d butir.",
                  dif$kelompok_acuan[1], dif$kelompok_fokal[1], sum(dif$kategori == "A (diabaikan)"),
                  sum(dif$kategori == "B (sedang)"), sum(dif$kategori == "C (besar)"))),
        if (nrow(bc)) tags$table(class = "tabel-sederhana",
          tags$thead(tags$tr(tags$th("Butir"), tags$th("Delta MH"), tags$th("p"), tags$th("Kategori ETS"), tags$th("Menguntungkan"))),
          tags$tbody(lapply(seq_len(nrow(bc)), function(j) tags$tr(tags$td(bc$id[j]), tags$td(sprintf("%.2f", bc$delta_MH[j])),
            tags$td(sprintf("%.4f", bc$p[j])), tags$td(bc$kategori[j]), tags$td(bc$menguntungkan[j])))))
        else p(class = "teks-redup kecil", "Tidak ada butir berkategori B atau C."))
    }
    div(class = "kotak-kalibrasi",
      kepala_tahap("1", "Analisis awal, reliabilitas, dan keadilan butir",
        "Statistik klasik memberi gambaran awal kesukaran, daya beda, dan reliabilitas instrumen. Keadilan (fairness) diperiksa dengan DIF Mantel-Haenszel; butir berkategori C perlu ditelaah isinya sebelum kalibrasi."),
      div(class = "baris-kartu kecil-kartu", style = "margin-top:12px",
        kartu_angka("Peserta", t$n, sprintf("sesi CBT · %d butir", t$k)),
        kartu_angka("Reliabilitas KR-20", if (is.na(t$kr20)) "–" else sprintf("%.3f", t$kr20),
                    sprintf("%s · SEM %.2f", kategori_reliabilitas(t$kr20), t$sem)),
        kartu_angka("Daya beda rendah", sprintf("%d butir", rendah), "r_it < 0,20; lihat tabel di bawah")),
      h4("DIF Mantel-Haenszel"),
      if (length(grp) < 2) p(class = "teks-redup kecil",
        "Isi kolom kelompok pada Data Peserta (misalnya jenis kelamin atau asal sekolah) agar DIF dapat dihitung. Saat ini kelompok peserta kurang dari dua.")
      else div(class = "baris-kalibrasi baris-dif",
        div(selectInput("dif_acuan", "Kelompok acuan", grp, selected = dif$kelompok_acuan[1] %||% grp[1], width = "100%")),
        div(selectInput("dif_fokal", "Kelompok fokal", grp, selected = dif$kelompok_fokal[1] %||% grp[2], width = "100%")),
        actionButton("dif_jalankan", HTML(paste(ikon_teks("butir"), "Hitung DIF")), class = "tombol tombol-garis tombol-sedang")),
      ringkas_dif)
  })
  observeEvent(input$dif_jalankan, {
    req(aktif_admin()); m <- matriks_cbt(); if (is.null(m)) { pesan_galat("Belum ada sesi CBT yang selesai."); return() }
    if (identical(input$dif_acuan, input$dif_fokal)) { pesan_galat("Kelompok acuan dan fokal harus berbeda."); return() }
    x <- tryCatch(dif_mh(m, grup_cbt(), input$dif_acuan, input$dif_fokal), error = function(e) e)
    if (inherits(x, "error")) { pesan_galat(conditionMessage(x)); return() }
    simpan_dif(x); difr(baca_dif())
    pesan_ok(sprintf("DIF selesai: %d butir berkategori C, %d berkategori B.", sum(x$kategori == "C (besar)"), sum(x$kategori == "B (sedang)")))
  })

  # Langkah 2: asumsi IRT dan pemilihan model
  output$adm_tahap2 <- renderUI({
    req(aktif_admin()); if (!identical(cfgr()$tes$mode, "CBT") || is.null(klasik())) return(NULL)
    a <- asumsi(); n <- n_sesi_mode()
    isi <- if (is.null(a)) p(class = "teks-redup kecil", "Belum dijalankan.") else {
      i <- a$info; tb <- a$model; rek <- i$model_rekomendasi %||% NA
      uni <- i$unidimensional; q3n <- angka(i$Q3_jumlah_tinggi)
      f <- function(x, d = 2) ifelse(is.na(x), "–", formatC(x, format = "f", digits = d))
      tagList(
        div(class = "baris-kartu kecil-kartu", style = "margin-top:12px",
          kartu_angka("Unidimensionalitas", if (is.null(uni) || is.na(uni)) "–" else if (isTRUE(uni)) "Terpenuhi" else "Perlu ditelaah",
                      if (!is.na(angka(i$BIC_1faktor))) sprintf("BIC 1 faktor %s · 2 faktor %s", i$BIC_1faktor, i$BIC_2faktor) else "BIC tidak dapat dihitung"),
          kartu_angka("Independensi lokal", if (is.na(q3n)) "–" else if (q3n == 0) "Terpenuhi" else sprintf("%d pasangan", as.integer(q3n)),
                      if (is.na(q3n)) "Q3 tidak dapat dihitung" else if (q3n == 0) sprintf("Q3 maks. %s; rerata %s", i$Q3_maks, i$Q3_rerata)
                      else paste0("Q3 > rerata + ", BATAS_Q3, ": ", i$Q3_pasangan)),
          kartu_angka("Model disarankan", if (is.na(rek)) "–" else MODEL_KALIBRASI[[rek]], "BIC terkecil di antara model yang konvergen")),
        tags$table(class = "tabel-sederhana",
          tags$thead(tags$tr(tags$th("Model"), tags$th("Status"), tags$th("AIC"), tags$th("BIC"), tags$th("M2 (df; p)"),
                             tags$th("RMSEA"), tags$th("Uji LR (df; p)"))),
          tags$tbody(lapply(seq_len(nrow(tb)), function(j) tags$tr(class = if (!is.na(rek) && tb$model[j] == rek) "baris-pilihan",
            tags$td(tb$label[j]), tags$td(tb$status[j]), tags$td(f(tb$AIC[j])), tags$td(f(tb$BIC[j])),
            tags$td(if (is.na(tb$M2[j])) "–" else sprintf("%.2f (%d; %.3f)", tb$M2[j], as.integer(tb$df_M2[j]), tb$p_M2[j])),
            tags$td(f(tb$RMSEA[j], 3)),
            tags$td(if (is.na(tb$LR[j])) "–" else sprintf("%.2f (%d; %.4f)", tb$LR[j], as.integer(tb$df_LR[j]), tb$p_LR[j])))))),
        {
          lr_kompleks <- tb$model[!is.na(tb$p_LR) & tb$p_LR < 0.05]
          lebih <- if (!is.na(rek)) lr_kompleks[match(lr_kompleks, names(MODEL_KALIBRASI)) > match(rek, names(MODEL_KALIBRASI))] else character()
          if (length(lebih)) p(class = "kecil peringatan-teks", style = "margin:8px 0 0", sprintf(paste(
            "BIC menyarankan %s, sedangkan uji LR menunjukkan %s lebih cocok secara statistik. BIC mengutamakan model yang lebih sederhana;",
            "putuskan dengan menimbang kecocokan butir, ukuran sampel, dan tujuan tes, lalu pilih model pada Langkah 3."),
            MODEL_KALIBRASI[[rek]], paste(MODEL_KALIBRASI[lebih], collapse = " dan ")))
        },
        p(class = "teks-redup kecil", style = "margin:6px 0 0",
          sprintf("Diperiksa %s · N = %d · %d butir · mirt %s. Uji LR membandingkan model dengan model satu tingkat lebih sederhana.",
                  i$waktu, as.integer(i$n), as.integer(i$k), i$versi_mirt)))
    }
    div(class = "kotak-kalibrasi",
      kepala_tahap("2", "Uji asumsi IRT dan pilih model",
        "Unidimensionalitas diperiksa dengan membandingkan model satu dan dua faktor (BIC). Independensi lokal diperiksa dengan Q3 Yen yang dibandingkan terhadap reratanya. Model 1PL, 2PL, dan 3PL diestimasi dengan mirt lalu dibandingkan dengan AIC, BIC, M2, RMSEA, dan uji rasio likelihood.",
        span(class = paste("lencana", if (is.null(a)) "lencana-kuning" else "lencana-hijau"), if (is.null(a)) "Belum diperiksa" else "Sudah diperiksa")),
      div(class = "baris-aksi",
        actionButton("asumsi_jalankan", HTML(paste(ikon_teks("butir"), "Uji asumsi dan bandingkan model")), class = "tombol tombol-garis tombol-sedang"),
        span(class = "teks-redup kecil", sprintf("%d sesi CBT selesai", n))),
      isi)
  })
  observeEvent(input$asumsi_jalankan, {
    req(aktif_admin()); m <- matriks_cbt(); if (is.null(m)) { pesan_galat("Belum ada sesi CBT yang selesai."); return() }
    x <- withProgress(message = "Menguji asumsi IRT dan membandingkan model dengan mirt...", value = 0.4,
      tryCatch(uji_asumsi_model(m), error = function(e) e))
    if (inherits(x, "error")) { pesan_galat(conditionMessage(x)); return() }
    simpan_asumsi(x); asumsi(baca_asumsi())
    rek <- x$info$model_rekomendasi
    pesan_ok(if (is.na(rek)) "Pemeriksaan selesai, tetapi tidak ada model yang konvergen."
             else sprintf("Pemeriksaan selesai. Model yang disarankan: %s.", MODEL_KALIBRASI[[rek]]))
  })

  # Langkah 3: estimasi parameter butir
  output$adm_kalibrasi <- renderUI({
    req(aktif_admin()); if (!identical(cfgr()$tes$mode, "CBT")) return(NULL)
    k <- kalib(); n <- n_sesi_mode(); rek <- asumsi()$info$model_rekomendasi %||% NA
    pilihan <- stats::setNames(names(MODEL_KALIBRASI), unname(MODEL_KALIBRASI))
    terpilih <- if (!is.na(rek)) rek else k$info$model %||% "2PL"
    pedoman <- paste(sprintf("%s: minimal %d, disarankan %d", MODEL_KALIBRASI, SAMPEL_MINIMUM, SAMPEL_DISARANKAN), collapse = " · ")
    div(class = "kotak-kalibrasi",
      kepala_tahap("3", "Estimasi parameter butir dengan mirt",
        paste("Parameter butir diestimasi dari respons seluruh peserta CBT dengan mirt::mirt() (marginal maximum likelihood). ",
              "Parameter disimpan ke instrumen_cbt.xlsx, lalu seluruh sesi CBT diskor ulang dengan mirt::fscores()."),
        span(class = paste("lencana", if (is.null(k)) "lencana-kuning" else "lencana-hijau"),
             if (is.null(k)) "Belum dikalibrasi" else paste("Terkalibrasi ·", k$info$label_model))),
      if (is.na(rek)) p(class = "kecil peringatan-teks", style = "margin:8px 0 0", "Jalankan Langkah 2 lebih dahulu agar pilihan model didasarkan pada pemeriksaan asumsi dan perbandingan model.")
      else p(class = "kecil", style = "margin:8px 0 0", sprintf("Model yang disarankan pada Langkah 2: %s.", MODEL_KALIBRASI[[rek]])),
      div(class = "baris-kalibrasi",
        div(class = "kal-model", selectInput("kal_model", "Model IRT", choices = pilihan, selected = terpilih, width = "100%")),
        div(class = "kal-info", strong(sprintf("%d sesi CBT selesai", n)), br(), span(class = "teks-redup kecil", "Ukuran sampel ", pedoman)),
        actionButton("kal_jalankan", HTML(paste(ikon_teks("butir"), "Kalibrasi dengan mirt")), class = "tombol tombol-utama tombol-sedang")),
      if (!is.null(k)) p(class = "teks-redup kecil", style = "margin:8px 0 0",
        sprintf("Kalibrasi terakhir %s · model %s · N = %d · %s · mirt %s", k$info$waktu, k$info$label_model, as.integer(k$info$n),
                if (isTRUE(k$info$konvergen)) "estimasi konvergen" else "PERINGATAN: estimasi belum konvergen", k$info$versi_mirt)))
  })
  observeEvent(input$kal_jalankan, {
    req(aktif_admin(), identical(cfgr()$tes$mode, "CBT"))
    r <- rinci_mode(); if (is.null(r)) { pesan_galat("Belum ada sesi CBT yang selesai."); return() }
    b <- bankr(); m <- matriks_01(r, b$id)
    k <- withProgress(message = "Mengkalibrasi instrumen dengan mirt...", value = 0.4,
      tryCatch(kalibrasi_cbt(m, input$kal_model, cfgr()$irt$konstanta_D %||% 1), error = function(e) e))
    if (inherits(k, "error")) { pesan_galat(conditionMessage(k)); return() }
    baru <- b; i <- match(baru$id, k$param$id)
    baru$a <- k$param$a[i]; baru$b <- k$param$b[i]; baru$c <- k$param$c[i]
    if (!terapkan_bank(baru)) return()
    simpan_kalibrasi(k); kalib(k)
    d <- data_hasil()
    h <- tryCatch(skor_ulang_cbt(d$hasil, d$rinci, baru, cfgr()), error = function(e) e)
    if (inherits(h, "error")) { pesan_galat(paste("Parameter tersimpan, tetapi skor ulang gagal:", conditionMessage(h))); return() }
    cadangkan(BERKAS_HASIL); tulis_csv_penuh(h, BERKAS_HASIL)
    pesan_ok(sprintf("Kalibrasi %s selesai (N = %d). Parameter disimpan dan %d sesi CBT diskor ulang dengan mirt::fscores().",
                     k$info$label_model, as.integer(k$info$n), sum(h$mode == "CBT")))
  })
  output$adm_info_wadah <- renderUI({
    req(aktif_admin()); if (!identical(cfgr()$tes$mode, "CBT") || !punya_parameter(bankr())) return(NULL)
    div(class = "kartu-dalam", h4("Kurva informasi dan galat baku instrumen"),
        plotOutput("adm_info_tes", height = "250px"))
  })
  output$adm_info_tes <- renderPlot({
    b <- bankr(); req(punya_parameter(b))
    it <- informasi_tes(b, cfgr()$irt$konstanta_D %||% 1)
    op <- par(mar = c(4, 4.2, 1, 4.2), family = "sans"); on.exit(par(op))
    plot(it$theta, it$info, type = "l", lwd = 2.5, col = "#1F3B73", las = 1, xlab = "Kemampuan (theta)", ylab = "Informasi tes", bty = "l",
         ylim = c(0, max(it$info) * 1.25))
    par(new = TRUE)
    plot(it$theta, pmin(it$se, 2), type = "l", lwd = 2, lty = 2, col = "#C8382E", axes = FALSE, xlab = "", ylab = "", ylim = c(0, 2.5))
    axis(4, at = seq(0, 2, 0.5), las = 1, col.axis = "#C8382E"); mtext("Galat baku (SE)", 4, line = 3, col = "#C8382E")
    legend("top", c("Informasi tes", "SE"), col = c("#1F3B73", "#C8382E"), lty = c(1, 2), lwd = 2, bty = "n", horiz = TRUE)
  }, res = 96)

  analisis_butir <- reactive({
    r <- rinci_mode(); if (is.null(r)) return(NULL)
    n_sesi <- length(unique(r$id_sesi))
    ag <- do.call(rbind, lapply(split(r, r$id_butir), function(x)
      data.frame(id = x$id_butir[1], muncul = nrow(x), benar = sum(x$benar),
                 waktu = round(mean(x$waktu_detik, na.rm = TRUE), 1))))
    b <- bankr()[match(ag$id, bankr()$id), ]
    if (cfgr()$tes$mode == "CBT") {
      kl <- klasik()$butir; kl <- kl[match(ag$id, kl$id), ]
      df <- data.frame(`ID Butir` = ag$id, Domain = b$domain, `Peserta` = ag$muncul, check.names = FALSE)
      if (punya_parameter(bankr())) {
        k <- kalib(); f <- if (!is.null(k)) k$param[match(ag$id, k$param$id), ] else NULL
        df$a <- round(b$a, 3); df$b <- round(b$b, 3); df$c <- round(b$c, 3)
        df$`S-X2` <- if (is.null(f)) NA else f$S_X2
        df$`p (S-X2)` <- if (is.null(f)) NA else f$p_S_X2
        df$`Kecocokan Butir` <- kategori_fit(df$`p (S-X2)`)
      }
      df$`p (klasik)` <- round(ag$benar / ag$muncul, 3)
      df$`Kategori p` <- kategori_p(ag$benar / ag$muncul)
      df$`r_it (klasik)` <- round(kl$r_it, 3)
      df$`Kategori Daya Beda` <- kategori_rit(kl$r_it)
      df$`Alpha Jika Dihapus` <- round(kl$alpha_hapus, 3)
      df$`Rata-rata Waktu (detik)` <- ag$waktu
      return(df[order(df$`ID Butir`), ])
    }
    df <- data.frame(`ID Butir` = ag$id, Domain = b$domain, a = b$a, b = b$b, c = b$c,
      `Muncul (kali)` = ag$muncul, `Paparan (%)` = round(100 * ag$muncul / n_sesi, 1),
      `Proporsi Benar` = round(ag$benar / ag$muncul, 3), `Rata-rata Waktu (detik)` = ag$waktu, check.names = FALSE)
    df[order(-df$`Muncul (kali)`), ]
  })
  output$adm_butir_ringkas <- renderUI({
    req(aktif_admin()); if (!identical(cfgr()$tes$mode, "CBT")) return(NULL)
    k <- kalib(); if (is.null(k) || !punya_parameter(bankr())) return(NULL)
    rmsea <- angka(k$info$RMSEA)
    p_fit <- suppressWarnings(as.numeric(k$param$p_S_X2))
    div(class = "kartu-dalam",
      h4("Hasil kalibrasi"),
      div(class = "baris-kartu kecil-kartu",
        kartu_angka("Model IRT", k$info$label_model, paste("dikalibrasi", substr(k$info$waktu, 1, 16))),
        kartu_angka("Reliabilitas marginal", if (is.na(angka(k$info$reliabilitas_marginal))) "–" else sprintf("%.3f", angka(k$info$reliabilitas_marginal)),
                    "IRT (mirt::marginal_rxx)"),
        kartu_angka("Kecocokan model", if (!is.na(rmsea)) sprintf("RMSEA %.3f", rmsea) else "–",
                    if (!is.na(rmsea)) sprintf("M2 = %.2f, df = %d, p = %.3f", angka(k$info$M2), as.integer(angka(k$info$df_M2)), angka(k$info$p_M2)) else "statistik M2 dari mirt"),
        kartu_angka("Kecocokan butir", if (all(is.na(p_fit))) "–" else sprintf("%d dari %d cocok", sum(p_fit >= 0.05, na.rm = TRUE), sum(!is.na(p_fit))),
                    "S-X2, p >= 0,05; rincian di tabel")))
  })
  # Kecocokan peserta (person fit) sesudah kalibrasi (Magis dkk., 2017, Subbab 2.4.3)
  output$adm_personfit <- renderUI({
    req(aktif_admin()); if (!identical(cfgr()$tes$mode, "CBT")) return(NULL)
    k <- kalib(); if (is.null(k) || !punya_parameter(bankr()) || is.null(k$orang)) return(NULL)
    d <- data_hasil(); o <- k$orang; zh <- angka(k$info$Zh_rendah)
    tandai <- if (!is.null(d$hasil)) {
      x <- merge(o[!is.na(o$Zh) & o$Zh < BATAS_ZH, ], d$hasil[, c("id_sesi", "nomor_peserta", "nama", "total_skor", "theta")], by = "id_sesi")
      x[order(x$Zh), ]
    } else NULL
    div(class = "kartu-dalam",
      h4("Kecocokan peserta"),
      p(class = "teks-redup kecil", sprintf(paste("Indeks Zh dari mirt::personfit(). Peserta dengan Zh < %d memiliki pola jawaban yang tidak wajar,",
        "misalnya menjawab benar soal sukar tetapi salah soal mudah. Hasil ini untuk ditelaah dan tidak mengubah skor."), BATAS_ZH)),
      p(class = "kecil", if (is.na(zh)) "Zh tidak dapat dihitung." else sprintf("%d peserta dengan Zh < %d.", as.integer(zh), BATAS_ZH)),
      if (!is.null(tandai) && nrow(tandai)) tags$details(class = "kecil",
        tags$summary(sprintf("Lihat %d peserta", nrow(tandai))),
        tags$table(class = "tabel-sederhana",
          tags$thead(tags$tr(tags$th("Nomor"), tags$th("Nama"), tags$th("Total skor"), tags$th("Theta"), tags$th("Zh"))),
          tags$tbody(lapply(seq_len(min(nrow(tandai), 50)), function(j) tags$tr(
            tags$td(tandai$nomor_peserta[j]), tags$td(tandai$nama[j]), tags$td(tandai$total_skor[j]),
            tags$td(sprintf("%.2f", tandai$theta[j])), tags$td(sprintf("%.2f", tandai$Zh[j]))))))))
  })
  output$adm_butir <- DT::renderDT({ req(aktif_admin()); tabel(analisis_butir()) })

  # ================= Unduh Excel =================
  output$unduh_excel <- downloadHandler(
    filename = function() paste0("hasil_", gsub("[^A-Za-z0-9]+", "_", cfgr()$tes$judul), "_", format(Sys.time(), "%Y%m%d_%H%M"), ".xlsx"),
    content = function(file) {
      d <- data_hasil(); kosong <- data.frame(Keterangan = "Belum ada data")
      lembar <- list(
        rekap_hasil = rekap() %||% kosong,
        respons_mentah = matriks("jawaban") %||% kosong,
        skor_0_1 = { m <- matriks("benar")
          if (!is.null(m)) { m[["Total Skor"]] <- d$hasil$total_skor; m[["Theta"]] <- d$hasil$theta; m[["Skor 0-100"]] <- d$hasil$skor_0_100 }
          m %||% kosong },
        respons_rinci = d$rinci %||% kosong,
        analisis_butir = analisis_butir() %||% kosong)
      if (identical(cfgr()$tes$mode, "CBT")) {
        if (!is.null(difr())) lembar$dif_mantel_haenszel <- difr()
        if (!is.null(asumsi())) lembar$perbandingan_model <- asumsi()$model
        if (!is.null(kalib()$orang)) lembar$kecocokan_peserta <- kalib()$orang
      }
      writexl::write_xlsx(lembar, file)
    })
}

# ---------- Kartu peserta siap cetak (HTML, 8 kartu per halaman A4) ----------
kartu_peserta_html <- function(d, cfg) {
  e <- htmltools::htmlEscape
  lg <- file.path("ubah-di-sini/gambar", cfg$lembaga$logo %||% "")
  logo <- if (nzchar(cfg$lembaga$logo %||% "") && file.exists(lg))
    sprintf('<img src="data:image/%s;base64,%s">', tolower(tools::file_ext(lg)), base64enc::base64encode(lg)) else ""
  kartu <- if (nrow(d)) vapply(seq_len(nrow(d)), function(i) sprintf(
    '<div class="k"><div class="h">%s<div><b>%s</b><br>%s</div></div><table><tr><td>Nomor</td><td><b>%s</b></td></tr><tr><td>Nama</td><td>%s</td></tr><tr><td>Kelompok</td><td>%s</td></tr><tr><td>Kata sandi</td><td><b class="s">%s</b></td></tr></table></div>',
    logo, e(cfg$lembaga$nama), e(cfg$tes$judul), e(d$nomor[i]), e(d$nama[i]), e(d$kelompok[i]), e(d$sandi[i])), "") else "<p>Belum ada peserta.</p>"
  c('<!doctype html><html lang="id"><head><meta charset="utf-8"><title>Kartu Peserta</title><style>',
    'body{font-family:Arial,sans-serif;margin:12mm;color:#1D2433}.g{display:grid;grid-template-columns:1fr 1fr;gap:6mm}',
    '.k{border:1.5px solid #1F3B73;border-radius:8px;padding:10px 12px;break-inside:avoid;height:58mm}',
    '.h{display:flex;gap:10px;align-items:center;border-bottom:1px solid #D9DFEA;padding-bottom:6px;margin-bottom:6px;font-size:12px;color:#1F3B73}',
    '.h img{width:38px;height:38px;object-fit:contain}table{font-size:13px;border-collapse:collapse;width:100%}td{padding:3px 4px}td:first-child{color:#5E6A80;width:32%}',
    '.s{font-family:monospace;font-size:15px;letter-spacing:.08em}@media print{body{margin:8mm}.p{display:none}}',
    '</style></head><body><p class="p">Tekan Ctrl+P (Cmd+P di Mac) untuk mencetak.</p><div class="g">', kartu, '</div></body></html>')
}
