# =====================================================================
# inti/skor.R  -  Penskoran kemampuan peserta dengan mirt::fscores()
# pada model IRT yang SEMUA parameternya ditetapkan (fixed) dari bank soal.
# (JANGAN DIUBAH)
#
# Rujukan dokumentasi:
# - Model berparameter tetap dibuat dengan generate.mirt_object() dari
#   paket mirtCAT (Chalmers, 2016), seperti dianjurkan contoh ?simdata
#   pada paket mirt. Kolom: a1, d, g (g pada skala peluang).
# - fscores(response.pattern = ...) menerima NA untuk butir yang tidak
#   diberikan, sama seperti yang dilakukan mirtCAT saat CAT berjalan.
# - mirt memakai parameterisasi slope-intercept: a1 = D*a dan d = -D*a*b
#   (sebaliknya b = -d/a1).
# =====================================================================

buat_model_mirt <- function(bank, D = 1) {
  for (p in c("mirt", "mirtCAT"))
    if (!requireNamespace(p, quietly = TRUE))
      stop("Paket ", p, " belum terpasang. Jalankan: source(\"pasang_paket.R\")", call. = FALSE)
  pars <- data.frame(a1 = D * bank$a, d = -D * bank$a * bank$b, g = bank$c)
  mirtCAT::generate.mirt_object(pars, itemtype = "3PL")
}

# Membuat fungsi penskor. Pemakaian:  skor(indeks_butir, respons_0_1) -> list(theta, se)
# Metode estimasi untuk tahap akhir (Magis dkk., 2017, Subbab 3.6.5):
# boleh berbeda dari metode selama tes, misalnya EAP selama tes lalu ML/WLE
# untuk skor akhir. "sama" berarti memakai metode_estimasi.
metode_akhir <- function(cfg) {
  m <- toupper(trimws(as.character(cfg$irt$metode_akhir %||% "SAMA")[1]))
  if (is.na(m) || !nzchar(m) || m == "SAMA") toupper(cfg$irt$metode_estimasi %||% "EAP") else m
}

buat_penskor <- function(bank, cfg, metode = NULL) {
  # Instrumen CBT yang belum dikalibrasi: theta belum dapat dihitung (NA).
  # Theta diisi setelah Kalibrasi IRT (inti/kalibrasi.R) menskor ulang semua sesi.
  if (!punya_parameter(bank)) return(function(indeks, respons) list(theta = NA_real_, se = NA_real_))
  D <- cfg$irt$konstanta_D %||% 1
  metode <- toupper(metode %||% cfg$irt$metode_estimasi %||% "EAP")
  if (!metode %in% c("EAP", "MAP", "ML", "WLE"))
    stop("irt > metode_estimasi dan metode_akhir harus salah satu dari EAP, MAP, ML, WLE (metode_akhir juga boleh \"sama\").", call. = FALSE)
  mod <- buat_model_mirt(bank, D)
  n <- nrow(bank)
  function(indeks, respons) {
    if (length(indeks) == 0) return(list(theta = 0, se = 1))
    pola <- matrix(NA_real_, nrow = 1, ncol = n)
    pola[1, indeks] <- respons
    m <- metode
    # ML/WLE tidak terdefinisi bila semua jawaban benar atau semua salah;
    # seperti mirtCAT, pakai MAP untuk pola seperti itu
    if (m %in% c("ML", "WLE") && length(unique(respons)) < 2) m <- "MAP"
    fs <- suppressWarnings(mirt::fscores(mod, method = m, response.pattern = pola,
                                         full.scores.SE = TRUE, verbose = FALSE))
    th <- unname(fs[1, "F1"]); se <- unname(fs[1, "SE_F1"])
    if (!is.finite(se)) se <- 99
    list(theta = th, se = se)
  }
}
