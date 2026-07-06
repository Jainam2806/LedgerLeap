import '../constants/state_codes.dart';

/// GSTIN structure: 2-digit state code, 10-char PAN, entity number,
/// literal 'Z', check character (mod-36 checksum over the first 14 chars).
class GstinValidator {
  GstinValidator._();

  static final RegExp _pattern = RegExp(
    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
  );

  static const String _alphabet = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  /// Returns null when valid, otherwise a human-readable error.
  static String? validate(String gstin) {
    final g = gstin.trim().toUpperCase();
    if (g.isEmpty) return 'GSTIN is empty';
    if (g.length != 15) return 'GSTIN must be 15 characters';
    if (!_pattern.hasMatch(g)) return 'GSTIN format is invalid';
    if (!StateCodes.isValid(g.substring(0, 2))) {
      return 'Unknown state code ${g.substring(0, 2)}';
    }
    if (g[14] != _checkChar(g.substring(0, 14))) {
      return 'GSTIN check digit is incorrect';
    }
    return null;
  }

  static bool isValid(String gstin) => validate(gstin) == null;

  /// State code embedded in a (valid-looking) GSTIN.
  static String? stateCodeOf(String gstin) {
    final g = gstin.trim();
    if (g.length < 2) return null;
    final code = g.substring(0, 2);
    return StateCodes.isValid(code) ? code : null;
  }

  static String _checkChar(String first14) {
    var sum = 0;
    for (var i = 0; i < first14.length; i++) {
      final value = _alphabet.indexOf(first14[i]);
      final factor = (i % 2 == 0) ? 1 : 2;
      final product = value * factor;
      sum += (product ~/ 36) + (product % 36);
    }
    final checkValue = (36 - (sum % 36)) % 36;
    return _alphabet[checkValue];
  }
}
