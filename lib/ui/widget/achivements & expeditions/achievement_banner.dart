import 'dart:async';

import 'package:flutter/material.dart';

import '../../viewmodel/achivements & expeditions/achivements_view_model.dart';

/// Top banner shown on whichever screen is open when an achievement unlocks
/// (UI-07, FR-PCP-03).
class AchievementBanner extends StatefulWidget {
  const AchievementBanner({
    super.key,
    required this.viewModel,
    this.autoDismissDuration = const Duration(seconds: 4),
  });

  final AchievementViewModel viewModel;
  final Duration autoDismissDuration;

  @override
  State<AchievementBanner> createState() => _AchievementBannerState();
}

class _AchievementBannerState extends State<AchievementBanner> {
  Timer? _dismissTimer;
  String? _activeAchievementId;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_syncTimer);
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant AchievementBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_syncTimer);
      widget.viewModel.addListener(_syncTimer);
      _syncTimer();
    }
  }

  void _syncTimer() {
    final banner = widget.viewModel.currentBanner;
    if (banner == null) {
      _dismissTimer?.cancel();
      _dismissTimer = null;
      _activeAchievementId = null;
      return;
    }

    if (_activeAchievementId != banner.id) {
      _activeAchievementId = banner.id;
      _dismissTimer?.cancel();
      _dismissTimer = Timer(widget.autoDismissDuration, () {
        if (mounted) {
          widget.viewModel.dismissBanner();
        }
      });
    }
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    widget.viewModel.removeListener(_syncTimer);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final banner = widget.viewModel.currentBanner;
        if (banner == null) {
          return const SizedBox.shrink();
        }

        return SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
              color: Colors.amber.shade100,
              child: ListTile(
                leading: const Icon(Icons.emoji_events, color: Colors.amber),
                title: Text(
                  'Pencapaian Terbuka: ${banner.achievementName}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('+${banner.rewardCoins} koin'),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: widget.viewModel.dismissBanner,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

