import '../../models/txn.dart';
import '../../models/txn_type.dart';

/// GSTR-1 B2B row: one line per invoice per GST rate.
class Gstr1B2bRow {
  const Gstr1B2bRow({
    required this.gstin,
    required this.partyName,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.invoiceValuePaise,
    required this.placeOfSupply,
    required this.reverseCharge,
    required this.ratePct,
    required this.taxableValuePaise,
    required this.cessPaise,
  });

  final String gstin;
  final String partyName;
  final String invoiceNumber;
  final DateTime invoiceDate;
  final int invoiceValuePaise;
  final String placeOfSupply;
  final bool reverseCharge;
  final double ratePct;
  final int taxableValuePaise;
  final int cessPaise;
}

/// GSTR-1 B2CS row: aggregated by state + rate for unregistered buyers.
class Gstr1B2csRow {
  const Gstr1B2csRow({
    required this.placeOfSupply,
    required this.ratePct,
    required this.taxableValuePaise,
    required this.cessPaise,
    required this.interState,
  });

  final String placeOfSupply;
  final double ratePct;
  final int taxableValuePaise;
  final int cessPaise;
  final bool interState;
}

/// HSN summary row.
class GstrHsnRow {
  const GstrHsnRow({
    required this.hsn,
    required this.description,
    required this.qty,
    required this.ratePct,
    required this.taxableValuePaise,
    required this.cgstPaise,
    required this.sgstPaise,
    required this.igstPaise,
    required this.cessPaise,
  });

  final String hsn;
  final String description;
  final num qty;
  final double ratePct;
  final int taxableValuePaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int cessPaise;
}

/// GSTR-3B summary (table 3.1a + 4A totals).
class Gstr3bSummary {
  const Gstr3bSummary({
    required this.outwardTaxablePaise,
    required this.outwardCgstPaise,
    required this.outwardSgstPaise,
    required this.outwardIgstPaise,
    required this.outwardCessPaise,
    required this.itcTaxablePaise,
    required this.itcCgstPaise,
    required this.itcSgstPaise,
    required this.itcIgstPaise,
    required this.itcCessPaise,
  });

  final int outwardTaxablePaise;
  final int outwardCgstPaise;
  final int outwardSgstPaise;
  final int outwardIgstPaise;
  final int outwardCessPaise;
  final int itcTaxablePaise;
  final int itcCgstPaise;
  final int itcSgstPaise;
  final int itcIgstPaise;
  final int itcCessPaise;
}

/// Builds GSTR report sections from posted transactions.
/// Reads only the persisted `taxSummary` / `lines` — never recomputes tax.
class GstrEngine {
  GstrEngine._();

  /// B2CL threshold: interstate invoices to unregistered buyers above this
  /// value are reported invoice-wise. (₹2.5 lakh.)
  static const int b2clThresholdPaise = 25000000;

  static double _pct(int bp) => bp / 100.0;

  static bool _isB2b(Txn t) => t.partySnapshot.gstin.isNotEmpty;

  // ------------------------------------------------------------------ B2B
  static List<Gstr1B2bRow> b2b(List<Txn> txns) {
    final rows = <Gstr1B2bRow>[];
    for (final t in txns.where((t) =>
        !t.isDeleted && t.type == TxnType.sale && _isB2b(t))) {
      for (final rate in t.taxSummary) {
        rows.add(Gstr1B2bRow(
          gstin: t.partySnapshot.gstin,
          partyName: t.partySnapshot.name,
          invoiceNumber: t.number,
          invoiceDate: t.date,
          invoiceValuePaise: t.grandTotalPaise,
          placeOfSupply: t.placeOfSupply,
          reverseCharge: t.reverseCharge,
          ratePct: _pct(rate.gstRateBp),
          taxableValuePaise: rate.taxableValuePaise,
          cessPaise: rate.cessPaise,
        ));
      }
    }
    rows.sort((a, b) {
      final byGstin = a.gstin.compareTo(b.gstin);
      if (byGstin != 0) return byGstin;
      return a.invoiceNumber.compareTo(b.invoiceNumber);
    });
    return rows;
  }

  // ------------------------------------------------------------- B2CL/B2CS
  /// Interstate consumer invoices above the threshold (invoice-wise).
  static List<Gstr1B2bRow> b2cl(List<Txn> txns) {
    final rows = <Gstr1B2bRow>[];
    for (final t in txns.where((t) =>
        !t.isDeleted &&
        t.type == TxnType.sale &&
        !_isB2b(t) &&
        t.isInterState &&
        t.grandTotalPaise > b2clThresholdPaise)) {
      for (final rate in t.taxSummary) {
        rows.add(Gstr1B2bRow(
          gstin: '',
          partyName: t.partySnapshot.name,
          invoiceNumber: t.number,
          invoiceDate: t.date,
          invoiceValuePaise: t.grandTotalPaise,
          placeOfSupply: t.placeOfSupply,
          reverseCharge: false,
          ratePct: _pct(rate.gstRateBp),
          taxableValuePaise: rate.taxableValuePaise,
          cessPaise: rate.cessPaise,
        ));
      }
    }
    return rows;
  }

