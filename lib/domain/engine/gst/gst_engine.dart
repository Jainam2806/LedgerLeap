import 'package:decimal/decimal.dart';

import '../../../core/constants/state_codes.dart';
import '../../../core/money/money.dart';

/// Input for one invoice line, before tax computation.
class GstLineInput {
  const GstLineInput({
    required this.qty,
    required this.pricePerUnitPaise,
    this.priceIncludesTax = false,
    this.gstRateBp = 0,
    this.cessRateBp = 0,
    this.cessPerUnitPaise = 0,
    this.discountPct,
    this.discountPaise,
  }) : assert(discountPct == null || discountPaise == null,
            'Give discountPct or discountPaise, not both');

  final num qty;

  /// Listed unit price in paise (may be tax-inclusive).
  final int pricePerUnitPaise;
  final bool priceIncludesTax;

  /// GST rate in basis points (1800 = 18%).
  final int gstRateBp;
  final int cessRateBp;
  final int cessPerUnitPaise;

  /// Item-level discount: percentage (0-100) or flat paise on the gross.
  final num? discountPct;
  final int? discountPaise;
}

/// Computed amounts for one line (all paise).
class GstLineResult {
  const GstLineResult({
    required this.grossPaise,
    required this.discountPaise,
    required this.taxableValuePaise,
    required this.cgstPaise,
    required this.sgstPaise,
    required this.igstPaise,
    required this.cessPaise,
    required this.gstRateBp,
  });

  final int grossPaise;
  final int discountPaise;
  final int taxableValuePaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int cessPaise;
  final int gstRateBp;

  int get taxPaise => cgstPaise + sgstPaise + igstPaise + cessPaise;
  int get totalPaise => taxableValuePaise + taxPaise;
}

/// Rate-wise summary row, persisted on the transaction for GSTR reports.
class TaxSummaryRow {
  const TaxSummaryRow({
    required this.gstRateBp,
    required this.taxableValuePaise,
    required this.cgstPaise,
    required this.sgstPaise,
    required this.igstPaise,
    required this.cessPaise,
  });

  final int gstRateBp;
  final int taxableValuePaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int cessPaise;

  Map<String, dynamic> toMap() => {
        'gstRateBp': gstRateBp,
        'taxableValue': taxableValuePaise,
        'cgst': cgstPaise,
        'sgst': sgstPaise,
        'igst': igstPaise,
        'cess': cessPaise,
      };
}

/// Full computation result for a transaction.
class GstComputation {
  const GstComputation({
    required this.lines,
    required this.taxSummary,
    required this.subtotalPaise,
    required this.itemDiscountPaise,
    required this.billDiscountPaise,
    required this.taxableTotalPaise,
    required this.taxTotalPaise,
    required this.roundOffPaise,
    required this.grandTotalPaise,
    required this.isInterState,
  });

  final List<GstLineResult> lines;
  final List<TaxSummaryRow> taxSummary;
  final int subtotalPaise;
  final int itemDiscountPaise;
  final int billDiscountPaise;
  final int taxableTotalPaise;
  final int taxTotalPaise;
  final int roundOffPaise;
  final int grandTotalPaise;
  final bool isInterState;

  Money get grandTotal => Money(grandTotalPaise);
}

/// Pure tax calculator. No Flutter, no Firestore.
///
/// Order of operations:
///  1. inter/intra state from place of supply vs firm state
///  2. per line: strip inclusive tax → gross → item discount → taxable
///  3. bill discount prorated across lines by taxable value
///     (largest-remainder so the proration sums exactly)
///  4. tax per line on final taxable value; CGST/SGST vs IGST
///  5. rate-wise tax summary
///  6. optional round-off of the grand total to the nearest rupee
class GstEngine {
  GstEngine._();

