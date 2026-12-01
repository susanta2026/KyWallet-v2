import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icons.dart';
import 'common.dart';

/// Membuka sheet tambah/ubah dompet, rekening bank, atau e-wallet.
/// Mengembalikan ID akun yang disimpan, atau null bila dibatalkan.
Future<String?> showAccountSheet(
  BuildContext context, {
  Account? existing,
  String initialType = AccountType.bank,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: _AccountSheet(existing: existing, initialType: initialType),
    ),
  );
}

class _AccountSheet extends StatefulWidget {
  final Account? existing;
  final String initialType;

  const _AccountSheet({this.existing, required this.initialType});

  @override
  State<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<_AccountSheet> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _balance = TextEditingController();
  late String _type;
  late int _color;
  bool _customColor = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? widget.initialType;
    _color = e?.color ?? AccountType.defaultColorIndex(_type);
    _customColor = e != null;
    _name.text = e?.name ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  String get _hint {
    switch (_type) {
      case AccountType.cash:
        return 'Misal: Dompet Utama, Uang Saku';
      case AccountType.bank:
        return 'Misal: BCA, BRI, Mandiri, BNI';
      case AccountType.wallet:
        return 'Misal: GoPay, OVO, DANA, ShopeePay';
      default:
        return 'Nama dompet / akun';
    }
  }

  Future<void> _save() async {
    final controller = context.read<AppController>();
    final name = _name.text.trim();
    if (name.isEmpty) {
      showMessage(context, 'Nama dompet/akun tidak boleh kosong.', error: true);
      return;
    }
    final duplicate = controller.activeAccounts.any((a) =>
        a.name.toLowerCase() == name.toLowerCase() && a.id != widget.existing?.id);
    if (duplicate) {
      showMessage(context, 'Dompet/akun "$name" sudah ada.', error: true);
      return;
    }

    setState(() => _saving = true);
    final e = widget.existing;
    final id = e?.id ?? 'acc_${DateTime.now().microsecondsSinceEpoch}';
    final initialBalance = e?.balance ?? parseRupiah(_balance.text);

    final account = Account(
      id: id,
      name: name,
      type: _type,
      balance: initialBalance,
      color: _color,
    );

    try {
      await controller.saveAccount(account, isNew: e == null);
      if (!mounted) return;
      Navigator.of(context).pop(id);
    } on AppException catch (err) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, err.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    final color = colorAt(_color);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryAvatar(icon: AccountType.icon(_type), color: color, size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(editing ? 'Ubah dompet / akun' : 'Tambah dompet / akun',
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink)),
                    Text(AccountType.label(_type),
                        style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Jenis',
              style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < AccountType.all.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _TypeOption(
                    type: AccountType.all[i],
                    selected: _type == AccountType.all[i],
                    onTap: () => setState(() {
                      _type = AccountType.all[i];
                      if (!_customColor) {
                        _color = AccountType.defaultColorIndex(_type);
                      }
                    }),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            maxLength: 28,
            inputFormatters: [LengthLimitingTextInputFormatter(28)],
            decoration: InputDecoration(
              labelText: 'Nama dompet / rekening / e-wallet',
              hintText: _hint,
              border: const OutlineInputBorder(),
            ),
          ),
          if (!editing) ...[
            const SizedBox(height: 6),
            TextField(
              controller: _balance,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                RupiahInputFormatter(),
              ],
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                labelText: 'Saldo awal (opsional)',
                helperText: 'Kosongkan jika 0 atau akan diisi lewat menu Pemasukan',
                border: OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Text('Warna kartu',
              style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < kCategoryColors.length; i++)
                GestureDetector(
                  onTap: () => setState(() {
                    _color = i;
                    _customColor = true;
                  }),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: kCategoryColors[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i == _color ? AppColors.ink : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: i == _color
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.check_rounded),
              label: Text(editing ? 'Simpan perubahan' : 'Tambah dompet'),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeOption extends StatelessWidget {
  final String type;
  final bool selected;
  final VoidCallback onTap;

  const _TypeOption({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = colorAt(AccountType.defaultColorIndex(type));
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? c : c.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(AccountType.icon(type),
                size: 20, color: selected ? Colors.white : c),
            const SizedBox(height: 4),
            Text(
              AccountType.shortLabel(type),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