  /// Everything consumer-facing that is not B2CL, aggregated state+rate.
  static List<Gstr1B2csRow> b2cs(List<Txn> txns) {
    final acc = <String, ({int taxable, int cess, bool inter})>{};
    for (final t in txns.where((t) =>
        !t.isDeleted &&
        t.type == TxnType.sale &&
        !_isB2b(t) &&
        !(t.isInterState && t.grandTotalPaise > b2clThresholdPaise))) {
      for (final rate in t.taxSummary) {
        final key = '${t.placeOfSupply}|${rate.gstRateBp}';
        final prev = acc[key] ?? (taxable: 0, cess: 0, inter: t.isInterState);
        acc[key] = (
          taxable: prev.taxable + rate.taxableValuePaise,
          cess: prev.cess + rate.cessPaise,
          inter: t.isInterState,
        );
      }
    }
    final rows = acc.entries.map((e) {
      final parts = e.key.split('|');
      return Gstr1B2csRow(
        placeOfSupply: parts[0],
        ratePct: _pct(int.parse(parts[1])),
        taxableValuePaise: e.value.taxable,
        cessPaise: e.value.cess,
        interState: e.value.inter,
      );
    }).toList()
      ..sort((a, b) {
        final byPos = a.placeOfSupply.compareTo(b.placeOfSupply);
        if (byPos != 0) return byPos;
        return a.ratePct.compareTo(b.ratePct);
      });
    return rows;
  }

  // -------------------------------------------------------------- CDNR
  /// Credit/debit notes against registered parties.
  static List<Gstr1B2bRow> cdnr(List<Txn> txns) {
    final rows = <Gstr1B2bRow>[];
    for (final t in txns.where((t) =>
        !t.isDeleted &&
        (t.type == TxnType.creditNote || t.type == TxnType.debitNote) &&
        _isB2b(t))) {
      for (final rate in t.taxSummary) {
        rows.add(Gstr1B2bRow(
          gstin: t.partySnapshot.gstin,
          partyName: t.partySnapshot.name,
          invoiceNumber: t.number,
          invoiceDate: t.date,
          invoiceValuePaise: t.grandTotalPaise,
          placeOfSupply: t.placeOfSupply,
          reverseCharge: false,
          ratePct: _pct(rate.gstRateBp),
          taxableValuePaise: rate.taxableValuePaise,
          cessPaise: rate.cessPaise,
        ));
      }
    }
    return rows;
  }

  // ---------------------------------------------------------------- HSN
  static List<GstrHsnRow> hsnSummary(List<Txn> txns) {
    final acc = <String,
        ({num qty, int taxable, int cgst, int sgst, int igst, int cess,
          String name})>{};
    for (final t in txns
        .where((t) => !t.isDeleted && t.type == TxnType.sale)) {
      for (final line in t.lines) {
        final key = '${line.hsn}|${line.gstRateBp}';
        final prev = acc[key] ??
            (qty: 0, taxable: 0, cgst: 0, sgst: 0, igst: 0, cess: 0,
             name: line.name);
        acc[key] = (
          qty: prev.qty + line.baseQty,
          taxable: prev.taxable + line.taxableValuePaise,
          cgst: prev.cgst + line.cgstPaise,
          sgst: prev.sgst + line.sgstPaise,
          igst: prev.igst + line.igstPaise,
          cess: prev.cess + line.cessPaise,
          name: prev.name,
        );
      }
    }
    return acc.entries.map((e) {
      final parts = e.key.split('|');
      return GstrHsnRow(
        hsn: parts[0],
        description: e.value.name,
        qty: e.value.qty,
        ratePct: _pct(int.parse(parts[1])),
        taxableValuePaise: e.value.taxable,
        cgstPaise: e.value.cgst,
        sgstPaise: e.value.sgst,
        igstPaise: e.value.igst,
        cessPaise: e.value.cess,
      );
    }).toList()
      ..sort((a, b) => a.hsn.compareTo(b.hsn));
  }

  // --------------------------------------------------------------- 3B
  static Gstr3bSummary gstr3b(List<Txn> txns) {
    var outTaxable = 0, outCgst = 0, outSgst = 0, outIgst = 0, outCess = 0;
    var itcTaxable = 0, itcCgst = 0, itcSgst = 0, itcIgst = 0, itcCess = 0;

    for (final t in txns.where((t) => !t.isDeleted)) {
      final sign = switch (t.type) {
        TxnType.sale => 1,
        TxnType.creditNote => -1,
        _ => 0,
      };
      final itcSign = switch (t.type) {
        TxnType.purchase => 1,
        TxnType.debitNote => -1,
        _ => 0,
      };
      for (final rate in t.taxSummary) {
        if (sign != 0) {
          outTaxable += sign * rate.taxableValuePaise;
          outCgst += sign * rate.cgstPaise;
          outSgst += sign * rate.sgstPaise;
          outIgst += sign * rate.igstPaise;
          outCess += sign * rate.cessPaise;
        }
        if (itcSign != 0) {
          itcTaxable += itcSign * rate.taxableValuePaise;
          itcCgst += itcSign * rate.cgstPaise;
          itcSgst += itcSign * rate.sgstPaise;
          itcIgst += itcSign * rate.igstPaise;
          itcCess += itcSign * rate.cessPaise;
        }
      }
    }
    return Gstr3bSummary(
      outwardTaxablePaise: outTaxable,
      outwardCgstPaise: outCgst,
      outwardSgstPaise: outSgst,
      outwardIgstPaise: outIgst,
      outwardCessPaise: outCess,
      itcTaxablePaise: itcTaxable,
      itcCgstPaise: itcCgst,
      itcSgstPaise: itcSgst,
      itcIgstPaise: itcIgst,
      itcCessPaise: itcCess,
    );
  }
}
