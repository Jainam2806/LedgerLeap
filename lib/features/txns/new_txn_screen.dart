import 'package:flutter/material.dart';

import '../../domain/models/txn_type.dart';
import '../payments/expense_form_screen.dart';
import '../payments/payment_form_screen.dart';
import '../payments/simple_txn_list_screen.dart';
import '../payments/transfer_form_screen.dart';
import '../pos/pos_screen.dart';
import 'txn_list_screen.dart';

class NewTxnScreen extends StatelessWidget {
  const NewTxnScreen({super.key});

  static const _lineItemTypes = [
    TxnType.sale,
    TxnType.purchase,
    TxnType.creditNote,
    TxnType.debitNote,
    TxnType.quotation,
    TxnType.proforma,
    TxnType.deliveryChallan,
    TxnType.saleOrder,
    TxnType.purchaseOrder,
  ];

  static const _comingSoonTypes = [
    TxnType.stockAdjust,
  ];

  static const _icons = {
    TxnType.sale: Icons.receipt_long_outlined,
    TxnType.purchase: Icons.shopping_cart_outlined,
    TxnType.creditNote: Icons.assignment_return_outlined,
    TxnType.debitNote: Icons.assignment_returned_outlined,
    TxnType.quotation: Icons.request_quote_outlined,
    TxnType.proforma: Icons.description_outlined,
    TxnType.deliveryChallan: Icons.local_shipping_outlined,
    TxnType.saleOrder: Icons.list_alt_outlined,
    TxnType.purchaseOrder: Icons.playlist_add_check_outlined,
    TxnType.paymentIn: Icons.arrow_downward,
    TxnType.paymentOut: Icons.arrow_upward,
    TxnType.expense: Icons.money_off_outlined,
    TxnType.transfer: Icons.swap_horiz,
    TxnType.stockAdjust: Icons.tune,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New transaction')),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          ListTile(
            leading: const Icon(Icons.point_of_sale_outlined),
            title: const Text('Quick sale (POS)'),
            subtitle: const Text('Tap or scan items, charge instantly'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PosScreen()),
            ),
          ),
          const Divider(),
          for (final type in _lineItemTypes)
            ListTile(
              leading: Icon(_icons[type]),
              title: Text(txnTypeConfigs[type]!.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => TxnListScreen(type: type)),
              ),
            ),
          const Divider(),
          ListTile(
            leading: Icon(_icons[TxnType.paymentIn]),
            title: const Text('Payment In'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SimpleTxnListScreen(
                  type: TxnType.paymentIn,
                  title: 'Payment In',
                  formBuilder: (existing) => PaymentFormScreen(
                      type: TxnType.paymentIn, existing: existing),
                ),
              ),
            ),
          ),
          ListTile(
            leading: Icon(_icons[TxnType.paymentOut]),
            title: const Text('Payment Out'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SimpleTxnListScreen(
                  type: TxnType.paymentOut,
                  title: 'Payment Out',
                  formBuilder: (existing) => PaymentFormScreen(
                      type: TxnType.paymentOut, existing: existing),
                ),
              ),
            ),
          ),
          ListTile(
            leading: Icon(_icons[TxnType.expense]),
            title: const Text('Expense'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SimpleTxnListScreen(
                  type: TxnType.expense,
                  title: 'Expenses',
                  formBuilder: (existing) =>
                      ExpenseFormScreen(existing: existing),
                ),
              ),
            ),
          ),
          ListTile(
            leading: Icon(_icons[TxnType.transfer]),
            title: const Text('Transfer'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SimpleTxnListScreen(
                  type: TxnType.transfer,
                  title: 'Transfers',
                  formBuilder: (existing) =>
                      TransferFormScreen(existing: existing),
                ),
              ),
            ),
          ),
          const Divider(),
          for (final type in _comingSoonTypes)
            ListTile(
              enabled: false,
              leading: Icon(_icons[type]),
              title: Text(txnTypeConfigs[type]!.title),
              trailing: const Text('Coming soon'),
            ),
        ],
      ),
    );
  }
}
