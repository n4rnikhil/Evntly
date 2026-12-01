// Form checks for event submissions. Each returns an error message, or null if valid.

String? validateRequired(String? value) =>
    (value == null || value.trim().isEmpty) ? 'Required' : null;

String? validateRegistrationLink(String? value) {
  final missing = validateRequired(value);
  if (missing != null) return missing;

  final uri = Uri.tryParse(value!.trim());
  final isWebLink = uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
  return isWebLink ? null : 'Enter a full link starting with http:// or https://';
}

String? validateSchedule({
  required DateTime eventDate,
  required DateTime deadline,
  required DateTime now,
}) {
  if (!deadline.isAfter(now)) return 'Registration deadline must be in the future';
  if (deadline.isAfter(eventDate)) return 'Registration deadline must be before the event starts';
  return null;
}
