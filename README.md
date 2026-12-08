# Paw Patrol (Virtual Pet Project) - afl_03

Aplikasi Virtual Pet **Paw Patrol** dikembangkan menggunakan Flutter dengan arsitektur terisolasi per modul (Clean Architecture / Domain-Driven) yang membagi fungsionalitas aplikasi menjadi 3 modul utama.

---

## 👥 Anggota Kelompok & Pemilik Modul

| Nama Anggota | NIM | Pemilik Modul | Deskripsi Modul |
| :--- | :--- | :--- | :--- |
| **Elvina** | `2086022510009` | **Modul A** | Pets & Time (Peliharaan, Status, Stage Pertumbuhan, & Waktu Game) |
| **Fajrun** | `2086022510036` | **Modul B** | Shop & Wallet (Katalog Toko, Pembelian/Penjualan, Tas Inventori, & Riwayat Koin) |
| **Bryant** | `2086022510003` | **Modul C** | Expeditions & Achievements (Ekspedisi Hewan, Hadiah Tertunda, & Pencapaian) |

---

## 🌀 Kode Twist

Mekanisme khusus (*twist rules*) yang diimplementasikan pada logika game:

* **TW-01 (Greedy Cat / Kucing Serakah)**:
  Saat berada di rumah, tingkat Kelaparan (*Hunger*) peliharaan bertambah **+12 per jam** (lebih tinggi dari standar SRS sebesar 10).
* **TW-12 (Bored / Kebosanan)**:
  Peliharaan yang tidak diajak bermain (*Play*) selama **12 jam berturut-turut** (`boredAfterHours = 12`) akan kehilangan Kebahagiaan (*Happiness*) ekstra sebesar **-10 per jam** (`boredHappinessLoss = 10`).

---

## 🚀 Cara Menjalankan Aplikasi

1. **Pastikan Flutter SDK** sudah terpasang di komputer Anda.
2. **Unduh dependensi proyek**:
   ```bash
   flutter pub get
   ```
3. **Jalankan aplikasi di emulator atau perangkat fisik**:
   ```bash
   flutter run
   ```

---

## 🧪 Cara Menjalankan Test

Untuk menjalankan pengujian otomatis (*unit tests*) pada proyek ini:

```bash
flutter test
```
Atau menjalankan pengerjaan test pada direktori `test/`:
```bash
dart test
```
