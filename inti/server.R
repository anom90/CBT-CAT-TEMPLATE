# =====================================================================
# inti/server.R  -  Logika tes CBT dan CAT (JANGAN DIUBAH)
# =====================================================================

BERKAS_HASIL <- "hasil/hasil_tes.csv"
BERKAS_RINCI <- "hasil/respons_rinci.csv"

# Menambahkan baris ke CSV. Bila kolom berkas lama berbeda (versi template
# lama), berkas lama diganti nama agar data tidak tercampur.
tulis_csv <- function(df, f) {
  if (file.exists(f)) {
    kepala <- names(utils::read.csv(f, nrows = 1, check.names = FALSE))
    if (!identical(kepala, names(df)))
      file.rename(f, sub("\\.csv$", format(Sys.time(), "_lama_%Y%m%d%H%M%S.csv"), f))
  }
  utils::write.table(df, f, sep = ",", row.names = FALSE, qmethod = "double",
                     col.names = !file.exists(f), append = file.exists(f), fileEncoding = "UTF-8")
}
simpan_hasil <- function(ringkas, rinci) {
  tulis_csv(ringkas, BERKAS_HASIL)
  if (!is.null(rinci)) tulis_csv(rinci, BERKAS_RINCI)
}

# Keadaan bersama seluruh sesi: pengaturan, bank soal, penskor, dan pencatat
# paparan. Diperbarui dari Panel Administrator tanpa perlu menjalankan ulang
# aplikasi. Peserta yang sedang mengerjakan tetap memakai versi saat ia mulai.
# Memeriksa data masuk peserta: token, daftar peserta, dan tes satu kali
cek_masuk <- function(cfg, nomor, nama, sandi, tkn, aktif, sesi_ini) {
  gagal <- function(p) list(pesan = p)
  if (nomor == "") return(gagal("Nomor peserta wajib diisi."))
  kelompok <- ""
  if (isTRUE(cfg$tes$peserta_terdaftar)) {
    d <- baca_peserta(); i <- match(toupper(nomor), toupper(d$nomor))
    if (is.na(i)) return(gagal("Nomor peserta tidak terdaftar. Periksa kembali kartu peserta Anda."))
    if (!identical(tolower(sandi), tolower(d$sandi[i]))) return(gagal("Kata sandi peserta salah."))
    nomor <- d$nomor[i]; nama <- d$nama[i]; kelompok <- d$kelompok[i]
  } else if (nama == "") return(gagal("Nomor peserta dan nama wajib diisi."))
  if (isTRUE(cfg$tes$pakai_token)) {
    if (!toupper(tkn) %in% token_berlaku()$token)
      return(gagal("Token tidak sesuai atau sudah tidak berlaku. Tanyakan token kepada pengawas."))
  }
  sedang <- Filter(function(x) identical(x$nomor, nomor) && identical(x$status, "Mengerjakan"), aktif[names(aktif) != sesi_ini])
  if (length(sedang)) return(gagal("Nomor peserta ini sedang dipakai mengerjakan tes di perangkat lain."))
  if (isTRUE(cfg$tes$satu_kali)) {
    h <- if (file.exists(BERKAS_HASIL)) tryCatch(utils::read.csv(BERKAS_HASIL, stringsAsFactors = FALSE,
           colClasses = "character"), error = function(e) NULL) else NULL
    if (!is.null(h) && nomor %in% h$nomor_peserta) {
      selesai <- max(h$waktu_selesai[h$nomor_peserta == nomor])
      r <- baca_reset(); reset <- if (nomor %in% r$nomor) max(r$waktu[r$nomor == nomor]) else ""
      if (selesai > reset)
        return(gagal("Anda sudah menyelesaikan tes ini. Hubungi pengawas bila perlu mengulang."))
    }
  }
  list(peserta = list(nomor = nomor, nama = nama, kelompok = kelompok))
}

buat_keadaan <- function(cfg, bank) {
  K <- new.env()
  K$versi <- reactiveVal(0)
  K$terapkan <- function(cfg = K$cfg, bank = K$bank) {
    skor <- buat_penskor(bank, cfg)   # dibuat dulu: bila gagal, keadaan lama tetap dipakai
    skor_akhir <- buat_penskor(bank, cfg, metode_akhir(cfg))
    K$paparan <- buat_pencatat_paparan(bank$id, cfg$cat$batas_paparan %||% 1, "hasil/paparan_butir.csv")
    K$skor <- skor; K$skor_akhir <- skor_akhir; K$cfg <- cfg; K$bank <- bank
    K$versi(isolate(K$versi()) + 1)
    invisible(TRUE)
  }
  K$terapkan(cfg, bank)
  K
}

