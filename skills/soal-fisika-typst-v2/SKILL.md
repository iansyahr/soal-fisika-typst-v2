---
name: "soal-fisika-typst-v2"
description: "Ubah soal fisika (teks/foto/PDF) jadi dokumen Typst A4 2 kolom hemat tinta (nomor gantung, label PEMBAHASAN bergaris), lalu compile ke PDF. Versi utama; soal-fisika-typst hanya jika diminta desain lama."
---

# Soal Fisika → Dokumen Typst (PDF) · v2 hemat tinta

Pengguna memberi soal-soal fisika (teks, foto, atau PDF). Tugasnya: kerjakan tiap soal, susun menjadi dokumen Typst bergaya tetap (A4, 2 kolom, Liberation Serif, kop 3 kotak, gaya "Label Sebaris" yang hemat tinta, ilustrasi pendukung), lalu compile ke PDF. Balas dalam bahasa Indonesia yang sederhana.

Skill ini adalah versi utama. Skill `soal-fisika-typst` (legacy: soal dalam kotak abu-abu dengan tab "Soal 1") dipakai hanya jika pengguna meminta desain lama. Untuk pembahasan soal biasa di chat (tanpa dokumen), pakai skill `pembahasan-soal-fisika`.

## Tampilan (sudah diatur oleh `gaya-soal.typ`)

- Nomor soal tebal menggantung di kiri ("1."), lalu teks soal, gambar, dan opsi A–E sejajar di sebelahnya. Tanpa kotak dan tanpa latar.
- Di bawah soal: label **PEMBAHASAN** (kapital, tebal, renggang) diikuti garis rambut abu-abu sampai tepi kolom.
- Pembahasan berhuruf lebih kecil (±9,5pt): Diketahui, Ditanya, Rumus (opsional), Jawab, lalu kotak bergaris tipis "Jawaban yang benar" (pilihan ganda) atau kesimpulan "Jadi, ..." (uraian).
- **Hemat tinta:** jangan menambah latar abu-abu, blok warna, atau kotak di sekeliling soal. Satu-satunya kotak adalah kotak jawaban bergaris tipis.

## Langkah 1: siapkan file gaya

Tulis file `gaya-soal.typ` di folder kerja dengan Write, **persis** seperti isi di bawah (jangan diubah, jangan diringkas). Logo bunga myosotis sudah tertanam di dalamnya, jadi tidak perlu file SVG atau aset lain. Jika `gaya-soal.typ` dari skill ini sudah ada di folder kerja pada sesi yang sama, pakai yang sudah ada.

