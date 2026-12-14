/// 14/12/2026
String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

/// 14/12/2026, 09:30
String formatDateTime(DateTime date) =>
    '${formatDate(date)}, ${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';
