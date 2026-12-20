# 🐹 Ocin — Belajar Astronomi Jadi Menyenangkan

Ocin adalah aplikasi edukasi astronomi dan luar angkasa untuk Android dan iOS.
Materi disajikan secara bertahap untuk pemula sampai tingkat lanjut, dengan
karakter panduan berupa hamster Winter White bernama **Ocin**.

> Status saat ini: **MVP / fondasi aplikasi** — sudah bisa dijalankan dan dibangun.

## ✨ Yang sudah ada

- **Beranda** yang disusun ulang menjadi lima bagian: sapaan personal dari Ocin,
  tombol lanjutkan pelajaran terakhir, **“Tahukah kamu?”** (5 fakta singkat
  bersumber, tampil satu per satu dan berganti otomatis tiap 2 menit),
  **progress belajar**, dan **fenomena langit** dengan ilustrasi khusus
  (hujan meteor Geminid, supermoon, aurora, gerhana Bulan) yang bisa dibuka
  untuk detail + sumber ilmiah.
- **10 materi astronomi** (Tata Surya, Planet, Bulan, Matahari, Bintang, Galaksi,
  Nebula, Lubang Hitam, Kosmologi, Astrofisika), disusun mengikuti **7 kategori
  kurikulum**: Astrofisika & Proses Fisis; Fisika Bintang; Ilmu Keplanetan &
  Tata Surya; Galaksi & Kosmologi; Astrometri & Astronomi Posisi; Astronomi
  Observasional & Instrumentasi; Topik Interdisipliner. Filter di halaman Materi
  memakai daftar kategori ini, dan satu materi bisa muncul di beberapa filter.
  Tiap materi diperdalam menjadi **4–5 bagian** (misalnya hukum Kepler/Newton,
  fusi CNO, paralaks, spektroskopi, kalibrasi data, dan astrokimia) lengkap dengan:
  - ringkasan;
  - penjelasan bertahap + tips;
  - fakta cepat;
  - **sumber ilmiah** yang bisa diketuk, termasuk sumber tambahan per bagian
    (NASA, ESA, ESO, IAU, LIGO, Particle Data Group, Britannica).
- **Kuis per materi** — 4 soal pilihan ganda untuk tiap materi (total 40 soal),
  umpan balik benar/salah + penjelasan bersumber, skor terbaik per materi,
  **XP**, dan **streak harian**. Bisa diulang kapan saja; tombolnya ada di
  bawah halaman materi. Ringkasan kuis/XP tampil di kartu progress Beranda
  dan statistik Profil.
- **Gamifikasi**: 8 level berbasis XP (Bintang Kecil sampai Legenda Ocin)
  dengan progress bar di Beranda & Profil, serta **10 badge pencapaian**
  (materi selesai, kuis, skor sempurna, XP, dan streak). Badge baru dan kenaikan
  level diumumkan langsung setelah kuis atau saat menandai materi selesai.
- **Chat dengan Ocin** berbasis pengetahuan lokal, jawaban disertai sumber,
  saran pertanyaan, dan kuota **20 chat gratis/hari**.
- **Physics & Math**: 7 rumus (gravitasi Newton, Kepler III, kecepatan lepas,
  Stefan–Boltzmann, Wien, paralaks, E = mc²) dengan arti variabel, langkah
  penyelesaian, contoh, dan sumber.
- **Sistem gratis vs premium (mode demo)**: premium membuka chat tanpa batas,
  materi lanjutan, dan seluruh rumus. Tidak ada pembayaran nyata. Build
  peninjauan saat ini otomatis membuka premium sekali; statusnya bisa
  dimatikan/dinyalakan lagi di **Pengaturan → Akses premium (demo)**.
- **Profil** dengan statistik, **nama sapaan yang bisa diubah**, tentang
  aplikasi, kredit sumber, dan reset demo.
- **Akun lokal (demo)** — daftar/masuk dengan email & kata sandi yang di-hash,
  nama akun otomatis jadi sapaan, dan perubahan data langsung tersinkron ke
  semua halaman. Layanan `AccountService` sengaja diabstraksi agar nanti bisa
  diganti implementasi cloud tanpa mengubah UI.
- **Pengaturan** untuk **ukuran teks global** (90–120%), nama sapaan, atur
  ulang kuota chat, status/upgrade premium, reset data demo, serta info sumber
  dan versi aplikasi.
