import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/providers.dart';
import '../../domain/models/firm.dart';
import '../txns/txn_providers.dart';

class InviteScreen extends ConsumerStatefulWidget {
  const InviteScreen({super.key});

  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> {
  MemberRole _role = MemberRole.salesman;
  String? _code;
  bool _loading = false;

  Future<void> _generate(String firmId, String firmName) async {
    setState(() => _loading = true);
    try {
      final uid = ref.read(authStateProvider).valueOrNull?.uid ?? '';
      final code = await ref.read(inviteRepoProvider).create(
            firmId: firmId,
            firmName: firmName,
            role: _role,
            invitedBy: uid,
          );
      setState(() => _code = code);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final firm = ref.watch(firmProvider(firmId)).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Invite a member')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_code == null) ...[
                  const Text(
                    'Choose the role for the person you\'re inviting.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<MemberRole>(
                    segments: const [
                      ButtonSegment(
                        value: MemberRole.admin,
                        label: Text('Admin'),
                      ),
                      ButtonSegment(
                        value: MemberRole.salesman,
                        label: Text('Salesman'),
                      ),
                    ],
                    selected: {_role},
                    onSelectionChanged: (s) =>
                        setState(() => _role = s.first),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _loading || firm == null
                        ? null
                        : () => _generate(firmId, firm.name),
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Generate invite code'),
                  ),
                ] else ...[
                  const Text('Share this code — it expires in 7 days.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: Theme.of(context).colorScheme.outline),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _code!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 32, letterSpacing: 6, fontFamily: 'monospace'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.copy),
                        label: const Text('Copy'),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _code!));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copied')),
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        icon: const Icon(Icons.share),
                        label: const Text('Share'),
                        onPressed: () => Share.share(
                          'Join ${firm?.name ?? 'my firm'} on LedgerLeap '
                          'with invite code: $_code',
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
