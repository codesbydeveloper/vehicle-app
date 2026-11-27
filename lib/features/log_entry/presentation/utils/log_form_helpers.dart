DateTime? parseApiDate(String? value) {
  if (value == null || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

String reverseMissionReliability(String? value) {
  switch (value) {
    case 'FMC':
      return 'Fully mission capable (FMC)';
    case 'PMC':
      return 'Partially mission capable (PMC)';
    case 'NMC':
      return 'Non mission capable (NMC)';
    default:
      return 'Fully mission capable (FMC)';
  }
}
