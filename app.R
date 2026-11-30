# =====================================================================
# app.R  -  Titik jalan aplikasi CBT/CAT
# Cara menjalankan: buka proyek ini di RStudio/Positron, buka berkas ini,
# lalu klik tombol "Run App". Atau ketik di Console:  shiny::runApp()
# Bagian yang boleh diubah HANYA ada di folder ubah-di-sini/
# =====================================================================
library(shiny)
source("inti/irt.R", encoding = "UTF-8")
source("inti/muat.R", encoding = "UTF-8")
source("inti/data.R", encoding = "UTF-8")
source("inti/skor.R", encoding = "UTF-8")
source("inti/kalibrasi.R", encoding = "UTF-8")
source("inti/tampilan.R", encoding = "UTF-8")
source("inti/admin.R", encoding = "UTF-8")
source("inti/server.R", encoding = "UTF-8")
dir.create("hasil", showWarnings = FALSE)
dir.create("data", showWarnings = FALSE)

siap <- tryCatch({
  CFG  <- muat_pengaturan("ubah-di-sini/pengaturan.yml")
  BANK <- muat_soal(CFG)
  addResourcePath("gambar", normalizePath("ubah-di-sini/gambar"))
  TRUE
}, error = function(e) conditionMessage(e))

if (isTRUE(siap)) {
  shinyApp(ui = ui_utama(CFG), server = buat_server(CFG, BANK))
} else {
  message(siap)
  shinyApp(
    ui = fluidPage(tags$link(rel = "stylesheet", href = versi_berkas("gaya.css")),
      div(class = "wadah-sempit", div(class = "kartu",
        h2("Aplikasi belum dapat dijalankan"),
        p("Perbaiki hal berikut pada folder ubah-di-sini/, simpan, lalu jalankan ulang aplikasi:"),
        tags$pre(class = "pesan-galat", style = "white-space:pre-wrap", siap)))),
    server = function(input, output, session) {})
}
