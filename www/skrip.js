// Skrip tampilan: timer, pilihan jawaban, ukuran huruf (JANGAN DIUBAH)
var cbtTimer = null, cbtAkhir = null, cbtUkuran = 0;
function pilihOpsi(huruf) {
  Shiny.setInputValue('pilih', {opsi: huruf, n: Math.random()}, {priority: 'event'});
}
function ubahHuruf(arah) {
  cbtUkuran = Math.max(-1, Math.min(3, cbtUkuran + arah));
  terapkanHuruf();
}
function terapkanHuruf() {
  var el = document.getElementById('isi_soal');
  if (el) el.style.fontSize = (17 + cbtUkuran * 2) + 'px';
}
function tulisWaktu() {
  var el = document.getElementById('sisa_waktu');
  if (!el || cbtAkhir === null) return;
  var s = Math.max(0, Math.round((cbtAkhir - Date.now()) / 1000));
  var j = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), d = s % 60;
  el.textContent = String(j).padStart(2, '0') + ':' + String(m).padStart(2, '0') + ':' + String(d).padStart(2, '0');
  var pil = el.parentElement;
  if (pil) pil.classList.toggle('waktu-kritis', s <= 300);
}
$(document).on('shiny:connected', function () {
  Shiny.addCustomMessageHandler('mulaiTimer', function (m) {
    cbtAkhir = Date.now() + m.sisa * 1000;
    if (cbtTimer) clearInterval(cbtTimer);
    cbtTimer = setInterval(tulisWaktu, 500);
    window.onbeforeunload = function () { return 'Tes sedang berlangsung. Yakin ingin meninggalkan halaman?'; };
  });
  Shiny.addCustomMessageHandler('hentiTimer', function (m) {
    if (cbtTimer) clearInterval(cbtTimer);
    cbtAkhir = null; window.onbeforeunload = null;
  });
  Shiny.addCustomMessageHandler('gulirAtas', function (m) { window.scrollTo({top: 0, behavior: 'smooth'}); });
});
// Rumus matematika: tulis \( ... \) untuk rumus di dalam kalimat, \[ ... \] atau $$ ... $$ untuk rumus tersendiri
function renderRumus(el) {
  if (!window.renderMathInElement || !el) return;
  renderMathInElement(el, {
    delimiters: [{left: '$$', right: '$$', display: true}, {left: '\\[', right: '\\]', display: true},
                 {left: '\\(', right: '\\)', display: false}],
    throwOnError: false, ignoredClasses: ['tanpa-rumus']
  });
}
$(document).on('shiny:value', function (e) {
  setTimeout(function () {
    if (e.name === 'panel_soal') terapkanHuruf();
    var el = document.getElementById(e.name); renderRumus(el || document.body);
  }, 0);
});
$(document).on('shown.bs.modal', function (e) { renderRumus(e.target); });
$(document).on('draw.dt', function (e) { renderRumus(e.target); });

// Panel administrator: pindah menu sidebar dan buka/tutup sidebar di layar kecil
function admMenu(el) {
  document.querySelectorAll('.menu-item').forEach(function (m) { m.classList.remove('aktif'); });
  el.classList.add('aktif');
  document.getElementById('adm_judul').textContent = el.dataset.judul;
  document.getElementById('adm_ket').textContent = el.dataset.ket;
  Shiny.setInputValue('adm_menu', el.dataset.menu, {priority: 'event'});
  admSidebar(false); window.scrollTo(0, 0);
}
function admSidebar(buka) {
  var s = document.getElementById('sidebar');
  if (s) s.classList.toggle('buka', buka);
}
