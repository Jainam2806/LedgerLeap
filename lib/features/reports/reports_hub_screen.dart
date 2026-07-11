import 'package:flutter/material.dart';

import 'financial_reports_screen.dart';
import 'gst_reports_screen.dart';
import 'party_statement_screen.dart';
import 'receivables_screen.dart';
import 'stock_summary_screen.dart';

class ReportsHubScreen extends StatelessWidget {
  const ReportsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, String title, String subtitle, Widget screen) {
      return ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => screen),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        children: [
          tile(
            Icons.book_outlined,
            'Day book & P&L',
            'Money in/out, sales, purchases, profit',
            const FinancialReportsScreen(),
          ),
          tile(
            Icons.receipt_long_outlined,
            'Party statement',
            'Ledger for one customer or supplier',
            const PartyStatementScreen(),
          ),
          tile(
            Icons.inventory_2_outlined,
            'Stock summary',
            'Current quantity and value on hand',
            const StockSummaryScreen(),
          ),
          tile(
            Icons.account_balance_outlined,
            'Receivables & payables',
            "Who owes you, who you owe, with aging",
            const ReceivablesScreen(),
          ),
          tile(
            Icons.description_outlined,
            'GST reports',
            'GSTR-1 (B2B/B2CL/B2CS/CDNR/HSN) and GSTR-3B',
            const GstReportsScreen(),
          ),
        ],
      ),
    );
  }
}