```typst
// ============================================================
//  SOAL & PEMBAHASAN FISIKA · gaya "Label Sebaris"
//  A4 · 2 kolom · Liberation Serif · hemat tinta
// ============================================================

#let font-utama = "Liberation Serif"
#let font-rumus = ("STIX Two Math", "New Computer Modern Math")
#let nomor-soal = counter("nomor-soal")

// ---------- Logo bunga myosotis (SVG tertanam) ----------
#let _kelopak = range(5).map(i => "<ellipse cx='50' cy='27' rx='15' ry='18' transform='rotate(" + str(i * 72) + " 50 50)'/>").join()
#let _urat = range(5).map(i => "<path d='M50 38 L50 22' transform='rotate(" + str(i * 72) + " 50 50)'/>").join()
#let _svg-logo = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><g stroke='#2f6fb0' stroke-width='1.6' stroke-linejoin='round'><g fill='#7db7ee'>" + _kelopak + "</g><g fill='none' stroke='#4f95d6' stroke-width='1.1' stroke-linecap='round'>" + _urat + "</g><circle cx='50' cy='50' r='10.5' fill='#ffffff' stroke='#9cc9f2' stroke-width='1'/><circle cx='50' cy='50' r='5.2' fill='#f7c935' stroke='#c9961a' stroke-width='1'/></g><circle cx='48.3' cy='48.3' r='1.3' fill='#fff3b0'/></svg>"
#let logo-myosotis(tinggi: 1cm) = image(bytes(_svg-logo), format: "svg", height: tinggi)

// ---------- Alat gambar (fitur bawaan Typst) ----------
// Koordinat dalam unit, (0,0) di kiri atas, sumbu y ke bawah.
#let U = 0.27mm
#let biru = rgb("#dfeaf7")
#let air = rgb("#bcd9f5")
#let _pt(p) = (p.at(0) * U, p.at(1) * U)

#let ln(a, b, w: 0.9pt, dash: none, color: black) = place(top + left, line(
  start: _pt(a), end: _pt(b),
  stroke: (thickness: w, paint: color, dash: dash, cap: "round"),
))
#let jalur(pts, w: 0.9pt, color: black) = {
  for i in range(pts.len() - 1) { ln(pts.at(i), pts.at(i + 1), w: w, color: color) }
}
#let pgn(pts, fill: none, w: 0.9pt, dash: none, color: black) = place(top + left, polygon(
  fill: fill,
  stroke: if w == 0pt { none } else { (thickness: w, paint: color, dash: dash) },
  ..pts.map(_pt),
))
#let rct(x, y, w, h, fill: none, lw: 0.9pt, r: 0, dash: none) = place(top + left, dx: x * U, dy: y * U, rect(
  width: w * U, height: h * U, fill: fill, radius: r * U,
  stroke: if lw == 0pt { none } else { (thickness: lw, dash: dash) },
))
#let cir(c, r, fill: none, lw: 0.9pt, dash: none) = place(top + left, dx: (c.at(0) - r) * U, dy: (c.at(1) - r) * U, circle(
  radius: r * U, fill: fill, inset: 0pt,
  stroke: if lw == 0pt { none } else { (thickness: lw, dash: dash) },
))
// Teks/rumus di titik p. a: "c" tengah, "l" mulai dari titik, "r" berakhir di titik
#let txt(p, body, a: "c", size: 8.5pt) = context {
  let t = text(size: size, body)
  let m = measure(t)
  let geser = if a == "c" { -m.width / 2 } else if a == "r" { -m.width } else { 0pt }
  place(top + left, dx: p.at(0) * U + geser, dy: p.at(1) * U - m.height / 2, t)
}
#let panah(a, b, w: 1.1pt, dua: false) = {
  let dx = b.at(0) - a.at(0)
  let dy = b.at(1) - a.at(1)
  let n = calc.sqrt(dx * dx + dy * dy)
  let ux = dx / n
  let uy = dy / n
  let hl = 7
  let hw = 2.8
  let kepala(tip, sx, sy) = {
    let bx = tip.at(0) + sx * hl
    let by = tip.at(1) + sy * hl
    pgn((tip, (bx - sy * hw, by + sx * hw), (bx + sy * hw, by - sx * hw)), fill: black, w: 0pt)
  }
  let a2 = if dua { (a.at(0) + ux * hl * 0.8, a.at(1) + uy * hl * 0.8) } else { a }
  let b2 = (b.at(0) - ux * hl * 0.8, b.at(1) - uy * hl * 0.8)
  ln(a2, b2, w: w)
  kepala(b, -ux, -uy)
  if dua { kepala(a, ux, uy) }
}
#let arsir(x1, x2, y, tinggi: 8) = {
  for x in range(x1, x2, step: 10) { ln((x + 6, y), (x, y + tinggi), w: 0.5pt) }
}
// atas: ruang kosong di sisi atas kanvas yang dipotong (unit)
#let kanvas(w, h, atas: 0, body) = box(
  width: w * U,
  height: (h - atas) * U,
  place(top + left, dy: -atas * U, box(width: w * U, height: h * U, body)),
)

// ---------- Bagian pembahasan ----------
#let jawaban(isi) = block(width: 100%, stroke: 0.5pt, inset: 5pt, radius: 2pt, above: 0.7em, below: 0.2em, {
  set par(justify: false)
  isi
})
#let langkah(judul) = block(sticky: true, above: 0.6em, below: 0.6em, strong(judul))
#let _bagian(label, items) = block(breakable: false, grid(
  columns: (5.6em, 1fr),
  column-gutter: 0.3em,
  strong(label + ":"),
  {
    set par(justify: false)
    stack(dir: ttb, spacing: 0.9em, ..items)
  },
))

// ---------- Satu soal ----------
//  #soal(diketahui: (...), ditanya: (...), rumus: (...), gambar: ..., pilihan: (...), kunci: "B")[Teks soal][Pembahasan]
#let soal(
  diketahui: (),
  ditanya: (),
  rumus: (),
  gambar: none,      // ilustrasi di bawah teks soal
  pilihan: none,     // array opsi A, B, C, ...; none = soal uraian
  kunci: none,       // huruf kunci, mis. "C"
  kolom-pilihan: 1,  // 2 = opsi pendek dibuat 2 kolom
  pertanyaan,
  jawab,
) = {
  nomor-soal.step()

  // Nomor gantung + teks soal, gambar, opsi (tidak terpotong antar kolom)
  block(width: 100%, breakable: false, sticky: true, above: 1.6em, below: 0.9em, grid(
    columns: (auto, 1fr),
    column-gutter: 0.45em,
    context strong(nomor-soal.display() + [.]),
    {
      pertanyaan
      if gambar != none {
        v(0.4em)
        align(center, gambar)
      }
      if pilihan != none {
        v(0.35em)
        pad(left: 1.4em, block(breakable: false, grid(
          columns: (1fr,) * kolom-pilihan,
          row-gutter: 0.45em,
          column-gutter: 0.5em,
          ..pilihan.enumerate().map(((i, p)) => grid(
            columns: (auto, 1fr),
            column-gutter: 0.4em,
            numbering("A.", i + 1),
            p,
          )),
        )))
      }
    },
  ))

  // PEMBAHASAN + garis rambut sampai tepi kolom
  block(width: 100%, sticky: true, above: 0em, below: 0.55em, grid(
    columns: (auto, 1fr),
    column-gutter: 0.5em,
    align: horizon,
    text(size: 8.5pt, weight: "bold", tracking: 0.7pt)[PEMBAHASAN],
    line(length: 100%, stroke: 0.4pt + luma(120)),
  ))

  // Pembahasan berhuruf lebih kecil (±9,5pt)
  block(width: 100%, breakable: true, above: 0em, below: 0em, {
    set text(size: 0.865em)
    if diketahui.len() > 0 { _bagian("Diketahui", diketahui); v(0.35em) }
    if ditanya.len() > 0 { _bagian("Ditanya", ditanya); v(0.35em) }
    if rumus.len() > 0 { _bagian("Rumus", rumus); v(0.35em) }
    v(0.45em)
    block(sticky: true, above: 0em, below: 0.6em, strong[Jawab:])
    jawab
    if pilihan != none and kunci != none {
      let idx = "ABCDEFGHIJ".position(kunci)
      jawaban[Jawaban yang benar: #strong(kunci). #pilihan.at(idx)]
    }
  })
}

// ---------- Kop 3 kotak: [logo] [jenis + judul] [mapel + kode] ----------
#let kop(logo: none, jenis: "", judul: "", mapel: none, kode: none) = {
  let kotak(isi) = block(width: 100%, height: 1.5cm, stroke: 1pt, inset: (x: 4pt, y: 3pt), align(center + horizon, isi))
  grid(
    columns: (3cm, 1fr, 2.5cm),
    column-gutter: 0.15cm,
    kotak(logo),
    kotak(stack(spacing: 0.3em, text(size: 9pt, upper(jenis)), text(size: 15pt, upper(judul)))),
    kotak(stack(spacing: 0.3em, ..(
      if mapel != none { text(size: 9pt, mapel) },
      if kode != none { text(size: 14pt, kode) },
    ).filter(x => x != none))),
  )
}

// ---------- Template utama ----------
#let template(
  jenis: "Soal Kuis",
  judul: "",
  mapel: "Fisika",
  kode: "F – 01",
  logo: auto,        // auto = bunga myosotis
  penyusun: "PZ",
  tanggal: none,
  ukuran-font: 11pt,
  body,
) = {
  set document(title: judul, author: if penyusun != none { penyusun } else { () })
  set page(
    paper: "a4",
    margin: (x: 1.5cm, top: 1.7cm, bottom: 2cm),
    columns: 2,
    footer: context align(center, text(size: 10pt, counter(page).display())),
  )
  set columns(gutter: 0.8cm)
  set text(font: font-utama, size: ukuran-font, lang: "id")
  set par(justify: true, leading: 0.6em, spacing: 0.8em)
  set math.equation(numbering: none)
  show math.equation: set text(font: font-rumus)
  show math.equation.where(block: true): set block(above: 0.6em, below: 0.6em)

  place(top + center, float: true, scope: "parent", clearance: 1em, block(width: 100%, {
    kop(
      logo: if logo == auto { logo-myosotis() } else { logo },
      jenis: jenis,
      judul: judul,
      mapel: mapel,
      kode: kode,
    )
    let info = (penyusun, tanggal).filter(x => x != none)
    if info.len() > 0 {
      v(0.35em)
      align(right, text(size: 9pt, style: "italic", info.join(" · ")))
    }
  }))

  body
}
```

