import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icons.dart';
import '../widgets/category_style_picker.dart';
import '../widgets/common.dart';
import '../widgets/evaluation_view.dart';

/// Anggaran dengan siklus tanggal fleksibel, kelola kategori, dan Tabungan.
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action, {
    String? success,
  }) async {
    try {
      await action();
      if (success != null && context.mounted) showMessage(context, success);
    } on AppException catch (e) {
      if (context.mounted) showMessage(context, e.message, error: true);
    }
  }

  Future<void> _editTotal(BuildContext context, AppController c) async {
    final m = c.selectedMonth;
    final r = await askAmount(
      context,
      title: 'Anggaran total (${c.periodLabel(m)})',
      initial: c.budgetOf(m, null),
      helper: 'Isi 0 untuk menghapus anggaran total',
    );
    if (r == null || !context.mounted) return;
    await _run(context, () => c.setBudget(m, null, r.$1));
  }

  Future<void> _editCategoryLimit(
    BuildContext context,
    AppController c,
    Category cat,
  ) async {
    final m = c.selectedMonth;
    final r = await askAmount(
      context,
      title: 'Batas ${cat.name}',
      initial: c.budgetOf(m, cat.id),
      helper: 'Isi 0 untuk menghapus batas',
    );
    if (r == null || !context.mounted) return;
    await _run(context, () => c.setBudget(m, cat.id, r.$1));
  }

  Future<void> _openPeriodSheet(BuildContext context, AppController c) async {
    bool useCustom = c.settings.useCustomRange;
    int startDay = c.settings.budgetStartDay;
    DateTime customStart =
        c.settings.customStartDate ?? c.activePeriod.start;
    DateTime customEnd = c.settings.customEndDate ??
        DateTime(
          c.activePeriod.end.year,
          c.activePeriod.end.month,
          c.activePeriod.end.day,
        );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final accent = accentColorAt(c.settings.accentColorIndex);
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  12,
                  0,
                  12,
                  MediaQuery.of(ctx).viewInsets.bottom + 14,
                ),
                child: _BudgetGlassSheet(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const Text(
                        'Atur Periode Anggaran',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Pilih siklus tanggal gajian bulanan atau rentang tanggal bebas.',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(
                            value: false,
                            icon: Icon(Icons.repeat_rounded),
                            label: Text('Siklus Bulanan'),
                          ),
                          ButtonSegment(
                            value: true,
                            icon: Icon(Icons.date_range_rounded),
                            label: Text('Rentang Kustom'),
                          ),
                        ],
                        selected: {useCustom},
                        onSelectionChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => useCustom = v.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      if (!useCustom) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Mulai setiap tanggal:',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            DropdownButton<int>(
                              value: startDay,
                              items: [
                                for (int d = 1; d <= 28; d++)
                                  DropdownMenuItem(
                                    value: d,
                                    child: Text('Tanggal $d'),
                                  ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => startDay = v);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          startDay == 1
                              ? 'Periode berjalan normal dari tanggal 1 sampai akhir bulan.'
                              : 'Contoh: tanggal $startDay bulan ini s.d. tanggal ${startDay - 1} bulan depan.',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ] else ...[
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.event_available_rounded),
                          title: const Text('Tanggal Mulai'),
                          subtitle: Text(dateLabel(customStart)),
                          trailing: const Icon(Icons.edit_calendar_rounded),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: customStart,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) {
                              setState(() {
                                customStart = picked;
                                if (customEnd.isBefore(customStart)) {
                                  customEnd = customStart;
                                }
                              });
                            }
                          },
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.event_busy_rounded),
                          title: const Text('Tanggal Selesai'),
                          subtitle: Text(dateLabel(customEnd)),
                          trailing: const Icon(Icons.edit_calendar_rounded),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: customEnd.isBefore(customStart)
                                  ? customStart
                                  : customEnd,
                              firstDate: customStart,
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) {
                              setState(() => customEnd = picked);
                            }
                          },
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style:
                              FilledButton.styleFrom(backgroundColor: accent),
                          onPressed: () async {
                            HapticFeedback.lightImpact();
                            Navigator.pop(ctx);
                            if (useCustom) {
                              await c.setCustomDateRange(
                                  customStart, customEnd);
                            } else {
                              await c.setBudgetStartDay(startDay);
                            }
                            if (context.mounted) {
                              showMessage(
                                  context, 'Periode anggaran diperbarui');
                            }
                          },
                          child: const Text('Terapkan Periode'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openCategoryForm(
    BuildContext context,
    AppController c, {
    Category? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    int selectedIcon = existing?.icon ?? 4;
    int selectedColor = existing?.color ?? 4;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final inkColor = isDark ? Colors.white : AppColors.ink;
            final mutedColor = isDark ? Colors.white60 : AppColors.muted;
            final activeColor = colorAt(selectedColor);
            final activeIcon = iconAt(selectedIcon);
            final previewName = nameCtrl.text.trim().isEmpty
                ? 'Nama Kategori'
                : nameCtrl.text.trim();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  12,
                  0,
                  12,
                  MediaQuery.of(ctx).viewInsets.bottom + 14,
                ),
                child: _BudgetGlassSheet(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: mutedColor.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                        Text(
                          existing == null
                              ? 'Tambah Kategori Pengeluaran'
                              : 'Edit Kategori',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: inkColor,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Live Preview Kategori Liquid Glass
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: activeColor.withValues(alpha: 0.14),
                            border: Border.all(
                              color: activeColor.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: activeColor,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: activeColor.withValues(alpha: 0.4),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(activeIcon, color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      previewName,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: inkColor,
                                      ),
                                    ),
                                    Text(
                                      'Kategori Pengeluaran',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: mutedColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        TextField(
                          controller: nameCtrl,
                          autofocus: existing == null,
                          textCapitalization: TextCapitalization.words,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Nama Kategori',
                            hintText: 'Misal: Kopi, Cicilan, Skincare',
                            filled: true,
                            fillColor: isDark
                                ? Colors.white.withValues(alpha: 0.06)
                                : Colors.white.withValues(alpha: 0.8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Tombol Pop-up Logo & Warna Fleksibel
                        Row(
                          children: [
                            Expanded(
                              child: _GlassActionTile(
                                accent: activeColor,
                                icon: activeIcon,
                                label: 'Logo Kategori',
                                onTap: () async {
                                  final picked =
                                      await showLiquidCategoryIconSheet(
                                    context: ctx,
                                    selectedIconIndex: selectedIcon,
                                    accentColor: activeColor,
                                  );
                                  if (picked != null) {
                                    setState(() => selectedIcon = picked);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _GlassActionTile(
                                accent: activeColor,
                                colorSwatch: activeColor,
                                label: 'Warna Fleksibel',
                                onTap: () async {
                                  final picked =
                                      await showLiquidFlexibleColorSheet(
                                    context: ctx,
                                    selectedColorIndex: selectedColor,
                                    previewIcon: activeIcon,
                                  );
                                  if (picked != null) {
                                    setState(() => selectedColor = picked);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Batal'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: activeColor,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.pop(ctx, true);
                                },
                                child: const Text('Simpan'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (saved != true || !context.mounted) return;
    final cleanName = nameCtrl.text.trim();
    if (cleanName.isEmpty) {
      showMessage(context, 'Nama kategori tidak boleh kosong.', error: true);
      return;
    }

    final cat = Category(
      id: existing?.id,
      name: cleanName,
      type: 'expense',
      icon: selectedIcon,
      color: selectedColor,
    );
    await _run(
      context,
      () => c.saveCategory(cat),
      success: existing == null
          ? 'Kategori ditambahkan'
          : 'Kategori diperbarui',
    );
  }

  Future<void> _deleteCategory(
    BuildContext context,
    AppController c,
    Category cat,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus kategori "${cat.name}"?',
      message:
          'Kategori ini akan dihapus dari daftar anggaran. Riwayat transaksi lama tetap aman tersimpan.',
      okLabel: 'Hapus',
    );
    if (!ok || !context.mounted) return;
    await _run(
      context,
      () => c.deleteCategory(cat),
      success: 'Kategori dihapus',
    );
  }

  Future<void> _closeMonth(
    BuildContext context,
    AppController c,
    int surplus,
  ) async {
    final m = c.selectedMonth;
    final label = c.periodLabel(m);
    final ok = await confirmDialog(
      context,
      title: 'Tutup buku $label?',
      message:
          'Sisa anggaran ${rupiah(surplus)} akan dipindahkan ke Tabungan. Periode ini tidak bisa ditutup dua kali.',
      okLabel: 'Tutup & pindahkan',
    );
    if (!ok || !context.mounted) return;
    await _run(
      context,
      () => c.closeMonth(m),
      success: '${rupiah(surplus)} dipindahkan ke Tabungan',
    );
  }

  Future<void> _saving(
    BuildContext context,
    AppController c,
    String type,
  ) async {
    final r = await askAmount(
      context,
      title: type == 'in' ? 'Setor ke tabungan' : 'Tarik dari tabungan',
      withNote: true,
      okLabel: type == 'in' ? 'Setor' : 'Tarik',
    );
    if (r == null || !context.mounted) return;
    await _run(
      context,
      () => c.addSaving(type, r.$1, r.$2),
      success: type == 'in' ? 'Setoran dicatat' : 'Penarikan dicatat',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final m = c.selectedMonth;
    final key = c.periodKey(m);
    final periodText = c.periodLabel(m);
    final budget = c.effectiveBudget(m);
    final spent = c.totalOf(m, 'expense');
    final byCat = c.expenseByCategory(m);
    final closed = c.isClosed(m);
    final expenseCats = c.activeCategories('expense');
    final canCopy = !c.settings.useCustomRange &&
        !c.hasBudgetsIn(m) &&
        c.hasBudgetsIn(DateTime(m.year, m.month - 1));
    final ratio = budget > 0 ? spent / budget : 0.0;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;
    final accent = accentColorAt(c.settings.accentColorIndex);
    final themeSpec = c.activeThemeSpec;
    final themeIcons = c.activeThemeIcons;
    final savingsGradient = themedSavingsGradient(themeSpec);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          const PageTitle(
            'Anggaran & Tabungan',
            subtitle: 'Kendalikan pengeluaran dengan periode fleksibel',
          ),
          const MonthSwitcher(),
          const SizedBox(height: 8),

          // ---------------- Info Siklus / Tanggal Fleksibel
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.date_range_rounded, color: accent, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.settings.useCustomRange
                            ? 'Rentang Tanggal Kustom'
                            : 'Siklus Mulai Tgl ${c.settings.budgetStartDay}',
                        style: TextStyle(fontSize: 11, color: mutedColor),
                      ),
                      Text(
                        periodText,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: inkColor,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openPeriodSheet(context, c),
                  icon: const Icon(Icons.tune_rounded, size: 16),
                  label: const Text('Atur Tanggal'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ---------------- Ringkasan anggaran
          Panel(
            child: budget <= 0
                ? Column(
                    children: [
                      EmptyState(
                        icon: themeIcons.budgetOutlined,
                        text:
                            'Belum ada anggaran untuk periode ini. Atur anggaran total atau batas per kategori.',
                      ),
                      FilledButton.icon(
                        onPressed: () => _editTotal(context, c),
                        style: FilledButton.styleFrom(backgroundColor: accent),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Atur anggaran total'),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              c.hasExplicitTotal(m)
                                  ? 'Anggaran total'
                                  : 'Anggaran (jumlah batas kategori)',
                              style: TextStyle(color: mutedColor, fontSize: 12),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _editTotal(context, c),
                            icon: const Icon(Icons.edit_rounded, size: 16),
                            label: const Text('Ubah total'),
                          ),
                        ],
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          rupiah(budget),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: inkColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      BudgetBar(spent: spent, limit: budget, height: 12),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Terpakai ${rupiah(spent)}',
                            style: TextStyle(color: inkColor),
                          ),
                          Text(
                            spent > budget
                                ? 'Minus ${rupiah(spent - budget)}'
                                : 'Sisa ${rupiah(budget - spent)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: budgetColor(
                                ratio,
                                warningRatio: c.warningRatio,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          if (canCopy)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _run(
                    context,
                    c.copyBudgetsFromPrevious,
                    success: 'Anggaran periode lalu disalin',
                  ),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Salin anggaran periode sebelumnya'),
                ),
              ),
            ),

          // ---------------- Tutup buku / evaluasi
          if (budget > 0) ...[
            const SizedBox(height: 12),
            if (closed)
              Panel(
                color: AppColors.teal.withValues(alpha: 0.12),
                child: Row(
                  children: [
                    const Icon(Icons.lock_rounded, color: AppColors.teal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Periode ini sudah ditutup. Sisa ${rupiah(c.closings[key] ?? 0)} telah dipindahkan ke Tabungan.',
                        style: TextStyle(color: inkColor),
                      ),
                    ),
                  ],
                ),
              )
            else if (spent > budget)
              Panel(
                gradient: kDeficitGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'Anggaran minus (over-budget)',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pengeluaran melebihi anggaran sebesar ${rupiah(spent - budget)}.',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => EvaluationScreen(month: m),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.red,
                      ),
                      child: const Text('Lihat laporan evaluasi'),
                    ),
                  ],
                ),
              )
            else
              Panel(
                gradient: kSafeGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(themeIcons.spark, color: Colors.white),
                        const SizedBox(width: 8),
                        const Text(
                          'Anggaran surplus',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      budget - spent > 0
                          ? 'Sisa ${rupiah(budget - spent)} bisa dipindahkan ke Tabungan dengan menutup buku periode ini.'
                          : 'Anggaran terpakai tepat 100%, belum ada sisa untuk ditabung.',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: budget - spent > 0
                          ? () => _closeMonth(context, c, budget - spent)
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.teal,
                      ),
                      child: const Text('Tutup buku & pindahkan ke tabungan'),
                    ),
                  ],
                ),
              ),
          ],

          // ---------------- Batas per kategori + Kelola Kategori
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(child: SectionTitle('Batas per kategori')),
              TextButton.icon(
                onPressed: () => _openCategoryForm(context, c),
                icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                label: const Text('Tambah'),
              ),
            ],
          ),
          if (expenseCats.isEmpty)
            Panel(
              child: EmptyState(
                icon: themeIcons.category,
                text: 'Belum ada kategori pengeluaran.',
              ),
            )
          else
            for (final cat in expenseCats)
              Panel(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                onTap: () => _editCategoryLimit(context, c, cat),
                child: Builder(
                  builder: (context) {
                    final limit = c.budgetOf(m, cat.id);
                    final used = byCat[cat.id] ?? 0;
                    return Column(
                      children: [
                        Row(
                          children: [
                            CategoryAvatar(
                              icon: cat.iconData,
                              color: cat.colorValue,
                              size: 40,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cat.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: inkColor,
                                    ),
                                  ),
                                  Text(
                                    limit > 0
                                        ? '${rupiah(used)} / ${rupiah(limit)}'
                                        : 'Terpakai ${rupiah(used)} \u2022 belum ada batas',
                                    style: TextStyle(
                                      color: mutedColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: Icon(
                                Icons.more_vert_rounded,
                                size: 20,
                                color: mutedColor,
                              ),
                              onSelected: (value) {
                                if (value == 'limit') {
                                  _editCategoryLimit(context, c, cat);
                                } else if (value == 'edit') {
                                  _openCategoryForm(context, c, existing: cat);
                                } else if (value == 'delete') {
                                  _deleteCategory(context, c, cat);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'limit',
                                  child: Text('Atur batas anggaran'),
                                ),
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit nama, ikon & warna'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(
                                    'Hapus kategori',
                                    style: TextStyle(color: AppColors.red),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (limit > 0) ...[
                          const SizedBox(height: 10),
                          BudgetBar(spent: used, limit: limit, height: 8),
                        ],
                      ],
                    );
                  },
                ),
              ),

          // ---------------- Tabungan
          const SectionTitle('Tabungan'),
          Panel(
            gradient: savingsGradient,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(themeIcons.wallet, color: Colors.white),
                    const SizedBox(width: 8),
                    const Text(
                      'Kantong tabungan',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    rupiah(c.savingsBalance),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _saving(context, c, 'in'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: themeSpec.primaryColor,
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Setor'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _saving(context, c, 'out'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white24,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.remove_rounded),
                        label: const Text('Tarik'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              'Tabungan adalah kantong pencatatan; saldo akun Cash/Wallet/Rekening tidak berubah saat sisa anggaran dipindahkan.',
              style: TextStyle(color: mutedColor, fontSize: 11),
            ),
          ),
          const SectionTitle('Riwayat mutasi tabungan'),
          if (c.savings.isEmpty)
            Panel(
              child: EmptyState(
                icon: themeIcons.reportOutlined,
                text: 'Belum ada mutasi tabungan.',
              ),
            )
          else
            for (final s in c.savings.take(30))
              _SavingTile(item: s, themeIcons: themeIcons),
        ],
      ),
    );
  }
}

class _GlassActionTile extends StatelessWidget {
  final Color accent;
  final IconData? icon;
  final Color? colorSwatch;
  final String label;
  final VoidCallback onTap;

  const _GlassActionTile({
    required this.accent,
    this.icon,
    this.colorSwatch,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final radius = BorderRadius.circular(16);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radius,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.white.withValues(alpha: 0.78),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.16)
                  : Colors.white.withValues(alpha: 0.92),
            ),
          ),
          child: Row(
            children: [
              if (colorSwatch != null)
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: colorSwatch,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                  ),
                )
              else
                Icon(icon ?? Icons.category_rounded, color: accent, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: inkColor,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: inkColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetGlassSheet extends StatelessWidget {
  final Widget child;

  const _BudgetGlassSheet({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(28);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      const Color(0xFF1E2230).withValues(alpha: 0.9),
                      const Color(0xFF141722).withValues(alpha: 0.85),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.94),
                      Colors.white.withValues(alpha: 0.84),
                    ],
            ),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.22)
                  : Colors.white.withValues(alpha: 0.95),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _SavingTile extends StatelessWidget {
  final SavingMutation item;
  final AppThemeIcons themeIcons;

  const _SavingTile({required this.item, required this.themeIcons});

  @override
  Widget build(BuildContext context) {
    final color = item.isIn ? AppColors.teal : AppColors.orange;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;

    return Panel(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CategoryAvatar(
            icon: item.isIn ? themeIcons.income : themeIcons.expense,
            color: color,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: inkColor,
                  ),
                ),
                Text(
                  dateLabel(item.date),
                  style: TextStyle(color: mutedColor, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${item.isIn ? '+' : '-'}${rupiah(item.amount)}',
            style: TextStyle(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}
