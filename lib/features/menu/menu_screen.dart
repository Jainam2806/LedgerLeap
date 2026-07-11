import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/permissions.dart';
import '../../data/providers.dart';
import '../accounts/accounts_screen.dart';
import '../recurring/recurring_list_screen.dart';
import '../reports/reports_hub_screen.dart';
import '../settings/backup_screen.dart';
import '../settings/firm_settings_screen.dart';
import '../txns/txn_providers.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    final firm = firmId != null
        ? ref.watch(firmProvider(firmId)).valueOrNull
        : null;
    final me = ref.watch(currentMemberProvider).valueOrNull;
    final profile = ref.watch(userProfileProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      body: ListView(
        children: [
          ListTile(
            leading: CircleAvatar(
              child: Text(
                (profile?.displayName.isNotEmpty == true
                        ? profile!.displayName[0]
                        : '?')
                    .toUpperCase(),
              ),
            ),
            title: Text(profile?.displayName ?? ''),
            subtitle: Text(profile?.email ?? ''),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: Text(firm?.name ?? 'Select a firm'),
            subtitle: me != null ? Text('Your role: ${me.role.name}') : null,
            trailing: const Icon(Icons.swap_horiz),
            onTap: () => context.push('/menu/switch-firm'),
          ),
          if (Permissions.has(me?.role, Permission.manageMembers))
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: const Text('Members'),
              onTap: () => context.push('/menu/members'),
            ),
          if (Permissions.has(me?.role, Permission.manageAccounts))
            ListTile(
              leading: const Icon(Icons.account_balance_wallet_outlined),
              title: const Text('Accounts'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AccountsScreen()),
              ),
            ),
          if (Permissions.has(me?.role, Permission.editSettings))
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Firm settings'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FirmSettingsScreen()),
              ),
            ),
          if (Permissions.has(me?.role, Permission.viewProfitReports))
            ListTile(
              leading: const Icon(Icons.bar_chart_outlined),
              title: const Text('Reports'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ReportsHubScreen()),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.repeat_outlined),
            title: const Text('Recurring invoices'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RecurringListScreen()),
            ),
          ),
          if (Permissions.has(me?.role, Permission.editSettings))
            ListTile(
              leading: const Icon(Icons.backup_outlined),
              title: const Text('Backup & restore'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BackupScreen()),
              ),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sign out', style: TextStyle(color: Colors.red)),
            onTap: () => ref.read(authRepoProvider).signOut(),
          ),
        ],
      ),
    );
  }
}
