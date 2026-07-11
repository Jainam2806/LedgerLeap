import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/permissions.dart';
import '../../data/providers.dart';
import '../../domain/models/firm.dart';
import '../txns/txn_providers.dart';

class MembersScreen extends ConsumerWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firmId = ref.watch(effectiveFirmIdProvider);
    final me = ref.watch(currentMemberProvider).valueOrNull;
    final isOwner = Permissions.isOwner(me?.role);

    if (firmId == null) {
      return const Scaffold(body: Center(child: Text('No firm selected')));
    }
    final membersAsync = ref.watch(firmMembersProvider(firmId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Members'),
        actions: [
          if (Permissions.has(me?.role, Permission.manageMembers))
            IconButton(
              icon: const Icon(Icons.person_add_alt_outlined),
              tooltip: 'Invite',
              onPressed: () => context.push('/menu/members/invite'),
            ),
        ],
      ),
      body: membersAsync.when(
        data: (members) {
          if (members.isEmpty) {
            return const Center(child: Text('No members yet'));
          }
          final active = members.where((m) => m.isActive).toList()
            ..sort((a, b) => a.role.index.compareTo(b.role.index));
          return ListView.separated(
            padding: const EdgeInsets.all(8),
            itemCount: active.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final m = active[i];
              return ListTile(
                leading: CircleAvatar(
                  child: Text(
                    (m.displayName.isNotEmpty ? m.displayName[0] : '?')
                        .toUpperCase(),
                  ),
                ),
                title: Text(m.displayName.isEmpty ? m.email : m.displayName),
                subtitle: Text(m.email),
                trailing: isOwner && m.uid != me?.uid
                    ? PopupMenuButton<String>(
                        onSelected: (value) async {
                          final repo = ref.read(firmRepoProvider);
                          if (value == 'revoke') {
                            await repo.revokeMember(firmId, m.uid);
                          } else {
                            await repo.setMemberRole(
                              firmId,
                              m.uid,
                              MemberRole.values.byName(value),
                            );
                          }
                        },
                        itemBuilder: (context) => [
                          for (final role in MemberRole.values)
                            if (role != m.role)
                              PopupMenuItem(
                                value: role.name,
                                child: Text('Make ${role.name}'),
                              ),
                          const PopupMenuDivider(),
                          const PopupMenuItem(
                            value: 'revoke',
                            child: Text('Remove from firm'),
                          ),
                        ],
                      )
                    : Chip(label: Text(m.role.name)),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load members: $e')),
      ),
    );
  }
}
