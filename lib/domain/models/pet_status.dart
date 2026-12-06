/// Health state of a pet. Derived from stats by [Pet.status], never stored
/// (NFR-ARS-08).
enum PetStatus {
  sakit('Sakit'),
  lapar('Lapar'),
  lelah('Lelah'),
  sehat('Sehat');

  const PetStatus(this.label);

  /// Text shown in the UI (Indonesian, as in the SRS).
  final String label;
}