import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/domain/engine/gst/gst_engine.dart';

/// Golden GST cases. Every expected value is hand-computed in paise.
void main() {
  group('GstEngine — basic slabs', () {
    test('intra-state, exclusive 18%: 2 x ₹500', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        lines: const [
          GstLineInput(qty: 2, pricePerUnitPaise: 50000, gstRateBp: 1800),
        ],
      );
      expect(c.isInterState, isFalse);
      expect(c.lines.single.taxableValuePaise, 100000);
      expect(c.lines.single.cgstPaise, 9000);
      expect(c.lines.single.sgstPaise, 9000);
      expect(c.lines.single.igstPaise, 0);
      expect(c.roundOffPaise, 0);
      expect(c.grandTotalPaise, 118000);
    });

    test('inter-state, exclusive 18%: 2 x ₹500', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '29',
        lines: const [
          GstLineInput(qty: 2, pricePerUnitPaise: 50000, gstRateBp: 1800),
        ],
      );
      expect(c.isInterState, isTrue);
      expect(c.lines.single.igstPaise, 18000);
      expect(c.lines.single.cgstPaise, 0);
      expect(c.grandTotalPaise, 118000);
    });

    test('export place of supply (96) is always inter-state', () {
      final c = GstEngine.compute(
        firmStateCode: '96', // pathological equality with PoS
        placeOfSupply: '96',
        lines: const [
          GstLineInput(qty: 1, pricePerUnitPaise: 10000, gstRateBp: 500),
        ],
      );
      expect(c.isInterState, isTrue);
      expect(c.lines.single.igstPaise, 500);
    });

    test('inclusive 18%: ₹118 → base ₹100', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        lines: const [
          GstLineInput(
            qty: 1,
            pricePerUnitPaise: 11800,
            priceIncludesTax: true,
            gstRateBp: 1800,
          ),
        ],
      );
      expect(c.lines.single.taxableValuePaise, 10000);
      expect(c.lines.single.cgstPaise, 900);
      expect(c.lines.single.sgstPaise, 900);
      expect(c.grandTotalPaise, 11800);
    });

    test('0.25% slab halves to 12.5bp exactly (intra)', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        lines: const [
          GstLineInput(qty: 1, pricePerUnitPaise: 1000000, gstRateBp: 25),
        ],
      );
      // ₹10,000 at 0.125% each = ₹12.50 = 1250 paise.
      expect(c.lines.single.cgstPaise, 1250);
      expect(c.lines.single.sgstPaise, 1250);
    });

    test('0.25% slab inter-state', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '24',
        lines: const [
          GstLineInput(qty: 1, pricePerUnitPaise: 1000000, gstRateBp: 25),
        ],
      );
      expect(c.lines.single.igstPaise, 2500);
    });

    test('zero-rate line has no tax', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        lines: const [
          GstLineInput(qty: 3, pricePerUnitPaise: 5000),
        ],
      );
      expect(c.taxTotalPaise, 0);
      expect(c.grandTotalPaise, 15000);
    });
  });

  group('GstEngine — discounts', () {
    test('item discount 10% on ₹1000 @ 12% intra', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        lines: const [
          GstLineInput(
            qty: 1,
            pricePerUnitPaise: 100000,
            gstRateBp: 1200,
            discountPct: 10,
          ),
        ],
      );
      expect(c.lines.single.grossPaise, 100000);
      expect(c.lines.single.discountPaise, 10000);
      expect(c.lines.single.taxableValuePaise, 90000);
      expect(c.lines.single.cgstPaise, 5400);
      expect(c.lines.single.sgstPaise, 5400);
      expect(c.grandTotalPaise, 100800);
    });

    test('flat bill discount prorated by taxable value', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        billDiscountPaise: 10000,
        lines: const [
          GstLineInput(qty: 1, pricePerUnitPaise: 60000, gstRateBp: 1800),
          GstLineInput(qty: 1, pricePerUnitPaise: 40000, gstRateBp: 500),
        ],
      );
      // Shares: 6000 + 4000. Taxables: 54000, 36000.
      expect(c.lines[0].taxableValuePaise, 54000);
      expect(c.lines[1].taxableValuePaise, 36000);
      expect(c.lines[0].cgstPaise, 4860);
      expect(c.lines[1].cgstPaise, 900);
      expect(c.taxableTotalPaise, 90000);
      expect(c.taxTotalPaise, 11520);
      // 101520 → ₹1015 exactly, round-off −20.
      expect(c.roundOffPaise, -20);
      expect(c.grandTotalPaise, 101500);
    });

    test('percentage bill discount', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        billDiscountPct: 10,
        roundOffEnabled: false,
        lines: const [
          GstLineInput(qty: 1, pricePerUnitPaise: 100000, gstRateBp: 1800),
        ],
      );
      expect(c.billDiscountPaise, 10000);
      expect(c.lines.single.taxableValuePaise, 90000);
      expect(c.grandTotalPaise, 106200);
    });

    test('bill discount larger than taxable clamps to taxable', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        billDiscountPaise: 999999,
        lines: const [
          GstLineInput(qty: 1, pricePerUnitPaise: 50000, gstRateBp: 1800),
        ],
      );
      expect(c.billDiscountPaise, 50000);
      expect(c.grandTotalPaise, 0);
    });

    test('proration sums exactly for awkward splits', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        billDiscountPaise: 100,
        roundOffEnabled: false,
        lines: const [
          GstLineInput(qty: 1, pricePerUnitPaise: 10000),
          GstLineInput(qty: 1, pricePerUnitPaise: 10000),
          GstLineInput(qty: 1, pricePerUnitPaise: 10000),
        ],
      );
      final discounted =
          c.lines.map((l) => 10000 - l.taxableValuePaise).toList();
      expect(discounted.fold(0, (a, b) => a + b), 100);
      for (final d in discounted) {
        expect(d, anyOf(33, 34));
      }
    });
  });

  group('GstEngine — cess', () {
    test('28% + 12% ad valorem cess (intra)', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        roundOffEnabled: false,
        lines: const [
          GstLineInput(
            qty: 1,
            pricePerUnitPaise: 10000,
            gstRateBp: 2800,
            cessRateBp: 1200,
          ),
        ],
      );
      expect(c.lines.single.cgstPaise, 1400);
      expect(c.lines.single.sgstPaise, 1400);
      expect(c.lines.single.cessPaise, 1200);
      expect(c.grandTotalPaise, 14000);
    });

    test('per-unit cess adds cess × qty', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        roundOffEnabled: false,
        lines: const [
          GstLineInput(
            qty: 3,
            pricePerUnitPaise: 10000,
            gstRateBp: 2800,
            cessPerUnitPaise: 50,
          ),
        ],
      );
      expect(c.lines.single.cessPaise, 150);
    });
  });

  group('GstEngine — composition & summary', () {
    test('composition scheme suppresses all tax', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        composition: true,
        lines: const [
          GstLineInput(qty: 2, pricePerUnitPaise: 50000, gstRateBp: 1800),
        ],
      );
      expect(c.taxTotalPaise, 0);
      expect(c.grandTotalPaise, 100000);
    });

    test('taxSummary groups by rate', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        roundOffEnabled: false,
        lines: const [
          GstLineInput(qty: 1, pricePerUnitPaise: 10000, gstRateBp: 1800),
          GstLineInput(qty: 1, pricePerUnitPaise: 20000, gstRateBp: 1800),
          GstLineInput(qty: 1, pricePerUnitPaise: 30000, gstRateBp: 500),
        ],
      );
      expect(c.taxSummary, hasLength(2));
      final r18 = c.taxSummary.singleWhere((r) => r.gstRateBp == 1800);
      expect(r18.taxableValuePaise, 30000);
      expect(r18.cgstPaise, 2700);
      final r5 = c.taxSummary.singleWhere((r) => r.gstRateBp == 500);
      expect(r5.taxableValuePaise, 30000);
      expect(r5.cgstPaise, 750);
    });

    test('round-off rounds half up', () {
      final c = GstEngine.compute(
        firmStateCode: '27',
        placeOfSupply: '27',
        lines: const [
          // taxable 8601, 18% → tax 1548.18 → 1548; total 10149 → ₹101.
          GstLineInput(qty: 1, pricePerUnitPaise: 8601, gstRateBp: 1800),
        ],
      );
      expect(c.taxTotalPaise, 1548);
      expect(c.roundOffPaise, -49);
      expect(c.grandTotalPaise, 10100);
    });
  });
}
