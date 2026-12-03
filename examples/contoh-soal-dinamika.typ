#import "gaya-soal.typ": *

// Helper pegas vertikal & atap (dari references/ekstensi-akm-dan-pegas.md)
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

#let atap(x1, x2, y) = {
  ln((x1, y), (x2, y), w: 1.2pt)
  for x in range(int(x1) + 2, int(x2) - 4, step: 10) {
    ln((x, y), (x + 6, y - 8), w: 0.5pt)
  }
}

// Ilustrasi 1: Balok di lantai licin
#let gambar-balok() = kanvas(240, 95, atas: 32, {
  ln((5, 70), (235, 70), w: 1.2pt)
  arsir(10, 230, 70)
  rct(70, 38, 52, 32, fill: biru)
  txt((96, 54), [5 kg], size: 9pt)
  panah((122, 54), (190, 54), w: 1.5pt)
  txt((156, 44), $F = 30 "N"$)
  txt((38, 54), $v_0 = 0$)
  txt((120, 88), text(style: "italic")[lantai licin], size: 8pt)
})

// Ilustrasi 2: Pegas vertikal sebelum dan sesudah diberi beban
#let gambar-pegas() = kanvas(240, 110, atas: 4, {
  atap(26, 206, 16)
  // Posisi awal (tanpa beban)
  pegas-v(54, 16, 52, n: 5, amp: 6)
  txt((54, 64), text(style: "italic")[tanpa beban], size: 7.5pt)
  // Posisi setimbang (dengan beban)
  pegas-v(158, 16, 74, n: 5, amp: 6)
  txt((172, 44), $k = 400 "N/m"$, a: "l", size: 8pt)
  rct(131, 74, 54, 28, fill: biru)
  txt((158, 88), $m = 2 "kg"$, size: 8.5pt)
  // Garis bantu ukur pertambahan panjang Delta x
  ln((60, 52), (124, 52), w: 0.6pt, dash: "dotted")
  ln((110, 74), (128, 74), w: 0.6pt, dash: "dotted")
  panah((118, 52), (118, 74), w: 0.9pt, dua: true)
  txt((112, 63), $Delta x$, a: "r", size: 8.5pt)
})

#show: template.with(
  judul: "Dinamika & Energi",
  tanggal: "Desember 2026",
)

#soal(
  diketahui: ($m = 5 "kg"$, $F = 30 "N"$, [$v_0 = 0$ (mula-mula diam)]),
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
  kolom-pilihan: 2,
)[
  Sebuah balok bermassa 5~kg mula-mula diam di atas lantai licin ditarik gaya mendatar 30~N seperti gambar. Percepatan balok adalah~...
][
  #langkah[Menghitung percepatan:]
  $ a = F / m = 30 / 5 = 6 thin "m/s"^2 $
]

#soal(
  diketahui: ($k = 400 "N/m"$, $m = 2 "kg"$, $g = 10 thin "m/s"^2$),
  ditanya: ([Pertambahan panjang pegas $(Delta x)$],),
  rumus: ($F = k Delta x$, $w = m g$),
  gambar: gambar-pegas(),
  pilihan: (
    [$2 "cm"$],
    [$4 "cm"$],
    [$5 "cm"$],
    [$8 "cm"$],
    [$20 "cm"$],
  ),
  kunci: "C",
  kolom-pilihan: 2,
)[
  Sebuah pegas vertikal dengan konstanta #box[400~N/m] digantungi beban bermassa 2~kg ($g = 10 thin "m/s"^2$). Pertambahan panjang pegas saat setimbang adalah~...
][
  #langkah[Gaya berat beban:]
  $ w = m g = 2 dot 10 = 20 "N" $

  #langkah[Pertambahan panjang pegas:]
  $ Delta x = w / k = 20 / 400 = 0","05 "m" = 5 "cm" $
]

#soal(
  diketahui: ($m = 2 "kg"$, $h = 20 "m"$, $g = 10 thin "m/s"^2$, [$v_0 = 0$ (jatuh bebas)]),
  ditanya: ([Kecepatan tepat sebelum menyentuh tanah $(v)$],),
  rumus: ($E_(p 1) + E_(k 1) = E_(p 2) + E_(k 2)$,),
)[
  Sebuah benda bermassa 2~kg dijatuhkan bebas dari ketinggian 20~m ($g = 10 thin "m/s"^2$). Tentukan kecepatan benda tepat sebelum menyentuh tanah!
][
  #langkah[Kekekalan energi mekanik:]
  $ m g h + 0 = 0 + 1/2 m v^2 $
  $ v = sqrt(2 g h) = sqrt(2 dot 10 dot 20) = sqrt(400) = 20 "m/s" $

  #jawaban[Jadi, kecepatan benda tepat sebelum menyentuh tanah adalah $20 "m/s"$.]
]

#soal(
  diketahui: ($W = 1.800 "J"$, $t = 1 "menit" = 60 "s"$),
  ditanya: ([Daya rata-rata motor $(P)$],),
  rumus: ($P = W / t$,),
  pilihan: (
    [$15 "W"$],
    [$18 "W"$],
    [$25 "W"$],
    [$30 "W"$],
    [$180 "W"$],
  ),
  kunci: "D",
  kolom-pilihan: 2,
)[
  Sebuah motor listrik melakukan usaha sebesar 1.800~J selama 1~menit. Daya rata-rata motor listrik tersebut adalah~...
][
  $ P = W / t = 1.800 / 60 = 30 "W" $
]
