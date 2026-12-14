Uri interviewCalendarLink(String company, String role, DateTime start) {
  String stamp(DateTime date) => date
      .toUtc()
      .toIso8601String()
      .replaceAll(RegExp(r'[-:]'), '')
      .replaceFirst(RegExp(r'\.\d+'), '');

  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': 'Interview: $company',
    'details': '$role (added from Intern Trail)',
    'dates': '${stamp(start)}/${stamp(start.add(const Duration(hours: 1)))}',
  });
}

/// Accepts "example.com/job" as well as full links. Null if it is not usable.
Uri? parseJobLink(String text) {
  var value = text.trim();
  if (value.isEmpty || value.contains(' ')) return null;
  if (!value.contains('://')) value = 'https://$value';
  final uri = Uri.tryParse(value);
  if (uri == null || !uri.host.contains('.')) return null;
  return uri.scheme == 'http' || uri.scheme == 'https' ? uri : null;
}
