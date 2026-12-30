import '../models/expense.dart';
import '../models/salary.dart';
import 'app_repository_base.dart';

class UnsupportedRepository implements AppRepository {
  @override
  Future<List<Expense>> getExpenses() =>
      throw UnsupportedError('Database lokal tidak tersedia di web.');

  @override
  Future<String?> savePhoto(String sourcePath) =>
      throw UnsupportedError('Penyimpanan file tidak tersedia di web.');

  @override
  Future<void> insertExpense(Expense expense) =>
      throw UnsupportedError('Database lokal tidak tersedia di web.');

  @override
  Future<void> deleteExpense(Expense expense) =>
      throw UnsupportedError('Database lokal tidak tersedia di web.');

  @override
  Future<List<SalaryEntry>> getSalaries(String period) =>
      throw UnsupportedError('Database lokal tidak tersedia di web.');

  @override
  Future<List<Allocation>> getAllocations(String period) =>
      throw UnsupportedError('Database lokal tidak tersedia di web.');

  @override
  Future<void> insertSalary(SalaryEntry entry) =>
      throw UnsupportedError('Database lokal tidak tersedia di web.');

  @override
  Future<void> deleteSalary(int id) =>
      throw UnsupportedError('Database lokal tidak tersedia di web.');

  @override
  Future<void> insertAllocation(Allocation allocation) =>
      throw UnsupportedError('Database lokal tidak tersedia di web.');

  @override
  Future<void> deleteAllocation(int id) =>
      throw UnsupportedError('Database lokal tidak tersedia di web.');
}

AppRepository createLocalRepository() => UnsupportedRepository();
