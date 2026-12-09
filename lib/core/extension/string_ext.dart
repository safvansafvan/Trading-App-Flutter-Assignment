extension StringExtension on String? {
  bool isNullOrEmpty() => this == null || this!.isEmpty;

  /// Single-space-normalised, trimmed copy ("  my   list " → "my list").
  String normalizedSpaces() =>
      (this ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
}
