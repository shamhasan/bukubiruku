<!-- docs/COMPONENTS.md · Versi 1.0 · BukuBiruKu (money_tracker_app) · Status: Final Draft · 2026-12-26 -->
# Katalog Komponen Atomic — BukuBiruKu

Pemetaan komponen UI dari preview `design/bukubiruku-full-ui.html` ke struktur widget Flutter.
**Aturan batas panjang file:** Screen maksimal **300 baris**; Widget modular maksimal **120–150 baris**.

## 1. Atoms (`lib/core/widgets/` atau `presentation/widgets/`)

| Komponen | Deskripsi & Varian | State |
| :--- | :--- | :--- |
| `AppPillTab` | Tab filter berbentuk pil (`Semua`, `Pengeluaran`, `Pemasukan`) | `default`, `active` |
| `AppPctBadge` | Pill persentase porsi kategori (`out`: merah lembut, `in`: hijau lembut) | `in`, `out` |
| `AppProgressBar` | Bar progres tipis tinggi `5px` dengan sudut `full` | `in`, `out` |
| `AppIconBox` | Wadah ikon `34–38px` sudut `10–12px` latar `surfaceAlt` | `default` |
| `AppPinDot` | Lingkaran indikator digit PIN `14px` (aksen `accent` saat terisi) | `empty`, `filled` |
| `AppCategoryIcon` | Pemetaan 9 kategori Pengeluaran & 6 kategori Pemasukan ke `Icons.*` bawaan | `default` |

## 2. Molecules

| Komponen | Isi & Aturan Pakai |
| :--- | :--- |
| `StatMiniCard` | Kartu ringkas transparan di dalam Hero Saldo (`↓ Pemasukan` / `↑ Pengeluaran`). |
| `TransactionListItem` | Card transaksi (`AppIconBox` + judul/kategori/waktu + nominal `success`/`error`). Klik → `DetailTransactionScreen`. |
| `CategorySummaryCard` | Card Grid 2 kolom: baris atas (`AppIconBox` + `AppPctBadge`), nama kategori (1 baris ellipsis), nominal Rupiah, `AppProgressBar`. |
| `ScanAiBanner` | Banner gradien biru dengan CTA pill `accent` (`Pindai`) untuk memicu scan struk AI. |
| `PinNumpad` | Grid `3×4` tombol lingkaran `60px` (`0–9`, `Batal`, `⌫`) dengan target sentuh ≥ 44px. |

## 3. Organisms

| Komponen | Isi & Aturan Pakai |
| :--- | :--- |
| `BalanceHeroCard` | Header gradien biru (`gradStart` → `gradEnd`, radius bawah `28px`) berisi avatar (`IH` → navigasi ke `ProfileScreen`), tombol kunci (`→ PinLockScreen`), total saldo besar, dan 2 `StatMiniCard`. |
| `FloatingCenterBottomNav` | Navbar pil melayang (`bottom: 14px`, `left/right: 24px`, `height: 58px`). Isi simetris 3 slot: **`Beranda`** — **FAB `+` lingkaran `56px` di tengah terangkat setengah (`-22px`) dengan ring `4px` warna `background`** — **`Kategori`**. **Tanpa menu Profil.** |
| `TransactionDetailCard` | Kartu detail transaksi: badge tipe, nominal besar, judul, garis putus-putus, dan baris key-value (`Kategori`, `Tanggal`, `Sumber Data: Lokal (SQLite)`, `Catatan`). |

## 4. Daftar Kategori Resmi

* **Expense (9 kategori):** `Makan & Minum`, `Transportasi`, `Pendidikan`, `Belanja`, `Tagihan & data`, `Kos`, `Hiburan`, `Kesehatan`, `Lainnya`.
* **Income (6 kategori):** `Gaji`, `Bonus`, `Hadiah`, `Penjualan`, `Investasi`, `Lainnya`.