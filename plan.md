# Plan — Catatan Uang (Flutter)

## 1. Tujuan
Aplikasi offline untuk mencatat pengeluaran harian dengan bukti opsional, plus fitur terpisah untuk menghitung pembagian gaji.

## 2. Fitur

### A. Catatan Pengeluaran
- Input: jumlah (Rp), tanggal, kategori, sumber uang (kolom teks bebas), catatan, foto bukti (opsional).
- Tampilan: ringkasan "periode ini" + daftar yang dikelompokkan per **hari / minggu / bulan / tahun** (segmen switch).
- Tiap grup menampilkan jumlah transaksi dan subtotal; transaksi bisa dilihat buktinya atau dihapus.

### B. Kalkulasi Gaji
- Modul **terpisah** dari catatan pengeluaran.
- Sumber gaji dibuat sendiri oleh user (contoh: Gaji pokok 3 jt, Freelance 3 jt, Ojol 3 jt) — bukan dropdown tetap.
- Alokasi juga user-defined (contoh: Nabung, Orang tua, Cicilan), dipilih dari sumber gaji yang sudah ada.
- Perhitungan: `sisa per sumber = gaji sumber − alokasi sumber`; `sisa total = total gaji − total alokasi`.
- Navigasi bulan (prev/next) supaya data bisa dicatat per periode.

## 3. Arsitektur & struktur file

```
lib/
  main.dart                     entry point + bottom navigation (2 tab)
  data/
    app_database.dart           SQLite (sqflite), file bukti, CRUD
    app_repository_base.dart    kontrak repository + DummyRepository
    app_repository_io.dart      implementasi DB untuk Android/Desktop
    app_repository_web.dart     stub untuk web (tidak dipakai saat preview)
    app_repository.dart         memilih dummy (web) atau DB (non-web)
  models/
    expense.dart                model transaksi pengeluaran
    salary.dart                 SalaryEntry + Allocation
  screens/
    expenses_screen.dart        UI pengeluaran + form + viewer bukti
    salary_screen.dart          UI kalkulasi gaji + form gaji/alokasi
  utils/
    format.dart                 Rupiah, tanggal, grouping periode
    photo_view_io.dart          Image.file untuk non-web
    photo_view_web.dart         fallback Image.network untuk web
test/
  widget_test.dart              test format Rupiah & grouping periode
plan.md
```

## 4. Schema SQLite (version 1)

- `expenses`: `id`, `amount INTEGER`, `date TEXT (ISO)`, `category`, `source`, `note`, `photo (path)`, `created_at`.
- `salary_entries`: `id`, `period (yyyy-MM)`, `source`, `amount`, `note`, `created_at`.
- `allocations`: `id`, `salary_id` (FK → `salary_entries.id`, `ON DELETE CASCADE`), `name`, `amount`, `note`, `created_at`.

Foreign key diaktifkan lewat `PRAGMA foreign_keys = ON`. File bukti disalin ke folder `bukti/` di direktori dokumen aplikasi; DB disimpan sebagai `catatan_uang.db`.

## 5. Alur data
Layar memanggil `appRepository`, bukan langsung DB. Di Android/HP repository memakai SQLite; di web repository memakai `DummyRepository` yang berisi contoh data lintas hari/minggu/bulan/tahun. Perubahan di web hanya berada di memori (tidak persist).

## 6. Mode preview web
- `flutter run -d chrome` → otomatis pakai data dummy (ada banner kuning di atas).
- Foto bukti di web sengaja tidak disimpan; kolomnya tetap ada supaya UI-nya bisa dilihat.
- Data dummy dibuat relatif terhadap tanggal hari ini supaya semua tab periode terisi.

## 7. Cara menjalankan
```bash
flutter pub get
flutter run -d chrome          # preview UI (dummy)
flutter run                    # Android/HP (data asli tersimpan)
flutter build apk --debug      # output: build/app/outputs/flutter-apk/app-debug.apk
flutter analyze
flutter test
```

## 8. Status
- [x] Schema DB + CRUD lokal
- [x] Modul catatan pengeluaran (foto opsional, grouping 4 periode)
- [x] Modul kalkulasi gaji terpisah (sumber & alokasi user-defined)
- [x] Mode preview web dengan data dummy
- [x] `flutter analyze`, `flutter test`, build APK & build web verifikasi
- [ ] (Opsional) Web full-feature: `sqflite_common_ffi_web` + foto base64
- [ ] (Opsional) Backup/export data, edit transaksi, kategori tersimpan
