import 'money.dart';

/// Converts amounts to words using the Indian numbering system
/// (thousand, lakh, crore) for invoice footers.
class NumberToWords {
  NumberToWords._();

  static const List<String> _ones = [
    '', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight',
    'Nine', 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen',
    'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen',
  ];

  static const List<String> _tens = [
    '', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy',
    'Eighty', 'Ninety',
  ];

  /// "Rupees One Lakh Twenty Three Thousand Four Hundred Fifty Six and
  ///  Seventy Eight Paise Only"
  static String amountInWords(Money amount) {
    final abs = amount.abs;
    final rupees = abs.paise ~/ 100;
    final paise = abs.paise % 100;

    final buffer = StringBuffer();
    if (amount.isNegative) buffer.write('Minus ');
    buffer.write('Rupees ');
    buffer.write(rupees == 0 ? 'Zero' : _integerToWords(rupees));
    if (paise > 0) {
      buffer.write(' and ${_integerToWords(paise)} Paise');
    }
    buffer.write(' Only');
    return buffer.toString();
  }

  static String _integerToWords(int n) {
    assert(n >= 0);
    if (n == 0) return '';
    final parts = <String>[];

    final crore = n ~/ 10000000;
    if (crore > 0) parts.add('${_integerToWords(crore)} Crore');
    n %= 10000000;

    final lakh = n ~/ 100000;
    if (lakh > 0) parts.add('${_twoDigits(lakh)} Lakh');
    n %= 100000;

    final thousand = n ~/ 1000;
    if (thousand > 0) parts.add('${_twoDigits(thousand)} Thousand');
    n %= 1000;

    final hundred = n ~/ 100;
    if (hundred > 0) parts.add('${_ones[hundred]} Hundred');
    n %= 100;

    if (n > 0) parts.add(_twoDigits(n));
    return parts.join(' ');
  }

  static String _twoDigits(int n) {
    assert(n >= 0 && n < 100);
    if (n < 20) return _ones[n];
    final tens = _tens[n ~/ 10];
    final ones = _ones[n % 10];
    return ones.isEmpty ? tens : '$tens $ones';
  }
}
