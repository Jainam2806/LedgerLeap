import 'package:flutter/material.dart';

class DateRangeField extends StatelessWidget {
  const DateRangeField({
    super.key,
    required this.from,
    required this.to,
    required this.onChanged,
  });

  final DateTime from;
  final DateTime to;
  final ValueChanged<(DateTime, DateTime)> onChanged;

  static String _fmt(DateTime d) =>
      '${d.day}/${d.month}/${d.year}';

  Future<void> _pick(BuildContext context) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(start: from, end: to),
    );
    if (range != null) {
      onChanged((range.start, range.end));
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pick(context),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Date range',
          suffixIcon: Icon(Icons.date_range_outlined),
        ),
        child: Text('${_fmt(from)} – ${_fmt(to)}'),
      ),
    );
  }
}

/// Common range presets used across report screens.
class DateRangePresets {
  DateRangePresets._();

  static (DateTime, DateTime) thisMonth() {
    final now = DateTime.now();
    return (DateTime(now.year, now.month, 1), now);
  }

  static (DateTime, DateTime) thisFinancialYear({int fyStartMonth = 4}) {
    final now = DateTime.now();
    final startYear =
        now.month >= fyStartMonth ? now.year : now.year - 1;
    return (DateTime(startYear, fyStartMonth, 1), now);
  }
}
