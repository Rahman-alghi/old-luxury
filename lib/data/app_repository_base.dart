import '../models/expense.dart';
import '../models/salary.dart';

abstract class AppRepository {
  Future<List<Expense>> getExpenses();

  Future<String?> savePhoto(String sourcePath);

  Future<void> insertExpense(Expense expense);

  Future<void> deleteExpense(Expense expense);

  Future<List<SalaryEntry>> getSalaries(String period);

  Future<List<Allocation>> getAllocations(String period);

  Future<void> insertSalary(SalaryEntry entry);

  Future<void> deleteSalary(int id);

  Future<void> insertAllocation(Allocation allocation);

  Future<void> deleteAllocation(int id);
}

String monthKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';

class DummyRepository implements AppRepository {
  DummyRepository() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];
  final List<SalaryEntry> _salaries = <SalaryEntry>[];
  final List<Allocation> _allocations = <Allocation>[];
  int _nextId = 1;

  int get _stamp => DateTime.now().microsecondsSinceEpoch;

  DateTime _daysAgo(int days) {
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day - days);
    return DateTime(date.year, date.month, date.day, 9 + (days % 8), 15);
  }

  void _seed() {
    final now = DateTime.now();
    final period = monthKey(now);
    final previous = monthKey(DateTime(now.year, now.month - 1));

    _salaries.addAll([
      SalaryEntry(
        id: _nextId++,
        period: period,
        source: 'Gaji pokok',
        amount: 3000000,
        note: 'Gaji bulanan',
        createdAt: _stamp,
      ),
      SalaryEntry(
        id: _nextId++,
        period: period,
        source: 'Freelance',
        amount: 3000000,
        note: 'Proyek desain',
        createdAt: _stamp,
      ),
      SalaryEntry(
        id: _nextId++,
        period: period,
        source: 'Ojol',
        amount: 3000000,
        note: 'Order harian',
        createdAt: _stamp,
      ),
      SalaryEntry(
        id: _nextId++,
        period: previous,
        source: 'Gaji pokok',
        amount: 3000000,
        note: 'Gaji bulanan',
        createdAt: _stamp,
      ),
    ]);

    final firstId = _salaries.first.id!;
    _allocations.addAll([
      Allocation(
        id: _nextId++,
        salaryId: firstId,
        name: 'Nabung',
        amount: 1000000,
        note: 'Dana darurat',
        createdAt: _stamp,
      ),
      Allocation(
        id: _nextId++,
        salaryId: firstId,
        name: 'Orang tua',
        amount: 750000,
        note: 'Transfer bulanan',
        createdAt: _stamp,
      ),
      Allocation(
        id: _nextId++,
        salaryId: firstId,
        name: 'Cicilan',
        amount: 500000,
        note: 'Cicilan laptop',
        createdAt: _stamp,
      ),
      Allocation(
        id: _nextId++,
        salaryId: _salaries[1].id!,
        name: 'Nabung',
        amount: 1500000,
        note: 'Liburan',
        createdAt: _stamp,
      ),
    ]);

    _expenses.addAll([
      Expense(
        id: _nextId++,
        amount: 25000,
        date: _daysAgo(0),
        category: 'Makan',
        source: 'Gaji pokok',
        note: 'Makan siang',
        createdAt: _stamp,
      ),
      Expense(
        id: _nextId++,
        amount: 60000,
        date: _daysAgo(0),
        category: 'Transport',
        source: 'Ojol',
        note: 'Bensin',
        createdAt: _stamp,
      ),
      Expense(
        id: _nextId++,
        amount: 150000,
        date: _daysAgo(2),
        category: 'Belanja',
        source: 'Freelance',
        note: 'Kebutuhan rumah',
        createdAt: _stamp,
      ),
      Expense(
        id: _nextId++,
        amount: 35000,
        date: _daysAgo(5),
        category: 'Makan',
        source: 'Gaji pokok',
        note: 'Kopi',
        createdAt: _stamp,
      ),
      Expense(
        id: _nextId++,
        amount: 450000,
        date: _daysAgo(12),
        category: 'Tagihan',
        source: 'Gaji pokok',
        note: 'Listrik dan internet',
        createdAt: _stamp,
      ),
      Expense(
        id: _nextId++,
        amount: 275000,
        date: _daysAgo(40),
        category: 'Belanja',
        source: 'Freelance',
        note: 'Pakaian',
        createdAt: _stamp,
      ),
      Expense(
        id: _nextId++,
        amount: 900000,
        date: _daysAgo(400),
        category: 'Tagihan',
        source: 'Gaji pokok',
        note: 'Asuransi tahunan',
        createdAt: _stamp,
      ),
    ]);
  }

  @override
  Future<List<Expense>> getExpenses() async => List<Expense>.of(_expenses);

  @override
  Future<String?> savePhoto(String sourcePath) async => null;

  @override
  Future<void> insertExpense(Expense expense) async {
    _expenses.insert(
      0,
      Expense(
        id: _nextId++,
        amount: expense.amount,
        date: expense.date,
        category: expense.category,
        source: expense.source,
        note: expense.note,
        photo: expense.photo,
        createdAt: expense.createdAt,
      ),
    );
  }

  @override
  Future<void> deleteExpense(Expense expense) async {
    _expenses.removeWhere((item) => item.id == expense.id);
  }

  @override
  Future<List<SalaryEntry>> getSalaries(String period) async =>
      _salaries.where((item) => item.period == period).toList();

  @override
  Future<List<Allocation>> getAllocations(String period) async {
    final ids = _salaries
        .where((item) => item.period == period)
        .map((item) => item.id)
        .toSet();
    return _allocations.where((item) => ids.contains(item.salaryId)).toList();
  }

  @override
  Future<void> insertSalary(SalaryEntry entry) async {
    _salaries.insert(
      0,
      SalaryEntry(
        id: _nextId++,
        period: entry.period,
        source: entry.source,
        amount: entry.amount,
        note: entry.note,
        createdAt: entry.createdAt,
      ),
    );
  }

  @override
  Future<void> deleteSalary(int id) async {
    _salaries.removeWhere((item) => item.id == id);
    _allocations.removeWhere((item) => item.salaryId == id);
  }

  @override
  Future<void> insertAllocation(Allocation allocation) async {
    _allocations.insert(
      0,
      Allocation(
        id: _nextId++,
        salaryId: allocation.salaryId,
        name: allocation.name,
        amount: allocation.amount,
        note: allocation.note,
        createdAt: allocation.createdAt,
      ),
    );
  }

  @override
  Future<void> deleteAllocation(int id) async {
    _allocations.removeWhere((item) => item.id == id);
  }
}
