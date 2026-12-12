import 'dart:io';

import 'package:cashbook/models/savings_transfer_model.dart';
import 'package:cashbook/models/transaction_model.dart';
import 'package:cashbook/providers/savings_provider.dart';
import 'package:cashbook/providers/transaction_provider.dart';
import 'package:cashbook/services/data_integrity_service.dart';
import 'package:cashbook/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final db = DatabaseService.instance;
  late Directory tempDir;
  late SavingsProvider savings;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cashbook_savings_test');
    await databaseFactoryFfi.setDatabasesPath(tempDir.path);
    savings = SavingsProvider(db);
  });

  tearDown(() async {
    await db.closeForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> seedIncome(int amount) {
    return db.insertTransaction(
      CashTransaction(
        type: 'income',
        amount: amount,
        category: 'Salary',
        date: DateTime(2026, 9, 1),
        note: '',
      ),
    );
  }

  Future<int> mainBalance() async {
    final all = await db.getTransactions();
    return all.fold<int>(
      0,
      (sum, t) => sum + (t.isIncome ? t.amount : -t.amount),
    );
  }

  test('deposit from another source leaves the main balance alone', () async {
    await seedIncome(5000);

    expect(await savings.deposit(amount: 2000), isTrue);

    expect(savings.balance, 2000);
    expect(savings.items.single.isLinkedToMain, isFalse);
    expect(await mainBalance(), 5000);
    expect(await db.getTransactions(), hasLength(1));
  });

  test('deposit from main balance records a matching expense', () async {
    await seedIncome(5000);

    expect(await savings.deposit(amount: 2000, fromMain: true), isTrue);

    expect(savings.balance, 2000);
    expect(await mainBalance(), 3000);

    final transfer = savings.items.single;
    final entry = (await db.getTransactions()).singleWhere(
      (t) => t.id == transfer.transactionId,
    );
    expect(entry.type, 'expense');
    expect(entry.amount, 2000);
    expect(entry.category, DatabaseService.savingsDepositCategory);
    expect((await DataIntegrityService(db).run()).healthy, isTrue);
  });

  test('deposit from main balance is refused when it is too low', () async {
    await seedIncome(500);

    expect(await savings.deposit(amount: 2000, fromMain: true), isFalse);

    expect(savings.errorMessage, 'Not enough Main Balance for this.');
    expect(savings.balance, 0);
    expect(await mainBalance(), 500);
    expect(await db.getTransactions(), hasLength(1));
  });

  test('withdraw to main balance records a matching income', () async {
    await savings.deposit(amount: 3000);

    expect(await savings.withdraw(amount: 1200, toMain: true), isTrue);

    expect(savings.balance, 1800);
    expect(await mainBalance(), 1200);

    final entry = (await db.getTransactions()).single;
    expect(entry.type, 'income');
    expect(entry.category, DatabaseService.savingsWithdrawalCategory);
  });

  test('withdraw spent elsewhere leaves the main balance alone', () async {
    await savings.deposit(amount: 3000);

    expect(await savings.withdraw(amount: 1200), isTrue);

    expect(savings.balance, 1800);
    expect(await db.getTransactions(), isEmpty);
  });

  test('editing a linked transfer changes both sides together', () async {
    await seedIncome(5000);
    await savings.deposit(amount: 2000, fromMain: true);

    final ok = await savings.updateTransfer(
      original: savings.items.single,
      amount: 3500,
    );

    expect(ok, isTrue);
    expect(savings.balance, 3500);
    expect(await mainBalance(), 1500);
    expect(savings.items.single.isLinkedToMain, isTrue);
  });

  test('editing a linked deposit beyond the main balance is refused', () async {
    await seedIncome(5000);
    await savings.deposit(amount: 2000, fromMain: true);

    final ok = await savings.updateTransfer(
      original: savings.items.single,
      amount: 6000,
    );

    expect(ok, isFalse);
    await savings.load();
    expect(savings.balance, 2000);
    expect(await mainBalance(), 3000);
  });

  test('deleting and restoring a linked transfer keeps both sides', () async {
    await seedIncome(5000);
    await savings.deposit(amount: 2000, fromMain: true);
    final item = savings.items.single;

    expect(await savings.deleteTransfer(item), isTrue);
    expect(savings.balance, 0);
    expect(await mainBalance(), 5000);
    expect(await db.getTransactions(), hasLength(1));

    expect(await savings.restoreTransfer(item), isTrue);
    expect(savings.balance, 2000);
    expect(await mainBalance(), 3000);
    expect(savings.items.single.isLinkedToMain, isTrue);
    expect(savings.items.single.date, item.date);
    expect((await DataIntegrityService(db).run()).healthy, isTrue);
  });

  test('the ledger entry of a transfer cannot be changed on its own', () async {
    await seedIncome(5000);
    await savings.deposit(amount: 2000, fromMain: true);

    final transactions = TransactionProvider(db);
    await transactions.loadTransactions();
    final entry = (await db.getTransactions()).singleWhere(
      (t) => t.id == savings.items.single.transactionId,
    );

    expect(await transactions.deleteTransaction(entry.id!), isFalse);
    expect(transactions.errorMessage, contains('savings transfer'));
    expect(
      await transactions.updateTransaction(entry.copyWith(amount: 1)),
      isFalse,
    );

    // Clearing the month skips it too, and removes everything else.
    expect(
      await transactions.deleteMonthTransactions(DateTime(2026, 9)),
      isTrue,
    );
    await transactions.loadTransactions();
    expect(
      await transactions.deleteMonthTransactions(
        DateTime(entry.date.year, entry.date.month),
      ),
      isTrue,
    );

    final remaining = await db.getTransactions();
    expect(remaining.single.id, entry.id);
    expect(remaining.single.amount, 2000);
    expect((await DataIntegrityService(db).run()).healthy, isTrue);
  });

  test('restore keeps a transfer linked to its own ledger entry', () async {
    final day = DateTime(2026, 9, 10, 12);

    await db.replaceFromBackup(
      transactions: [
        CashTransaction(
          id: 40,
          type: 'income',
          amount: 5000,
          category: 'Salary',
          date: day,
          note: '',
        ),
        CashTransaction(
          id: 12,
          type: 'expense',
          amount: 900,
          category: DatabaseService.savingsDepositCategory,
          date: day,
          note: 'Moved to Savings',
        ),
      ],
      customCategories: const [],
      settings: const {},
      savingsTransfers: [
        SavingsTransfer(
          id: 8,
          type: 'deposit',
          amount: 900,
          date: day,
          transactionId: 12,
        ),
        SavingsTransfer(id: 3, type: 'deposit', amount: 100, date: day),
      ],
    );

    final transfers = await db.getSavingsTransfers();
    final linked = transfers.singleWhere((t) => t.isLinkedToMain);
    final entry = (await db.getTransactions()).singleWhere(
      (t) => t.id == linked.transactionId,
    );

    expect(linked.amount, 900);
    expect(entry.category, DatabaseService.savingsDepositCategory);
    expect(transfers.where((t) => !t.isLinkedToMain), hasLength(1));
    expect((await DataIntegrityService(db).run()).healthy, isTrue);
  });

  test('integrity check reports a transfer whose ledger entry is gone', () async {
    await seedIncome(5000);
    await savings.deposit(amount: 2000, fromMain: true);

    final raw = await db.database;
    await raw.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [savings.items.single.transactionId],
    );

    final result = await DataIntegrityService(db).run();
    expect(
      result.issues.map((i) => i.title),
      contains('Savings transfers missing their Main Balance entry'),
    );
  });
}
