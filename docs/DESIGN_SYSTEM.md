<!-- docs/DESIGN_SYSTEM.md · Versi 1.0 · BukuBiruKu (money_tracker_app) · Status: Final Draft · 2026-12-26 -->
# Design System — BukuBiruKu

Single source of truth visual untuk perombakan UI **BukuBiruKu** (`money_tracker_app`) dengan dukungan **Light & Dark Mode** serta target ukuran APK **~15 MB**.

## 1. Token Warna (Light & Dark Mode)

| Peran Token | Light Mode | Dark Mode | Pemakaian |
| :--- | :--- | :--- | :--- |
| `primary` | `#0B3B8C` | `#7AA7FF` | Tombol utama, tab aktif, ikon kategori |
| `onPrimary` | `#FFFFFF` | `#071530` | Teks/ikon di atas `primary` |
| `gradStart` | `#061A44` | `#07112B` | Awal gradien hero saldo, header kategori, PIN |
| `gradEnd` | `#0E4AC4` | `#14316B` | Akhir gradien hero saldo, header kategori, PIN |
| `accent` | `#DDF45B` | `#E8F568` | FAB `+` tengah, tombol Scan Struk, dot PIN aktif |
| `onAccent` | `#0F172A` | `#0F172A` | Teks/ikon di atas `accent` |
| `background` | `#F4F6FB` | `#070E1F` | Latar utama layar |
| `surface` | `#FFFFFF` | `#0F1930` | Kartu, bottom sheet, navbar, input field |
| `surfaceAlt` | `#E9EEF8` | `#172544` | Latar chip, pill tab track, wadah ikon |
| `text` | `#0F172A` | `#F1F5F9` | Teks utama & nominal |
| `textMuted` | `#475569` | `#94A3B8` | Subtitle, label form, tanggal |
| `border` | `#CBD5E1` | `#25375C` | Garis tepi kartu, divider, outline input |
| `success` | `#0F766E` | `#34D399` | Nominal pemasukan, progress bar income |
| `successBg` | `#CCFBF1` | `rgba(52,211,153,0.14)` | Latar badge persentase income |
| `error` | `#BE123C` | `#FB7185` | Nominal pengeluaran, progress bar expense, tombol hapus |
| `errorBg` | `#FFE4E6` | `rgba(251,113,133,0.14)` | Latar badge persentase expense |

### Aturan Proporsi Warna (60–30–10)
* **60% Netral:** `background` dan `surface`.
* **30% Primer:** Gradien `gradStart` → `gradEnd` (hanya di Hero Saldo, Header Kategori, dan layar PIN).
* **10% Aksen & Status:** `accent` (hanya untuk CTA utama: tombol `+` tengah navbar, Scan Struk, dot PIN) serta `success`/`error` khusus untuk nominal & badge status.

## 2. Tipografi (Zero-Asset System Font)

Demi menjaga APK tetap ~15 MB, **jangan bundling file `.ttf/.otf` eksternal**. Gunakan font sistem bawaan perangkat (`Roboto` di Android / `SF Pro` di iOS).

| Token | Ukuran | Berat | Pemakaian |
| :--- | :--- | :--- | :--- |
| `heroAmount` | `30px` | `700` (Bold) | Total saldo & nominal detail |
| `sectionTotal` | `26px` | `800` (ExtraBold) | Total pengeluaran di header Kategori |
| `inputNominal` | `24px` | `700` (Bold) | Input nominal di form Tambah/Edit |
| `headingSm` | `16px` | `700` (Bold) | Judul AppBar & section utama |
| `body` | `14px` | `400/600` | Judul transaksi, menu profil, teks form |
| `label` | `12px` | `600` (SemiBold) | Label form, subtitle tanggal, chip |
| `caption` | `10.5px` | `600` (SemiBold) | Label item navbar, badge persentase |

## 3. Spasi, Radius, & Elevation

* **Spasi (`4px` grid):** `4`, `8`, `12`, `16`, `20` (padding horizontal layar), `24`, `32`.
* **Radius:** `sm: 8px`, `md: 14–16px` (input, tombol, item transaksi), `lg: 18–20px` (card kategori, detail card), `xl: 28px` (sudut bawah hero), `full: 999px` (pill tab, navbar, FAB).
* **Elevation:** Light mode menggunakan bayangan lembut `0 8px 24px rgba(7,31,79,0.12)`; Dark mode menggunakan border `1px` `border` tanpa bayangan berlebihan.

## 4. Aturan Efisiensi APK (~15 MB) & Aksesibilitas

* **Ikon:** Wajib gunakan `Icons.*` bawaan Flutter (otomatis *tree-shaken*) atau `CustomPainter` / inline path minimal. **Jangan** menambah aset PNG/SVG ikon per kategori.
* **Kontras:** Minimal **4.5:1** untuk teks normal (semua pasangan token di atas sudah tervalidasi WCAG AA/AAA).
* **Target sentuh:** Minimal **44×44 px** pada tombol, ikon, dan key numpad PIN.