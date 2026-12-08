import 'package:flutter/material.dart';

import '../../../domain/models/pets & time/pet_status.dart';
import '../../../domain/rules/game_rules.dart';
import '../../../domain/rules/messages.dart';
import '../../viewmodel/pets & time/pet_view_model.dart';
import '../../widget/pets/pet_stat_bar.dart';
import '../../widget/pets/pet_avatar.dart';

/// Pets tab (UI-01 and UI-02). Knows only [PetViewModel] (NFR-ARS-02) and
/// imports no repository, use-case or service.
///
/// Three states:
///  - no pet and a new game: ask the first name (UI-01)
///  - no pet after all ran away: free adoption (FR-PET-08)
///  - otherwise: the selected pet with its actions (UI-02)
class PetScreen extends StatefulWidget {
  const PetScreen({super.key, required this.viewModel});

  final PetViewModel viewModel;

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_showPendingMessage);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_showPendingMessage);
    super.dispose();
  }

  /// Every rejected action becomes a SnackBar with the exact message from
  /// the SRS. The message is cleared first, so it is shown only once.
  void _showPendingMessage() {
    final message = widget.viewModel.snackBarMessage;
    if (message == null || !mounted) return;
    widget.viewModel.clearSnackBarMessage();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _chooseFood() async {
    final choices = widget.viewModel.feedChoices;
    final itemId = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: choices.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text(Messages.outOfStock),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final choice in choices)
                    ListTile(
                      title: Text(choice.name),
                      trailing: Text('×${choice.quantity}'),
                      onTap: () =>
                          Navigator.of(sheetContext).pop(choice.itemId),
                    ),
                ],
              ),
      ),
    );
    if (itemId != null) await widget.viewModel.feed(itemId);
  }

  Future<void> _showAdoptDialog() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Adopsi peliharaan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Biaya ${GameRules.adoptCost} koin'),
            const SizedBox(height: 12),
            _NameForm(
              buttonLabel: 'Adopsi',
              onSubmit: (name) async {
                final adopted = await widget.viewModel.adopt(name);
                if (adopted && dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final pet = viewModel.selectedPet;

        // UI-01: first launch.
        if (pet == null && viewModel.isNewGame) {
          return _EmptyState(
            title: 'Beri nama peliharaan pertamamu',
            buttonLabel: 'Mulai',
            onSubmit: (name) async {
              await viewModel.adopt(name);
            },
          );
        }
        // FR-PET-08: every pet ran away, one free adoption.
        if (pet == null) {
          return _EmptyState(
            title: 'Semua peliharaanmu pergi',
            subtitle: 'Kamu boleh mengadopsi satu peliharaan secara gratis.',
            buttonLabel: 'Adopsi Gratis',
            onSubmit: (name) async {
              await viewModel.adopt(name);
            },
          );
        }

        final busy = viewModel.isBusy;
        final expedition = viewModel.expeditionOf(pet.id);
        final activity = expedition == null
            ? 'Di rumah'
            : 'Berekspedisi sampai Jam ${expedition.endHour}';

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (busy) const LinearProgressIndicator(),
            Text(
              'Peliharaan (${viewModel.pets.length}/${GameRules.maxPets})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final p in viewModel.pets)
                  ChoiceChip(
                    label: Text(p.name),
                    selected: p.id == pet.id,
                    onSelected: (_) => viewModel.selectPet(p.id),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: PetAvatar(
                        appearance: pet.appearance,
                        status: pet.status,
                        stage: pet.stage,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            pet.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        Chip(
                          label: Text(pet.status.label),
                          backgroundColor: _statusColor(pet.status)
                              .withValues(alpha: 0.2),
                        ),
                      ],
                    ),
                    Text(
                      '${pet.stage.label} · Umur ${pet.age} jam · '
                      'PP ${pet.carePoints}',
                    ),
                    Text(activity),
                    const SizedBox(height: 12),
                    PetStatBar(
                      label: 'Lapar',
                      value: pet.hunger,
                      icon: Icons.restaurant,
                      color: Colors.orange,
                    ),
                    PetStatBar(
                      label: 'Senang',
                      value: pet.happiness,
                      icon: Icons.favorite,
                      color: Colors.pink,
                    ),
                    PetStatBar(
                      label: 'Energi',
                      value: pet.energy,
                      icon: Icons.bolt,
                      color: Colors.blue,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Buttons are only disabled while an action runs (NFR-UX-01).
            // A pet on an expedition is NOT disabled here: the action must
            // be rejected with "Sedang berekspedisi" (FR-PET-02).
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: busy ? null : _chooseFood,
                  icon: const Icon(Icons.restaurant),
                  label: const Text('Beri Makan'),
                ),
                FilledButton.icon(
                  onPressed: busy ? null : viewModel.play,
                  icon: const Icon(Icons.sports_esports),
                  label: const Text('Main'),
                ),
                FilledButton.icon(
                  onPressed: busy ? null : viewModel.sleep,
                  icon: const Icon(Icons.bedtime),
                  label: const Text('Tidur'),
                ),
                FilledButton.icon(
                  onPressed: busy ? null : viewModel.skipHour,
                  icon: const Icon(Icons.skip_next),
                  label: const Text('Lewati 1 Jam'),
                ),
                OutlinedButton.icon(
                  onPressed: busy ? null : _showAdoptDialog,
                  icon: const Icon(Icons.pets),
                  label: const Text('Adopsi'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Color _statusColor(PetStatus status) => switch (status) {
    PetStatus.sakit => Colors.red,
    PetStatus.lapar => Colors.orange,
    PetStatus.lelah => Colors.blueGrey,
    PetStatus.sehat => Colors.green,
  };
}

/// Full-screen name input: first pet (UI-01) and free adoption (FR-PET-08).
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.buttonLabel,
    required this.onSubmit,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final String buttonLabel;
  final Future<void> Function(String name) onSubmit;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/icon/app_icon.png', width: 96, height: 96),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 16),
            _NameForm(buttonLabel: buttonLabel, onSubmit: onSubmit),
          ],
        ),
      ),
    );
  }
}

/// Name field and submit button. The 1-12 character limit and the unique
/// name rule are checked by the use-case (FR-PET-01); the field only caps
/// the input length.
class _NameForm extends StatefulWidget {
  const _NameForm({required this.buttonLabel, required this.onSubmit});

  final String buttonLabel;
  final Future<void> Function(String name) onSubmit;

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  final TextEditingController _controller = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    await widget.onSubmit(_controller.text);
    if (mounted) setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _controller,
          maxLength: GameRules.petNameMaxLength,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Nama',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(widget.buttonLabel),
        ),
      ],
    );
  }
}
