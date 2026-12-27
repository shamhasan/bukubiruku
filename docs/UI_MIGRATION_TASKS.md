<!-- docs/UI_MIGRATION_TASKS.md · Versi 1.0 · BukuBiruKu (money_tracker_app) · Status: Ready · 2026-12-26 -->
# Checklist Migrasi UI ke Flutter — BukuBiruKu

Urutan pengerjaan aman untuk coding agent (**tidak mengubah logika di `domain/` & `data/`**).

- [ ] **Fase 1 — Design Tokens & Theme**
  - [ ] Buat `lib/core/theme/app_colors.dart` (Light & Dark color palette dari `DESIGN_SYSTEM.md`).
  - [ ] Buat `lib/core/theme/app_theme.dart` (`ThemeData.light` & `ThemeData.dark` memakai system font stack).
  - [ ] Pasang theme di `lib/main.dart`.

- [ ] **Fase 2 — Atomic Widgets & Navigation**
  - [ ] Buat `lib/core/widgets/floating_center_bottom_nav.dart` (`Beranda` | FAB `+` lingkaran `-22px` | `Kategori`).
  - [ ] Buat `lib/transaction/presentation/widgets/app_category_icon.dart` (mapping 9 expense + 6 income ke `Icons.*`).
  - [ ] Buat `balance_hero_card.dart`, `transaction_list_item.dart`, `category_summary_card.dart`, dan `app_pill_tabs.dart`.

- [ ] **Fase 3 — Refactor Screen & Tambah Layar Kategori**
  - [ ] Refactor `home_screen.dart` (target ≤ 300 baris) + tab filter `Semua | Pengeluaran | Pemasukan` ada di sini.
  - [ ] Buat `category_summary_screen.dart` (tanpa kalender, tanpa tab filter, Grid 2 kolom real-time).
  - [ ] Rapikan `add_transaction_screen.dart`, `detail_screen.dart`, `edit_transaction_screen.dart`.
  - [ ] Rapikan `profile_screen.dart`, `pin_lock_screen.dart`, `setup_pin_screen.dart`.

- [ ] **Fase 4 — Verifikasi & Cek Ukuran APK**
  - [ ] Pastikan tidak ada font/ikon aset eksternal yang ikut terbundel di `pubspec.yaml`.
  - [ ] Jalankan `flutter build apk --split-per-abi` dan pastikan `app-arm64-v8a-release.apk` tetap efisien (~15 MB).