import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/party.dart';
import '../../parties/party_form_screen.dart';
import '../txn_providers.dart';

/// Modal picker returning a [Party], with inline "create new" support.
Future<Party?> showPartyPicker(BuildContext context, String firmId) {
  return showModalBottomSheet<Party>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PartyPickerSheet(firmId: firmId),
  );
}

class _PartyPickerSheet extends ConsumerStatefulWidget {
  const _PartyPickerSheet({required this.firmId});
  final String firmId;

  @override
  ConsumerState<_PartyPickerSheet> createState() => _PartyPickerSheetState();
}

class _PartyPickerSheetState extends ConsumerState<_PartyPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final partiesAsync = ref.watch(partiesProvider(widget.firmId));
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              autofocus: false,
              decoration: const InputDecoration(
                hintText: 'Search parties',
                prefixIcon: Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: partiesAsync.when(
              data: (parties) {
                final filtered = _query.isEmpty
                    ? parties
                    : parties
                        .where((p) => p.name.toLowerCase().contains(_query))
                        .toList();
                return ListView.builder(
                  controller: scrollController,
                  itemCount: filtered.length + 1,
                  itemBuilder: (context, i) {
                    if (i == filtered.length) {
                      return ListTile(
                        leading: const Icon(Icons.add),
                        title: const Text('Create new party'),
                        onTap: () async {
                          await Navigator.of(context).push<void>(
                            MaterialPageRoute(
                                builder: (_) => const PartyFormScreen()),
                          );
                          // PartyFormScreen pops with no return value on
                          // success; close the sheet and let the user reopen
                          // it to pick the newly created party.
                          if (context.mounted) Navigator.of(context).pop();
                        },
                      );
                    }
                    final party = filtered[i];
                    return ListTile(
                      title: Text(party.name),
                      subtitle:
                          party.phone.isNotEmpty ? Text(party.phone) : null,
                      onTap: () => Navigator.of(context).pop(party),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
