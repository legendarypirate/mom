String isoDate(DateTime d) {
  final z = DateTime(d.year, d.month, d.day);
  return '${z.year.toString().padLeft(4, '0')}-${z.month.toString().padLeft(2, '0')}-${z.day.toString().padLeft(2, '0')}';
}

DateTime dateAtNoon(DateTime d) => DateTime(d.year, d.month, d.day, 12);

DateTime parseIso(String value) {
  final parts = value.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]), 12);
}

DateTime shiftDays(DateTime d, int n) => DateTime(d.year, d.month, d.day, 12).add(Duration(days: n));

int daysBetween(DateTime a, DateTime b) {
  final aa = DateTime(a.year, a.month, a.day);
  final bb = DateTime(b.year, b.month, b.day);
  return bb.difference(aa).inDays;
}

int daysBetweenIso(String a, String b) => daysBetween(parseIso(a), parseIso(b));

String niceDate(String? value) {
  if (value == null || value.isEmpty) return 'Товлоогүй';
  final d = parseIso(value);
  return '${d.year} оны ${d.month}-р сарын ${d.day}';
}

String monthDay(String? value) {
  if (value == null || value.isEmpty) return '-';
  final d = parseIso(value);
  return '${d.month}-р сарын ${d.day}';
}

const mongolianMonths = [
  '1-р сар',
  '2-р сар',
  '3-р сар',
  '4-р сар',
  '5-р сар',
  '6-р сар',
  '7-р сар',
  '8-р сар',
  '9-р сар',
  '10-р сар',
  '11-р сар',
  '12-р сар',
];

String monthGroup(String date) {
  final d = parseIso(date);
  return '${d.year} · ${d.month}-р сар';
}

String todayIso() => isoDate(DateTime.now());

String timeHm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Without the year when it is this year.
String shortDate(String? value) {
  if (value == null || value.isEmpty) return '-';
  return parseIso(value).year == DateTime.now().year ? monthDay(value) : niceDate(value);
}

/// 'Өнөөдөр', 'Маргааш' or how many days are left.
String daysLeft(String date) {
  final n = daysBetweenIso(todayIso(), date);
  if (n == 0) return 'Өнөөдөр';
  if (n == 1) return 'Маргааш';
  return '$n хоногийн дараа';
}
