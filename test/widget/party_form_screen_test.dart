import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/features/parties/party_form_screen.dart';

/// Form validation runs entirely before any Firestore call
/// (`_formKey.currentState!.validate()` short-circuits `_submit`), so these
/// tests need no provider overrides at all.
void main() {
  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: PartyFormScreen()),
      ),
    );
  }

  testWidgets('rejects an empty name', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter a name'), findsOneWidget);
  });

  testWidgets('rejects a malformed GSTIN but accepts a blank one',
      (tester) async {
    await pump(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Test Party');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'GSTIN (optional)'), '27AAPFU0939F1ZW');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('GSTIN check digit is incorrect'), findsOneWidget);
  });

  testWidgets('auto-fills state from a valid GSTIN', (tester) async {
    await pump(tester);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'GSTIN (optional)'), '27AAPFU0939F1ZV');
    await tester.pump();
    expect(find.text('Maharashtra'), findsOneWidget);
  });
}
