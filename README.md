# soal-fisika-typst-v2

Agent Skill untuk mengubah soal fisika (dari teks, foto, maupun PDF) menjadi dokumen **Typst** siap cetak berformat **A4 · 2 kolom · Liberation Serif · hemat tinta** (gaya *Label Sebaris*), lengkap dengan pembahasan terstruktur dan ilustrasi fisika bawaan Typst, lalu meng-compile-nya otomatis ke **PDF**.

## Preview Hasil

Contoh 1 halaman A4 yang dihasilkan langsung dari [`examples/contoh-soal-dinamika.typ`](examples/contoh-soal-dinamika.typ) ([lihat PDF](examples/contoh-soal-dinamika.pdf)):

<p align="center">
  <img src="assets/preview.png" alt="Preview hasil compile PDF soal fisika Typst v2" width="680">
</p>

## Fitur Utama

- **Tata letak hemat tinta (*Label Sebaris*)**: A4, 2 kolom, nomor soal tebal menggantung di kiri, tanpa kotak soal maupun blok latar abu-abu. Satu-satunya kotak hanyalah kotak jawaban bergaris tipis.
- **Kop 3 kotak siap pakai**: Logo bunga myosotis tertanam sebagai SVG di dalam `gaya-soal.typ` (tidak butuh file gambar eksternal), dipadukan dengan jenis dokumen, judul, mata pelajaran, kode, penyusun, dan tanggal.
- **Format pembahasan konsisten**: Label **PEMBAHASAN** diikuti garis rambut, berhuruf lebih kecil (±9,5pt), berisi *Diketahui*, *Ditanya*, *Rumus* (opsional), *Jawab*, serta kotak *Jawaban yang benar* (pilihan ganda) atau kesimpulan *Jadi, ...* (uraian).
- **Ilustrasi bawaan Typst (100% offline)**: Helper gambar (`ln`, `jalur`, `pgn`, `rct`, `cir`, `panah`, `arsir`, `txt`, `kanvas`) dibangun memakai fitur native Typst tanpa bergantung pada paket `@preview/...` atau CeTZ.
- **Ekstensi model AKM & pegas**: Tersedia di [`references/ekstensi-akm-dan-pegas.md`](skills/soal-fisika-typst-v2/references/ekstensi-akm-dan-pegas.md) untuk **Pilihan Ganda Kompleks** (kotak centang), **Benar–Salah** (tabel B/S), **pembahasan terpisah di halaman akhir**, serta helper gambar **pegas** (`pegas-v`, `pegas-h`, `pegas-miring`, `atap`, `dinding-kiri`).
- **Alur kerja + inspeksi visual**: Mencakup verifikasi hitungan, kompilasi PDF, pengecekan jumlah halaman (`pdfinfo`), dan pemeriksaan tata letak/gambar melalui render PNG (`pdftoppm`).

## Cara Memasang

### 1. Menggunakan `npx skills` (Lintas AI Coding Agent)

Mendukung berbagai agent yang mengikuti standar Agent Skills (Antigravity, Claude Code, Codex, OpenCode, Cursor, Gemini CLI, dll.):

```bash
npx skills add iansyahr/soal-fisika-typst-v2
```

### 2. Menggunakan Antigravity CLI (`agy`)

Repo ini menyertakan `plugin.json` sehingga bisa dipasang langsung sebagai plugin:

```bash
agy plugin install https://github.com/iansyahr/soal-fisika-typst-v2
```

Atau pasang manual hanya skill-nya:

```bash
# Global (berlaku di semua proyek)
git clone https://github.com/iansyahr/soal-fisika-typst-v2.git /tmp/soal-fisika-typst-v2
mkdir -p ~/.gemini/config/skills
cp -r /tmp/soal-fisika-typst-v2/skills/soal-fisika-typst-v2 ~/.gemini/config/skills/

# Atau khusus satu workspace/proyek
mkdir -p .agents/skills
cp -r /tmp/soal-fisika-typst-v2/skills/soal-fisika-typst-v2 .agents/skills/
```

### 3. Pemasangan Manual (Claude Code / Codex / OpenCode / Lainnya)

Clone repositori ini lalu salin folder `skills/soal-fisika-typst-v2` ke direktori skills milik agent Anda:

| Agent | Lokasi Folder Skills (Global) |
| --- | --- |
| Antigravity | `~/.gemini/config/skills/soal-fisika-typst-v2` |
| Claude Code | `~/.claude/skills/soal-fisika-typst-v2` |
| Codex CLI | `~/.codex/skills/soal-fisika-typst-v2` |
| Standar `.agents` | `~/.agents/skills/soal-fisika-typst-v2` atau `.agents/skills/soal-fisika-typst-v2` |

