## ADR-1: Aturan group twist (TW-01 Greedy cat & TW-12 Bored) diletakkan di `GameRules` dan `AdvanceTimeUseCase`
Author: Elvina Angelina

**Context:** Group twist kelompok kami mengubah dua aturan permainan pada Modul A. Pertama, TW-01 (Greedy cat) menaikkan penambahan *Hunger* per jam saat hewan di rumah dari 10 menjadi 12. Kedua, TW-12 (Bored) membuat hewan yang tidak diajak bermain selama 12 jam kehilangan 10 *Happiness* tambahan setiap jam, sehingga sistem perlu mencatat jam terakhir hewan bermain. Keputusan ini terkait dengan aturan perubahan status per jam (`FR-WKT-03`) dan kewajiban menyimpan seluruh angka aturan di satu tempat (`NFR-ARS-10`).

**Decision:** Semua angka konstanta twist disimpan di kelas `GameRules` (`homeHungerGain = 12`, `boredAfterHours = 12`, dan `boredHappinessLoss = 10`). Pada model `Pet`, ditambahkan properti baru `lastPlayedHour` yang diperbarui oleh `PlayPetUseCase` setiap kali hewan berhasil bermain. Pengecekan kondisi bosan (*Bored*) dijalankan di dalam `AdvanceTimeUseCase` saat pembaruan waktu per jam. Perubahan ini tidak menambah kelas maupun layar baru.

**Rationale:** Berdasarkan *Flutter Guide to App Architecture*, aplikasi harus menerapkan pemisahan tanggung jawab (*separation of concerns*) dengan memisahkan logika bisnis dari lapisan UI (*View* dan *ViewModel*). Makanya karena twist merupakan aturan inti permainan, logikanya ditempatkan di *domain layer* (`GameRules` dan *use-case*). Menyimpan semua angka konstanta dalam satu kelas `GameRules` memudahkan perawatan kode karena perubahan nilai aturan cukup dilakukan pada satu baris.

**Rejected alternative:** Menulis angka aturan langsung di dalam `AdvanceTimeUseCase` (*hard-code*), atau meletakkan pengecekan *Bored* di dalam `PetViewModel`. Opsi ini ditolak karena angka yang tersebar sulit dicari dan diubah, sedangkan logika di `PetViewModel` hanya berjalan saat tab *Pets* dibuka sehingga hewan tidak akan menjadi bosan ketika pengguna berada di tab lain.

**Consequences:** Perubahan angka aturan menjadi sangat mudah dan aturan twist tetap berjalan setiap jam tanpa bergantung pada layar yang sedang dibuka. Konsekuensinya, properti baru `lastPlayedHour` pada model `Pet` wajib ikut disertakan dalam proses simpan dan muat data lokal (`NFR-DAT-01`) agar riwayat waktu bermain tidak hilang saat aplikasi ditutup.

---

## ADR-2: State *app bar* diletakkan pada *ViewModel* bersama (`StatusBarViewModel` di `ui/viewmodel/shared`)
Author: Elvina Angelina

**Context:** Setiap layar utama di aplikasi menampilkan *app bar* yang sama berisi informasi jumlah koin dan jam permainan saat ini (`SRS 3.1`). Data jam dimiliki oleh Modul A (`GameClockRepository`), sedangkan data koin dimiliki oleh Modul B (`WalletRepository`). Karena *app bar* tampil di semua tab dan bukan bagian dari satu layar tertentu, nilai jam dan koin wajib selalu identik di seluruh layar (`NFR-ARS-07`, `TC-24`).

**Decision:** Dibuat pasangan kelas `StatusBarViewModel` di `lib/ui/viewmodel/shared/` dan *widget* `StatusAppBar` di `lib/ui/widget/shared/`. `StatusBarViewModel` membaca `hour` dari `GameClockRepository` (Modul A) dan `balance` dari `WalletRepository` (Modul B), lalu memanggil `notifyListeners()` setiap kali salah satu repositori berubah. Satu *instance* tunggal dibuat di `buildDependencies()` (`dependencies.dart`) dan diteruskan ke *app shell* (`AppShell`) serta layar dompet (`WalletScreen`).

**Rationale:** Berdasarkan *Flutter Guide to App Architecture*, sebuah *View* dan *ViewModel* dipasangkan satu-ke-satu, dan sebuah *View* dapat berupa sekumpulan kecil *widget* yang dipakai ulang di banyak layar (seperti contoh `LogoutViewModel` dengan `LogoutView` pada dokumentasi resmi Flutter). Panduan tersebut juga menyatakan bahwa satu *ViewModel* boleh menggabungkan data dari beberapa *repository* sekaligus.

**Rejected alternative:** Mengekspos *getter* `hour` dan `balance` di masing-masing *ViewModel* tiap tab (`PetViewModel`, `ShopViewModel`, `ExpeditionViewModel`, dan `AchievementViewModel`). Opsi ini ditolak karena menyebabkan duplikasi kode di empat *ViewModel*, membuat *app bar* bergantung pada tab yang sedang dibuka, serta berisiko menampilkan nilai jam atau koin yang berbeda antarlayar.

**Consequences:** Pengaturan *state* untuk *app bar* terpusat di satu *ViewModel*, sehingga nilai jam (saat waktu maju di Modul A) dan koin selalu konsisten di semua layar tanpa duplikasi kode. Konsekuensinya, terdapat tambahan satu kelas dan folder `shared`, serta `StatusBarViewModel` wajib melepas *listener* dari kedua repositori di dalam metode `dispose()` agar tidak terjadi *memory leak*.