/// Growth stage of a pet. Derived from age and care points by [Pet.stage],
/// never stored (NFR-ARS-08).
///
/// The declaration order matters: bayi < remaja < dewasa. [isAtLeast] relies
/// on it, and the names match the 'minStage' strings from ExpeditionService.
enum PetStage {
  bayi('Bayi'),
  remaja('Remaja'),
  dewasa('Dewasa');

  const PetStage(this.label);

  /// Text shown in the UI (Indonesian, as in the SRS).
  final String label;

  /// True when this stage is [other] or later, e.g. dewasa.isAtLeast(remaja).
  bool isAtLeast(PetStage other) => index >= other.index;
}