  static GstComputation compute({
    required String firmStateCode,
    required String placeOfSupply,
    required List<GstLineInput> lines,
    num? billDiscountPct,
    int? billDiscountPaise,
    bool roundOffEnabled = true,
    bool composition = false,
  }) {
    assert(billDiscountPct == null || billDiscountPaise == null);

    final isInterState = placeOfSupply != firmStateCode ||
        StateCodes.exportCodes.contains(placeOfSupply);

    // ---- pass 1: gross, item discount, provisional taxable ----
    final grosses = <int>[];
    final itemDiscounts = <int>[];
    final taxables = <int>[];

    for (final line in lines) {
      final rateBp = composition ? 0 : line.gstRateBp;
      final cessBp = composition ? 0 : line.cessRateBp;

      // Strip tax from an inclusive price: base = price / (1 + rate).
      final Decimal unitBase;
      final priceD = Decimal.fromInt(line.pricePerUnitPaise);
      if (line.priceIncludesTax && (rateBp > 0 || cessBp > 0)) {
        final divisor = (Decimal.fromInt(10000 + rateBp + cessBp) /
                Decimal.fromInt(10000))
            .toDecimal(scaleOnInfinitePrecision: 12);
        unitBase = (priceD / divisor).toDecimal(scaleOnInfinitePrecision: 12);
      } else {
        unitBase = priceD;
      }

      final qtyD = Decimal.parse(line.qty.toString());
      final gross = _roundPaise(unitBase * qtyD);

      final int discount;
      if (line.discountPct != null) {
        final pctD = Decimal.parse(line.discountPct!.toString());
        discount = _roundPaise(
          (Decimal.fromInt(gross) * pctD / Decimal.fromInt(100))
              .toDecimal(scaleOnInfinitePrecision: 12),
        );
      } else {
        discount = line.discountPaise ?? 0;
      }

      grosses.add(gross);
      itemDiscounts.add(discount);
      taxables.add(gross - discount);
    }

    final subtotal = grosses.fold(0, (a, b) => a + b);
    final itemDiscountTotal = itemDiscounts.fold(0, (a, b) => a + b);
    final taxableBeforeBillDiscount = taxables.fold(0, (a, b) => a + b);

    // ---- pass 2: bill discount prorated by taxable value ----
    int billDiscount = 0;
    if (billDiscountPct != null && taxableBeforeBillDiscount > 0) {
      final pctD = Decimal.parse(billDiscountPct.toString());
      billDiscount = _roundPaise(
        (Decimal.fromInt(taxableBeforeBillDiscount) *
                pctD /
                Decimal.fromInt(100))
            .toDecimal(scaleOnInfinitePrecision: 12),
      );
    } else if (billDiscountPaise != null) {
      billDiscount = billDiscountPaise;
    }
    if (billDiscount > taxableBeforeBillDiscount) {
      billDiscount = taxableBeforeBillDiscount;
    }

    if (billDiscount > 0) {
      final shares = _prorate(billDiscount, taxables);
      for (var i = 0; i < taxables.length; i++) {
        taxables[i] -= shares[i];
      }
    }

    // ---- pass 3: tax per line ----
    final results = <GstLineResult>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final rateBp = composition ? 0 : line.gstRateBp;
      final cessBp = composition ? 0 : line.cessRateBp;
      final cessPerUnit = composition ? 0 : line.cessPerUnitPaise;
      final taxable = taxables[i];

      int cgst = 0, sgst = 0, igst = 0;
      if (rateBp > 0) {
        if (isInterState) {
          igst = _taxOn(taxable, rateBp);
        } else {
          // Half rate each, computed exactly (25 bp slab halves to 12.5 bp,
          // so integer bp division would drop half a basis point).
          cgst = _halfTaxOn(taxable, rateBp);
          sgst = cgst;
        }
      }

      var cess = 0;
      if (cessBp > 0) cess += _taxOn(taxable, cessBp);
      if (cessPerUnit > 0) {
        final qtyD = Decimal.parse(line.qty.toString());
        cess += _roundPaise(Decimal.fromInt(cessPerUnit) * qtyD);
      }

      results.add(GstLineResult(
        grossPaise: grosses[i],
        discountPaise: itemDiscounts[i],
        taxableValuePaise: taxable,
        cgstPaise: cgst,
        sgstPaise: sgst,
        igstPaise: igst,
        cessPaise: cess,
        gstRateBp: rateBp,
      ));
    }

