import '../models/expense.dart';
import '../models/salary.dart';
import 'app_database.dart';
import 'app_repository_base.dart';

class DatabaseRepository implements AppRepository {
  @override
  Future<List<Expense>> getExpenses() => AppDatabase.instance.getExpenses();

  @override
  Future<String?> savePhoto(String sourcePath) =>
      AppDatabase.instance.savePhoto(sourcePath);

  @override
  Future<void> insertExpense(Expense expense) =>
      AppDatabase.instance.insertExpense(expense);

  @override
  Future<void> deleteExpense(Expense expense) =>
      AppDatabase.instance.deleteExpense(expense);

  @override
  Future<List<SalaryEntry>> getSalaries(String period) =>
      AppDatabase.instance.getSalaries(period);

  @override
  Future<List<Allocation>> getAllocations(String period) =>
      AppDatabase.instance.getAllocations(period);

  @override
  Future<void> insertSalary(SalaryEntry entry) =>
      AppDatabase.instance.insertSalary(entry);

  @override
  Future<void> deleteSalary(int id) => AppDatabase.instance.deleteSalary(id);

  @override
  Future<void> insertAllocation(Allocation allocation) =>
      AppDatabase.instance.insertAllocation(allocation);

  @override
  Future<void> deleteAllocation(int id) =>
      AppDatabase.instance.deleteAllocation(id);
}

AppRepository createLocalRepository() => DatabaseRepository();
