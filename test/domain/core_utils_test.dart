import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/core/money/money.dart';
import 'package:ledgerleap/core/money/number_to_words.dart';
import 'package:ledgerleap/core/utils/fy_utils.dart';
import 'package:ledgerleap/core/utils/gstin_validator.dart';

void main() {
  group('Money', () {
    test('arithmetic in paise', () {
      const a = Money(15050);
      const b = Money(4950);
      expect((a + b).paise, 20000);
      expect((a - b).paise, 10100);
      expect((-b).paise, -4950);
      expect(a > b, isTrue);
    });

    test('fromRupees', () {
      expect(Money.fromRupees(123.45).paise, 12345);
      expect(Money.fromRupees(0).paise, 0);
    });

    test('roundToRupee half-up', () {
      expect(const Money(101549).roundToRupee().paise, 101500);
      expect(const Money(101550).roundToRupee().paise, 101600);
      expect(const Money(101551).roundToRupee().paise, 101600);
      expect(const Money(-150).roundToRupee().paise, -200);
    });

    test('roundOffDelta', () {
      expect(const Money(101549).roundOffDelta().paise, -49);
      expect(const Money(101550).roundOffDelta().paise, 50);
      expect(const Money(100000).roundOffDelta().paise, 0);
    });

    test('Indian digit grouping', () {
      expect(const Money(12345678).plain, '1,23,456.78');
      expect(const Money(100).plain, '1.00');
    });
  });

  group('NumberToWords', () {
    test('zero', () {
      expect(NumberToWords.amountInWords(Money.zero), 'Rupees Zero Only');
    });

    test('lakh scale with paise', () {
      expect(
        NumberToWords.amountInWords(const Money(12345678)),
        'Rupees One Lakh Twenty Three Thousand Four Hundred Fifty Six '
        'and Seventy Eight Paise Only',
      );
    });

    test('one crore', () {
      expect(
        NumberToWords.amountInWords(const Money(1000000000)),
        'Rupees One Crore Only',
      );
    });

    test('paise only wording', () {
      expect(
        NumberToWords.amountInWords(const Money(10050)),
        'Rupees One Hundred and Fifty Paise Only',
      );
    });

    test('negative amounts', () {
      expect(
        NumberToWords.amountInWords(const Money(-500)),
        'Minus Rupees Five Only',
      );
    });

    test('teens and tens', () {
      expect(
        NumberToWords.amountInWords(const Money(1900)),
        'Rupees Nineteen Only',
      );
      expect(
        NumberToWords.amountInWords(const Money(9900)),
        'Rupees Ninety Nine Only',
      );
    });
  });

  group('GstinValidator', () {
    // Structurally valid GSTIN whose mod-36 check digit is verified
    // by hand in the test comment of the engine design doc.
    const valid = '27AAPFU0939F1ZV';

    test('accepts a valid GSTIN', () {
      expect(GstinValidator.validate(valid), isNull);
      expect(GstinValidator.isValid(valid), isTrue);
    });

    test('normalises case and whitespace', () {
      expect(GstinValidator.validate(' 27aapfu0939f1zv '), isNull);
    });

    test('rejects wrong length', () {
      expect(GstinValidator.validate('27AAPFU0939F1Z'), isNotNull);
    });

    test('rejects bad checksum', () {
      expect(GstinValidator.validate('27AAPFU0939F1ZW'), isNotNull);
    });

    test('rejects unknown state code', () {
      expect(GstinValidator.validate('99AAPFU0939F1ZV'), isNotNull);
    });

    test('rejects malformed structure', () {
      expect(GstinValidator.validate('27AAPFU0939F1AV'), isNotNull);
      expect(GstinValidator.validate(''), isNotNull);
    });

    test('extracts state code', () {
      expect(GstinValidator.stateCodeOf(valid), '27');
      expect(GstinValidator.stateCodeOf('9'), isNull);
    });
  });

  group('FyUtils', () {
    test('dates after April belong to the starting year FY', () {
      expect(FyUtils.fyOf(DateTime(2026, 7, 6)), '2026-27');
      expect(FyUtils.fyOf(DateTime(2026, 4, 1)), '2026-27');
    });

    test('dates before April belong to the previous FY', () {
      expect(FyUtils.fyOf(DateTime(2026, 3, 31)), '2025-26');
      expect(FyUtils.fyOf(DateTime(2026, 1, 15)), '2025-26');
    });

    test('century padding', () {
      expect(FyUtils.fyOf(DateTime(2099, 6, 1)), '2099-00');
    });

    test('fyStart / fyEnd bounds', () {
      expect(FyUtils.fyStart('2026-27'), DateTime(2026, 4, 1));
      final end = FyUtils.fyEnd('2026-27');
      expect(end.isBefore(DateTime(2027, 4, 1)), isTrue);
      expect(end.isAfter(DateTime(2027, 3, 31)), isTrue);
    });
  });
}