    // ---- pass 4: rate-wise summary ----
    final byRate = <int, List<GstLineResult>>{};
    for (final r in results) {
      byRate.putIfAbsent(r.gstRateBp, () => []).add(r);
    }
    final summary = byRate.entries.map((e) {
      return TaxSummaryRow(
        gstRateBp: e.key,
        taxableValuePaise:
            e.value.fold(0, (a, r) => a + r.taxableValuePaise),
        cgstPaise: e.value.fold(0, (a, r) => a + r.cgstPaise),
        sgstPaise: e.value.fold(0, (a, r) => a + r.sgstPaise),
        igstPaise: e.value.fold(0, (a, r) => a + r.igstPaise),
        cessPaise: e.value.fold(0, (a, r) => a + r.cessPaise),
      );
    }).toList()
      ..sort((a, b) => a.gstRateBp.compareTo(b.gstRateBp));

    // ---- pass 5: totals & round-off ----
    final taxableTotal = results.fold(0, (a, r) => a + r.taxableValuePaise);
    final taxTotal = results.fold(0, (a, r) => a + r.taxPaise);
    final beforeRounding = taxableTotal + taxTotal;
    final roundOff =
        roundOffEnabled ? Money(beforeRounding).roundOffDelta().paise : 0;

    return GstComputation(
      lines: results,
      taxSummary: summary,
      subtotalPaise: subtotal,
      itemDiscountPaise: itemDiscountTotal,
      billDiscountPaise: billDiscount,
      taxableTotalPaise: taxableTotal,
      taxTotalPaise: taxTotal,
      roundOffPaise: roundOff,
      grandTotalPaise: beforeRounding + roundOff,
      isInterState: isInterState,
    );
  }

  /// taxable × rateBp / 10000, rounded half-up to the paisa.
  static int _taxOn(int taxablePaise, int rateBp) => _roundPaise(
        (Decimal.fromInt(taxablePaise) *
                Decimal.fromInt(rateBp) /
                Decimal.fromInt(10000))
            .toDecimal(scaleOnInfinitePrecision: 12),
      );

  /// taxable × (rateBp/2) / 10000 without losing the half basis point.
  static int _halfTaxOn(int taxablePaise, int rateBp) => _roundPaise(
        (Decimal.fromInt(taxablePaise) *
                Decimal.fromInt(rateBp) /
                Decimal.fromInt(20000))
            .toDecimal(scaleOnInfinitePrecision: 12),
      );

  /// Half-up rounding of a Decimal paise value to int: floor(x + 0.5).
  static int _roundPaise(Decimal value) {
    final half = (Decimal.one / Decimal.fromInt(2))
        .toDecimal(scaleOnInfinitePrecision: 1);
    return (value + half).floor().toBigInt().toInt();
  }

  /// Largest-remainder proration of [total] across weights so shares sum
  /// exactly to [total].
  static List<int> _prorate(int total, List<int> weights) {
    final weightSum = weights.fold(0, (a, b) => a + b);
    if (weightSum == 0 || total == 0) {
      return List.filled(weights.length, 0);
    }
    final raw = <Decimal>[];
    for (final w in weights) {
      raw.add((Decimal.fromInt(total) *
              Decimal.fromInt(w) /
              Decimal.fromInt(weightSum))
          .toDecimal(scaleOnInfinitePrecision: 12));
    }
    final floors = raw.map((d) => d.floor().toBigInt().toInt()).toList();
    var remainder = total - floors.fold(0, (a, b) => a + b);
    // Distribute leftover paise to the largest fractional remainders.
    final order = List.generate(raw.length, (i) => i)
      ..sort((a, b) {
        final fa = raw[a] - raw[a].floor();
        final fb = raw[b] - raw[b].floor();
        return fb.compareTo(fa);
      });
    final shares = List<int>.from(floors);
    for (var i = 0; i < order.length && remainder > 0; i++, remainder--) {
      shares[order[i]] += 1;
    }
    return shares;
  }
}
