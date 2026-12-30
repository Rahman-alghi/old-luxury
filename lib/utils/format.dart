import 'package:intl/intl.dart';

enum PeriodGroup { day, week, month, year }

final NumberFormat _rupiahFormatter = NumberFormat.decimalPattern('id_ID');

String formatRupiah(int amount) => 'Rp${_rupiahFormatter.format(amount)}';

String formatDate(DateTime date) => DateFormat('dd MMM yyyy', 'id_ID').format(date);

String formatMonthKey(DateTime date) => DateFormat('yyyy-MM').format(date);

String formatPeriodLabel(DateTime date) => DateFormat('MMMM yyyy', 'id_ID').format(date);

DateTime _midnight(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime _isoWeekThursday(DateTime date) {
  final day = _midnight(date);
  return day.add(Duration(days: 4 - day.weekday));
}

int _isoWeekNumber(DateTime date) {
  final thursday = _isoWeekThursday(date);
  final startOfYear = DateTime(thursday.year);
  return ((thursday.difference(startOfYear).inDays) ~/ 7) + 1;
}

String groupKey(DateTime date, PeriodGroup group) {
  switch (group) {
    case PeriodGroup.day:
      return DateFormat('yyyy-MM-dd').format(date);
    case PeriodGroup.week:
      final thursday = _isoWeekThursday(date);
      return '${thursday.year}-W${_isoWeekNumber(date).toString().padLeft(2, '0')}';
    case PeriodGroup.month:
      return formatMonthKey(date);
    case PeriodGroup.year:
      return date.year.toString();
  }
}

String groupLabel(DateTime date, PeriodGroup group) {
  switch (group) {
    case PeriodGroup.day:
      return DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(date);
    case PeriodGroup.week:
      return 'Minggu ke-${_isoWeekNumber(date)} • ${_isoWeekThursday(date).year}';
    case PeriodGroup.month:
      return DateFormat('MMMM yyyy', 'id_ID').format(date);
    case PeriodGroup.year:
      return date.year.toString();
  }
}

String currentPeriodLabel(PeriodGroup group) {
  switch (group) {
    case PeriodGroup.day:
      return 'Total hari ini';
    case PeriodGroup.week:
      return 'Total minggu ini';
    case PeriodGroup.month:
      return 'Total bulan ini';
    case PeriodGroup.year:
      return 'Total tahun ini';
  }
}

bool isInCurrentPeriod(DateTime date, PeriodGroup group) =>
    groupKey(date, group) == groupKey(DateTime.now(), group);
