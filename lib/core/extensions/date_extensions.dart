import 'package:intl/intl.dart';

extension DateTimeExtensions on DateTime {
  String get dayLabel {
    final now = DateTime.now();
    if (isSameDay(now)) return 'Aujourd\'hui';
    if (isSameDay(now.add(const Duration(days: 1)))) return 'Demain';
    return DateFormat('EEEE d MMMM', 'fr_FR').format(this);
  }

  String get shortDate => DateFormat('d MMM', 'fr_FR').format(this);

  String get fullDate => DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(this);

  String get time => DateFormat('HH:mm').format(this);

  String get monthYear => DateFormat('MMMM yyyy', 'fr_FR').format(this);

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  String get relativeTime {
    final now = DateTime.now();
    final diff = difference(now);
    if (diff.isNegative) return 'Passé';
    if (diff.inMinutes < 60) return 'Dans ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Dans ${diff.inHours}h';
    return dayLabel;
  }
}

extension DurationExtensions on Duration {
  String get travelDuration {
    final h = inHours;
    final m = inMinutes.remainder(60);
    if (h == 0) return '${m}min';
    if (m == 0) return '${h}h';
    return '${h}h${m.toString().padLeft(2, '0')}';
  }
}