buat_server <- function(cfg, bank) {
  K <- buat_keadaan(cfg, bank)
  siapkan_token(cfg)
  # daftar peserta yang sedang mengerjakan, dibagikan ke halaman administrator
  AKTIF <- reactiveVal(list())
  perbarui_aktif <- function(token, nilai) {
    a <- isolate(AKTIF()); a[[token]] <- if (is.null(nilai)) NULL else modifyList(a[[token]] %||% list(), nilai); AKTIF(a)
  }

  function(input, output, session) {
    # salinan keadaan untuk sesi ini (diambil ulang saat masuk dan saat mulai)
    cfg <- bank <- SKOR <- SKOR_AKHIR <- mode <- n_cbt <- D <- NULL
    ambil_keadaan <- function() {
      cfg <<- K$cfg; bank <<- K$bank; SKOR <<- K$skor; SKOR_AKHIR <<- K$skor_akhir; mode <<- cfg$tes$mode
      D <<- cfg$irt$konstanta_D %||% 1
      n_cbt <<- if (mode == "CBT") {
        j <- cfg$cbt$jumlah_soal %||% 0
        if (j <= 0 || j > nrow(bank)) nrow(bank) else j
      } else NA
    }
    ambil_keadaan()
    terlarang <- function() match(K$paparan$terlarang_id(), bank$id)

    s <- reactiveValues(halaman = "login", pesan = NULL, peserta = NULL,
                        urutan = integer(0), jawaban = character(0), ragu = logical(0),
                        posisi = 1, perm = list(), waktu = numeric(0),
                        theta = cfg$cat$theta_awal %||% 0, se = 1, pending = NULL,
                        riwayat_theta = numeric(0), riwayat_se = numeric(0),
                        mulai = NULL, berakhir = NULL, ringkas = NULL, t_butir = NULL, id_sesi = NULL,
                        pesan_admin = NULL)
    token <- session$token
    session$onSessionEnded(function() {
      a <- isolate(AKTIF())
      if (!is.null(a[[token]]) && identical(a[[token]]$status, "Mengerjakan")) {
        perbarui_aktif(token, list(status = "Terputus", terakhir = Sys.time()))
      }
    })
    # buka halaman administrator lewat alamat ...?admin
    observe({
      q <- parseQueryString(session$clientData$url_search)
      if (!is.null(q$admin)) isolate(s$halaman <- "admin_login")
    })

    output$halaman <- renderUI({
      switch(s$halaman,
        login = { K$versi(); ambil_keadaan(); hal_login(cfg, s$pesan) },
        konfirmasi = hal_konfirmasi(cfg, s$peserta,
          if (mode == "CAT") sprintf("%d sampai %d soal (adaptif)", cfg$cat$butir_min, cfg$cat$butir_maks)
          else sprintf("%d soal", n_cbt)),
        tes = hal_tes(cfg, s$peserta),
        selesai = hal_selesai(cfg, s$peserta, s$ringkas),
        admin_login = hal_admin_login(cfg, s$pesan_admin),
        admin = hal_admin(cfg))
    })
    observeEvent(input$ke_admin, { s$pesan_admin <- NULL; s$halaman <- "admin_login" })
    observeEvent(input$admin_batal, { s$halaman <- "login" })
    observeEvent(input$admin_masuk, {
      sandi <- as.character(K$cfg$admin$kata_sandi %||% "")
      if (nzchar(sandi) && identical(input$admin_sandi, sandi)) { s$halaman <- "admin" }
      else s$pesan_admin <- "Kata sandi salah."
    })
    observeEvent(input$admin_keluar, { s$halaman <- "login" })
    server_admin(input, output, session, K, AKTIF, reactive(s$halaman == "admin"))

    # ---- Masuk ----
    observeEvent(input$masuk, {
      ambil_keadaan()
      hasil <- cek_masuk(cfg, trimws(input$nomor %||% ""), trimws(input$nama %||% ""),
                         trimws(input$sandi_peserta %||% ""), trimws(input$token %||% ""), isolate(AKTIF()), token)
      if (!is.null(hasil$pesan)) { s$pesan <- hasil$pesan; return() }
      s$pesan <- NULL
      s$peserta <- hasil$peserta
      s$halaman <- "konfirmasi"
    })
    observeEvent(input$kembali_login, { s$halaman <- "login" })
    # halaman akhir: muat ulang aplikasi agar komputer siap untuk peserta berikutnya
    observeEvent(input$ke_beranda, { session$reload() })

    perm_opsi <- function(i) {
      teks <- c(bank$opsi_a[i], bank$opsi_b[i], bank$opsi_c[i], bank$opsi_d[i], bank$opsi_e[i])
      idx <- which(teks != "")
      # soal dua pilihan (misalnya Benar/Salah) tidak diacak agar urutannya tetap wajar
      if (isTRUE(cfg$tes$acak_opsi) && length(idx) > 2) idx <- idx[sample.int(length(idx))]
      idx
    }

    # ---- Mulai ----
    observeEvent(input$mulai, {
      if (!isTRUE(input$setuju)) {
        showNotification("Centang pernyataan bahwa Anda telah membaca petunjuk.", type = "warning"); return()
      }
      ambil_keadaan()
      s$mulai <- Sys.time()
      s$berakhir <- s$mulai + cfg$tes$durasi_menit * 60
      if (mode == "CBT") {
        u <- seq_len(nrow(bank))
        if (isTRUE(cfg$cbt$acak_soal)) u <- sample(u)
        s$urutan <- u[seq_len(n_cbt)]
        s$jawaban <- rep("", n_cbt); s$ragu <- rep(FALSE, n_cbt); s$waktu <- rep(0, n_cbt)
        s$perm <- lapply(s$urutan, perm_opsi)
      } else {
        pertama <- cat_butir_awal(s$theta, bank, D, cfg$cat$kontrol_paparan %||% 1,
                                   unlist(cfg$cat$keseimbangan_konten), terlarang())
        s$urutan <- pertama; s$perm <- list(perm_opsi(pertama)); s$jawaban <- character(0)
      }
      s$posisi <- 1; s$t_butir <- Sys.time()
      s$id_sesi <- paste0(format(s$mulai, "%Y%m%d-%H%M%S"), "-", paste(sample(c(0:9, LETTERS[1:6]), 4, TRUE), collapse = ""))
      perbarui_aktif(token, list(nomor = s$peserta$nomor, nama = s$peserta$nama,
                                 kelompok = s$peserta$kelompok %||% "", mulai = s$mulai,
                                 berakhir = s$berakhir, dijawab = 0L, status = "Mengerjakan",
                                 theta = NA_real_, terakhir = Sys.time()))
      s$halaman <- "tes"
      session$sendCustomMessage("mulaiTimer", list(sisa = cfg$tes$durasi_menit * 60))
    })

    catat_waktu <- function() {
      if (mode == "CBT" && length(s$waktu)) {
        w <- s$waktu; w[s$posisi] <- w[s$posisi] + as.numeric(difftime(Sys.time(), s$t_butir, units = "secs"))
        s$waktu <- w
      }
      s$t_butir <- Sys.time()
    }

    # ---- Panel soal ----
    output$panel_soal <- renderUI({
      req(s$halaman == "tes")
      i <- s$urutan[s$posisi]; butir <- bank[i, ]
      if (mode == "CBT") {
        tagList(
          div(class = "kartu kartu-soal",
            soal_ui(butir, s$perm[[s$posisi]], s$jawaban[s$posisi],
                    sprintf("Soal nomor %d dari %d", s$posisi, length(s$urutan)))),
          div(class = "navigasi",
            actionButton("sebelum", HTML("&#8592; Sebelumnya"), class = "tombol tombol-garis",
                         disabled = if (s$posisi == 1) "disabled"),
            tags$label(class = paste("tombol tombol-ragu", if (s$ragu[s$posisi]) "aktif"),
              tags$input(type = "checkbox", onclick = "Shiny.setInputValue('ragu_klik', Math.random(), {priority:'event'})",
                         checked = if (s$ragu[s$posisi]) "checked"), " Ragu-ragu"),
            if (s$posisi < length(s$urutan))
              actionButton("berikut", HTML("Berikutnya &#8594;"), class = "tombol tombol-utama")
            else actionButton("akhiri", "Selesai", class = "tombol tombol-selesai"))
        )
      } else {
        tagList(
          div(class = "kartu kartu-soal",
            soal_ui(butir, s$perm[[s$posisi]], s$pending, sprintf("Soal ke-%d", s$posisi))),
          div(class = "navigasi navigasi-cat",
            span(class = "teks-redup", "Pilih jawaban, lalu simpan. Jawaban tersimpan tidak dapat diubah."),
            actionButton("simpan_cat", HTML("Simpan &amp; Lanjutkan &#8594;"), class = "tombol tombol-utama",
                         disabled = if (is.null(s$pending)) "disabled"))
        )
      }
    })

    # ---- Panel samping ----
    output$panel_samping <- renderUI({
      req(s$halaman == "tes")
      if (mode == "CBT") {
        n_jawab <- sum(s$jawaban != ""); n_ragu <- sum(s$ragu)
        div(class = "kartu",
          div(class = "judul-samping", "Daftar Soal"),
          div(class = "grid-soal",
            lapply(seq_along(s$urutan), function(k) {
              kelas <- c("kotak-no",
                         if (s$jawaban[k] != "") "terjawab",
                         if (s$ragu[k]) "ragu",
                         if (k == s$posisi) "sekarang")
              tags$button(type = "button", class = paste(kelas, collapse = " "),
                          onclick = sprintf("Shiny.setInputValue('lompat', %d, {priority:'event'})", k),
                          k, if (s$jawaban[k] != "") span(class = "huruf-kecil", huruf_tampil(k)))
            })),
          div(class = "keterangan",
            div(span(class = "contoh terjawab"), "Sudah dijawab (", n_jawab, ")"),
            div(span(class = "contoh ragu"), "Ragu-ragu (", n_ragu, ")"),
            div(span(class = "contoh"), "Belum dijawab (", length(s$urutan) - n_jawab, ")")))
      } else {
        n <- length(s$jawaban); mx <- cfg$cat$butir_maks
        div(class = "kartu",
          div(class = "judul-samping", "Kemajuan Tes"),
          div(class = "angka-besar", n, span(class = "teks-redup", " soal tersimpan")),
          div(class = "bar-kemajuan", div(class = "isi-kemajuan", style = sprintf("width:%d%%", round(100 * n / mx)))),
          p(class = "teks-redup kecil", sprintf("Tes adaptif berisi %d sampai %d soal. Tes berakhir otomatis ketika kemampuan Anda sudah terukur cukup teliti.",
                                              cfg$cat$butir_min, mx)),
          div(class = "info-cat", HTML("&#9432;"), " Soal berikutnya dipilih berdasarkan jawaban Anda. Kerjakan setiap soal sebaik mungkin."))
      }
    })
    # huruf tampil di daftar soal (sesuai urutan opsi peserta)
    huruf_tampil <- function(k) {
      j <- s$jawaban[k]; if (j == "") return("")
      LETTERS[which(LETTERS[s$perm[[k]]] == j)]
    }

    # ---- Interaksi ----
    observeEvent(input$pilih, {
      req(s$halaman == "tes")
      if (mode == "CBT") {
        j <- s$jawaban; j[s$posisi] <- input$pilih$opsi; s$jawaban <- j
        perbarui_aktif(token, list(dijawab = sum(j != ""), terakhir = Sys.time()))
      }
      else s$pending <- input$pilih$opsi
    })
    observeEvent(input$berikut, { catat_waktu(); s$posisi <- min(length(s$urutan), s$posisi + 1) })
    observeEvent(input$sebelum, { catat_waktu(); s$posisi <- max(1, s$posisi - 1) })
    observeEvent(input$lompat, { catat_waktu(); s$posisi <- input$lompat })
    observeEvent(input$ragu_klik, { r <- s$ragu; r[s$posisi] <- !r[s$posisi]; s$ragu <- r })

    observeEvent(input$akhiri, {
      n_kosong <- sum(s$jawaban == ""); n_ragu <- sum(s$ragu)
      showModal(modalDialog(title = "Akhiri tes?",
        div(class = "isi-modal",
          p("Periksa kembali sebelum mengakhiri tes."),
          tags$ul(tags$li(sprintf("Sudah dijawab: %d soal", sum(s$jawaban != ""))),
                  tags$li(sprintf("Belum dijawab: %d soal", n_kosong)),
                  tags$li(sprintf("Ditandai ragu-ragu: %d soal", n_ragu))),
          if (n_kosong > 0) p(class = "peringatan", "Masih ada soal yang belum dijawab.")),
        footer = tagList(modalButton("Periksa lagi"),
                         actionButton("yakin_akhiri", "Ya, akhiri tes", class = "tombol tombol-selesai")),
        easyClose = TRUE))
    })
    observeEvent(input$yakin_akhiri, { removeModal(); catat_waktu(); selesaikan("Anda telah mengakhiri tes.") })

    observeEvent(input$simpan_cat, {
      req(mode == "CAT", !is.null(s$pending))
      i <- s$urutan[s$posisi]
      w <- as.numeric(difftime(Sys.time(), s$t_butir, units = "secs"))
      s$jawaban <- c(s$jawaban, s$pending); s$waktu <- c(s$waktu, w); s$pending <- NULL
      resp <- as.integer(s$jawaban == bank$kunci[s$urutan])
      est <- SKOR(s$urutan, resp)
      s$theta <- est$theta; s$se <- est$se
      perbarui_aktif(token, list(dijawab = length(s$jawaban), theta = est$theta, terakhir = Sys.time()))
      s$riwayat_theta <- c(s$riwayat_theta, est$theta); s$riwayat_se <- c(s$riwayat_se, est$se)
      alasan <- cat_alasan_berhenti(length(s$jawaban), est$theta, est$se, cfg$cat, nrow(bank))
      if (!is.null(alasan)) { selesaikan(alasan); return() }
      nxt <- cat_pilih_butir(est$theta, bank, s$urutan, D, cfg$cat$kontrol_paparan %||% 1,
                             unlist(cfg$cat$keseimbangan_konten), terlarang())
      s$urutan <- c(s$urutan, nxt); s$perm <- c(s$perm, list(perm_opsi(nxt)))
      s$posisi <- length(s$urutan); s$t_butir <- Sys.time()
      session$sendCustomMessage("gulirAtas", list())
    })

    # ---- Batas waktu ----
    observe({
      req(s$halaman == "tes")
      invalidateLater(1000)
      if (Sys.time() >= s$berakhir) isolate({ catat_waktu(); selesaikan("Waktu pengerjaan telah habis.") })
    })

    # ---- Menyelesaikan dan menyimpan ----
    selesaikan <- function(alasan) {
      if (s$halaman != "tes") return()
      if (mode == "CBT") {
        u <- s$urutan; resp <- as.integer(s$jawaban == bank$kunci[u])
        est <- SKOR_AKHIR(u, resp)
        jaw <- s$jawaban; th_r <- NA; se_r <- NA
      } else {
        u <- s$urutan[seq_along(s$jawaban)]; resp <- as.integer(s$jawaban == bank$kunci[u])
        # tahap akhir: estimasi ulang dengan metode_akhir (sama dengan theta terakhir bila metodenya sama)
        est <- if (length(u)) SKOR_AKHIR(u, resp) else SKOR(integer(0), integer(0))
        jaw <- s$jawaban; th_r <- s$riwayat_theta; se_r <- s$riwayat_se
      }
      if (mode == "CAT" && length(u)) K$paparan$catat_id(bank$id[u])
      if (is.na(est$theta)) {
        # Instrumen CBT belum dikalibrasi: theta dan skor diisi setelah
        # administrator menjalankan Kalibrasi IRT (inti/kalibrasi.R)
        skor100 <- NA_real_; skor <- NA_real_
      } else {
        skor <- skala_laporan(est$theta, cfg$skor)
        skor100 <- skala_laporan(est$theta, list(jenis = "0-100"))
      }
      durasi <- round(as.numeric(difftime(Sys.time(), s$mulai, units = "secs")))
      ringkas <- data.frame(id_sesi = s$id_sesi, waktu_mulai = format(s$mulai, "%Y-%m-%d %H:%M:%S"),
        waktu_selesai = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
        nomor_peserta = s$peserta$nomor, nama = s$peserta$nama, kelompok = s$peserta$kelompok %||% "", mode = mode,
        jumlah_soal = length(u), total_skor = sum(resp), theta = round(est$theta, 4),
        se = round(est$se, 4), skor_0_100 = skor100, skor_laporan = skor,
        durasi_detik = durasi, alasan_selesai = alasan)
      rinci <- if (length(u)) data.frame(id_sesi = s$id_sesi, nomor_peserta = s$peserta$nomor,
        nama = s$peserta$nama, urutan = seq_along(u),
        id_butir = bank$id[u], domain = bank$domain[u], jawaban = jaw, kunci = bank$kunci[u],
        benar = resp, ragu = if (mode == "CBT") s$ragu else NA,
        theta_setelah = if (mode == "CAT") round(th_r, 4) else NA,
        se_setelah = if (mode == "CAT") round(se_r, 4) else NA,
        waktu_detik = round(s$waktu[seq_along(u)], 1)) else NULL
      tryCatch(simpan_hasil(ringkas, rinci), error = function(e)
        showNotification(paste("Gagal menyimpan hasil:", conditionMessage(e)), type = "error", duration = NULL))
      s$ringkas <- list(alasan = alasan, skor = skor, n = length(u), benar = sum(resp))
      perbarui_aktif(token, list(status = "Selesai", dijawab = length(u), theta = est$theta, terakhir = Sys.time()))
      s$halaman <- "selesai"
      session$sendCustomMessage("hentiTimer", list())
    }
  }
}
