import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:cashbook/models/savings_transfer_model.dart';
import 'package:cashbook/providers/savings_provider.dart';
import 'package:cashbook/screens/savings/savings_screen.dart';
import 'package:cashbook/services/database_service.dart';
import 'package:cashbook/utils/money_formatter.dart';
import 'package:cashbook/widgets/savings_transfer_sheet.dart';

class _FakeDatabaseService implements DatabaseService {
  final List<SavingsTransfer> transfers = [];

  @override
  Future<List<SavingsTransfer>> getSavingsTransfers() async => List.from(transfers);

  @override
  Future<int> insertSavingsTransfer(SavingsTransfer transfer) async {
    transfers.add(SavingsTransfer(
      id: transfers.length + 1,
      type: transfer.type,
      amount: transfer.amount,
      date: transfer.date,
      note: transfer.note,
    ));
    return transfers.length;
  }

  @override
  Future<int> updateSavingsTransfer(SavingsTransfer transfer) async => 1;

  @override
  Future<int> deleteSavingsTransfer(int id) async {
    transfers.removeWhere((t) => t.id == id);
    return 1;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    MoneyFormatter.currencySymbol = '৳';
  });

  Widget createSubject(SavingsProvider provider) {
    return ChangeNotifierProvider<SavingsProvider>.value(
      value: provider,
      child: const MaterialApp(
        home: SavingsScreen(),
      ),
    );
  }

  testWidgets('SavingsScreen displays Savings Balance and Add button is enabled with zero balance', (tester) async {
    final fakeDb = _FakeDatabaseService();
    final provider = SavingsProvider(fakeDb);
    await provider.load();

    await tester.pumpWidget(createSubject(provider));
    await tester.pumpAndSettle();

    expect(find.text('Savings Balance'), findsOneWidget);
    expect(find.text('৳0'), findsWidgets);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Withdraw'), findsOneWidget);

    // Add button should be enabled
    final addButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Add'),
    );
    expect(addButton.onPressed, isNotNull);

    // Withdraw button should be disabled when balance is 0
    final withdrawButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Withdraw'),
    );
    expect(withdrawButton.onPressed, isNull);
  });

  testWidgets('showSavingsTransferSheet allows adding savings without main balance restriction', (tester) async {
    final fakeDb = _FakeDatabaseService();
    final provider = SavingsProvider(fakeDb);
    await provider.load();

    await tester.pumpWidget(
      ChangeNotifierProvider<SavingsProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showSavingsTransferSheet(context, deposit: true),
                child: const Text('Open Add'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Add'));
    await tester.pumpAndSettle();

    expect(find.text('Add to Savings'), findsWidgets);
    expect(find.text('Current Savings: ৳0'), findsOneWidget);

    // Enter amount 5000
    await tester.enterText(find.byType(TextField).first, '5000');
    await tester.tap(find.widgetWithText(FilledButton, 'Add to Savings'));
    await tester.pumpAndSettle();

    // Verify deposit succeeded
    expect(provider.balance, 5000);
  });

  testWidgets('transfer sheet offers a source and defaults to leaving the main balance alone', (tester) async {
    final fakeDb = _FakeDatabaseService();
    final provider = SavingsProvider(fakeDb);
    await provider.load();

    Future<void> open(bool deposit) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<SavingsProvider>.value(
          value: provider,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () =>
                      showSavingsTransferSheet(context, deposit: deposit),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    await open(true);
    expect(find.text('From'), findsOneWidget);
    expect(find.text('Main Balance'), findsOneWidget);
    expect(find.text('Other source'), findsOneWidget);
    expect(find.text('Main Balance stays the same.'), findsOneWidget);

    final segments = tester.widget<SegmentedButton<bool>>(
      find.byType(SegmentedButton<bool>),
    );
    expect(segments.selected, {false});

    await tester.pumpWidget(const SizedBox());
    await open(false);
    expect(find.text('To'), findsOneWidget);
    expect(find.text('Spent elsewhere'), findsOneWidget);
  });
}