## Preferensi tetap pengguna (pakai sebagai default)

- Kertas A4, **2 kolom**, font **Liberation Serif** (sudah diatur, tidak perlu memberi tahu pengguna soal font).
- Kop 3 kotak: kiri = logo bunga myosotis (tanpa slogan/tagline), tengah = jenis dokumen + judul, kanan = mapel + kode. Default di template: `jenis: "Soal Kuis"`, `mapel: "Fisika"`, `kode: "F – 01"`, `penyusun: "PZ"`, logo otomatis. Cukup isi:
  - `judul`: dari topik soal (mis. "GGL Induksi").
  - `tanggal`: bulan dan tahun sekarang dalam bahasa Indonesia (ambil dari tool waktu, mis. "November 2026").
  - Ubah `jenis` atau `kode` hanya jika pengguna menyebutnya.
- **Tanpa judul topik/bab** di badan dokumen.
- Nomor halaman hanya angka (sudah diatur).
- Format pembahasan tetap: **Diketahui, Ditanya, Rumus (opsional), Jawab**. Untuk pilihan ganda: opsi A–E + kotak "Jawaban yang benar" (otomatis dari `kunci`).
- Ilustrasi digambar dengan **fitur bawaan Typst** (lihat Ilustrasi). **Jangan pakai SVG untuk ilustrasi soal dan jangan pakai CeTZ.**
- Hasil akhir: **PDF**, file `.typ` dokumen, dan `gaya-soal.typ` (dokumen membutuhkannya untuk di-compile ulang).

