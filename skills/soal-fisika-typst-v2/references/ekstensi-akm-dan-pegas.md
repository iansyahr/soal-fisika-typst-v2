# Ekstensi: Soal Model AKM, Pembahasan di Akhir Halaman & Helper Pegas

Gunakan pola berikut **di dalam file dokumen** (tanpa mengubah `gaya-soal.typ`) saat pengguna meminta format Pilihan Ganda Kompleks, Benar–Salah, pembahasan dikumpulkan di halaman akhir, atau ilustrasi pegas.

## 1. Helper Ilustrasi Pegas & Penahan (Typst Bawaan)

Letakkan setelah `#import "gaya-soal.typ": *`:

```typst
#let pegas-v(x, y1, y2, n: 6, amp: 7, w: 0.9pt) = {
  let dy = y2 - y1
  let lead = calc.min(8, dy * 0.15)
  let span = dy - 2 * lead
  let step = span / n
  let pts = ((x, y1), (x, y1 + lead))
  for i in range(n) {
    let ya = y1 + lead + i * step
    pts.push((x - amp, ya + 0.25 * step))
    pts.push((x + amp, ya + 0.75 * step))
  }
  pts.push((x, y2 - lead))
  pts.push((x, y2))
  jalur(pts, w: w)
}

#let pegas-h(x1, x2, y, n: 6, amp: 7, w: 0.9pt) = {
  let dx = x2 - x1
  let lead = calc.min(8, dx * 0.15)
  let span = dx - 2 * lead
  let step = span / n
  let pts = ((x1, y), (x1 + lead, y))
  for i in range(n) {
    let xa = x1 + lead + i * step
    pts.push((xa + 0.25 * step, y - amp))
    pts.push((xa + 0.75 * step, y + amp))
  }
  pts.push((x2 - lead, y))
  pts.push((x2, y))
  jalur(pts, w: w)
}

#let pegas-miring(a, b, n: 6, amp: 6, w: 0.9pt) = {
  let dx = b.at(0) - a.at(0)
  let dy = b.at(1) - a.at(1)
  let L = calc.sqrt(dx * dx + dy * dy)
  let ux = dx / L
  let uy = dy / L
  let nx = -uy
  let ny = ux
  let lead = calc.min(8, L * 0.15)
  let span = L - 2 * lead
  let step = span / n
  let pt(s, off) = (a.at(0) + s * ux + off * nx, a.at(1) + s * uy + off * ny)
  let pts = (a, pt(lead, 0))
  for i in range(n) {
    let sa = lead + i * step
    pts.push(pt(sa + 0.25 * step, amp))
    pts.push(pt(sa + 0.75 * step, -amp))
  }
  pts.push(pt(L - lead, 0))
  pts.push(b)
  jalur(pts, w: w)
}

#let atap(x1, x2, y) = {
  ln((x1, y), (x2, y), w: 1.2pt)
  for x in range(int(x1) + 2, int(x2) - 4, step: 10) {
    ln((x, y), (x + 6, y - 8), w: 0.5pt)
  }
}

#let dinding-kiri(x, y1, y2) = {
  ln((x, y1), (x, y2), w: 1.2pt)
  for y in range(int(y1) + 2, int(y2) - 4, step: 10) {
    ln((x, y), (x - 8, y + 6), w: 0.5pt)
  }
}
```

## 2. Helper Soal AKM (PG, PGK, Benar–Salah) & Pembahasan di Akhir

Tetap hemat tinta (tanpa latar abu-abu/blok warna) dan memanfaatkan `_bagian`, `langkah`, dan `jawaban` dari `gaya-soal.typ`:

