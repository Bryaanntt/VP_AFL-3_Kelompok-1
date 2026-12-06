import 'package:flutter/foundation.dart';
import '../../models/achievement_expedition/destination.dart';
import '../../models/achievement_expedition/expedition.dart';
import '../../models/achievement_expedition/pending_reward.dart';

abstract class ExpeditionRepository extends ChangeNotifier {
  List<Destination> get destinations;
  List<Expedition> get runningExpeditions;
  List<PendingReward> get pendingRewards;

  bool isPetOnExpedition(String petId);

  /// Mengambil daftar destinasi dari ExpeditionService
  Future<List<Destination>> fetchDestinations();

  /// Mencatat ekspedisi baru dan menyimpannya ke StorageService 
  Future<void> addExpedition(Expedition expedition);

  /// Dipanggil oleh AdvanceTimeUseCase (Modul A) saat jam bertambah 
  /// Mengembalikan daftar petId yang baru saja selesai ekspedisi
  Future<List<String>> completeFinishedExpeditions(int currentHour);

  /// Memanggil ExpeditionService.claimReward lalu menghapus PendingReward jika sukses
  /// Mengembalikan Map {'coins': int, 'item': String?}
  Future<Map<String, dynamic>> claimReward(PendingReward reward);
}