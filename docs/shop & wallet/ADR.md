## ADR-1: Penghitungan Saldo Koin sebagai Nilai Turunan Riwayat Transaksi
Author: Fajrun

**Context:** Bagaimana saldo koin dilacak dan dijaga konsistensinya saat aplikasi berjalan maupun setelah disimpan (FR-TKO-05, FR-TKO-06, FR-TKO-07)?

**Decision:** Saldo koin (`_balance`) dijaga sebagai nilai turunan (*derived state*) yang dihitung dari modal koin awal (`GameRules.startingCoins = 100`) ditambah jumlah seluruh nominal transaksi pada daftar `WalletTransaction` di dalam `WalletRepositoryLocal`. Setiap transaksi yang menyebabkan saldo menjadi negatif (`_balance + amount < 0`) ditolak dengan `ActionResult.rejected(Messages.notEnoughCoins)`.

**Rationale:** Berdasarkan prinsip *State Management* Flutter dan *Single Source of Truth*, menjaga state sebagai turunan dari satu riwayat transaksi mencegah bug konkurensi, desinkronisasi nilai, dan korupsi data antara memori runtime dan penyimpanan persisten.

**Rejected alternative:** Menyimpan angka `balance` sebagai field integer berdiri sendiri di penyimpanan lokal tanpa bergantung pada riwayat transaksi. Opsi ini ditolak karena mengubah saldo dan riwayat secara terpisah berisiko menyebabkan ketidakcocokan data jika terjadi kesalahan simpan.

**Consequences:** Konsistensi saldo terjamin 100% dan selalu cocok dengan riwayat transaksi. Dampak kecilnya adalah proses kalkulasi penjumlahan (*fold sum*) saat aplikasi pertama kali dimuat.

## ADR-2: Kontrak Interface Abstrak Repository untuk Operasi Lintas Modul Toko & Dompet
Author: Fajrun

**Context:** Modul A (aksi Makan/Bermain) dan Modul C (klaim hadiah ekspedisi) perlu berinteraksi dengan koin dompet dan inventori barang milik Modul B tanpa ketergantungan yang erat (NFR-ARS-06, NFR-ARS-07).

**Decision:** Modul B mengekspos kontrak interface abstrak `WalletRepository`, `InventoryRepository`, dan `ShopRepository` di direktori `lib/data/repositories/shop & wallet/`. Implementasi konkret (`WalletRepositoryLocal`, `InventoryRepositoryLocal`, `ShopRepositoryLocal`) serta fake repository untuk testing (`FakeWalletRepository`, `FakeInventoryRepository`) menginduk pada interface abstrak ini.

**Rationale:** *Dependency Inversion Principle* (SOLID) menyatakan bahwa modul tingkat tinggi dan pemanggil antar-modul harus bergantung pada abstraksi, bukan pada implementasi konkret.

**Rejected alternative:** Pemanggilan metode statis langsung atau mengimpor kelas konkret (`WalletRepositoryLocal`) secara langsung di modul lain. Opsi ini ditolak karena menciptakan keterikatan yang erat (*tight coupling*) dan membuat pengujian unit menggunakan fake repository tidak memungkinkan.

**Consequences:** Modul dapat berkomunikasi secara aman tanpa perlu mengetahui detail penyimpanan internal. Pengujian unit menjadi sangat mudah dengan menggunakan fake repository. Dampak kecilnya adalah pembuatan kelas abstrak dan kelas konkret secara terpisah.
