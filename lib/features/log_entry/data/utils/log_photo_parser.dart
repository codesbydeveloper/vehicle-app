List<String> parsePhotosFromJson(dynamic value) {
  if (value is! List) return const [];

  final result = <String>[];
  for (final entry in value) {
    if (entry is String && entry.trim().isNotEmpty) {
      result.add(entry.trim());
      continue;
    }
    if (entry is Map) {
      final raw = entry['url'] ?? entry['path'] ?? entry['photo'] ?? entry['file'];
      if (raw != null && raw.toString().trim().isNotEmpty) {
        result.add(raw.toString().trim());
      }
    }
  }
  return result;
}
