import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import '../utils/icons.dart';

class AppException implements Exception {
  final String message;
  const AppException(this.message);
  @override
  String toString() => message;
}

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  DatabaseService._();

  static const int _dbVersion = 3;
  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'kywallet.db');
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database d, int version) async {
    await d.execute('''
      CREATE TABLE accounts(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance INTEGER NOT NULL DEFAULT 0,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await d.execute('''
      CREATE TABLE categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await d.execute('''
      CREATE TABLE transactions_v2(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        account_id TEXT NOT NULL,
        to_account_id TEXT,
        category_id INTEGER NOT NULL,
        amount INTEGER NOT NULL,
        admin_fee INTEGER NOT NULL DEFAULT 0,
        date TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT ''
      )
    ''');

    await d.execute('''
      CREATE TABLE budgets(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month TEXT NOT NULL,
        category_id INTEGER,
        amount INTEGER NOT NULL DEFAULT 0,
        UNIQUE(month, category_id)
      )
    ''');

    await d.execute('''
      CREATE TABLE savings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount INTEGER NOT NULL,
        date TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        month TEXT
      )
    ''');

    await d.execute('''
      CREATE TABLE month_closings(
        month TEXT PRIMARY KEY,
        budget INTEGER NOT NULL,
        spent INTEGER NOT NULL,
        surplus INTEGER NOT NULL,
        closed_at TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT ''
      )
    ''');

    await _seedDefaults(d);
  }

  Future<void> _seedDefaults(Database d) async {
    final defaultAccounts = [
      Account(
        id: 'cash',
        name: 'Dompet Tunai',
        type: AccountType.cash,
        balance: 0,
        iconCode: Icons.account_balance_wallet_rounded.codePoint,
        colorValue: 0xFF7C3AED,
        sortOrder: 0,
      ),
      Account(
        id: 'bank',
        name: 'Rekening Bank',
        type: AccountType.bank,
        balance: 0,
        iconCode: Icons.account_balance_rounded.codePoint,
        colorValue: 0xFF2563EB,
        sortOrder: 1,
      ),
      Account(
        id: 'ewallet',
        name: 'E-Wallet',
        type: AccountType.ewallet,
        balance: 0,
        iconCode: Icons.qr_code_scanner_rounded.codePoint,
        colorValue: 0xFF0EA5E9,
        sortOrder: 2,
      ),
    ];
    for (final a in defaultAccounts) {
      await d.insert('accounts', a.toMap());
    }

    final defaultCategories = >[
      {'name': 'Gaji', 'type': 'income', 'icon_code': iconCodeAt(0), 'color_value': colorAt(0).toARGB32(), 'is_deleted': 0},
      {'name': 'Bonus & THR', 'type': 'income', 'icon_code': iconCodeAt(1), 'color_value': colorAt(1).toARGB32(), 'is_deleted': 0},
      {'name': 'Usaha / Freelance', 'type': 'income', 'icon_code': iconCodeAt(2), 'color_value': colorAt(2).toARGB32(), 'is_deleted': 0},
      {'name': 'Hadiah / Lainnya', 'type': 'income', 'icon_code': iconCodeAt(3), 'color_value': colorAt(3).toARGB32(), 'is_deleted': 0},

      {'name': 'Makan & Minum', 'type': 'expense', 'icon_code': iconCodeAt(4), 'color_value': colorAt(4).toARGB32(), 'is_deleted': 0},
      {'name': 'Transportasi', 'type': 'expense', 'icon_code': iconCodeAt(5), 'color_value': colorAt(5).toARGB32(), 'is_deleted': 0},
      {'name': 'Belanja Bulanan', 'type': 'expense', 'icon_code': iconCodeAt(6), 'color_value': colorAt(6).toARGB32(), 'is_deleted': 0},
      {'name': 'Tagihan & Kuota', 'type': 'expense', 'icon_code': iconCodeAt(7), 'color_value': colorAt(7).toARGB32(), 'is_deleted': 0},
      {'name': 'Kesehatan', 'type': 'expense', 'icon_code': iconCodeAt(8), 'color_value': colorAt(8).toARGB32(), 'is_deleted': 0},
      {'name': 'Hiburan & Nongkrong', 'type': 'expense', 'icon_code': iconCodeAt(9), 'color_value': colorAt(9).toARGB32(), 'is_deleted': 0},
      {'name': 'Cicilan / Hutang', 'type': 'expense', 'icon_code': iconCodeAt(10), 'color_value': colorAt(10).toARGB32(), 'is_deleted': 0},
      {'name': 'Lainnya', 'type': 'expense', 'icon_code': iconCodeAt(11), 'color_value': colorAt(11).toARGB32(), 'is_deleted': 0},
    ];
    for (final c in defaultCategories) {
      await d.insert('categories', c);
    }
  }

  Future<void> _onUpgrade(Database d, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await d.execute('''
        CREATE TABLE IF NOT EXISTS month_closings(
          month TEXT PRIMARY KEY,
          budget INTEGER NOT NULL,
          spent INTEGER NOT NULL,
          surplus INTEGER NOT NULL,
          closed_at TEXT NOT NULL,
          note TEXT NOT NULL DEFAULT ''
        )
      ''');
    }
    if (oldVersion < 3) {
      final cols = await d.rawQuery('PRAGMA table_info(transactions_v2)');
      final hasToAccount = cols.any((c) => c['name'] == 'to_account_id');
      final hasAdminFee = cols.any((c) => c['name'] == 'admin_fee');
      if (!hasToAccount) {
        await d.execute('ALTER TABLE transactions_v2 ADD COLUMN to_account_id TEXT');
      }
      if (!hasAdminFee) {
        await d.execute('ALTER TABLE transactions_v2 ADD COLUMN admin_fee INTEGER NOT NULL DEFAULT 0');
      }

      final catCols = await d.rawQuery('PRAGMA table_info(categories)');
      final hasCatDeleted = catCols.any((c) => c['name'] == 'is_deleted');
      if (!hasCatDeleted) {
        await d.execute('ALTER TABLE categories ADD COLUMN is_deleted INTEGER NOT NULL DEFAULT 0');
      }

      final transferCats = await d.query('categories', where: "type = 'transfer'");
      for (final tc in transferCats) {
        await d.update(
          'categories',
          {'is_deleted': 1},
          where: 'id = ?',
          whereArgs: [tc['id']],
        );
      }
    }
  }

  // ---------- ACCOUNTS ----------

  Future<List<Account>> getAccounts() async {
    final d = await db;
    final rows = await d.query('accounts', orderBy: 'sort_order ASC, name ASC');
    return rows.map(Account.fromMap).toList();
  }

  Future<void> insertAccount(Account a) async {
    final d = await db;
    await d.insert('accounts', a.toMap());
  }

  Future<void> updateAccount(Account a) async {
    final d = await db;
    await d.update(
      'accounts',
      {
        'name': a.name,
        'type': a.type,
        'balance': a.balance,
        'icon_code': a.iconCode,
        'color_value': a.colorValue,
      },
      where: 'id = ?',
      whereArgs: [a.id],
    );
  }

  Future<void> softDeleteAccount(String id) async {
    final d = await db;
    await d.update('accounts', {'is_deleted': 1}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> _apply(DatabaseExecutor txn, String accountId, int delta) async {
    if (delta == 0) return;
    await txn.rawUpdate(
      'UPDATE accounts SET balance = balance + ? WHERE id = ?',
      [delta, accountId],
    );
  }

  /// Menerapkan atau membatalkan dampak saldo transaksi secara atomik.
  /// Jika [reverse] = true, efek transaksi dibalikkan.
  Future<void> _applyEffect(
    DatabaseExecutor txn,
    TransactionItem t, {
    bool reverse = false,
  }) async {
    final sign = reverse ? -1 : 1;
    if (t.isTransfer) {
      final totalOut = t.amount + t.adminFee;
      await _apply(txn, t.accountId, -totalOut * sign);
      if (t.toAccountId != null && t.toAccountId!.isNotEmpty) {
        await _apply(txn, t.toAccountId!, t.amount * sign);
      }
    } else if (t.type == 'income') {
      await _apply(txn, t.accountId, t.amount * sign);
    } else {
      await _apply(txn, t.accountId, -t.amount * sign);
    }
  }

  // ---------- CATEGORIES ----------

  Future<List<Category>> getCategories() async {
    final d = await db;
    final rows = await d.query('categories', orderBy: 'id ASC');
    return rows.map(Category.fromMap).toList();
  }

  Future<void> insertCategory(Category c) async {
    final d = await db;
    await d.insert('categories', c.toMap());
  }

  Future<void> updateCategory(Category c) async {
    final d = await db;
    await d.update('categories', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<void> softDeleteCategory(int id) async {
    final d = await db;
    await d.update('categories', {'is_deleted': 1}, where: 'id = ?', whereArgs: [id]);
  }

  // ---------- TRANSACTIONS ----------

  Future<List<TransactionItem>> getTransactions() async {
    final d = await db;
    final rows = await d.query('transactions_v2', orderBy: 'date DESC, id DESC');
    return rows.map(TransactionItem.fromMap).toList();
  }

  Future<List<TransactionItem>> getTransactionsInRange(
    DateTime startInclusive,
    DateTime endInclusive,
  ) async {
    final d = await db;
    final startStr = DateTime(startInclusive.year, startInclusive.month, startInclusive.day)
        .toIso8601String();
    final endStr = DateTime(endInclusive.year, endInclusive.month, endInclusive.day, 23, 59, 59)
        .toIso8601String();
    final rows = await d.query(
      'transactions_v2',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startStr, endStr],
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(TransactionItem.fromMap).toList();
  }

  Future<void> addTransaction(TransactionItem t) async {
    final d = await db;
    await d.transaction((txn) async {
      await txn.insert('transactions_v2', t.toMap());
      await _applyEffect(txn, t, reverse: false);
    });
  }

  Future<void> updateTransaction(TransactionItem old, TransactionItem nw) async {
    final d = await db;
    await d.transaction((txn) async {
      await _applyEffect(txn, old, reverse: true);
      await txn.update('transactions_v2', nw.toMap(), where: 'id = ?', whereArgs: [old.id]);
      await _applyEffect(txn, nw, reverse: false);
    });
  }

  Future<void> deleteTransaction(TransactionItem t) async {
    final d = await db;
    await d.transaction((txn) async {
      await _applyEffect(txn, t, reverse: true);
      await txn.delete('transactions_v2', where: 'id = ?', whereArgs: [t.id]);
    });
  }

  // ---------- BUDGETS ----------

  Future<List<Budget>> getBudgets() async {
    final d = await db;
    final rows = await d.query('budgets');
    return rows.map(Budget.fromMap).toList();
  }

  Future<void> setBudget(String month, int? categoryId, int amount) async {
    final d = await db;
    if (categoryId == null) {
      final existing = await d.query(
        'budgets',
        where: 'month = ? AND category_id IS NULL',
        whereArgs: [month],
      );
      if (existing.isEmpty) {
        await d.insert('budgets', {'month': month, 'category_id': null, 'amount': amount});
      } else {
        await d.update(
          'budgets',
          {'amount': amount},
          where: 'month = ? AND category_id IS NULL',
          whereArgs: [month],
        );
      }
    } else {
      await d.insert(
        'budgets',
        {'month': month, 'category_id': categoryId, 'amount': amount},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> copyBudgets(String from, String to) async {
    final d = await db;
    final source = await d.query('budgets', where: 'month = ?', whereArgs: [from]);
    for (final row in source) {
      await setBudget(to, row['category_id'] as int?, row['amount'] as int);
    }
  }

  // ---------- SAVINGS & CLOSINGS ----------

  Future<List<SavingMutation>> getSavings() async {
    final d = await db;
    final rows = await d.query('savings', orderBy: 'date DESC, id DESC');
    return rows.map(SavingMutation.fromMap).toList();
  }

  Future<void> addSaving(String type, int amount, String note) async {
    final d = await db;
    await d.insert('savings', {
      'type': type,
      'amount': amount,
      'date': DateTime.now().toIso8601String(),
      'note': note,
      'month': null,
    });
  }

  Future> getClosings() async {
    final d = await db;
    final rows = await d.query('month_closings');
    return {for (final r in rows) r['month'] as String: r['surplus'] as int};
  }

  /// Tutup buku: mencatat penutupan periode dan memindahkan sisa anggaran
  /// ke tabungan dalam satu transaksi database.
  Future<void> closeMonth(String month, int budget, int spent, String note) async {
    final d = await db;
    await d.transaction((txn) async {
      final exist =
          await txn.query('month_closings', where: 'month = ?', whereArgs: [month]);
      if (exist.isNotEmpty) throw const AppException('Periode ini sudah ditutup.');
      final surplus = budget - spent;
      if (surplus <= 0) {
        throw const AppException('Tidak ada sisa anggaran untuk dipindahkan ke tabungan.');
      }
      final now = DateTime.now().toIso8601String();
      await txn.insert('month_closings', {
        'month': month,
        'budget': budget,
        'spent': spent,
        'surplus': surplus,
        'closed_at': now,
        'note': note,
      });
      await txn.insert('savings', {
        'type': 'deposit',
        'amount': surplus,
        'date': now,
        'note': note.isEmpty ? 'Sisa anggaran periode $month' : note,
        'month': month,
      });
    });
  }
}
