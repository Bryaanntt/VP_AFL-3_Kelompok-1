enum PetStage {
  bayi('Bayi'),
  remaja('Remaja'),
  dewasa('Dewasa');

  const PetStage(this.label);

  final String label;

  bool isAtLeast(PetStage other) => index >= other.index;
}
