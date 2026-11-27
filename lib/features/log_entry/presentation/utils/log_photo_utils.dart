import '../../../../core/network/api_config.dart';

String? resolveLogPhotoUrl(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return null;
  if (value.startsWith('http://') || value.startsWith('https://')) return value;
  if (value.startsWith('/')) return '${ApiConfig.baseUrl}$value';
  return '${ApiConfig.baseUrl}/$value';
}

List<String> resolveLogPhotoUrls(List<String> photos) {
  return photos
      .map(resolveLogPhotoUrl)
      .whereType<String>()
      .where((url) => url.isNotEmpty)
      .toList();
}

String? firstLogPhotoUrl(List<String> photos) {
  final urls = resolveLogPhotoUrls(photos);
  return urls.isEmpty ? null : urls.first;
}