## Alur kerja

1. **Baca soal.** Catat jumlah soal, ada pilihan jawaban atau tidak, dan apakah kunci diberikan. Dari foto/PDF, baca teliti; angka yang ambigu diambil tafsiran paling masuk akal dan disebutkan di pesan akhir.
2. **Siapkan file:** tulis `gaya-soal.typ` (Langkah 1), lalu pasang typst jika belum ada (lihat Compile).
3. **Kerjakan tiap soal** dengan teliti. Verifikasi angka (Python singkat jika perlu; gabungkan semua soal dalam satu skrip). Jika kunci dari pengguna berbeda dengan hasil hitungan, pakai hasil yang benar dan laporkan perbedaannya.
   - Soal tanpa opsi → soal uraian (jangan isi `pilihan`/`kunci`).
   - Soal dengan opsi → isi `pilihan` (array) dan `kunci` (huruf). Jika pengguna meminta soal uraian dijadikan pilihan ganda: buat 5 opsi, pengecoh dari kesalahan umum (lupa konversi satuan, lupa faktor, salah rumus), dan sebar posisi kunci.
4. **Putuskan ilustrasi.** Beri `gambar:` pada soal yang punya situasi fisis. Soal murni hitungan rumus tidak perlu gambar. Buat fungsi gambar di file dokumen; angka di label gambar harus sama dengan angka di soal.
5. **Tulis file dokumen** (mis. `soal-<topik>.typ`) sekali jalan dengan Write, lalu compile.
6. **Periksa hasil** (lihat Pemeriksaan). **Perbaiki dengan Edit pada bagian yang salah saja**, jangan menulis ulang seluruh file. Compile ulang.
7. **Kirim** PDF, file `.typ` dokumen, dan `gaya-soal.typ` dengan SendUserFile. Pesan akhir singkat: jumlah soal/halaman, catatan asumsi, dan perbedaan kunci (jika ada).

