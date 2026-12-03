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
