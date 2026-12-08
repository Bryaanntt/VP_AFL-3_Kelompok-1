import 'package:flutter/material.dart';

import '../../../domain/models/achievement & expedition/expedition.dart';

/// Displays one running expedition with pet name and remaining hours (UI-05).
class ExpeditionTile extends StatelessWidget {
  const ExpeditionTile({
    super.key,
    required this.expedition,
    required this.petName,
    required this.remainingHours,
  });

  final Expedition expedition;
  final String petName;
  final int remainingHours;

  @override
  Widget build(BuildContext context) {
    final statusText = remainingHours > 0
        ? 'Sisa $remainingHours jam'
        : 'Selesai';

    return Card(
      child: ListTile(
        leading: const Icon(Icons.explore),
        title: Text(expedition.destinationName),
        subtitle: Text(
          'Peliharaan: $petName (Jam ${expedition.startHour} - ${expedition.endHour})',
        ),
        trailing: Chip(label: Text(statusText)),
      ),
    );
  }
}