```typst
#let subbagian(judul, petunjuk) = block(width: 100%, sticky: true, above: 1.3em, below: 0.55em, {
  text(size: 11pt, weight: "bold", judul)
  v(0.15em)
  line(length: 100%, stroke: 0.5pt + luma(100))
  if petunjuk != none {
    v(0.2em)
    text(size: 9pt, style: "italic", petunjuk)
  }
})

#let butir-pg(no, gambar: none, pilihan: (), kolom-pilihan: 1, pertanyaan) = {
  block(width: 100%, breakable: false, above: 1.05em, below: 0.75em, grid(
    columns: (auto, 1fr),
    column-gutter: 0.45em,
    strong[#no.],
    {
      pertanyaan
      if gambar != none { v(0.4em); align(center, gambar) }
      if pilihan.len() > 0 {
        v(0.35em)
        pad(left: 1.2em, block(breakable: false, grid(
          columns: (1fr,) * kolom-pilihan,
          row-gutter: 0.4em,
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
}

#let _kotak-cek = box(width: 0.72em, height: 0.72em, stroke: 0.6pt, baseline: 12%)

#let butir-pgk(no, gambar: none, pernyataan: (), pertanyaan) = {
  block(width: 100%, breakable: false, above: 1.05em, below: 0.75em, grid(
    columns: (auto, 1fr),
    column-gutter: 0.45em,
    strong[#no.],
    {
      pertanyaan
      if gambar != none { v(0.4em); align(center, gambar) }
      if pernyataan.len() > 0 {
        v(0.4em)
        block(breakable: false, grid(
          columns: (auto, auto, 1fr),
          row-gutter: 0.4em,
          column-gutter: 0.4em,
          ..pernyataan.enumerate().map(((i, p)) => (
            _kotak-cek,
            [(#(i + 1))],
            p,
          )).flatten(),
        ))
      }
    },
  ))
}

#let butir-bs(no, gambar: none, pernyataan: (), pertanyaan) = {
  block(width: 100%, breakable: false, above: 1.05em, below: 0.75em, grid(
    columns: (auto, 1fr),
    column-gutter: 0.45em,
    strong[#no.],
    {
      pertanyaan
      if gambar != none { v(0.4em); align(center, gambar) }
      if pernyataan.len() > 0 {
        v(0.4em)
        set text(size: 0.94em)
        table(
          columns: (1fr, 1.8em, 1.8em),
          stroke: 0.45pt + luma(90),
          inset: (x: 4pt, y: 4pt),
          align: (left, center + horizon, center + horizon),
          [*Pernyataan*], [*B*], [*S*],
          ..pernyataan.enumerate().map(((i, p)) => (
            [(#(i + 1)) #p], [], [],
          )).flatten(),
        )
      }
    },
  ))
}

#let bahas(no, diketahui: (), ditanya: (), rumus: (), kunci-teks: none, jawab) = {
  block(width: 100%, sticky: true, above: 1.05em, below: 0.45em, grid(
    columns: (auto, 1fr),
    column-gutter: 0.5em,
    align: horizon,
    text(size: 8.5pt, weight: "bold", tracking: 0.7pt)[PEMBAHASAN #no],
    line(length: 100%, stroke: 0.4pt + luma(120)),
  ))
  block(width: 100%, breakable: true, above: 0em, below: 0em, {
    set text(size: 0.865em)
    if diketahui.len() > 0 { _bagian("Diketahui", diketahui); v(0.4em) }
    if ditanya.len() > 0 { _bagian("Ditanya", ditanya); v(0.4em) }
    if rumus.len() > 0 { _bagian("Rumus", rumus); v(0.4em) }
    v(0.35em)
    block(sticky: true, above: 0em, below: 0.5em, strong[Jawab:])
    jawab
    if kunci-teks != none { jawaban(kunci-teks) }
  })
}
```

Untuk memulai bagian pembahasan di halaman baru (lebar 2 kolom):

```typst
#pagebreak()

#place(top + center, float: true, scope: "parent", clearance: 0.9em, block(width: 100%, {
  align(center, text(size: 11.5pt, weight: "bold", tracking: 1pt)[KUNCI JAWABAN DAN PEMBAHASAN])
  v(0.25em)
  line(length: 100%, stroke: 0.8pt)
}))
```
