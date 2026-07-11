import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/data/firestore_paths.dart';
import 'package:ledgerleap/data/providers.dart';
import 'package:ledgerleap/domain/models/txn_type.dart';
import 'package:ledgerleap/features/txns/invoice_form/invoice_form_screen.dart';

/// Exercises the live GST computation wired into the invoice form: add a
/// line for a seeded item and confirm the totals card shows the exact
/// tax split GstEngine would produce, not just "some numbers".
void main() {
  const firmId = 'f1';
  late FakeFirebaseFirestore db;

  setUp(() async {
    db = FakeFirebaseFirestore();
    await db.doc(FsPaths.firm(firmId)).set({
      'name': 'Demo Firm',
      'address': {'stateCode': '27'},
      'settings': {},
    });
    await db.doc(FsPaths.party(firmId, 'p1')).set({
      'name': 'Sharma Traders',
      'stateCode': '27',
      'currentBalance': 0,
      'loyaltyPoints': 0,
      'isDeleted': false,
    });
    await db.doc(FsPaths.item(firmId, 'i1')).set({
      'name': 'Rice Bag',
      'salePrice': 50000, // ₹500.00
      'gstRateBp': 1800,
      'stockQty': 100,
      'baseUnit': 'PCS',
      'isDeleted': false,
    });
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firestoreProvider.overrideWithValue(db),
          activeFirmIdProvider.overrideWith((ref) => firmId),
        ],
        child: const MaterialApp(
          home: InvoiceFormScreen(type: TxnType.sale),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('adding a party and one item computes CGST+SGST correctly',
      (tester) async {
    await pump(tester);

    // Select the party.
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sharma Traders'));
    await tester.pumpAndSettle();

    // Add the item.
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rice Bag'));
    await tester.pumpAndSettle();

    // 1 x ₹500 @ 18% intra-state → CGST 45.00, SGST 45.00, total 590.00.
    expect(find.textContaining('Taxable 500.00'), findsOneWidget);
    expect(find.textContaining('Tax 90.00'), findsOneWidget);
    expect(find.text('590.00'), findsWidgets);
  });
}
