import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';

/// Dates and numbers the way the user's language writes them.
extension Format on BuildContext {
  String get _code => Localizations.localeOf(this).languageCode;

  String number(num v) => NumberFormat.decimalPattern(_code).format(v);

  /// At most one decimal: 72.5 but 72.
  String decimal(double v) => NumberFormat('#,##0.#', _code).format(v);
  String money(double v, String currency) => NumberFormat.simpleCurrency(locale: _code, name: currency).format(v);
  String day(DateTime d) => DateFormat.yMMMd(_code).format(d);
  String shortDay(DateTime d) => DateFormat.MMMd(_code).format(d);
  String weekday(DateTime d) => _capital(DateFormat.MMMMEEEEd(_code).format(d));
  String month(DateTime d) => _capital(DateFormat.yMMMM(_code).format(d));

  /// 1 = Monday, as the API counts.
  String weekdayName(int iso, {bool short = false}) {
    final date = DateTime(2024, 1, iso); // 1 January 2024 was a Monday.
    return _capital((short ? DateFormat.E(_code) : DateFormat.EEEE(_code)).format(date).replaceAll('.', ''));
  }

  String clock(String hhmm) {
    final parsed = tryParseTime(hhmm);
    return parsed?.format(this) ?? hhmm;
  }

  String ago(DateTime moment) {
    final d = DateTime.now().difference(moment);
    if (d.inMinutes < 1) return t.justNow;
    if (d.inMinutes < 60) return t.minutesAgo(d.inMinutes);
    if (d.inHours < 24) return t.hoursAgo(d.inHours);
    return day(moment);
  }

  String _capital(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

String isoDay(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String hhmm(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay parseTime(String hhmm) {
  return tryParseTime(hhmm) ?? const TimeOfDay(hour: 9, minute: 0);
}

TimeOfDay? tryParseTime(String value) {
  final match = RegExp(r'^(\d{2}):(\d{2})(?::\d{2})?$').firstMatch(value);
  if (match == null) return null;
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  if (hour > 23 || minute > 59) return null;
  return TimeOfDay(hour: hour, minute: minute);
}
