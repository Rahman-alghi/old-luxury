import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:old_luxury/utils/format.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('formatRupiah memakai format Indonesia', () {
    expect(formatRupiah(3000000), 'Rp3.000.000');
    expect(formatRupiah(0), 'Rp0');
  });

  test('groupKey mengikuti periode yang dipilih', () {
    final date = DateTime(2026, 12, 18);
    expect(groupKey(date, PeriodGroup.day), '2026-12-18');
    expect(groupKey(date, PeriodGroup.month), '2026-12');
    expect(groupKey(date, PeriodGroup.year), '2026');
  });

  test('tanggal hari ini termasuk periode hari ini', () {
    expect(isInCurrentPeriod(DateTime.now(), PeriodGroup.day), isTrue);
  });
}
