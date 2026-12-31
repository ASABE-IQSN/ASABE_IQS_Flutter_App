import 'package:intl/intl.dart';

String feet(num? distance) => distance == null ? '–' : '${distance.toStringAsFixed(2)} ft';

String ordinal(int n) {
  if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
  return '$n${switch (n % 10) { 1 => 'st', 2 => 'nd', 3 => 'rd', _ => 'th' }}';
}

String clock(num seconds) {
  final s = seconds < 0 ? 0 : seconds.ceil();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// Scores without a pointless ".0".
String points(num? n) =>
    n == null ? '–' : NumberFormat('#,##0.#').format(n);

/// The server sends event and schedule times as the time on the clock at the
/// event, marked as UTC. Showing them unconverted is what makes them right.
DateTime? eventTime(Object? value) => value is String ? DateTime.tryParse(value)?.toUtc() : null;

String timeOfDay(DateTime? t) => t == null ? '' : DateFormat.jm().format(t);
String day(DateTime? t) => t == null ? '' : DateFormat('EEEE, MMMM d').format(t);
String date(DateTime? t) => t == null ? '' : DateFormat('MMMM d, y').format(t);

String ago(DateTime then) {
  final gap = DateTime.now().difference(then);
  if (gap.inMinutes < 1) return 'just now';
  if (gap.inHours < 1) return '${gap.inMinutes} min ago';
  if (gap.inDays < 1) return '${gap.inHours} hr ago';
  return gap.inDays == 1 ? 'yesterday' : '${gap.inDays} days ago';
}

String stateLabel(String? state) => switch (state) {
      null || '' => '',
      'DNC' => 'Did not compete',
      'COMPLETED' => 'Finished',
      final s => s[0] + s.substring(1).toLowerCase().replaceAll('_', ' '),
    };

const upcomingStates = {'SCHEDULED', 'CHECKED_IN', 'ON_DECK'};
