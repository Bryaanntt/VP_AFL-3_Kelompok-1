import 'dart:convert';
import '../../../domain/models/achievement_expedition/destination.dart';
import '../../../domain/models/achievement_expedition/expedition.dart';
import '../../../domain/models/achievement_expedition/pending_reward.dart';
import '../../../domain/repositories/achievement_expedition/expedition_repository.dart';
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

  ExpeditionRepositoryImpl({
    required ExpeditionService service,
    required StorageService storage,
  })  : _service = service,
        _storage = storage {
    _loadFromStorage();
  }

  @override
  List<Destination> get destinations => List.unmodifiable(_destinations);

  @override
  List<Expedition> get runningExpeditions => List.unmodifiable(_runningExpeditions);

  @override
  List<PendingReward> get pendingRewards => List.unmodifiable(_pendingRewards);

  @override
  bool isPetOnExpedition(String petId) {
    return _runningExpeditions.any((e) => e.petId == petId);
  }

  @override
  Future<List<Destination>> fetchDestinations() async {
    final rawList = await _service.fetchDestinations();
    _destinations = rawList.map((map) => Destination.fromMap(map)).toList();
    notifyListeners();
    return destinations;
  }

  @override
  Future<void> addExpedition(Expedition expedition) async {
    _runningExpeditions = [..._runningExpeditions, expedition];
    await _saveRunning();
    notifyListeners();
  }

  @override
  Future<List<String>> completeFinishedExpeditions(int currentHour) async {
    final finished = _runningExpeditions
        .where((e) => currentHour >= e.endHour)
        .toList();

    if (finished.isEmpty) return [];

    final finishedPetIds = finished.map((e) => e.petId).toList();
    final newRewards = finished.map(
      (e) => PendingReward(
        id: '${e.id}_reward',
        destinationId: e.destinationId,
        destinationName: e.destinationName,
        completedHour: currentHour,
      ),
    );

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
  Future> claimReward(PendingReward reward) async {
    // Jika gagal, _service.claimReward akan melempar Exception
    // sehingga reward tetap ada di _pendingRewards (FR-EKS-05).
    final result = await _service.claimReward(reward.destinationId);

    _pendingRewards = _pendingRewards.where((r) => r.id != reward.id).toList();
    await _savePending();
    notifyListeners();

    return result;
  }

  void _loadFromStorage() {
    final runningRaw = _storage.getString(_runningKey);
    if (runningRaw != null) {
      final list = jsonDecode(runningRaw) as List<dynamic>;
      _runningExpeditions = list
          .map((e) => Expedition.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final pendingRaw = _storage.getString(_pendingKey);
    if (pendingRaw != null) {
      final list = jsonDecode(pendingRaw) as List<dynamic>;
      _pendingRewards = list
          .map((e) => PendingReward.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  Future<void> _saveRunning() async {
    final encoded = jsonEncode(_runningExpeditions.map((e) => e.toJson()).toList());
    await _storage.setString(_runningKey, encoded);
  }

  Future<void> _savePending() async {
    final encoded = jsonEncode(_pendingRewards.map((e) => e.toJson()).toList());
    await _storage.setString(_pendingKey, encoded);
  }
}