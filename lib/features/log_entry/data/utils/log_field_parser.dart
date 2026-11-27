String parseStringOrStringListFromJson(
  dynamic value, {
  String separator = ', ',
}) {
  if (value == null) return '';
  if (value is String) return value;
  if (value is List) {
    return value
        .map((item) => item?.toString().trim() ?? '')
        .where((item) => item.isNotEmpty)
        .join(separator);
  }
  return value.toString();
}
