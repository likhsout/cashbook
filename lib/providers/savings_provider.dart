import 'package:flutter/foundation.dart';

import '../models/savings_transfer_model.dart';
import '../services/database_service.dart';

class SavingsProvider extends ChangeNotifier {
  SavingsProvider(this._databaseService);

  final DatabaseService _databaseService;

  List<SavingsTransfer> _items = [];
  bool _loading = false;
  String? _errorMessage;

  List<SavingsTransfer> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  String? get errorMessage => _errorMessage;

  int get balance => _items.fold(
    0,
    (sum, item) => sum + (item.isDeposit ? item.amount : -item.amount),
  );

  Future<void> load() async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _databaseService.getSavingsTransfers();
    } catch (_) {
      _errorMessage = 'Could not load savings.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Adds to savings. With [fromMain] the amount is also taken out of the
  /// main balance as an expense; otherwise the main balance is untouched.
  Future<bool> deposit({
    required int amount,
    String note = '',
    bool fromMain = false,
  }) async {
    if (amount <= 0) return false;

    return _insert(
      SavingsTransfer(
        type: 'deposit',
        amount: amount,
        date: DateTime.now(),
        note: note,
      ),
      linked: fromMain,
      failure: 'Could not add to savings.',
    );
  }

  /// Withdraws from savings. With [toMain] the amount is also added to the
  /// main balance as income; otherwise the main balance is untouched.
  Future<bool> withdraw({
    required int amount,
    String note = '',
    bool toMain = false,
  }) async {
    if (amount <= 0 || amount > balance) return false;

    return _insert(
      SavingsTransfer(
        type: 'withdraw',
        amount: amount,
        date: DateTime.now(),
        note: note,
      ),
      linked: toMain,
      failure: 'Could not withdraw savings.',
    );
  }

  Future<bool> _insert(
    SavingsTransfer item, {
    required bool linked,
    required String failure,
    bool enforceBalances = true,
  }) async {
    try {
      if (linked) {
        await _databaseService.insertSavingsTransferWithLedger(
          item,
          enforceBalances: enforceBalances,
        );
      } else {
        await _databaseService.insertSavingsTransfer(item);
      }
      await load();
      return true;
    } on StateError catch (error) {
      _errorMessage = _describe(error, failure);
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = failure;
      notifyListeners();
      return false;
    }
  }

  String _describe(StateError error, String fallback) {
    return switch (error.message) {
      DatabaseService.insufficientMainBalanceError =>
        'Not enough Main Balance for this.',
      DatabaseService.insufficientSavingsError => 'Not enough savings balance.',
      _ => fallback,
    };
  }

  Future<bool> updateTransfer({
    required SavingsTransfer original,
    required int amount,
  }) async {
    if (original.id == null || amount <= 0) return false;

    final currentBalance = balance;
    final oldEffect = original.isDeposit ? original.amount : -original.amount;
    final newEffect = original.isDeposit ? amount : -amount;
    final projectedBalance = currentBalance - oldEffect + newEffect;

    if (projectedBalance < 0) {
      _errorMessage = 'This change would make savings negative.';
      notifyListeners();
      return false;
    }

    try {
      final changed = await _databaseService.updateSavingsTransfer(
        SavingsTransfer(
          id: original.id,
          type: original.type,
          amount: amount,
          date: original.date,
          note: original.note,
          transactionId: original.transactionId,
        ),
      );

      if (changed <= 0) return false;
      await load();
      return true;
    } on StateError catch (error) {
      _errorMessage = _describe(error, 'Could not update savings entry.');
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Could not update savings entry.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> restoreTransfer(SavingsTransfer item) async {
    // Undo of a delete: put back exactly what was removed, including its
    // main-ledger entry, without re-checking balances.
    return _insert(
      SavingsTransfer(
        type: item.type,
        amount: item.amount,
        date: item.date,
        note: item.note,
      ),
      linked: item.isLinkedToMain,
      failure: 'Could not restore savings entry.',
      enforceBalances: false,
    );
  }

  Future<bool> deleteTransfer(SavingsTransfer item) async {
    if (item.id == null) return false;

    final projectedBalance =
        balance - (item.isDeposit ? item.amount : -item.amount);

    if (projectedBalance < 0) {
      _errorMessage = 'Delete blocked because savings would become negative.';
      notifyListeners();
      return false;
    }

    try {
      final changed = await _databaseService.deleteSavingsTransfer(item.id!);
      if (changed <= 0) return false;
      await load();
      return true;
    } catch (_) {
      _errorMessage = 'Could not delete savings entry.';
      notifyListeners();
      return false;
    }
  }
}
