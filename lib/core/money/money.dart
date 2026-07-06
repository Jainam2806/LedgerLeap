import 'package:intl/intl.dart';

/// All monetary amounts in LedgerLeap are integer paise (1 rupee = 100 paise).
/// This type wraps an int to prevent accidental mixing with rupee doubles.
extension type const Money(int paise) implements Object {
  static const Money zero = Money(0);

  factory Money.fromRupees(num rupees) => Money((rupees * 100).round());

  double get rupees => paise / 100;

  Money operator +(Money other) => Money(paise + other.paise);
  Money operator -(Money other) => Money(paise - other.paise);
  Money operator -() => Money(-paise);
  bool operator <(Money other) => paise < other.paise;
  bool operator <=(Money other) => paise <= other.paise;
  bool operator >(Money other) => paise > other.paise;
  bool operator >=(Money other) => paise >= other.paise;

  bool get isNegative => paise < 0;
  bool get isZero => paise == 0;
  Money get abs => Money(paise.abs());

  /// Rounds to the nearest whole rupee, returning the rounded amount.
  Money roundToRupee() => Money(((paise + (paise >= 0 ? 50 : -50)) ~/ 100) * 100);

  /// Difference between the rupee-rounded value and this value (signed paise).
  Money roundOffDelta() => roundToRupee() - this;

  /// "₹1,23,456.78" — Indian digit grouping.
  String formatted({bool symbol = true}) {
    final f = NumberFormat.currency(
      locale: 'en_IN',
      symbol: symbol ? '₹' : '',
      decimalDigits: 2,
    );
    return f.format(rupees).trim();
  }

  /// "1,23,456.78" without symbol, for PDF cells and inputs.
  String get plain => formatted(symbol: false);
}
