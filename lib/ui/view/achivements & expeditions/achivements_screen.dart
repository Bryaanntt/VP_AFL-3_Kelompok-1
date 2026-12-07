import 'package:flutter/material.dart';

import '../../../domain/models/achievement & expedition/achievement.dart';
import '../../viewmodel/achivements & expeditions/achivements_view_model.dart';

/// Achievements screen (UI-06, FR-PCP-03).
/// Knows only [AchievementViewModel] (NFR-ARS-02).
class AchievementScreen extends StatelessWidget {
  const AchievementScreen({super.key, required this.viewModel});

  final AchievementViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final achievements = viewModel.achievements;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Pencapaian (${viewModel.unlockedCount}/${viewModel.totalCount})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...achievements.map((Achievement achievement) {
              final unlocked = achievement.isUnlocked;
              final statusText = unlocked
                  ? 'Terbuka pada Jam ${achievement.unlockedHour ?? 0}'
                  : 'Terkunci';

              return Card(
                child: ListTile(
                  leading: Icon(
                    unlocked ? Icons.emoji_events : Icons.lock_outline,
                    color: unlocked ? Colors.amber : Colors.grey,
                  ),
                  title: Text(achievement.achievementName),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(achievement.description),
                      const SizedBox(height: 4),
                      Text(
                        '$statusText • +${achievement.rewardCoins} koin',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

