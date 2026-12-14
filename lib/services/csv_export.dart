import 'dart:convert';

import 'package:share_plus/share_plus.dart';

import '../models/application.dart';
import '../widgets/format.dart';

/// Turns the applications into spreadsheet (CSV) text.
String toCsv(List<Application> applications) {
  String cell(String value) {
    // Stops a spreadsheet from treating typed text as a formula.
    final safe = value.startsWith(RegExp(r'[=+\-@]')) ? "'$value" : value;
    return '"${safe.replaceAll('"', '""')}"';
  }

  final rows = [
    [
      'Company',
      'Role',
      'Status',
      'Date applied',
      'Interview',
      'Job link',
      'Notes',
    ],
    for (final a in applications)
      [
        a.company,
        a.role,
        a.status.label,
        formatDate(a.dateApplied),
        a.interviewDate == null ? '' : formatDateTime(a.interviewDate!),
        a.jobLink,
        a.notes,
      ],
  ];
  return rows.map((row) => row.map(cell).join(',')).join('\r\n');
}

/// Opens the phone's share sheet with the CSV file.
Future<void> shareCsv(List<Application> applications) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(utf8.encode(toCsv(applications)), mimeType: 'text/csv'),
      ],
      fileNameOverrides: ['intern_trail.csv'],
    ),
  );
}