## Kerangka dokumen

```typst
#import "gaya-soal.typ": *

// Fungsi gambar khusus dokumen ini (contoh lengkap ada di bagian Ilustrasi)
#let gambar-balok() = kanvas(240, 95, atas: 32, { /* ... */ })

#show: template.with(
  judul: "Hukum Newton",
  tanggal: "November 2026",
)

// Pilihan ganda + ilustrasi
#soal(
  diketahui: ($m = 5 "kg"$, $F = 30 "N"$),
  ditanya: ([Percepatan balok $(a)$],),
  rumus: ($sum F = m a$,),
  gambar: gambar-balok(),
  pilihan: (
    [$3 thin "m/s"^2$],
    [$6 thin "m/s"^2$],
    [$25 thin "m/s"^2$],
    [$35 thin "m/s"^2$],
    [$150 thin "m/s"^2$],
  ),
  kunci: "B",
  kolom-pilihan: 2,   // 2 = opsi pendek dibuat 2 kolom
)[
  Sebuah balok bermassa 5~kg ditarik dengan gaya mendatar 30~N di atas lantai licin. Percepatan balok adalah ...
][
  #langkah[Percepatan:]
  $ a = F / m = 30 / 5 = 6 thin "m/s"^2 $
]

// Soal uraian: tanpa pilihan/kunci, tutup dengan #jawaban
#soal(
  diketahui: ($R = 12 thin Omega$, $V = 24 "V"$),
  ditanya: ([Kuat arus $(I)$],),
)[
  Teks soal ...
][
  $ I = V / R = 24 / 12 = 2 "A" $

  #jawaban[Jadi, kuat arus yang mengalir $2 "A"$.]
]
```

Catatan sintaks `#soal`: argumen bernama dulu (`diketahui`, `ditanya`, `rumus`, `gambar`, `pilihan`, `kunci`, `kolom-pilihan`), lalu dua blok konten: `[teks soal][pembahasan]`. Sub-judul langkah pakai `#langkah[Nama langkah:]`. Daftar yang hanya berisi **satu item wajib diberi koma di akhir**, mis. `ditanya: ([Kuat arus $(I)$],)`; tanpa koma compile gagal ("has no method `len`"). Item yang mencampur rumus dan teks dibungkus kurung siku: `[$v_0 = 0$ (mula-mula diam)]`.

Parameter `template.with(...)`: `judul`, `tanggal`, serta `jenis`, `mapel`, `kode`, `penyusun`, `logo` (`auto` = bunga myosotis), `ukuran-font` (default 11pt) yang sudah punya nilai default.

## Aturan menulis rumus (sintaks matematika Typst, bukan LaTeX)

- Subskrip/pangkat: `v_0`, `v_t`, `t^2`, `E_p`. Pecahan: `1/2`, `(a + b)/c`. Akar: `sqrt(400)`. Perkalian: `dot`. Panah: `=>`. Spasi lebar: `quad`.
- Huruf Yunani/simbol: `Delta T`, `epsilon` (BUKAN `varepsilon`), `lambda`, `Omega`, `theta`, `mu`, `rho`, `pi`, `sum F`.
- **Satuan selalu dalam tanda kutip**: `"kg"`, `"m/s"`, `"N"`, `"J"`, `"°C"`, `"J/kg°C"`.
- Satuan berpangkat perlu `thin` di depannya: `2 thin "m/s"^2`.
- **Koma desimal** di dalam rumus ditulis `0","2` (bukan `0,2`). Pemisah ribuan pakai titik: `50.400`.
- **Tanda kurung wajib pada pecahan**: di Typst math, `/` mengikat lebih kuat daripada `,` dan spasi. Pembilang/penyebut yang memuat koma desimal atau lebih dari satu token wajib dikurung: `(12","5) / 250`, `10 / (0","05)`, dan `F / (Delta x)`.
- Tampilkan konversi satuan di Diketahui, mis. `$m = 200 "g" = 0","2 "kg"$`.
- Tanda tanya jawaban: `$s = space ?$`.
- Tiap langkah hitung ditulis sebagai persamaan blok `$ ... $`: rumus → substitusi → hasil dengan satuan. Pada layout 2 kolom, pecah menjadi 2 baris jika memuat lebih dari satu `=>` atau `quad`, dan taruh keterangan teks panjang di luar `$ ... $` agar tidak meluber ke kolom sebelah.
- Di teks soal biasa, cetak tebal memakai satu bintang (`*tebal*`, bukan `**tebal**`), angka dan satuan disambung `~` (`30~N`, `5~kg`), serta satuan bergaris miring di kolom/tabel sempit dibungkus `#box[500~N/m]` atau `$500 "N/m"$` agar tidak patah di `/`.

