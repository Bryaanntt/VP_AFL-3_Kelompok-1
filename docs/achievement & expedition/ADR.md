# Architecture Decision Records (ADRs)

## ADR-5: Penguncian Berlapis untuk Mencegah Klaim Hadiah Ganda dan Kehilangan Hadiah Saat Gagal
Author: Bryant

**Context:** Saat mengklaim `PendingReward`, `ExpeditionService.claimReward` membutuhkan waktu 1 detik dan berpeluang gagal 10% (FR-EKS-05, TC-19). Aplikasi harus menjamin hadiah tetap pending dengan pesan `"Gagal mengambil hadiah, coba lagi"` bila server gagal, serta mencegah klaim ganda saat tombol ditekan berulang kali (NFR-UX-01).

**Decision:** Pengamanan dibagi di `ExpeditionRepositoryImpl` dan `ExpeditionViewModel`. `ExpeditionRepositoryImpl.claimReward` memakai `Set<String> _claimingIds` untuk langsung melempar `StateError` jika hadiah sudah tidak pending atau sedang diproses, dan baru menghapus `PendingReward` dari daftar serta `StorageService` setelah `ExpeditionService.claimReward` berhasil sebelum `ClaimRewardUseCase` mencatat koin/item. `ExpeditionViewModel` ikut melacak `_claimingIds` untuk menonaktifkan tombol Klaim selama loading (NFR-UX-01) dan mengabaikan `StateError` tap ganda agar hanya kegagalan server yang memunculkan `Messages.claimFailed` (NFR-ARS-09).

**Rationale:** Mengacu pada Data layer, repository adalah satu-satunya sumber kebenaran dan tempat mutasi data, sehingga kunci anti-klaim ganda wajib berada di `ExpeditionRepositoryImpl` agar tetap berlaku walau dipanggil langsung lewat use-case atau unit test.

**Rejected alternative:** Hanya mematikan tombol di `ExpeditionViewModel` / `ExpeditionScreen`, atau menghapus `PendingReward` sebelum memanggil server. Mematikan tombol saja tidak melindungi pemanggilan paralel di luar UI, sedangkan menghapus sebelum request akan menghilangkan hadiah secara permanen ketika server gagal (melanggar FR-EKS-05).

**Consequences:** `ExpeditionRepositoryImpl` perlu mengelola `_claimingIds` di blok `try/finally` dan `ExpeditionViewModel` harus memisahkan `StateError` dari `Exception` server. Sebagai hasilnya, skenario gagal maupun tap ganda di TC-19 tertangani konsisten di lapisan data dan UI.

## ADR-6: Evaluasi Pencapaian Terpadu via Listener State, Panggilan Eksplisit, dan Stream Event di AchievementTracker
Author: Bryant

**Context:** Enam pencapaian harus langsung dievaluasi dari modul mana pun tanpa bergantung pada layar yang sedang terbuka (FR-PCP-02), terbuka maksimal 1 kali dengan transaksi `"Pencapaian: <nama>"` (FR-PCP-01), dan langsung memunculkan banner `UI-07` sambil mencatat jam terbukanya (FR-PCP-03). Tantangannya, `Juragan`, `Keluarga Besar`, `Tumbuh Dewasa`, dan `Penjelajah` dibaca dari data terkini, sedangkan `Sahabat Pertama` dan `Dokter Hewan` bergantung pada kejadian sesaat di Modul A, sementara antar-repository tidak boleh saling mengenal (NFR-ARS-05).

**Decision:** Dibuat `AchievementTracker` di domain layer yang menerima `AchievementRepository`, `WalletRepository`, `PetRepository`, dan `GameClockRepository` lewat constructor di `dependencies.dart`. `AchievementTracker.start()` memantau `WalletRepository` dan `PetRepository` via listener, ditambah panggilan eksplisit `evaluate()` dari `ClaimRewardUseCase` serta use-case Modul A (`AdvanceTimeUseCase`, `AdoptPetUseCase`, `PlayPetUseCase`, `FeedPetUseCase`), serta jalur event `onFeedSucceeded()` dan `onMedicineGiven(before:, after:)` dari `FeedPetUseCase`. Data inti pencapaian tetap tersimpan tunggal di `AchievementRepositoryImpl` (NFR-ARS-07) yang langsung menandai `isUnlocked = true` sebelum `await` storage agar aman dari pembukaan ganda, lalu `AchievementTracker` memancarkan `Stream<Achievement> unlocked` ke `AchievementViewModel` yang mengelola antrean banner sementara (`_bannerQueue`) untuk ditampilkan oleh `AchievementBanner` di `App`.

**Rationale:** Mengacu pada logika yang ditaruh di domain layer (`AchievementTracker`) agar repository terisolasi (NFR-ARS-05), sumber data tetap tunggal di `AchievementRepositoryImpl` (NFR-ARS-07), komunikasi ke UI memakai stream agar domain tidak mengenal layar aktif, dan antrean tampilan sementara ditaruh di `AchievementViewModel` tanpa mencemari penyimpanan lokal (NFR-DAT-01).

**Rejected alternative:** Menaruh logika evaluasi di dalam `WalletRepositoryImpl` / `PetRepositoryImpl` atau hanya di ViewModel tiap layar. Menaruhnya di repository melanggar NFR-ARS-05 karena repository menjadi saling bergantung, sedangkan di ViewModel membuat pencapaian terlewat saat layar terkait tidak sedang dibuka (melanggar FR-PCP-02).

**Consequences:** Use-case Modul A dan `ClaimRewardUseCase` perlu memanggil `AchievementTracker` sesuai kontrak di `dependencies.dart`. Sebaliknya, sistem bebas dari loop hadiah ganda ketika hadiah koin masuk ke `WalletRepository`, karena `AchievementRepositoryImpl.unlock` langsung mengembalikan `false` untuk pencapaian yang sudah terbuka.
