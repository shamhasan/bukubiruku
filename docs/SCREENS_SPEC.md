<!-- docs/SCREENS_SPEC.md · Versi 1.0 · BukuBiruKu (money_tracker_app) · Status: Final Draft · 2026-12-26 -->
# Spesifikasi 8 Layar — BukuBiruKu

Acuan tata letak, navigasi, dan state tiap layar tanpa mengubah layer `domain/` dan `data/`.

## 1. `HomeScreen` (`lib/transaction/presentation/screen/home_screen.dart`)
* **Menampilkan `FloatingCenterBottomNav`:** Ya (tab `Beranda` aktif).
* **Struktur:**
  1. `BalanceHeroCard` (avatar `IH` kiri atas → `ProfileScreen`; ikon gembok kanan atas → `PinLockScreen`).
  2. Row 2 tombol aksi: `Scan Struk` (`accent`) dan `Catat Manual` (`surface`).
  3. **Tab Filter (`Semua | Pengeluaran | Pemasukan`)** — khusus hanya ada di `HomeScreen`.
  4. Header `Transaksi Terbaru` + link `Lihat Kategori ›` (→ `CategorySummaryScreen`).
  5. List `TransactionListItem` yang tersaring sesuai tab aktif.

## 2. `CategorySummaryScreen` (`lib/transaction/presentation/screen/category_summary_screen.dart`)
* **Menampilkan `FloatingCenterBottomNav`:** Ya (tab `Kategori` aktif).
* **Catatan desain wajib:**
  * **Tanpa tombol kalender** di pojok kanan atas.
  * **Tanpa tab filter** di halaman ini.
* **Struktur:**
  1. Header gradien biru: tombol kembali, judul `Ringkasan Kategori`, total pengeluaran bulan berjalan, badge periode (mis. `Des 2026`).
  2. Section `Pengeluaran (9 Kategori)` dengan **Grid 2 kolom** `CategorySummaryCard`.
  3. Section `Pemasukan (6 Kategori)` dengan **Grid 2 kolom** `CategorySummaryCard`.
  4. Nilai nominal & persentase dihitung real-time dari daftar transaksi di `TransactionProvider`.

## 3. `AddTransactionScreen`
* **Navbar:** Disembunyikan.
* **Struktur:** AppBar + `ScanAiBanner` + Segmented Toggle (`Pengeluaran` / `Pemasukan`) + Input Nominal besar + Judul + **Dropdown Kategori dinamis** (mengikuti toggle tipe) + Catatan + Tombol `Simpan Transaksi`.

## 4. `DetailTransactionScreen`
* **Navbar:** Disembunyikan.
* **Struktur:** AppBar (kembali & ikon Edit) + `TransactionDetailCard` + Tombol `Edit Transaksi` + Tombol `Hapus Transaksi` (`errorBg`/`error`).

## 5. `EditTransactionScreen`
* **Navbar:** Disembunyikan.
* **Struktur:** AppBar + Form edit (Nominal, Judul, Dropdown Kategori sesuai tipe transaksi, Catatan) + Tombol `Simpan Perubahan`.

## 6. `ProfileScreen`
* **Akses:** Dari klik avatar `IH` di kiri atas `HomeScreen` (bukan dari navbar).
* **Navbar:** Disembunyikan.
* **Struktur:** Kartu profil gradien + list menu (`Ubah PIN Keamanan` → `SetupPinScreen`, `Kunci Aplikasi Sekarang` → `PinLockScreen`, `Ganti Tema Terang/Gelap`, `Status Database: Aktif`).

## 7. `PinLockScreen` & 8. `SetupPinScreen`
* **Navbar:** Disembunyikan.
* **Struktur:** Latar gradien penuh (`gradStart` → `gradEnd`), ikon keamanan di wadah transparan, judul, 4 `AppPinDot`, pesan error opsional, dan `PinNumpad`.