## Ilustrasi (fitur bawaan Typst)

Semua alat gambar sudah ada di `gaya-soal.typ`. Buat fungsi gambar di file dokumen, setelah baris import:

`#let gambar-nama() = kanvas(W, H, atas: A, { ... })`

- Koordinat dalam "unit", (0,0) di kiri atas, sumbu y ke bawah. `U = 0.27mm`. Lebar maksimal sekitar 260 unit (±70 mm, muat di samping nomor soal); tinggi usahakan ≤ 120 unit.
- `ln(a, b, w:, dash:)` garis · `jalur(titik)` garis berurutan · `pgn(titik, fill:)` poligon · `rct(x, y, w, h, fill:, r:)` persegi · `cir(pusat, r, fill:)` lingkaran · `panah(a, b, dua: true/false)` anak panah · `arsir(x1, x2, y)` arsiran lantai/tanah · `txt(titik, konten, a: "c"/"l"/"r", size:)` label teks atau rumus.
- Tebal garis default 0.9pt; lantai/tanah 1.2pt; panah gaya 1.4–1.5pt; garis bantu ukur 0.6pt `dash: "dotted"`.
- `atas:` memotong ruang kosong di atas kanvas supaya tidak ada jarak berlebih di atas gambar.
- **Hemat tinta:** warna lembut `biru` (benda) atau `air` (air) hanya untuk benda utama yang kecil; bidang besar dibiarkan tanpa isi. Garis tepi tetap hitam.
- **Konsistensi & ruang label:** semua balok/beban utama wajib diberi `fill: biru` (terutama saat dikerjakan paralel dengan banyak subagent). Beri ruang cukup untuk label di dalam wadah/kotak: teks seperti `k = 600 N/m` (7,5–8,5pt) butuh ±50–55 unit, dan kotak beban berlabel `m = ... kg` minimal selebar 50–55 unit agar tidak mepet atau menabrak garis tepi.
- Benda "bayangan"/posisi akhir digambar putus-putus dengan `fill: none`.
- Label gambar memakai rumus Typst yang sama dengan soal (`$a = 2 thin "m/s"^2$`), dan angkanya harus sama dengan soal.

Contoh lengkap (balok di lantai licin):

```typst
#let gambar-balok() = kanvas(240, 95, atas: 32, {
  // Lantai
  ln((5, 70), (235, 70), w: 1.2pt)
  arsir(10, 230, 70)
  // Balok
  rct(70, 38, 50, 32, fill: biru)
  txt((95, 54), [5 kg], size: 9.5pt)
  // Gaya tarik
  panah((120, 54), (188, 54), w: 1.5pt)
  txt((154, 45), $F = 30 "N"$)
  // Keterangan
  txt((38, 54), $v_0 = 0$)
  txt((120, 89), text(style: "italic")[lantai licin], size: 8pt)
})
```

Setelah membuat gambar, **selalu render dan lihat hasilnya** (label tidak boleh bertabrakan atau keluar dari kanvas).

## Compile dan pemeriksaan

