# Test Plan — LedgerLeap

**Date:** 2026-07-06

## 1. Test levels

### 1.1 Unit tests (pure Dart — the bulk of the suite)
| Area | Coverage |
|---|---|
| GST engine | Golden table: every slab (0/0.25/3/5/12/18/28) × intra/inter state × inclusive/exclusive pricing × item discount × bill discount × cess (% and per-unit) × round-off. Expected values hand-computed to the paisa. Composition scheme. Wholesale price auto-apply. Unit conversion. |
| Bill-discount proration | Largest-remainder proration sums exactly to the discount; taxSummary stays consistent |
| GSTIN validator | Valid/invalid structure, checksum failures, state-code mismatch warning |
| Money / number-to-words | Paise arithmetic, Indian-numbering words (lakh/crore), ₹ formatting |
| Numbering | FY rollover (Apr 1), prefix schemes, provisional numbering |
| Allocation engine | FIFO ordering, manual override, over/under allocation guards, settlement discount |
| Report engine | Aggregations over a seeded fixture dataset with precomputed expected totals (P&L, day book, stock summary, cash flow, GSTR-1 sections, GSTR-3B tables) |

### 1.2 Repository tests (`fake_cloud_firestore`)
- `TxnWriter` side-effect matrix: for each of the 13 voucher types assert exact effects on `party.currentBalance`, `item.stockQty`, `account.currentBalance`, `stats/{yyyyMM}`, `stockMoves`, counters
- Edit → reversal + repost correctness; delete → full reversal; allocation updates on payment edit
- Invariant test: after a randomized sequence of creates/edits/deletes, denormalized balances == recomputed-from-scratch balances

### 1.3 Security-rules tests (Firestore emulator, Node)
- Non-member: no read/write anywhere in a firm
- Salesman: can create sale txns/parties; cannot write settings/members; cannot update others' txns
- Owner/admin: full access; only owner manages members

### 1.4 Widget tests
- Invoice form: add line → totals update live; discount fields; inter-state toggle changes CGST/SGST↔IGST
- Party form: GSTIN validation feedback
- Payment allocation screen: FIFO prefill, manual edit, over-allocation block
- Template picker: switch persists

### 1.5 Integration test (Android emulator, `integration_test/`)
Smoke: sign in → create party + item → create sale invoice → verify PDF bytes render → record payment → dashboard totals update.

### 1.6 Manual checklist (`docs/manual_test_checklist.md`, executed at M13)
- Offline billing in airplane mode → reconnect → invoice visible on second device/account
- Two-user role restrictions live
- WhatsApp share of PDF and reminder link
- Backup export → wipe → restore round-trip
- Barcode scan on Android camera (hardware-dependent)
- Thermal print on 58/80 mm printer (hardware-dependent)
- Local notification reminder fires

## 2. Quality gates
- `flutter analyze` — zero issues at every milestone
- Full `flutter test` green before each milestone is marked complete; target ≥ 200 tests by M13
- Release APK builds and installs before M13 sign-off

## 3. Fixture strategy
A deterministic in-app "demo data" seeder (debug builds only) creates a known dataset — 2 firms, 6 parties across states, 10 items (goods+services, batches, conversions), ~40 txns across all types — reused by report unit tests (as pure-Dart fixtures) and manual exploratory testing.