- Tema *cute modern + mature playful* dengan palet **kosmik gelap** (deep indigo
  #140A65, ungu neon, cyan), kartu glass, gradasi langit malam, dan taburan
  bintang — terinspirasi referensi "Above & Below: Explore Everything".
- Tipografi menggemaskan: **Fredoka** untuk judul dan **Nunito** untuk teks isi,
  keduanya dibundling dalam aplikasi (tidak butuh internet).
- Maskot hamster Winter White dari ilustrasi khusus
  (`assets/images/ocin_mascot.png`, latar transparan).

## 📁 Struktur proyek

```text
lib/
├── main.dart                     # entry point + navigasi + dialog premium
├── theme/ocin_theme.dart         # warna & tema Material 3
├── models/lesson.dart            # model materi, kategori, sumber, dan level
├── models/account.dart           # model akun
├── models/quiz.dart              # model soal, kuis, dan hasil kuis
├── models/badge.dart             # model badge, syarat, dan level
├── data/
│   ├── lessons.dart              # 10 materi, 7 kategori, sumber per bagian
│   ├── quizzes.dart              # 40 soal kuis (4 per materi) + sumber
│   ├── chat_knowledge.dart       # basis pengetahuan chat Ocin
│   ├── fun_facts.dart            # fakta "Tahukah kamu?" + sumber
│   ├── sky_events.dart           # fenomena langit + sumber
│   └── formulas.dart             # rumus Physics & Math
├── services/account_service.dart # kontrak akun + implementasi lokal
├── services/gamification_service.dart # aturan level & badge
├── services/preferences_service.dart  # kuota chat, premium, nama, teks, kuis
├── screens/                      # Beranda, Materi, Detail, Kuis, Chat,
│                                 # Rumus, Profil, Pengaturan, Akun
└── widgets/                      # maskot, kartu materi, name dialog, komponen
assets/images/ocin_mascot.png     # ilustrasi maskot (bisa ditimpa/ganti)
assets/images/sky_*.png           # ilustrasi fenomena langit
android/                          # proyek Android (label: Ocin)
ios/                              # proyek iOS (dibangun di macOS + Xcode)
test/widget_test.dart             # tes navigasi, sapaan, fakta, pengaturan,
                                  # akun, kuis, gamifikasi, dan filter kategori
```

## 🚀 Menjalankan

Toolchain Flutter **tidak** dipasang ke sistem globally, melainkan di `~/tools`.
Selalu muat environment lebih dulu:

```bash
source ~/tools/env.sh
cd ~/Desktop/app\ melfa
flutter run
```

Pastikan HP Android terhubung lewat USB dan **USB debugging** aktif.
Cek perangkat dengan:

```bash
adb devices
```

## 📦 Build APK

```bash
source ~/tools/env.sh
flutter build apk --release --target-platform android-arm64
```

Hasil: `build/app/outputs/flutter-apk/app-release.apk` (~22 MB). Build release
arm64 dipakai karena APK debug universal berukuran besar dan pernah gagal
dipasang pada HP dengan penyimpanan terbatas.

Pasang ke HP:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell monkey -p com.melfa.app_melfa -c android.intent.category.LAUNCHER 1
```

## 🍎 Build iOS

Folder `ios/` sudah disiapkan, tetapi build iOS **wajib** dilakukan di macOS
dengan Xcode:

```bash
cd ios && open Runner.xcworkspace   # macOS
flutter build ios --release
```

## ✅ Kualitas kode

```bash
flutter analyze   # No issues found
flutter test      # All tests passed
```

## 🧭 Rencana pengembangan berikutnya

- Animasi/transisi antarhalaman dan ilustrasi materi yang lebih kaya.
- Visualisasi interaktif tata surya (drag, zoom, timeline fase Bulan).
- Chat Ocin versi dinamis dengan layanan AI + kebijakan sumber/RAG.
- Pembayaran premium sungguhan (Google Play Billing / App Store IAP).
- Notifikasi harian dan bookmark materi.
- Lokalisasi Bahasa Inggris.

## 📚 Sumber ilmiah

Materi merujuk pada NASA, ESA, ESO, Encyclopaedia Britannica, dan Particle Data
Group. Setiap materi, jawaban chat, dan rumus menampilkan tautan sumbernya
langsung di aplikasi.
