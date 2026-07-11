import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/features/items/item_form_screen.dart';

void main() {
  testWidgets('rejects an empty item name', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ItemFormScreen()),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter a name'), findsOneWidget);
  });
}
