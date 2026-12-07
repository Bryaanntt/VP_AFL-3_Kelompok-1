import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/achievement & expedition/achievement_repository.dart';
import '../../../domain/models/achievement & expedition/achievement.dart';
import '../../../domain/usecases/expeditions/achievement_tracker.dart';

/// State for the Achievements screen (UI-06) and global unlock banner (UI-07).
class AchievementViewModel extends ChangeNotifier {
  AchievementViewModel({
    required AchievementRepository achievements,
    required AchievementTracker tracker,
  })  : _achievements = achievements,
        _tracker = tracker {
    _achievements.addListener(_onRepositoryChanged);
    _unlockedSubscription = _tracker.unlocked.listen(_onAchievementUnlocked);
  }

  final AchievementRepository _achievements;
  final AchievementTracker _tracker;
  late final StreamSubscription<Achievement> _unlockedSubscription;

  final Queue<Achievement> _bannerQueue = Queue<Achievement>();

  List<Achievement> get achievements => _achievements.achievements;

  int get unlockedCount => achievements.where((a) => a.isUnlocked).length;

  int get totalCount => achievements.length;

  /// The currently visible unlock banner (UI-07), or null if none is queued.
  Achievement? get currentBanner =>
      _bannerQueue.isEmpty ? null : _bannerQueue.first;

  void dismissBanner() {
    if (_bannerQueue.isEmpty) return;
    _bannerQueue.removeFirst();
    notifyListeners();
  }

  void _onRepositoryChanged() {
    notifyListeners();
  }

  void _onAchievementUnlocked(Achievement achievement) {
    _bannerQueue.addLast(achievement);
    notifyListeners();
  }

  @override
  void dispose() {
    _achievements.removeListener(_onRepositoryChanged);
    _unlockedSubscription.cancel();
    super.dispose();
  }
}

