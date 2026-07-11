import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/models/account.dart';
import '../../domain/models/firm.dart';
import '../../domain/models/item.dart';
import '../../domain/models/party.dart';
import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';

/// Streams of master data for the active firm.
final partiesProvider =
    StreamProvider.family<List<Party>, String>((ref, firmId) {
  return ref.watch(partyRepoProvider).watchAll(firmId);
});

final itemsProvider = StreamProvider.family<List<Item>, String>((ref, firmId) {
  return ref.watch(itemRepoProvider).watchAll(firmId);
});

final accountsProvider =
    StreamProvider.family<List<Account>, String>((ref, firmId) {
  return ref.watch(accountRepoProvider).watchAll(firmId);
});

final firmProvider = StreamProvider.family<Firm?, String>((ref, firmId) {
  return ref.watch(firmRepoProvider).watch(firmId);
});

final firmMembersProvider =
    StreamProvider.family<List<Member>, String>((ref, firmId) {
  return ref.watch(firmRepoProvider).watchMembers(firmId);
});

/// Transactions of one type for list screens.
final txnsByTypeProvider = StreamProvider.family
    .autoDispose<List<Txn>, ({String firmId, TxnType type})>((ref, args) {
  return ref.watch(txnRepoProvider).watchByType(args.firmId, args.type);
});

/// One transaction by id (detail screen).
final txnProvider = FutureProvider.family
    .autoDispose<Txn?, ({String firmId, String id})>((ref, args) {
  return ref.watch(txnRepoProvider).get(args.firmId, args.id);
});

/// All transactions (any type) for one party — feeds the party statement.
final txnsByPartyProvider = StreamProvider.family
    .autoDispose<List<Txn>, ({String firmId, String partyId})>((ref, args) {
  return ref.watch(txnRepoProvider).watchByParty(args.firmId, args.partyId);
});

/// Next number for a document type in the current FY.
final nextNumberProvider = FutureProvider.family
    .autoDispose<int, ({String firmId, TxnType type, String fy})>((ref, args) {
  return ref
      .watch(txnRepoProvider)
      .nextNumber(args.firmId, args.type, args.fy);
});

/// Every transaction (any type) within a date range — feeds the report
/// engine from the Firestore local cache.
final txnsInRangeProvider = StreamProvider.family
    .autoDispose<List<Txn>, ({String firmId, DateTime from, DateTime to})>(
        (ref, args) {
  return ref.watch(txnRepoProvider).watchRange(args.firmId, args.from, args.to);
});
