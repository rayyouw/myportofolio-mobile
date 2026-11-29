/// Formats [date] as `12 Nov 2026`.
String formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// Builds the period string stored by Django, e.g. `2025 - Now` or
/// `2022 - 2025`. A `null` [end] means the education is still ongoing.
String formatPeriod(DateTime start, DateTime? end) =>
    '${start.year} - ${end == null ? 'Now' : end.year}';

/// Splits comma separated [text] into trimmed, non-empty course names.
List<String> parseCourses(String text) => text
    .split(',')
    .map((course) => course.trim())
    .where((course) => course.isNotEmpty)
    .toList();
