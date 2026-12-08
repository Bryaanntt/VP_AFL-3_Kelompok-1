import 'package:flutter/foundation.dart';

import '../../../domain/models/achievement & expedition/destination.dart';
import '../../../domain/models/achievement & expedition/expedition.dart';
import '../../../domain/models/achievement & expedition/pending_reward.dart';

abstract class ExpeditionRepository extends ChangeNotifier {
  List<Destination> get destinations;
  List<Expedition> get runningExpeditions;
  List<PendingReward> get pendingRewards;

  bool isPetOnExpedition(String petId);

  /// Mengambil daftar destinasi dari ExpeditionService (FR-EKS-01).
  /// Melempar exception jika server gagal; ViewModel yang menerjemahkannya.
  Future<List<Destination>> fetchDestinations();

  /// Mencatat ekspedisi baru dan menyimpannya ke StorageService (FR-EKS-02).
  Future<void> addExpedition(Expedition expedition);

  /// Dipanggil AdvanceTimeUseCase (Modul A) saat jam bertambah (FR-EKS-04).
  /// Mengembalikan daftar petId yang baru saja selesai ekspedisi.
  Future<List<String>> completeFinishedExpeditions(int currentHour);

  /// Memanggil ExpeditionService.claimReward, lalu menghapus PendingReward
  /// jika sukses (FR-EKS-05). Jika gagal, reward tetap pending.
  /// Mengembalikan Map {'coins': int, 'item': String?}.
  Future<Map<String, dynamic>> claimReward(PendingReward reward);
}
