import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/app_repository.dart';
import '../models/expense.dart';
import '../utils/format.dart';
import '../utils/palette.dart';
import '../utils/photo_view_web.dart' if (dart.library.io) '../utils/photo_view_io.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.active,
    required this.onOpenExpenses,
    required this.onOpenSalary,
  });

  final bool active;
  final VoidCallback onOpenExpenses;
  final VoidCallback onOpenSalary;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _SalarySummary {
  const _SalarySummary({required this.total, required this.remaining});

  final int total;
  final int remaining;
}

class _HomeScreenState extends State<HomeScreen> {
  PeriodGroup _period = PeriodGroup.day;
  Future<List<Expense>>? _expenses;
  Future<_SalarySummary>? _salary;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _reload();
  }

  void _reload() {
    setState(() {
      _expenses = appRepository.getExpenses();
      _salary = _loadSalary();
    });
  }

  Future<_SalarySummary> _loadSalary() async {
    final period = monthKey(DateTime.now());
    final salaries = await appRepository.getSalaries(period);
    final allocations = await appRepository.getAllocations(period);
    final total = salaries.fold<int>(0, (sum, item) => sum + item.amount);
    final used = allocations.fold<int>(0, (sum, item) => sum + item.amount);
    return _SalarySummary(total: total, remaining: total - used);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: FutureBuilder<List<Expense>>(
              future: _expenses,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Gagal memuat data: ${snapshot.error}'),
                  );
                }
                final expenses = List<Expense>.of(snapshot.data ?? const [])
                  ..sort((a, b) => b.date.compareTo(a.date));
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildPeriodSwitcher(),
                      const SizedBox(height: 16),
                      _buildHero(expenses),
                      const SizedBox(height: 24),
                      _buildSalaryShortcut(),
                      const SizedBox(height: 24),
                      _buildFeed(expenses),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      color: AppColors.surface,
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            child: const Icon(
              Icons.wallet,
              size: 18,
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DompetSaku',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              Text(
                'Beranda & Rekap',
                style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.offline_pin, size: 14, color: AppColors.primary),
                SizedBox(width: 6),
                Text(
                  'Offline • HP',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSwitcher() {
    final buttons = <Widget>[];
    for (final period in PeriodGroup.values) {
      if (buttons.isNotEmpty) buttons.add(const SizedBox(width: 4));
      final active = period == _period;
      buttons.add(
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: active ? AppColors.surfaceContainerLowest : null,
              borderRadius: BorderRadius.circular(999),
              boxShadow: active
                  ? const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: InkWell(
              onTap: () => setState(() => _period = period),
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: Text(
                    _periodLabel(period),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: active
                          ? AppColors.primary
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(children: buttons),
    );
  }

  Widget _buildHero(List<Expense> expenses) {
    final current = expenses
        .where((expense) => isInCurrentPeriod(expense.date, _period))
        .toList();
    final total = current.fold<int>(0, (sum, item) => sum + item.amount);
    final proofs = current.where(_hasProof).length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x29000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                'Total Pengeluaran',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onPrimaryContainer,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _periodBadge(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatRupiah(total),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${current.length} catatan • $proofs bukti foto & screenshot tersimpan',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildCategoryChip(
                  'Makan',
                  _categoryTotal(current, 'Makan'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCategoryChip(
                  'Belanja',
                  _categoryTotal(current, 'Belanja'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCategoryChip(
                  'Transport',
                  _categoryTotal(current, 'Transport'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, int amount) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatRupiah(amount),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalaryShortcut() {
    return FutureBuilder<_SalarySummary>(
      future: _salary,
      builder: (context, snapshot) {
        final summary = snapshot.data;
        final detail = summary == null
            ? 'Kalkulasi gaji bulanan'
            : 'Sisa ${formatRupiah(summary.remaining)} dari ${formatRupiah(summary.total)}';
        return InkWell(
          onTap: widget.onOpenSalary,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    size: 20,
                    color: AppColors.onSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Kalkulasi Gaji',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Terpisah',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeed(List<Expense> expenses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Text(
              'Catatan & Bukti',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
            const Spacer(),
            InkWell(
              onTap: widget.onOpenExpenses,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  '+ Catat Baru',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (expenses.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Belum ada catatan pengeluaran.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant),
            ),
          )
        else
          ...expenses.take(8).map(_buildExpenseCard),
      ],
    );
  }

  Widget _buildExpenseCard(Expense expense) {
    final photo = expense.photo == null ? null : buildPhotoImage(expense.photo!);
    final qris = expense.note.toLowerCase().contains('qris');
    final proofLabel = _proofLabel(expense);
    final time = DateFormat('HH:mm', 'id_ID').format(expense.date);
    final subtitle = '$time • $proofLabel';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: expense.photo != null ? () => _showProof(expense) : null,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: photo ?? Container(
                    color: AppColors.surfaceContainer,
                    child: Icon(
                      qris
                          ? Icons.screenshot
                          : expense.note.toLowerCase().contains('parkir')
                              ? Icons.local_parking
                              : Icons.receipt_long_outlined,
                      size: 22,
                      color: qris
                          ? AppColors.secondary
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.note.isEmpty ? expense.category : expense.note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          qris ? Icons.qr_code_2 : Icons.photo_camera_outlined,
                          size: 13,
                          color: qris ? AppColors.secondary : AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '-${formatRupiah(expense.amount)}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProof(Expense expense) {
    final image = buildPhotoImage(expense.photo!);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.note.isEmpty ? expense.category : expense.note,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        '${formatDate(expense.date)} • ${_proofLabel(expense)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup pratinjau',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 256,
                child: image == null
                    ? Container(
                        color: AppColors.surfaceContainer,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          size: 40,
                          color: AppColors.onSurfaceVariant,
                        ),
                      )
                    : InteractiveViewer(child: image),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Nominal Tercatat',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                Text(
                  '-${formatRupiah(expense.amount)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool _hasProof(Expense expense) =>
      expense.photo != null || expense.note.toLowerCase().contains('qris');

  String _proofLabel(Expense expense) {
    if (expense.photo != null) return 'Foto Kuitansi';
    if (expense.note.toLowerCase().contains('qris')) return 'Screenshot QRIS';
    return 'Tanpa bukti foto';
  }

  int _categoryTotal(List<Expense> expenses, String category) => expenses
      .where(
        (expense) => expense.category.toLowerCase() == category.toLowerCase(),
      )
      .fold<int>(0, (sum, item) => sum + item.amount);

  String _periodLabel(PeriodGroup period) {
    switch (period) {
      case PeriodGroup.day:
        return 'Hari';
      case PeriodGroup.week:
        return 'Minggu';
      case PeriodGroup.month:
        return 'Bulan';
      case PeriodGroup.year:
        return 'Tahun';
    }
  }

  String _periodBadge() {
    final now = DateTime.now();
    switch (_period) {
      case PeriodGroup.day:
        return 'Hari Ini • ${DateFormat('d MMM', 'id_ID').format(now)}';
      case PeriodGroup.week:
        final start = now.subtract(Duration(days: now.weekday - 1));
        final end = start.add(const Duration(days: 6));
        return 'Minggu Ini • ${start.day}–${DateFormat('d MMM', 'id_ID').format(end)}';
      case PeriodGroup.month:
        return DateFormat('MMMM yyyy', 'id_ID').format(now);
      case PeriodGroup.year:
        return 'Tahun ${now.year}';
    }
  }
}
