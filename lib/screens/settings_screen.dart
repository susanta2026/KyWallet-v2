import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icons.dart';
import '../widgets/account_sheet.dart';
import '../widgets/category_style_picker.dart';
import '../widgets/common.dart';
import '../widgets/liquid_motion_glass.dart';

/// Pengaturan: tampilan, siklus anggaran, manajemen dompet/akun, dan kategori.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _tab = 'general'; // general | account | income | expense

  Future<void> _openCategorySheet([Category? existing]) {
    final type = _tab == 'income' ? 'income' : 'expense';
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: _CategorySheet(existing: existing, type: type),
      ),
    );
  }

  Future<void> _deleteCategory(Category cat) async {
    final controller = context.read<AppController>();
    final ok = await confirmDialog(
      context,
      title: 'Hapus kategori?',
      message:
          'Kategori "${cat.name}" akan dihapus dari daftar pilihan. Riwayat transaksi yang sudah tersimpan tetap aman dan tetap menampilkan kategori ini.',
      okLabel: 'Hapus',
      danger: true,
    );
    if (!ok || !mounted) return;
    try {
      await controller.deleteCategory(cat);
      if (!mounted) return;
      showMessage(context, 'Kategori dihapus');
    } on AppException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
    }
  }

  Future<void> _deleteAccount(Account acc) async {
    final controller = context.read<AppController>();
    final ok = await confirmDialog(
      context,
      title: 'Hapus dompet / akun?',
      message:
          'Akun "${acc.name}" (saldo ${rupiah(acc.balance)}) akan disembunyikan dari daftar pilihan dan total saldo. Riwayat transaksi lama tetap aman.',
      okLabel: 'Hapus',
      danger: true,
    );
    if (!ok || !mounted) return;
    try {
      await controller.deleteAccount(acc);
      if (!mounted) return;
      showMessage(context, 'Dompet/akun dihapus');
    } on AppException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
    }
  }

  Future<void> _pickCustomRange(AppController c) async {
    final now = DateTime.now();
    final initialRange = DateTimeRange(
      start: c.settings.customStartDate ?? c.activePeriod.start,
      end: c.settings.customEndDate ?? DateTime(now.year, now.month, now.day),
    );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: initialRange,
    );
    if (picked == null || !mounted) return;
    await c.setCustomDateRange(picked.start, picked.end);
    if (mounted) {
      showMessage(context, 'Rentang tanggal kustom diterapkan');
    }
  }

  Future<void> _resetPreferences(AppController c) async {
    final ok = await confirmDialog(
      context,
      title: 'Reset preferensi tampilan?',
      message:
          'Tema, warna aksen, siklus anggaran, dan tab awal akan dikembalikan ke setelan standar. Data transaksi dan saldo tidak akan terhapus.',
      okLabel: 'Reset',
    );
    if (!ok || !mounted) return;
    await c.setThemePreset(AppThemePreset.liquidGlass);
    await c.updateSettings(const AppSettings());
    if (mounted) {
      showMessage(context, 'Pengaturan dikembalikan ke standar');
    }
  }

  Future<void> _copySummary(AppController c) async {
    final accounts = [
      for (final type in AccountType.all) ...c.activeAccountsByType(type),
    ];
    final totalBalance = accounts.fold<int>(0, (sum, a) => sum + a.balance);
    final incCount = c.activeCategories('income').length;
    final expCount = c.activeCategories('expense').length;
    final period = c.periodLabel(c.selectedMonth);

    final text = [
      'KyWallet v2.0.0 — Ringkasan Offline',
      'Tema aktif: ${c.activeThemeSpec.name}',
      'Periode aktif: $period',
      'Dompet aktif: ${accounts.length} (Total: ${rupiah(totalBalance)})',
      'Kategori: $incCount pemasukan, $expCount pengeluaran',
    ].join('\n');

    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      showMessage(context, 'Ringkasan data disalin ke clipboard');
    }
  }

  Widget _buildGeneralTab(AppController c) {
    final s = c.settings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;
    final accent = accentColorAt(s.accentColorIndex);
    final themeIcons = c.activeThemeIcons;

    final accounts = [
      for (final type in AccountType.all) ...c.activeAccountsByType(type),
    ];
    final totalBalance = accounts.fold<int>(0, (sum, a) => sum + a.balance);
    final incCount = c.activeCategories('income').length;
    final expCount = c.activeCategories('expense').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Tampilan & Tema (10 Gaya)'),
        ThickLiquidGlass(
          tintColor: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Koleksi tema',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: inkColor,
                    ),
                  ),
                  Text(
                    c.activeThemeSpec.name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                c.activeThemeSpec.tagline,
                style: TextStyle(fontSize: 12, color: mutedColor),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kThemePresets.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.35,
                ),
                itemBuilder: (context, idx) {
                  final spec = kThemePresets[idx];
                  final selected = c.themePreset == spec.preset;
                  final presetIcons = iconsForThemePreset(spec.preset);

                  return LiquidPressEffect(
                    borderRadius: 18,
                    pressedScale: 0.96,
                    onTap: () => c.setThemePreset(spec.preset),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: selected
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  spec.primaryColor.withValues(alpha: 0.24),
                                  spec.secondaryColor.withValues(alpha: 0.14),
                                ],
                              )
                            : null,
                        color: selected
                            ? null
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.white.withValues(alpha: 0.72)),
                        border: Border.all(
                          width: selected ? 2 : 1,
                          color: selected
                              ? spec.primaryColor
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.16)
                                  : Colors.white.withValues(alpha: 0.92)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              gradient: spec.gradient,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              presetIcons.spark,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  spec.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: inkColor,
                                  ),
                                ),
                                Text(
                                  spec.tagline,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: mutedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (selected)
                            Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: spec.primaryColor,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 24),
              Text(
                'Mode tema',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_rounded, size: 16),
                      label: Text('Sistem'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_rounded, size: 16),
                      label: Text('Terang'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_rounded, size: 16),
                      label: Text('Gelap'),
                    ),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (v) {
                    HapticFeedback.selectionClick();
                    c.updateSettings(s.copyWith(themeMode: v.first));
                  },
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Warna aksen',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: inkColor,
                    ),
                  ),
                  Text(
                    accentChoiceAt(s.accentColorIndex).name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (var i = 0; i < kAccentChoices.length; i++)
                    LiquidPressEffect(
                      borderRadius: 99,
                      pressedScale: 0.90,
                      onTap: () =>
                          c.updateSettings(s.copyWith(accentColorIndex: i)),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: kAccentChoices[i].color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: i == s.accentColorIndex
                                ? inkColor
                                : Colors.white.withValues(alpha: 0.45),
                            width: i == s.accentColorIndex ? 3 : 1.2,
                          ),
                          boxShadow: i == s.accentColorIndex
                              ? [
                                  BoxShadow(
                                    color: kAccentChoices[i]
                                        .color
                                        .withValues(alpha: 0.5),
                                    blurRadius: 10,
                                  ),
                                ]
                              : null,
                        ),
                        child: i == s.accentColorIndex
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 18,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),

        const SectionTitle('Siklus & Peringatan Anggaran'),
        ThickLiquidGlass(
          tintColor: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mulai siklus setiap tanggal',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: inkColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.useCustomRange
                              ? 'Saat ini memakai rentang tanggal kustom'
                              : (s.budgetStartDay == 1
                                  ? 'Normal tiap tanggal 1 - akhir bulan'
                                  : 'Tgl ${s.budgetStartDay} bulan ini s.d. tgl ${s.budgetStartDay - 1} bulan depan'),
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                  DropdownButton<int>(
                    value: s.budgetStartDay,
                    items: [
                      for (int d = 1; d <= 28; d++)
                        DropdownMenuItem(value: d, child: Text('Tgl $d')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        HapticFeedback.selectionClick();
                        c.setBudgetStartDay(v);
                      }
                    },
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rentang tanggal kustom',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: inkColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.useCustomRange
                              ? c.periodLabel(c.selectedMonth)
                              : 'Atur tanggal mulai & selesai bebas',
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                  if (s.useCustomRange)
                    TextButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        c.clearCustomDateRange();
                      },
                      child: const Text('Nonaktifkan'),
                    ),
                  OutlinedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _pickCustomRange(c);
                    },
                    child: Text(s.useCustomRange ? 'Ubah' : 'Pilih'),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Batas peringatan anggaran',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: inkColor,
                    ),
                  ),
                  Text(
                    '${s.budgetAlertPercent}%',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ],
              ),
              Text(
                'Progress bar anggaran berubah kuning saat pemakaian mencapai ${s.budgetAlertPercent}%.',
                style: TextStyle(fontSize: 12, color: mutedColor),
              ),
              Slider(
                value: s.budgetAlertPercent.toDouble(),
                min: 50,
                max: 95,
                divisions: 9,
                label: '${s.budgetAlertPercent}%',
                onChanged: (v) =>
                    c.updateSettings(s.copyWith(budgetAlertPercent: v.round())),
              ),
            ],
          ),
        ),

        const SectionTitle('Akses Cepat & Manajemen Data'),
        ThickLiquidGlass(
          tintColor: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _QuickStatPill(
                      label: 'Dompet Aktif',
                      value: '${accounts.length}',
                      accent: accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickStatPill(
                      label: 'Kategori',
                      value: '${incCount + expCount}',
                      accent: accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: accent.withValues(alpha: isDark ? 0.16 : 0.10),
                  border: Border.all(color: accent.withValues(alpha: 0.30)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Saldo Dompet',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                    Text(
                      rupiah(totalBalance),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: inkColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        showAccountSheet(context);
                      },
                      icon: Icon(themeIcons.wallet, size: 18),
                      label: const Text('Tambah Dompet'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        setState(() => _tab = 'expense');
                        _openCategorySheet();
                      },
                      icon: Icon(themeIcons.category, size: 18),
                      label: const Text('Tambah Kategori'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _copySummary(c),
                  icon: const Icon(Icons.content_copy_rounded, size: 18),
                  label: const Text('Salin Ringkasan Data Offline'),
                ),
              ),
            ],
          ),
        ),

        const SectionTitle('Preferensi Lainnya'),
        ThickLiquidGlass(
          tintColor: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halaman awal saat dibuka',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: inkColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tab utama yang langsung tampil',
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                  DropdownButton<int>(
                    value: s.defaultTabIndex,
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('Beranda')),
                      DropdownMenuItem(value: 1, child: Text('Transaksi')),
                      DropdownMenuItem(value: 2, child: Text('Anggaran')),
                      DropdownMenuItem(value: 3, child: Text('Laporan')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        HapticFeedback.selectionClick();
                        c.updateSettings(s.copyWith(defaultTabIndex: v));
                      }
                    },
                  ),
                ],
              ),
              const Divider(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _resetPreferences(c),
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('Reset preferensi ke standar'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabContent(AppController c) {
    final isGeneral = _tab == 'general';
    final isAccount = _tab == 'account';
    final cats = (isGeneral || isAccount)
        ? const <Category>[]
        : c.activeCategories(_tab);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;
    final accent = accentColorAt(c.settings.accentColorIndex);
    final themeIcons = c.activeThemeIcons;

    if (isGeneral) {
      return _buildGeneralTab(c);
    }

    if (isAccount) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final type in AccountType.all) ...[
            if (c.activeAccountsByType(type).isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
                child: Text(
                  AccountType.label(type),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: mutedColor,
                  ),
                ),
              ),
              for (final acc in c.activeAccountsByType(type))
                ThickLiquidGlass(
                  tintColor: acc.colorValue,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  onTap: () => showAccountSheet(context, existing: acc),
                  child: Row(
                    children: [
                      CategoryAvatar(
                        icon: acc.icon,
                        color: acc.colorValue,
                        size: 42,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              acc.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: inkColor,
                              ),
                            ),
                            Text(
                              rupiah(acc.balance),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: acc.balance < 0
                                    ? AppColors.red
                                    : mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ubah',
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          showAccountSheet(context, existing: acc);
                        },
                        icon: const Icon(
                          Icons.edit_rounded,
                          color: AppColors.blue,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus',
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          _deleteAccount(acc);
                        },
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.red,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ],
      );
    }

    if (cats.isEmpty) {
      return ThickLiquidGlass(
        tintColor: accent,
        child: EmptyState(
          icon: themeIcons.category,
          text: 'Belum ada kategori. Ketuk tombol Kategori untuk menambah.',
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final cat in cats)
          ThickLiquidGlass(
            tintColor: cat.colorValue,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            onTap: () => _openCategorySheet(cat),
            child: Row(
              children: [
                CategoryAvatar(
                  icon: cat.iconData,
                  color: cat.colorValue,
                  size: 42,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    cat.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: inkColor,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Ubah',
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _openCategorySheet(cat);
                  },
                  icon: const Icon(Icons.edit_rounded, color: AppColors.blue),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _deleteCategory(cat);
                  },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.red,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  int get _subTabIndex {
    switch (_tab) {
      case 'account':
        return 1;
      case 'income':
        return 2;
      case 'expense':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final isGeneral = _tab == 'general';
    final isAccount = _tab == 'account';

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;
    final accent = accentColorAt(c.settings.accentColorIndex);
    final themeSpec = c.activeThemeSpec;
    final themeIcons = c.activeThemeIcons;
    final mainGradient = themedMainGradient(themeSpec, c.settings.accentColorIndex);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: isGeneral
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 72),
              child: LiquidPressEffect(
                borderRadius: 28,
                onTap: () => isAccount
                    ? showAccountSheet(context)
                    : _openCategorySheet(),
                child: FloatingActionButton.extended(
                  onPressed: isAccount
                      ? () => showAccountSheet(context)
                      : _openCategorySheet,
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(isAccount ? 'Dompet' : 'Kategori'),
                ),
              ),
            ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 14, 20, isGeneral ? 105 : 155),
          children: [
            const PageTitle(
              'Pengaturan',
              subtitle: 'Tema, siklus anggaran, dompet & kategori',
            ),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<String>(value: 'general', label: Text('Umum')),
                  ButtonSegment<String>(value: 'account', label: Text('Dompet')),
                  ButtonSegment<String>(value: 'income', label: Text('Masuk')),
                  ButtonSegment<String>(value: 'expense', label: Text('Keluar')),
                ],
                selected: {_tab},
                onSelectionChanged: (s) {
                  HapticFeedback.selectionClick();
                  setState(() => _tab = s.first);
                },
              ),
            ),
            const SizedBox(height: 14),
            LiquidMenuSwitcher(
              currentIndex: _subTabIndex,
              duration: const Duration(milliseconds: 240),
              child: KeyedSubtree(
                key: ValueKey<String>('settings_$_tab'),
                child: _buildTabContent(c),
              ),
            ),
            const SectionTitle('Tentang'),
            ThickLiquidGlass(
              tintColor: accent,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: mainGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      themeIcons.spark,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KyWallet v2.0.0 · ${c.activeThemeSpec.name}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: inkColor,
                          ),
                        ),
                        Text(
                          'Seluruh data tersimpan offline di perangkat ini.',
                          style: TextStyle(color: mutedColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _QuickStatPill({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.72),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.92),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: mutedColor),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: inkColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategorySheet extends StatefulWidget {
  final Category? existing;
  final String type;

  const _CategorySheet({required this.existing, required this.type});

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  final TextEditingController _name = TextEditingController();
  late String _type;
  late int _icon;
  late int _color;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? widget.type;
    _icon = e?.icon ?? 23;
    _color = e?.color ?? 0;
    _name.text = e?.name ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final controller = context.read<AppController>();
    final name = _name.text.trim();
    if (name.isEmpty) {
      showMessage(context, 'Nama kategori tidak boleh kosong.', error: true);
      return;
    }
    final duplicate = controller.activeCategories(_type).any(
          (c) =>
              c.name.toLowerCase() == name.toLowerCase() &&
              c.id != widget.existing?.id,
        );
    if (duplicate) {
      showMessage(context, 'Kategori "$name" sudah ada.', error: true);
      return;
    }
    final cat = Category(
      id: widget.existing?.id,
      name: name,
      type: _type,
      icon: _icon,
      color: _color,
    );
    try {
      await controller.saveCategory(cat);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on AppException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorAt(_color);
    final editing = widget.existing != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;
    final accent = accentColorAt(
      context.watch<AppController>().settings.accentColorIndex,
    );

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      const Color(0xFF1F2434).withValues(alpha: 0.90),
                      const Color(0xFF131622).withValues(alpha: 0.86),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.92),
                      Colors.white.withValues(alpha: 0.82),
                    ],
            ),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.25)
                  : Colors.white.withValues(alpha: 0.96),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CategoryAvatar(icon: iconAt(_icon), color: color, size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        editing ? 'Ubah kategori' : 'Kategori baru',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: inkColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 24,
                  decoration: InputDecoration(
                    labelText: 'Nama kategori',
                    filled: true,
                    fillColor: isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : Colors.white.withValues(alpha: 0.85),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                if (!editing) ...[
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment<String>(
                          value: 'income',
                          label: Text('Pemasukan'),
                        ),
                        ButtonSegment<String>(
                          value: 'expense',
                          label: Text('Pengeluaran'),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (s) {
                        HapticFeedback.selectionClick();
                        setState(() => _type = s.first);
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: LiquidPressEffect(
                        borderRadius: 16,
                        onTap: () async {
                          final picked = await showLiquidCategoryIconSheet(
                            context: context,
                            selectedIconIndex: _icon,
                            accentColor: color,
                          );
                          if (picked != null && mounted) {
                            setState(() => _icon = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.07)
                                : Colors.white.withValues(alpha: 0.82),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.20)
                                  : Colors.white.withValues(alpha: 0.95),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(iconAt(_icon), color: color, size: 22),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Logo Diperluas',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: inkColor,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: mutedColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LiquidPressEffect(
                        borderRadius: 16,
                        onTap: () async {
                          final picked = await showLiquidFlexibleColorSheet(
                            context: context,
                            selectedColorIndex: _color,
                            previewIcon: iconAt(_icon),
                          );
                          if (picked != null && mounted) {
                            setState(() => _color = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.07)
                                : Colors.white.withValues(alpha: 0.82),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.20)
                                  : Colors.white.withValues(alpha: 0.95),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Warna Fleksibel',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: inkColor,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: mutedColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Ikon Cepat',
                  style: TextStyle(fontWeight: FontWeight.w700, color: inkColor),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < kCategoryIcons.length; i++)
                      LiquidPressEffect(
                        borderRadius: 14,
                        pressedScale: 0.92,
                        onTap: () => setState(() => _icon = i),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: i == _icon
                                ? color
                                : color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            kCategoryIcons[i],
                            color: i == _icon ? Colors.white : color,
                            size: 22,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Warna Cepat',
                  style: TextStyle(fontWeight: FontWeight.w700, color: inkColor),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < kCategoryColors.length; i++)
                      LiquidPressEffect(
                        borderRadius: 99,
                        pressedScale: 0.90,
                        onTap: () => setState(() => _color = i),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: kCategoryColors[i],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: i == _color
                                  ? inkColor
                                  : Colors.white.withValues(alpha: 0.4),
                              width: i == _color ? 3 : 1,
                            ),
                          ),
                          child: i == _color
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _save();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(
                      editing ? 'Simpan perubahan' : 'Tambah kategori',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
