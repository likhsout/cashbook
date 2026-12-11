import 'package:cashbook/utils/money_formatter.dart';
import 'package:cashbook/widgets/smart_amount_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SmartAmountField Custom M3 Keyboard Tests', () {
    setUp(() {
      MoneyFormatter.currencySymbol = '৳';
    });

    testWidgets(
      'suppresses device keyboard, evaluates expressions live, and supports AC / backspace / dismiss',
      (tester) async {
        final controller = TextEditingController();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: SmartAmountField(
                  controller: controller,
                  labelText: 'Amount',
                ),
              ),
            ),
          ),
        );

        expect(find.text('৳'), findsOneWidget);

        // Verify device soft keyboard is suppressed
        final editable = tester.widget<TextField>(find.byType(TextField));
        expect(editable.keyboardType, equals(TextInputType.none));

        // Tap field to reveal custom M3 numeric keyboard
        await tester.tap(find.byType(TextFormField));
        await tester.pumpAndSettle();

        expect(find.text('AC'), findsOneWidget);
        expect(find.text('Done'), findsNothing);
        expect(find.text('Calculate (=)'), findsNothing);

        // Enter 250 + 150 via custom keypad keys
        for (final key in ['2', '5', '0', '+', '1', '5', '0']) {
          await tester.tap(find.text(key));
          await tester.pump();
        }

        expect(find.text('Total ৳400'), findsOneWidget);

        // Test Backspace removes one digit
        await tester.tap(find.byIcon(Icons.backspace_outlined));
        await tester.pump();
        expect(controller.text, equals('250 + 15'));

        // Test AC clears all
        await tester.tap(find.text('AC'));
        await tester.pump();
        expect(controller.text, isEmpty);

        // Enter 75 and hide keypad via collapse icon
        await tester.tap(find.text('7'));
        await tester.tap(find.text('5'));
        await tester.pump();
        await tester.tap(find.byIcon(Icons.keyboard_hide_rounded));
        await tester.pumpAndSettle();

        expect(controller.text, equals('75'));
        expect(find.text('AC'), findsNothing);
      },
    );

    testWidgets('supports direct enterText expression preview', (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SmartAmountField(
                controller: controller,
                labelText: 'Amount',
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), '250+150');
      await tester.pumpAndSettle();

      expect(find.text('Total ৳400'), findsOneWidget);
    });
  });
}
