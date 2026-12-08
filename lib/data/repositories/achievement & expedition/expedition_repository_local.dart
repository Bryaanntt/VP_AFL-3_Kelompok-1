import '../../../domain/models/achievement & expedition/destination.dart';
import '../../../domain/models/achievement & expedition/expedition.dart';
import '../../../domain/models/achievement & expedition/pending_reward.dart';
import 'expedition_repository.dart';
import '../../services/expedition/expedition_service.dart';
import '../../services/storage_service.dart';

class ExpeditionRepositoryImpl extends ExpeditionRepository {
  static const _runningKey = 'running_expeditions';
  static const _pendingKey = 'pending_rewards';

  final ExpeditionService _service;
  final StorageService _storage;

  List<Destination> _destinations = [];
  List<Expedition> _runningExpeditions = [];
  List<PendingReward> _pendingRewards = [];

  /// Id reward yang sedang diklaim ke server. Mencegah klaim ganda (FR-EKS-05).
  final Set<String> _claimingIds = {};

  ExpeditionRepositoryImpl({
    required ExpeditionService service,
    required StorageService storage,
  }) : _service = service,
       _storage = storage {
    _loadFromStorage();
  }

  @override
  List<Destination> get destinations => List.unmodifiable(_destinations);

  @override
  List<Expedition> get runningExpeditions =>
      List.unmodifiable(_runningExpeditions);

  @override
  List<PendingReward> get pendingRewards => List.unmodifiable(_pendingRewards);

  @override
  bool isPetOnExpedition(String petId) {
    return _runningExpeditions.any((e) => e.petId == petId);
  }

  @override
  Future<List<Destination>> fetchDestinations() async {
    // Jika service gagal, exception naik ke ViewModel dan daftar lama utuh.
    final rawList = await _service.fetchDestinations();
    _destinations = rawList.map((map) => Destination.fromMap(map)).toList();
    notifyListeners();
    return destinations;
  }

  @override
  Future<void> addExpedition(Expedition expedition) async {
    // FR-EKS-03: satu hewan maksimal satu ekspedisi.
    if (isPetOnExpedition(expedition.petId)) {
      throw StateError('pet_already_on_expedition');
    }
    _runningExpeditions = [..._runningExpeditions, expedition];
    await _saveRunning();
    notifyListeners();
  }

  @override
  Future<List<String>> completeFinishedExpeditions(int currentHour) async {
    // FR-EKS-04: jam == endHour masih dihitung jam ekspedisi (Modul A sudah menambah Hunger +5 lebih dulu), baru setelah itu hewan pulang.
    final finished = _runningExpeditions
        .where((e) => currentHour >= e.endHour)
        .toList();

    if (finished.isEmpty) return [];

    final finishedPetIds = finished.map((e) => e.petId).toList();
    final newRewards = finished
        .map(
          (e) => PendingReward(
            id: '${e.id}_reward',
            destinationId: e.destinationId,
            destinationName: e.destinationName,
            completedHour: currentHour,
          ),
        )
        .toList();

    _runningExpeditions = _runningExpeditions
        .where((e) => currentHour < e.endHour)
        .toList();
    _pendingRewards = [..._pendingRewards, ...newRewards];

    await _saveRunning();
    await _savePending();
    notifyListeners();

    return finishedPetIds;
  }

  @override
  Future<Map<String, dynamic>> claimReward(PendingReward reward) async {
    // Reward sudah diklaim / tidak ada: tolak (tidak boleh klaim dua kali).
    if (!_pendingRewards.any((r) => r.id == reward.id)) {
      throw StateError('reward_not_pending');
    }
    // Reward yang sama sedang diproses server: tolak tap kedua.
    if (!_claimingIds.add(reward.id)) {
      throw StateError('reward_in_progress');
    }

    try {
      // Jika gagal, service melempar Exception dan baris di bawah tidak
      // jalan, sehingga reward tetap pending (FR-EKS-05).
      final result = await _service.claimReward(reward.destinationId);

      _pendingRewards = _pendingRewards
          .where((r) => r.id != reward.id)
          .toList();
      await _savePending();
      notifyListeners();

      return result;
    } finally {
      _claimingIds.remove(reward.id);
    }
  }

  void _loadFromStorage() {
    final running = _storage.getObjectList(_runningKey);
    if (running != null) {
      _runningExpeditions = running.map(Expedition.fromJson).toList();
    }

    final pending = _storage.getObjectList(_pendingKey);
    if (pending != null) {
      _pendingRewards = pending.map(PendingReward.fromJson).toList();
    }
  }

  Future<void> _saveRunning() async {
    await _storage.setObjectList(
      _runningKey,
      _runningExpeditions.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> _savePending() async {
    await _storage.setObjectList(
      _pendingKey,
      _pendingRewards.map((r) => r.toJson()).toList(),
    );
  }
}
