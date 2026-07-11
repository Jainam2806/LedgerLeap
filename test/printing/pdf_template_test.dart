import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/domain/engine/gst/gst_engine.dart';
import 'package:ledgerleap/domain/models/firm.dart';
import 'package:ledgerleap/domain/models/party.dart';
import 'package:ledgerleap/domain/models/txn.dart';
import 'package:ledgerleap/domain/models/txn_type.dart';
import 'package:ledgerleap/domain/pdf/invoice_render_model.dart';
import 'package:ledgerleap/features/printing/pdf/template_registry.dart';

Firm _fixtureFirm({bool composition = false, String upiId = ''}) => Firm(
      id: 'f1',
      name: 'LedgerLeap Demo Store',
      gstin: '27AAPFU0939F1ZV',
      phone: '9812345678',
      address: const Address(city: 'Mumbai', stateCode: '27'),
      settings: FirmSettings(
        compositionScheme: composition,
        upiId: upiId,
        termsAndConditions: 'Goods once sold will not be taken back.',
      ),
    );

Txn _fixtureTxn() => Txn(
      id: 't1',
      type: TxnType.sale,
      number: 'INV-42',
      fy: '2026-27',
      date: DateTime(2026, 7, 6),
      dueDate: DateTime(2026, 8, 5),
      partyId: 'p1',
      partySnapshot: const PartySnapshot(
        name: 'Sharma Traders',
        gstin: '27AAPFU0939F1ZV',
        stateCode: '27',
        billingAddress: '12 Market Rd, Pune',
      ),
      placeOfSupply: '27',
      lines: const [
        TxnLine(
          itemId: 'i1',
          name: 'Basmati Rice 5kg',
          hsn: '1006',
          qty: 2,
          unit: 'BAG',
          pricePerUnitPaise: 65000,
          gstRateBp: 500,
          taxableValuePaise: 130000,
          cgstPaise: 3250,
          sgstPaise: 3250,
        ),
      ],
      taxSummary: [
        const TaxSummaryRow(
          gstRateBp: 500,
          taxableValuePaise: 130000,
          cgstPaise: 3250,
          sgstPaise: 3250,
          igstPaise: 0,
          cessPaise: 0,
        ),
      ],
      subtotalPaise: 130000,
      taxableTotalPaise: 130000,
      taxTotalPaise: 6500,
      grandTotalPaise: 136500,
    );

void main() {
  group('InvoiceRenderModel', () {
    test('builds pre-formatted fields from a txn + firm', () {
      final model =
          InvoiceRenderModel.from(txn: _fixtureTxn(), firm: _fixtureFirm());
      expect(model.number, 'INV-42');
      expect(model.documentTitle, 'TAX INVOICE');
      expect(model.lines, hasLength(1));
      expect(model.lines.single.taxableDisplay, 'Rs. 1,300.00');
      expect(model.grandTotalDisplay, 'Rs. 1,365.00');
      expect(model.amountInWords, contains('One Thousand Three Hundred'));
      expect(model.showTaxColumns, isTrue);
    });

    test('composition scheme hides tax columns and rows', () {
      final model = InvoiceRenderModel.from(
        txn: _fixtureTxn(),
        firm: _fixtureFirm(composition: true),
      );
      expect(model.showTaxColumns, isFalse);
      expect(model.taxRows, isEmpty);
    });

    test('UPI QR payload only present when firm has a UPI id', () {
      final without =
          InvoiceRenderModel.from(txn: _fixtureTxn(), firm: _fixtureFirm());
      expect(without.upiQrPayload, isNull);

      final with_ = InvoiceRenderModel.from(
        txn: _fixtureTxn(),
        firm: _fixtureFirm(upiId: 'demo@upi'),
      );
      expect(with_.upiQrPayload, contains('pa=demo@upi'));
      expect(with_.upiQrPayload, contains('am=1365.00'));
    });
  });

  group('PDF templates — golden render', () {
    for (final entry in templateRegistry.entries) {
      test('${entry.key} renders without throwing and produces bytes', () async {
        final model =
            InvoiceRenderModel.from(txn: _fixtureTxn(), firm: _fixtureFirm());
        final doc = entry.value.build(model);
        final bytes = await doc.save();
        expect(bytes, isNotEmpty);
      });

      test('${entry.key} renders a composition-scheme (no-tax) invoice',
          () async {
        final model = InvoiceRenderModel.from(
          txn: _fixtureTxn(),
          firm: _fixtureFirm(composition: true),
        );
        final doc = entry.value.build(model);
        final bytes = await doc.save();
        expect(bytes, isNotEmpty);
      });

      test('${entry.key} renders with a UPI QR code present', () async {
        final model = InvoiceRenderModel.from(
          txn: _fixtureTxn(),
          firm: _fixtureFirm(upiId: 'demo@upi'),
        );
        final doc = entry.value.build(model);
        final bytes = await doc.save();
        expect(bytes, isNotEmpty);
      });
    }
  });
}
