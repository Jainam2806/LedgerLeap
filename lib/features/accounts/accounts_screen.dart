import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../data/providers.dart';
import '../../domain/models/account.dart';
import '../txns/txn_providers.dart';
import 'account_form_screen.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final accountsAsync = ref.watch(accountsProvider(firmId));

    return Scaffold(
      appBar: AppBar(title: const Text('Accounts')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AccountFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: accountsAsync.when(
        data: (accounts) {
          if (accounts.isEmpty) {
            return const Center(
              child: Text('No accounts yet. Tap + to add cash or bank.'),
            );
          }
          final total =
              accounts.fold<int>(0, (a, b) => a + b.currentBalancePaise);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total balance'),
                        Text(
                          Money(total).plain,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: accounts.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) => _AccountTile(account: accounts[i]),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load accounts: $e')),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        account.type == AccountType.cash
            ? Icons.payments_outlined
            : Icons.account_balance_outlined,
      ),
      title: Text(account.name),
      subtitle: account.type == AccountType.bank && account.bankName.isNotEmpty
          ? Text(account.bankName)
          : null,
      trailing: Text(
        Money(account.currentBalancePaise).plain,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => AccountFormScreen(existing: account)),
      ),
    );
  }
}
