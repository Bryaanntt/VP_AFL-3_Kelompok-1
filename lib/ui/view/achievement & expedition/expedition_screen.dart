import 'package:flutter/material.dart';

import '../../../domain/models/achievement & expedition/destination.dart';
import '../../../domain/models/achievement & expedition/pending_reward.dart';
import '../../../domain/models/pets & time/pet.dart';
import '../../../domain/results/action_result.dart';
import '../../viewmodel/achievement & expedition/expedition_view_model.dart';
import '../../widget/achievement & expedition/expedition_tile.dart';

/// Expeditions screen (UI-05, FR-EKS-01..05).
/// Knows only [ExpeditionViewModel] (NFR-ARS-02).
class ExpeditionScreen extends StatefulWidget {
  const ExpeditionScreen({super.key, required this.viewModel});

  final ExpeditionViewModel viewModel;

  @override
  State<ExpeditionScreen> createState() => _ExpeditionScreenState();
}

class _ExpeditionScreenState extends State<ExpeditionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          widget.viewModel.destinations.isEmpty &&
          !widget.viewModel.isLoadingDestinations) {
        widget.viewModel.loadDestinations();
      }
    });
  }

  Future<void> _onDepart(Destination destination) async {
    final result = await widget.viewModel.depart(destination);
    if (!mounted) return;
    if (result is ActionRejected) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result.message)));
    }
  }

  Future<void> _onClaim(PendingReward reward) async {
    final error = await widget.viewModel.claim(reward);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildPetSelector(vm),
            const SizedBox(height: 16),
            _buildDestinationsSection(vm),
            const SizedBox(height: 16),
            _buildRunningExpeditionsSection(vm),
            const SizedBox(height: 16),
            _buildPendingRewardsSection(vm),
          ],
        );
      },
    );
  }

  Widget _buildPetSelector(ExpeditionViewModel vm) {
    final pets = vm.pets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pilih Peliharaan',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (pets.isEmpty)
          const Text('Belum ada peliharaan.')
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: pets.map((Pet pet) {
              final selected = pet.id == vm.selectedPetId;
              final onExpedition = vm.isPetOnExpedition(pet.id);
              final label = onExpedition
                  ? '${pet.name} (Ekspedisi)'
                  : '${pet.name} (${pet.stage.label}, E:${pet.energy})';
              return ChoiceChip(
                label: Text(label),
                selected: selected,
                onSelected: (_) => vm.selectPet(pet.id),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildDestinationsSection(ExpeditionViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Destinasi Ekspedisi',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (vm.isLoadingDestinations && vm.destinations.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          )
        else if (vm.destinationsError != null && vm.destinations.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vm.destinationsError!),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: vm.isLoadingDestinations
                        ? null
                        : vm.loadDestinations,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          if (vm.destinationsError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(child: Text(vm.destinationsError!)),
                  TextButton(
                    onPressed: vm.isLoadingDestinations
                        ? null
                        : vm.loadDestinations,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ...vm.destinations.map((d) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          d.destinationName,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text('${d.hours} jam'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Min tahap: ${d.minStage} • Min energi: ${d.minEnergy} • Biaya energi: ${d.energyCost}',
                    ),
                    Text('Hadiah: ${d.coinMin}-${d.coinMax} koin'),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: vm.selectedPetId == null
                            ? null
                            : () => _onDepart(d),
                        child: const Text('Berangkat'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildRunningExpeditionsSection(ExpeditionViewModel vm) {
    final running = vm.runningExpeditions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ekspedisi Berjalan',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (running.isEmpty)
          const Text('Tidak ada ekspedisi yang sedang berjalan.')
        else
          ...running.map(
            (exp) => ExpeditionTile(
              expedition: exp,
              petName: vm.petNameFor(exp.petId),
              remainingHours: vm.remainingHours(exp),
            ),
          ),
      ],
    );
  }

  Widget _buildPendingRewardsSection(ExpeditionViewModel vm) {
    final rewards = vm.pendingRewards;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hadiah Menunggu', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (rewards.isEmpty)
          const Text('Belum ada hadiah yang menunggu diklaim.')
        else
          ...rewards.map((reward) {
            final claiming = vm.isClaiming(reward.id);
            return Card(
              child: ListTile(
                leading: const Icon(Icons.card_giftcard),
                title: Text(reward.destinationName),
                subtitle: Text('Selesai pada Jam ${reward.completedHour}'),
                trailing: ElevatedButton(
                  onPressed: claiming ? null : () => _onClaim(reward),
                  child: claiming
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Klaim'),
                ),
              ),
            );
          }),
      ],
    );
  }
}
