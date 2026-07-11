import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../txns/txn_providers.dart';

class FirmSwitcherScreen extends ConsumerWidget {
  const FirmSwitcherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final effective = ref.watch(effectiveFirmIdProvider);
    final firmIds = profile?.firmIds ?? const <String>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Switch firm')),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          for (final firmId in firmIds)
            Consumer(
              builder: (context, ref, _) {
                final firm = ref.watch(firmProvider(firmId)).valueOrNull;
                return RadioListTile<String>(
                  value: firmId,
                  groupValue: effective,
                  title: Text(firm?.name ?? firmId),
                  subtitle: firm?.gstin.isNotEmpty == true
                      ? Text(firm!.gstin)
                      : null,
                  onChanged: (value) {
                    ref.read(activeFirmIdProvider.notifier).state = value;
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add_business_outlined),
            title: const Text('Create a new firm'),
            onTap: () => context.push('/onboarding/create'),
          ),
          ListTile(
            leading: const Icon(Icons.group_add_outlined),
            title: const Text('Join with invite code'),
            onTap: () => context.push('/onboarding/join'),
          ),
        ],
      ),
    );
  }
}