```bash
typst compile --font-path /data/data/com.termux/files/usr/share/fonts soal-topik.typ soal-topik.pdf
pdfinfo soal-topik.pdf | grep Pages
pdftoppm -r 90 -png soal-topik.pdf prev
```

Jika compile gagal, baca pesan galatnya saja, perbaiki baris yang disebut dengan Edit, lalu compile ulang.

Strategi pemeriksaan visual (hemat tanpa mengurangi ketelitian):

- **Putaran pertama:** lihat semua halaman di 90 DPI dengan Read untuk mengecek tata letak.
- **Halaman dengan ilustrasi atau label kecil:** render ulang halaman itu saja di 150 DPI, mis. `pdftoppm -r 150 -f 2 -l 2 -png soal-topik.pdf zoom`, untuk memastikan label, subskrip, dan angka terbaca.
- **Setelah perbaikan:** kumpulkan beberapa perbaikan dulu, lalu render ulang **hanya halaman yang berubah** (`-f N -l N`). Jika perbaikan menggeser tata letak ke halaman berikutnya, cek halaman itu juga.

Checklist:

- Kop rapi, logo bunga di tengah kotak kiri, tanpa slogan; "PZ · bulan tahun" di kanan bawah kop.
- Dua kolom, A4, nomor halaman hanya angka, teks memakai Liberation Serif.
- Tiap soal: nomor menggantung di kiri; teks, gambar, dan opsi A–E tidak terpotong antar kolom.
- Label PEMBAHASAN + garisnya tidak tertinggal sendirian di ujung kolom; pembahasan tampak berhuruf lebih kecil.
- Tidak ada latar abu-abu, blok warna, atau kotak tambahan selain kotak jawaban.
- "Jawab:" dan sub-judul langkah tidak tertinggal sendirian di ujung kolom; Diketahui/Ditanya/Rumus tidak terpotong antar kolom.
- Angka dan satuan di teks soal tidak terpisah baris.
- Gambar tidak melebihi lebar kolom, label tidak tumpang tindih.
- Angka pada rumus, hasil, opsi, kunci, dan gambar semuanya konsisten.
- Jika layout janggal, perbaiki (mis. kecilkan gambar, ubah `kolom-pilihan`) lalu compile ulang.

## Jebakan yang sudah diketahui

- `packages.typst.org` diblokir di sandbox, jadi `@preview/...` tidak bisa dipakai. Gambar harus dibuat dengan fitur bawaan.
- `txt` memakai `measure` untuk memusatkan label; jangan diganti dengan `move(dx: -50%)` (persentase dihitung terhadap wadah, bukan teks).
- Jangan menjalankan `rm` dengan variabel shell (mis. `rm -f $P/*`); pemeriksa keamanan menolaknya. Pakai path literal atau cukup beri nama file baru.
- File teks baru dibuat dengan Write, bukan heredoc Bash.
- Bagian soal (teks, gambar, opsi) tidak bisa terpotong antar kolom, jadi soal panjang bisa menyisakan ruang kosong di ujung kolom; itu wajar.
- Jangan mengubah `gaya-soal.typ` untuk satu dokumen; tambahan seperti gambar baru ditulis di file dokumen. Jika pengguna ingin mengubah desain secara permanen, tawarkan untuk memperbarui skill ini.
- Jika `gaya-soal.typ` di skill ini baru diperbarui, timpa file `gaya-soal.typ` lama yang sudah ada di folder kerja agar perbaikan tata letak ikut aktif.
- Untuk format **Pilihan Ganda Kompleks (kotak centang)**, **Pilihan Benar–Salah (tabel B/S)**, **pembahasan terpisah di halaman akhir**, serta **helper gambar pegas/dinding**, lihat [ekstensi-akm-dan-pegas.md](./references/ekstensi-akm-dan-pegas.md).
- Font utama selalu **Liberation Serif** (sudah ada di sandbox). Jika pengguna meng-compile `.typ` di komputernya sendiri dan Liberation Serif belum terpasang, sarankan memasangnya dulu agar hasilnya sama.
- Jangan menyalin logo/merek dari gambar contoh milik pihak lain; logo kop adalah bunga myosotis yang tertanam di `gaya-soal.typ`.