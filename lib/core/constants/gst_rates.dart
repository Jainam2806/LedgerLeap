/// GST rates expressed in basis points (1% = 100 bp) to keep all tax math
/// integer-friendly. 0.25% = 25 bp.
class GstRates {
  GstRates._();

  static const List<int> slabsBp = [0, 25, 300, 500, 1200, 1800, 2800];

  static String label(int bp) {
    if (bp % 100 == 0) return 'GST ${bp ~/ 100}%';
    return 'GST ${(bp / 100).toStringAsFixed(2)}%';
  }
}
