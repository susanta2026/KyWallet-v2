import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart' show Account, AccountType, Category;
import '../utils/formatters.dart';
import '../utils/icons.dart';
import 'liquid_glass_ui.dart';

/// Pop-up form tambah / edit kategori dengan live preview Liquid Glass,
/// pemilih logo kategori, dan pemilih warna fleksibel.
Future showLiquidCategoryFormSheet({
  required BuildContext context,
  Category? existing,
  String defaultType = 'expense',
}) {
  var type = existing?.type ?? defaultType;
  var iconIndex = existing?.icon ?? 4;
  var colorIndex = existing?.color ?? 4;
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  var isSaving = false;

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;

      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          final activeColor = colorAt(colorIndex);
          final activeIcon = iconAt(iconIndex);

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + bottomInset),
              child: LiquidGlassSurface(
                borderRadius: 28,
                blurSigma: 20,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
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
                            color: theme.colorScheme.onSurfaceVariant.withAlpha(90),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      Text(
                        existing == null ? 'Kategori Baru' : 'Edit Kategori',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Live Preview Liquid Glass
                      LiquidGlassSurface(
                        borderRadius: 20,
                        blurSigma: 12,
                        tintColor: activeColor.withAlpha(36),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: activeColor,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: activeColor.withAlpha(95),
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
                                    nameCtrl.text.trim().isEmpty
                                        ? 'Nama Kategori'
                                        : nameCtrl.text.trim(),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    type == 'income' ? 'Pemasukan' : 'Pengeluaran',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: activeColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (existing == null) ...[
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: const Center(child: Text('Pengeluaran')),
                                selected: type == 'expense',
                                onSelected: (_) {
                                  HapticFeedback.selectionClick();
                                  setSheetState(() => type = 'expense');
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ChoiceChip(
                                label: const Center(child: Text('Pemasukan')),
                                selected: type == 'income',
                                onSelected: (_) {
                                  HapticFeedback.selectionClick();
                                  setSheetState(() => type = 'income');
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                      ],

                      TextField(
                        controller: nameCtrl,
                        onChanged: (_) => setSheetState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Nama Kategori',
                          hintText: 'Contoh: Kopi, Kos, Gaji',
                          filled: true,
                          fillColor: theme.colorScheme.surface.withAlpha(110),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: LiquidGlassSurface(
                              borderRadius: 18,
                              blurSigma: 10,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              onTap: () async {
                                final picked = await showLiquidIconPickerSheet(
                                  context: ctx,
                                  selectedIconIndex: iconIndex,
                                  accentColor: activeColor,
                                );
                                if (picked != null) {
                                  setSheetState(() => iconIndex = picked);
                                }
                              },
                              child: Row(
                                children: [
                                  Icon(activeIcon, color: activeColor, size: 22),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Text(
                                      'Logo',
                                      style: TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: LiquidGlassSurface(
                              borderRadius: 18,
                              blurSigma: 10,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              onTap: () async {
                                final picked = await showLiquidColorPickerSheet(
                                  context: ctx,
                                  selectedColorIndex: colorIndex,
                                  previewIcon: activeIcon,
                                );
                                if (picked != null) {
                                  setSheetState(() => colorIndex = picked);
                                }
                              },
                              child: Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: activeColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Text(
                                      'Warna',
                                      style: TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: activeColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: isSaving
                              ? null
                              : () {
                                  final cleanName = nameCtrl.text.trim();
                                  if (cleanName.isEmpty) return;
                                  HapticFeedback.lightImpact();
                                  setSheetState(() => isSaving = true);
                                  final result = existing == null
                                      ? Category(
                                          name: cleanName,
                                          type: type,
                                          icon: iconIndex,
                                          color: colorIndex,
                                        )
                                      : existing.copyWith(
                                          name: cleanName,
                                          type: type,
                                          icon: iconIndex,
                                          color: colorIndex,
                                        );
                                  Navigator.of(ctx).pop(result);
                                },
                          child: Text(
                            existing == null ? 'Simpan Kategori' : 'Perbarui Kategori',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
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
}

/// Pop-up form tambah / edit dompet atau akun bergaya Liquid Glass.
Future showLiquidAccountFormSheet({
  required BuildContext context,
  Account? existing,
}) {
  var type = existing?.type ?? AccountType.wallet;
  var colorIndex =
      existing?.color ?? AccountType.defaultColorIndex(type);
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final balanceCtrl = TextEditingController(
    text: existing != null ? existing.balance.toString() : '0',
  );
  var isSaving = false;

  const accountTypes = [
    AccountType.wallet,
    AccountType.bank,
    AccountType.cash,
  ];

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;

      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          final activeColor = colorAt(colorIndex);
          final parsedBalance = parseRupiah(balanceCtrl.text);

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + bottomInset),
              child: LiquidGlassSurface(
                borderRadius: 28,
                blurSigma: 20,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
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
                            color: theme.colorScheme.onSurfaceVariant.withAlpha(90),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      Text(
                        existing == null ? 'Dompet / Akun Baru' : 'Edit Dompet / Akun',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Live Preview Saldo & Warna
                      LiquidGlassSurface(
                        borderRadius: 20,
                        blurSigma: 12,
                        tintColor: activeColor.withAlpha(36),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: activeColor,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Icon(
                                AccountType.icon(type),
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nameCtrl.text.trim().isEmpty
                                        ? 'Nama Dompet'
                                        : nameCtrl.text.trim(),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    AccountType.label(type),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatRupiah(parsedBalance),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: activeColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Pilih Tipe via Pop-up
                      LiquidGlassSurface(
                        borderRadius: 18,
                        blurSigma: 10,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        onTap: () async {
                          final picked = await showLiquidChoiceSheet(
                            context: ctx,
                            title: 'Tipe Akun / Dompet',
                            items: accountTypes,
                            titleBuilder: (t) => AccountType.label(t as String),
                            iconBuilder: (t) => AccountType.icon(t as String),
                            colorBuilder: (_) => activeColor,
                            isSelected: (t) => t == type,
                          );
                          if (picked is String) {
                            setSheetState(() => type = picked);
                          }
                        },
                        child: Row(
                          children: [
                            Icon(AccountType.icon(type), color: activeColor),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Tipe: ${AccountType.label(type)}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            const Icon(Icons.expand_more_rounded),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: nameCtrl,
                        onChanged: (_) => setSheetState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Nama Dompet / Akun',
                          hintText: 'Contoh: GoPay, BCA, Kas Harian',
                          filled: true,
                          fillColor: theme.colorScheme.surface.withAlpha(110),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: balanceCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setSheetState(() {}),
                        decoration: InputDecoration(
                          labelText: existing == null ? 'Saldo Awal (Rp)' : 'Saldo Saat Ini (Rp)',
                          filled: true,
                          fillColor: theme.colorScheme.surface.withAlpha(110),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      LiquidGlassSurface(
                        borderRadius: 18,
                        blurSigma: 10,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        onTap: () async {
                          final picked = await showLiquidColorPickerSheet(
                            context: ctx,
                            selectedColorIndex: colorIndex,
                            previewIcon: AccountType.icon(type),
                          );
                          if (picked != null) {
                            setSheetState(() => colorIndex = picked);
                          }
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: activeColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Pilih Warna Dompet',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: activeColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: isSaving
                              ? null
                              : () {
                                  final cleanName = nameCtrl.text.trim();
                                  if (cleanName.isEmpty) return;
                                  HapticFeedback.lightImpact();
                                  setSheetState(() => isSaving = true);
                                  final id = existing?.id ??
                                      'acc_${DateTime.now().millisecondsSinceEpoch}';
                                  final acc = Account(
                                    id: id,
                                    name: cleanName,
                                    type: type,
                                    balance: parsedBalance,
                                    color: colorIndex,
                                    isDeleted: existing?.isDeleted ?? false,
                                  );
                                  Navigator.of(ctx).pop(acc);
                                },
                          child: Text(
                            existing == null ? 'Simpan Dompet' : 'Perbarui Dompet',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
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
}
