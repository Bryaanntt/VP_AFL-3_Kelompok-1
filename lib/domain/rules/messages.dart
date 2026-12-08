import 'game_rules.dart';
/// Every user-facing Indonesian string of the SRS, written exactly as quoted
/// there and defined once. Rejection messages are shown in SnackBars; the
/// transaction descriptions are stored in the wallet history.
class Messages {
  const Messages._();

  // Shared
  static const String notEnoughCoins = 'Koin tidak cukup';
  static const String onExpedition = 'Sedang berekspedisi';

  // Module A: pets and time
  static const String petSick = 'Sedang sakit';
  static const String tooTired = 'Terlalu lelah';
  static const String notSleepy = 'Belum mengantuk';
  static const String outOfStock = 'Barang habis';
  static const String sickGiveMedicine = 'Sedang sakit, beri Obat dulu';
  static const String notSick = 'Tidak sedang sakit';
  static const String stillFull = 'Masih kenyang';
  static const String vitaminAlreadyTaken = 'Sudah minum vitamin hari ini';
  static const String maxPets = 'Maksimal 3 peliharaan';
    // Pet name validation (FR-PET-01, UI-01). The SRS gives no exact text for
  // these two, so the wording is ours. The numbers come from GameRules
  // (NFR-ARS-10).
  static String get petNameLength =>
      'Nama harus ${GameRules.petNameMinLength}-${GameRules.petNameMaxLength} '
      'karakter';
  static const String petNameTaken = 'Nama sudah dipakai';
  static const String needTeenPet = 'Butuh peliharaan Remaja';
  static const String allowance = 'Uang saku';
  static const String play = 'Main';
  static String adopt(String petName) => 'Adopsi $petName';
  static String petRanAway(String petName) =>
      '$petName kabur karena tidak dirawat';

  // Module B: shop and wallet
  static const String shopUnavailable = 'Toko tidak bisa dibuka, coba lagi';
  static const String shopBusy = 'Toko sedang sibuk, coba lagi';
  static const String ballMax = 'Bola maksimal 1';
  static const String bagFull = 'Tas penuh';
  static String buy(String itemName, int quantity) =>
      'Beli $itemName ×$quantity';
  static String sell(String itemName) => 'Jual $itemName';

  // Module C: expeditions and achievements
  static const String expeditionUnavailable =
      'Ekspedisi tidak bisa dibuka, coba lagi';
  static const String noPetSelected = 'Pilih peliharaan dulu';
  static const String needTeenStage = 'Butuh tahap Remaja';
  static const String needAdultStage = 'Butuh tahap Dewasa';
  static const String mustBeHealthy = 'Peliharaan harus sehat dulu';
  static const String notEnoughEnergy = 'Energi kurang';
  static const String claimFailed = 'Gagal mengambil hadiah, coba lagi';
  static const String rewardBagFull = 'Hadiah (tas penuh)';
  static const String unexpectedError = 'Terjadi kesalahan, coba lagi';
  static String expeditionReward(String destinationName) =>
      'Hadiah ekspedisi $destinationName';
  static String achievementReward(String achievementName) =>
      'Pencapaian: $achievementName';
}