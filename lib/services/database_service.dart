import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

/// Lapisan akses data SQLite (offline). Saldo akun selalu diubah di dalam
/// satu transaksi database bersama pencatatan transaksinya.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'kywallet.db');
    return openDatabase(
      path,
      version: 3,
      onConfigure: (d) async => d.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database d, int version) async {
    await d.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL DEFAULT 'cash',
        balance INTEGER NOT NULL DEFAULT 0,
        color INTEGER NOT NULL DEFAULT 4,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )''');
    await d.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('income','expense')),
        icon INTEGER NOT NULL,
        color INTEGER NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )''');
    await d.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL CHECK (type IN ('income','expense','transfer')),
        account_id TEXT NOT NULL,
        to_account_id TEXT,
        category_id INTEGER,
        amount INTEGER NOT NULL CHECK (amount > 0),
        admin_fee INTEGER NOT NULL DEFAULT 0 CHECK (admin_fee >= 0),
        date TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        FOREIGN KEY (account_id) REFERENCES accounts (id),
        FOREIGN KEY (to_account_id) REFERENCES accounts (id),
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )''');
    await d.execute('CREATE INDEX idx_tx_date ON transactions (date)');
    await d.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month TEXT NOT NULL,
        category_id INTEGER,
        amount INTEGER NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )''');
    await d.execute('''
      CREATE TABLE savings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL CHECK (type IN ('in','out')),
        amount INTEGER NOT NULL CHECK (amount > 0),
        date TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        month TEXT
      )''');
    await d.execute('''
      CREATE TABLE month_closings (
        month TEXT PRIMARY KEY,
        budget INTEGER NOT NULL,
        spent INTEGER NOT NULL,
        surplus INTEGER NOT NULL,
        closed_at TEXT NOT NULL
      )''');

    await d.insert('accounts', {
      'id': 'cash',
      'name': 'Dompet Tunai',
      'type': AccountType.cash,
      'balance': 0,
      'color': 4,
      'is_deleted': 0,
    });
    await d.insert('accounts', {
      'id': 'wallet',
      'name': 'E-Wallet',
      'type': AccountType.wallet,
      'balance': 0,
      'color': 0,
      'is_deleted': 0,
    });
    await d.insert('accounts', {
      'id': 'bank',
      'name': 'Rekening Bank',
      'type': AccountType.bank,
      'balance': 0,
      'color': 1,
      'is_deleted': 0,
    });

    // nama, indeks ikon, indeks warna
    const income = <(String, int, int)>[
      ('Gaji', 7, 5),
      ('Bonus', 10, 4),
      ('Investasi', 9, 1),
      ('Hadiah', 8, 3),
      ('Saldo Awal', 11, 2),
      ('Lainnya', 23, 7),
    ];
    const expense = <(String, int, int)>[
      ('Makanan', 0, 4),
      ('Transportasi', 1, 1),
      ('Belanja', 2, 3),
      ('Tagihan', 3, 6),
      ('Hiburan', 4, 0),
      ('Kesehatan', 5, 5),
      ('Pendidikan', 6, 8),
      ('Lainnya', 23, 7),
    ];
    for (final c in income) {
      await d.insert('categories',
          {'name': c.$1, 'type': 'income', 'icon': c.$2, 'color': c.$3, 'is_deleted': 0});
    }
    for (final c in expense) {
      await d.insert('categories',
          {'name': c.$1, 'type': 'expense', 'icon': c.$2, 'color': c.$3, 'is_deleted': 0});
    }
  }

  Future<void> _onUpgrade(Database d, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await d.execute("ALTER TABLE accounts ADD COLUMN type TEXT NOT NULL DEFAULT 'cash'");
      await d.execute("ALTER TABLE accounts ADD COLUMN color INTEGER NOT NULL DEFAULT 4");
      await d.execute("ALTER TABLE accounts ADD COLUMN is_deleted INTEGER NOT NULL DEFAULT 0");
      await d.update('accounts', {'type': AccountType.cash, 'color': 4},
          where: "id = 'cash'");
      await d.update('accounts', {'type': AccountType.wallet, 'color': 0},
          where: "id = 'wallet'");
      await d.update('accounts', {'type': AccountType.bank, 'color': 1},
          where: "id = 'bank'");
    }
    if (oldVersion < 3) {
      // Migrasi tabel transactions agar mendukung tipe 'transfer', to_account_id,
      // admin_fee, dan category_id opsional (NULL) tanpa menghapus data lama.
      await d.execute('''
        CREATE TABLE transactions_new (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          type TEXT NOT NULL CHECK (type IN ('income','expense','transfer')),
          account_id TEXT NOT NULL,
          to_account_id TEXT,
          category_id INTEGER,
          amount INTEGER NOT NULL CHECK (amount > 0),
          admin_fee INTEGER NOT NULL DEFAULT 0 CHECK (admin_fee >= 0),
          date TEXT NOT NULL,
          note TEXT NOT NULL DEFAULT '',
          created_at TEXT NOT NULL,
          FOREIGN KEY (account_id) REFERENCES accounts (id),
          FOREIGN KEY (to_account_id) REFERENCES accounts (id),
          FOREIGN KEY (category_id) REFERENCES categories (id)
        )''');
      await d.execute('''
        INSERT INTO transactions_new
          (id, type, account_id, to_account_id, category_id, amount, admin_fee, date, note, created_at)
        SELECT
          id, type, account_id, NULL, category_id, amount, 0, date, note, created_at
        FROM transactions''');
      await d.execute('DROP TABLE transactions');
      await d.execute('ALTER TABLE transactions_new RENAME TO transactions');
      await d.execute('CREATE INDEX idx_tx_date ON transactions (date)');
    }
  }

  // ---------------------------------------------------------------- Akun / Wallet
  Future<List<Account>> getAccounts() async {
    final d = await db;
    final rows = await d.query('accounts',
        orderBy:
            "CASE type WHEN 'cash' THEN 0 WHEN 'bank' THEN 1 ELSE 2 END, name COLLATE NOCASE");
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
      {'name': a.name, 'type': a.type, 'color': a.color},
      where: 'id = ?',
      whereArgs: [a.id],
    );
  }

  /// Soft delete: baris tetap ada sehingga riwayat transaksi tidak rusak.
  Future<void> softDeleteAccount(String id) async {
    final d = await db;
    await d.update('accounts', {'is_deleted': 1}, where: 'id = ?', whereArgs: [id]);
  }

  /// Menambah/mengurangi saldo akun. Saldo diperbolehkan menjadi minus.
  Future<void> _apply(DatabaseExecutor txn, String accountId, int delta) async {
    final rows = await txn.query('accounts',
        columns: ['balance'], where: 'id = ?', whereArgs: [accountId]);
    if (rows.isEmpty) throw const AppException('Akun tidak ditemukan.');
    final balance = rows.first['balance'] as int;
    await txn.update('accounts', {'balance': balance + delta},
        where: 'id = ?', whereArgs: [accountId]);
  }

  /// Menghitung efek perubahan saldo untuk income, expense, maupun transfer.
  Future<void> _applyEffect(
    DatabaseExecutor txn,
    TransactionItem t, {
    required bool reverse,
  }) async {
    if (t.isTransfer) {
      final dest = t.toAccountId;
      if (!reverse) {
        if (dest == null || dest.isEmpty) {
          throw const AppException('Akun tujuan transfer harus dipilih.');
        }
        if (dest == t.accountId) {
          throw const AppException('Akun asal dan akun tujuan tidak boleh sama.');
        }
        if (t.adminFee < 0) {
          throw const AppException('Biaya admin tidak boleh negatif.');
        }
      }
      final totalOut = t.amount + t.adminFee;
      await _apply(txn, t.accountId, reverse ? totalOut : -totalOut);
      if (dest != null && dest.isNotEmpty) {
        await _apply(txn, dest, reverse ? -t.amount : t.amount);
      }
      return;
    }

    final delta = t.isIncome ? t.amount : -t.amount;
    await _apply(txn, t.accountId, reverse ? -delta : delta);
  }

  Map<String, Object?> _normalizeTxValues(TransactionItem t, {bool removeId = false}) {
    final values = t.toMap();
    if (removeId) values.remove('id');
    if (t.isTransfer || t.categoryId <= 0) {
      values['category_id'] = null;
    }
    if (!t.isTransfer) {
      values['to_account_id'] = null;
      values['admin_fee'] = 0;
    }
    return values;
  }

  // ------------------------------------------------------------ Kategori
  Future<List<Category>> getCategories() async {
    final d = await db;
    final rows = await d.query('categories', orderBy: 'type, id');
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

  /// Soft delete: baris tetap ada sehingga riwayat transaksi tidak rusak.
  Future<void> softDeleteCategory(int id) async {
    final d = await db;
    await d.transaction((txn) async {
      final rows = await txn.query('categories',
          columns: ['type'], where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty) return;
      final type = rows.first['type'] as String;
      final remaining = await txn.query(
        'categories',
        columns: ['id'],
        where: 'type = ? AND is_deleted = 0 AND id != ?',
        whereArgs: [type, id],
      );
      if (remaining.isEmpty) {
        throw const AppException('Minimal harus tersisa 1 kategori aktif.');
      }
      await txn.update('categories', {'is_deleted': 1}, where: 'id = ?', whereArgs: [id]);
      await txn.delete('budgets', where: 'category_id = ?', whereArgs: [id]);
    });
  }

  // ----------------------------------------------------------- Transaksi
  Future<List<TransactionItem>> getTransactions() async {
    final d = await db;
    final rows = await d.query('transactions', orderBy: 'date DESC, id DESC');
    return rows.map(TransactionItem.fromMap).toList();
  }

  Future<List<TransactionItem>> getTransactionsInRange(
      DateTime start, DateTime end) async {
    final d = await db;
    final rows = await d.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(TransactionItem.fromMap).toList();
  }

  Future<void> addTransaction(TransactionItem t) async {
    final d = await db;
    await d.transaction((txn) async {
      await _applyEffect(txn, t, reverse: false);
      await txn.insert('transactions', _normalizeTxValues(t));
    });
  }

  Future<void> updateTransaction(TransactionItem old, TransactionItem nw) async {
    final d = await db;
    await d.transaction((txn) async {
      await _applyEffect(txn, old, reverse: true);
      await _applyEffect(txn, nw, reverse: false);
      final values = _normalizeTxValues(nw, removeId: true);
      await txn.update('transactions', values, where: 'id = ?', whereArgs: [old.id]);
    });
  }

  Future<void> deleteTransaction(TransactionItem t) async {
    final d = await db;
    await d.transaction((txn) async {
      await _applyEffect(txn, t, reverse: true);
      await txn.delete('transactions', where: 'id = ?', whereArgs: [t.id]);
    });
  }

  // ------------------------------------------------------------ Anggaran
  Future<List<Budget>> getBudgets() async {
    final d = await db;
    final rows = await d.query('budgets');
    return rows.map(Budget.fromMap).toList();
  }

  /// [categoryId] null = anggaran total periode. [amount] <= 0 menghapus.
  Future<void> setBudget(String month, int? categoryId, int amount) async {
    final d = await db;
    await d.transaction((txn) async {
      if (categoryId == null) {
        await txn.delete('budgets',
            where: 'month = ? AND category_id IS NULL', whereArgs: [month]);
      } else {
        await txn.delete('budgets',
            where: 'month = ? AND category_id = ?', whereArgs: [month, categoryId]);
      }
      if (amount > 0) {
        await txn.insert('budgets',
            {'month': month, 'category_id': categoryId, 'amount': amount});
      }
    });
  }

  Future<void> copyBudgets(String from, String to) async {
    final d = await db;
    await d.transaction((txn) async {
      final rows = await txn.query('budgets', where: 'month = ?', whereArgs: [from]);
      await txn.delete('budgets', where: 'month = ?', whereArgs: [to]);
      for (final r in rows) {
        await txn.insert('budgets',
            {'month': to, 'category_id': r['category_id'], 'amount': r['amount']});
      }
    });
  }

  // ------------------------------------------------------------ Tabungan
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

Future> getClosings (String, int) async {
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
      });
      await txn.insert('savings', {
        'type': 'in',
        'amount': surplus,
        'date': now,
        'note': note,
        'month': month,
      });
    });
  }
}
