import 'package:flutter/material.dart';

import '../../../domain/rules/game_rules.dart';

/// One stat (Hunger, Happiness or Energy) shown as a labelled bar (UI-02).
/// It only draws what it is given and knows no ViewModel.
class PetStatBar extends StatelessWidget {
  const PetStatBar({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;

  /// Between GameRules.statMin and GameRules.statMax.
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          SizedBox(width: 64, child: Text(label)),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: value / GameRules.statMax,
                minHeight: 10,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Text('$value', textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}