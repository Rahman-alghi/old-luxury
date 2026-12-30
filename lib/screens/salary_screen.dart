import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/app_repository.dart';
import '../models/salary.dart';
import '../utils/format.dart';
import '../utils/palette.dart';

class SalaryScreen extends StatefulWidget {
  const SalaryScreen({super.key});

  @override
  State<SalaryScreen> createState() => _SalaryScreenState();
}

class _SalaryData {
  const _SalaryData(this.salaries, this.allocations);

  final List<SalaryEntry> salaries;
  final List<Allocation> allocations;
}

class _SalaryScreenState extends State<SalaryScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  Future<_SalaryData>? _data;

  final _amountController = TextEditingController();
  final _sourceController = TextEditingController();
  int? _selectedSalaryId;
  bool _savingDeduction = false;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  Future<_SalaryData> _load() async {
    final period = formatMonthKey(_month);
    final salaries = await appRepository.getSalaries(period);
    final allocations = await appRepository.getAllocations(period);
    return _SalaryData(salaries, allocations);
  }

  void _reload() {
    setState(() => _data = _load());
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      _selectedSalaryId = null;
      _data = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: FutureBuilder<_SalaryData>(
                future: _data,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Gagal memuat data: ${snapshot.error}'),
                    );
                  }
                  final data = snapshot.data ?? const _SalaryData([], []);
                  return _buildContent(data);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      color: AppColors.surface,
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.wallet, size: 18, color: AppColors.onPrimary),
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
                'Kalkulasi Gaji',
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

  Widget _buildContent(_SalaryData data) {
    final totalSalary = data.salaries.fold<int>(0, (sum, item) => sum + item.amount);
    final totalUsed = data.allocations.fold<int>(0, (sum, item) => sum + item.amount);
    final remaining = totalSalary - totalUsed;
    final progress = totalSalary <= 0
        ? 0.0
        : (remaining / totalSalary).clamp(0.0, 1.0);

    final salaryById = {for (final s in data.salaries) s.id: s};
    _selectedSalaryId ??= data.salaries.isNotEmpty ? data.salaries.first.id : null;
    if (_selectedSalaryId != null &&
        !data.salaries.any((s) => s.id == _selectedSalaryId)) {
      _selectedSalaryId = data.salaries.isNotEmpty ? data.salaries.first.id : null;
    }

    final sortedAllocations = List<Allocation>.of(data.allocations)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTitleRow(),
          const SizedBox(height: 16),
          _buildHero(totalSalary, totalUsed, remaining, progress),
          const SizedBox(height: 24),
          _buildDeductionForm(data.salaries),
          const SizedBox(height: 24),
          _buildHistory(sortedAllocations, salaryById, totalSalary),
        ],
      ),
    );
  }

  Widget _buildTitleRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Kalkulasi Gaji',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Fitur Terpisah',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Hitung sisa gaji dengan sistem pengurangan langsung beserta keterangan sumbernya.',
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _monthButton(Icons.chevron_left, () => _shiftMonth(-1), 'Bulan sebelumnya'),
              Expanded(
                child: Center(
                  child: Text(
                    formatPeriodLabel(_month),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ),
              _monthButton(Icons.chevron_right, () => _shiftMonth(1), 'Bulan berikutnya'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _monthButton(IconData icon, VoidCallback onTap, String tooltip) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 20, color: AppColors.onSurfaceVariant, semanticLabel: tooltip),
      ),
    );
  }

  Widget _buildHero(int totalSalary, int totalUsed, int remaining, double progress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x29000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sisa Gaji Saat Ini',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFFFFBFF),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupiah(remaining),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: AppColors.onSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: _openSalaryForm,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Ubah Gaji',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 10,
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.secondaryContainer,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.onSecondary),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Gaji Awal: ${formatRupiah(totalSalary)}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFFFFFBFF)),
                ),
              ),
              Text(
                'Terpakai: -${formatRupiah(totalUsed)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFFFFFBFF)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeductionForm(List<SalaryEntry> salaries) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Catat Pengeluaran dari Gaji',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Nominal Pengurangan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              _ThousandsSeparatorFormatter(),
            ],
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurface,
            ),
            decoration: InputDecoration(
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 14, right: 8),
                child: Text(
                  'Rp',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              hintText: '150.000',
              hintStyle: const TextStyle(color: AppColors.onSurfaceVariant),
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.secondary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Sumber & Keterangan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _sourceController,
            style: const TextStyle(fontSize: 14, color: AppColors.onSurface),
            decoration: InputDecoration(
              hintText: 'Misal: Token listrik — Sumber: Gaji Utama',
              hintStyle: const TextStyle(color: AppColors.onSurfaceVariant),
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.secondary, width: 2),
              ),
            ),
          ),
          if (salaries.length > 1) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _selectedSalaryId,
              decoration: InputDecoration(
                labelText: 'Potong dari sumber gaji',
                labelStyle: const TextStyle(color: AppColors.onSurfaceVariant),
                filled: true,
                fillColor: AppColors.surfaceContainerLow,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: salaries
                  .where((s) => s.id != null)
                  .map(
                    (s) => DropdownMenuItem<int>(
                      value: s.id,
                      child: Text(s.source),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _selectedSalaryId = value),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _savingDeduction ? null : () => _addDeduction(salaries),
            icon: _savingDeduction
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.remove_circle_outline, size: 18),
            label: Text(_savingDeduction ? 'Menyimpan...' : 'Catat Potongan Gaji'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.onSecondary,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(
    List<Allocation> allocations,
    Map<int?, SalaryEntry> salaryById,
    int totalSalary,
  ) {
    // Compute running remaining in chronological order, then display newest-first.
    final chronological = List<Allocation>.of(allocations)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    var running = totalSalary;
    final remainingAfter = <int?, int>{};
    for (final item in chronological) {
      running -= item.amount;
      remainingAfter[item.id] = running;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              const Text(
                'Riwayat Pengurangan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                '${allocations.length} pos tercatat',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (allocations.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Belum ada pengurangan gaji.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant),
            ),
          )
        else
          ...allocations.map((item) {
            final source = salaryById[item.salaryId]?.source ?? 'Gaji';
            final remaining = remainingAfter[item.id] ?? 0;
            final dateLabel = DateFormat('dd MMM', 'id_ID').format(
              DateTime.fromMicrosecondsSinceEpoch(item.createdAt),
            );
            final subtitle = 'Sumber: $source • $dateLabel';
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1)),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.note.isEmpty ? subtitle : '$subtitle • ${item.note}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '-${formatRupiah(item.amount)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sisa ${formatRupiah(remaining)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      onPressed: () => _confirmDeleteAllocation(item),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      color: AppColors.onSurfaceVariant,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Future<void> _addDeduction(List<SalaryEntry> salaries) async {
    if (salaries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan gaji terlebih dahulu.')),
      );
      return;
    }
    final amount = int.tryParse(_amountController.text.replaceAll('.', ''));
    final raw = _sourceController.text.trim();
    if (amount == null || amount <= 0 || raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal dan keterangan wajib diisi.')),
      );
      return;
    }
    final salaryId = _selectedSalaryId ?? salaries.first.id;
    if (salaryId == null) return;

    // Split "Nama — catatan" if user uses dash, else whole text as name.
    var name = raw;
    var note = '';
    final dashIndex = raw.indexOf('—');
    final dashIndex2 = dashIndex >= 0 ? dashIndex : raw.indexOf(' - ');
    if (dashIndex2 >= 0) {
      final sepLen = raw.substring(dashIndex2).startsWith('—') ? 1 : 3;
      name = raw.substring(0, dashIndex2).trim();
      note = raw.substring(dashIndex2 + sepLen).trim();
    }

    setState(() => _savingDeduction = true);
    try {
      await appRepository.insertAllocation(
        Allocation(
          salaryId: salaryId,
          name: name.isEmpty ? raw : name,
          amount: amount,
          note: note,
          createdAt: DateTime.now().microsecondsSinceEpoch,
        ),
      );
      if (!mounted) return;
      _amountController.clear();
      _sourceController.clear();
      setState(() => _savingDeduction = false);
      _reload();
      FocusScope.of(context).unfocus();
    } catch (e) {
      if (!mounted) return;
      setState(() => _savingDeduction = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    }
  }

  Future<void> _openSalaryForm() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _SalaryFormSheet(period: formatMonthKey(_month)),
    );
    if (saved == true) _reload();
  }

  Future<void> _confirmDeleteAllocation(Allocation allocation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus potongan?'),
        content: Text('${allocation.name} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || allocation.id == null) return;
    await appRepository.deleteAllocation(allocation.id!);
    _reload();
  }
}

class _SalaryFormSheet extends StatefulWidget {
  const _SalaryFormSheet({required this.period});

  final String period;

  @override
  State<_SalaryFormSheet> createState() => _SalaryFormSheetState();
}

class _SalaryFormSheetState extends State<_SalaryFormSheet> {
  final _sourceController = TextEditingController(text: 'Gaji Utama');
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _sourceController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Tambah Sumber Gaji',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Periode: ${widget.period}',
              style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            _field(_sourceController, 'Sumber gaji', 'Contoh: Gaji pokok, Freelance'),
            const SizedBox(height: 12),
            _field(
              _amountController,
              'Jumlah (Rp)',
              '3.000.000',
              number: true,
            ),
            const SizedBox(height: 12),
            _field(_noteController, 'Catatan (opsional)', 'Catatan'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.onSecondary,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String hint, {
    bool number = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      inputFormatters: number
          ? [FilteringTextInputFormatter.digitsOnly, _ThousandsSeparatorFormatter()]
          : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppColors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Future<void> _save() async {
    final source = _sourceController.text.trim();
    final amount = int.tryParse(_amountController.text.replaceAll('.', ''));
    if (source.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sumber dan jumlah wajib diisi.')),
      );
      return;
    }
    await appRepository.insertSalary(
      SalaryEntry(
        period: widget.period,
        source: source,
        amount: amount,
        note: _noteController.text.trim(),
        createdAt: DateTime.now().microsecondsSinceEpoch,
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }
}

class _ThousandsSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final positionFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) buffer.write('.');
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