## Prasyarat

Agar agent (atau Anda sendiri) bisa meng-compile dokumen `.typ` ke PDF dan memeriksa hasil visualnya, pasang paket berikut:

1. **[Typst](https://github.com/typst/typst)** — compiler dokumen `.typ` → `.pdf`
2. **Font Liberation Serif** — font utama template (rumus memakai *STIX Two Math* atau *New Computer Modern Math* bawaan Typst)
3. **Poppler (`pdfinfo`, `pdftoppm`)** — untuk mengecek jumlah halaman dan merender preview gambar

Contoh pemasangan di beberapa sistem:

- **Ubuntu / Debian**:
  ```bash
  sudo apt install fonts-liberation poppler-utils
  # Install typst: https://github.com/typst/typst/releases (atau via cargo/snap/brew)
  ```
- **Arch Linux**:
  ```bash
  sudo pacman -S typst ttf-liberation poppler
  ```
- **macOS (Homebrew)**:
  ```bash
  brew install typst poppler
  brew install --cask font-liberation
  ```
- **Android (Termux)**:
  ```bash
  pkg install typst poppler
  # Letakkan file font Liberation Serif (.ttf) di $PREFIX/share/fonts
  ```

> **Catatan lintas OS:** Di dalam `SKILL.md` tertulis perintah contoh `typst compile --font-path /data/data/com.termux/files/usr/share/fonts ...` untuk lingkungan Termux. Pada Linux/macOS/Windows yang sudah memasang font Liberation Serif secara sistem, cukup jalankan `typst compile nama-file.typ nama-file.pdf` tanpa `--font-path` (atau arahkan `--font-path` ke folder font Anda).

## Cara Menggunakan

Setelah skill terpasang, cukup kirimkan soal fisika (ketik langsung, tempel foto soal, atau lampirkan PDF) lalu minta agent membuatkan dokumen Typst/PDF-nya. Contoh prompt:

- *"Ubah soal-soal fisika ini menjadi dokumen PDF pakai skill `soal-fisika-typst-v2`."*
- *"Buatkan latihan soal Hukum Hooke 5 nomor model AKM (PG, PGK, Benar–Salah) dengan pembahasan di halaman akhir pakai `soal-fisika-typst-v2`."*
- *"Kerjakan soal fisika di foto ini dan compile jadi PDF 2 kolom, judul 'Fluida Statis', kode 'F – 03', penyusun 'Budi'."*

### Kustomisasi Kop Dokumen

Di file `.typ` dokumen Anda, parameter kop bisa diubah lewat `#show: template.with(...)`:

```typst
#show: template.with(
  jenis: "Soal Latihan",    // default: "Soal Kuis"
  judul: "GGL Induksi",
  mapel: "Fisika",          // default: "Fisika"
  kode: "F – 02",           // default: "F – 01"
  penyusun: "Nama Anda",    // default: "PZ" (isi none untuk menyembunyikan)
  tanggal: "Desember 2026",
  logo: auto,               // default: bunga myosotis (bisa diganti image(...))
  ukuran-font: 11pt,
)
```

### Mencoba Compile Contoh Secara Lokal

```bash
cd examples
typst compile contoh-soal-dinamika.typ contoh-soal-dinamika.pdf
```

## Struktur Repositori

```text
.
├── plugin.json                                     # Manifest plugin untuk Antigravity CLI
├── LICENSE                                         # Lisensi MIT
├── README.md
├── assets/
│   ├── logo.svg                                    # Ikon bunga myosotis untuk manifest plugin
│   └── preview.png                                 # Preview hasil render contoh PDF
├── examples/
│   ├── gaya-soal.typ                               # Template gaya bawaan dari SKILL.md
│   ├── contoh-soal-dinamika.typ                    # Contoh dokumen (PG, uraian, gambar balok & pegas)
│   └── contoh-soal-dinamika.pdf                    # Hasil compile contoh
└── skills/
    └── soal-fisika-typst-v2/
        ├── SKILL.md                                # Instruksi utama skill
        └── references/
            └── ekstensi-akm-dan-pegas.md           # Ekstensi AKM (PGK, B/S), pembahasan akhir & pegas
```

## Lisensi

Dirilis di bawah lisensi [MIT](LICENSE) — bebas dipakai, dimodifikasi, dan dibagikan oleh siapa saja.
