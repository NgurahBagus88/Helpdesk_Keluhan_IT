# IT Helpdesk SLA — Aplikasi Helpdesk Keluhan IT

Tugas Ujian Akhir Semester (UAS) Mata Kuliah **Pemrograman Mobile (SI23P0704)**.

## Identitas Mahasiswa
- **Nama:** Ngurah Gede Rangga Krishna Adiwangsa
- **NIM:** 2401010061
- **Kelas:** SI PAGI2 (Kelas B) — Selasa 13.00–17.05
- **Dosen Pengampu:** Ida Bagus Kresna Sudiatmika, S.Kom., M.T.

---

## Fitur Utama
1. **Daftar Tiket & Dashboard SLA:** Menampilkan seluruh tiket keluhan yang diurutkan otomatis berdasarkan batas waktu (SLA) paling dekat, dilengkapi filter status (`Semua`, `Baru`, `Dikerjakan`, `Selesai`) serta penanda **Terlambat** jika melewati batas SLA.
2. **Pembuatan & Edit Tiket:** Formulir dengan validasi input lengkap (pelapor, judul, kategori, prioritas, deskripsi, teknisi opsional) serta **lampiran foto masalah** menggunakan `image_picker`.
3. **Detail, Penugasan Teknisi & Ubah Status:** Menetapkan atau mengubah teknisi yang menangani tiket, mengubah status (`Baru`, `Dikerjakan`, `Selesai`) dengan pencatatan waktu selesai (`completedAt`) otomatis, serta hapus tiket dengan dialog konfirmasi.
4. **Laporan SLA:** Menampilkan ringkasan performa tim IT, termasuk persentase tiket selesai tepat waktu (dibulatkan 1 angka di belakang koma), jumlah tiket selesai, tepat waktu, terlambat, dan tiket aktif terlambat.
5. **Penyimpanan Lokal Persisten:** Menggunakan `sqflite` sehingga data tiket tetap tersimpan di perangkat setelah aplikasi ditutup.

---

## Aturan Bisnis SLA (Terpusat di `lib/logic/sla_rules.dart`)
- **Batas Waktu (SLA) sejak tiket dibuat (`createdAt`):**
  - **Tinggi:** `+4 jam`
  - **Sedang:** `+24 jam`
  - **Rendah:** `+72 jam`
- **Status Terlambat:** Tiket berstatus **Terlambat** jika belum `Selesai` (`Baru` atau `Dikerjakan`) dan waktu pengecekan (`now`) lebih besar dari batas waktu SLA (`now.isAfter(deadline)`).
- **Selesai Tepat Waktu:** Tiket berstatus `Selesai` dengan `completedAt <= deadline`.
- **Rumus Persentase Tepat Waktu:**
  $$\text{Persentase Tepat Waktu} = \frac{\text{Jumlah tiket selesai tepat waktu}}{\text{Total semua tiket berstatus Selesai}} \times 100$$
  Dibulatkan ke 1 angka di belakang koma (contoh: `66.7%`). Jika belum ada tiket selesai, mengembalikan `0.0%`.

---

## Cara Menjalankan Proyek
```bash
# 1. Unduh seluruh dependensi
flutter pub get

# 2. Jalankan unit test aturan bisnis SLA & model
flutter test

# 3. Periksa kualitas kode (static analysis)
flutter analyze

# 4. Jalankan aplikasi di emulator / perangkat
flutter run

# 5. Build APK rilis (Android)
flutter build apk --release
```

---

## Screenshot Aplikasi
> Tambahkan screenshot hasil eksekusi aplikasi di bawah ini:

| 1. Dashboard & Daftar Tiket | 2. Form Buat / Edit Tiket |
| :---: | :---: |
| ![Dashboard Tiket](docs/screenshots/01_dashboard.png) | ![Form Tiket](docs/screenshots/02_form_tiket.png) |

| 3. Detail & Penugasan Teknisi | 4. Laporan SLA |
| :---: | :---: |
| ![Detail Tiket](docs/screenshots/03_detail_tiket.png) | ![Laporan SLA](docs/screenshots/04_laporan_sla.png) |
