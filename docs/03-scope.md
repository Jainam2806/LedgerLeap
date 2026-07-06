# Project Scope — LedgerLeap v1

**Date:** 2026-07-06

## In scope

### Functional
- All 13 voucher types in one unified transaction model: sale, purchase, credit note, debit note, quotation, proforma, delivery challan, sale order, purchase order, payment-in, payment-out, expense, transfer/stock-adjustment
- Full GST engine (slabs, cess, CGST/SGST/IGST, inclusive/exclusive, composition, round-off)
- Parties, items (with units/conversions, batches, barcodes, images), categories
- Payments with allocation, partial payments, cheque lifecycle, cash/bank accounts
- Reports: day book, sales/purchase, party statement, P&L, bill-wise profit, stock summary, cash flow, expense report, balance-sheet basics
- GSTR-1 / GSTR-2 / GSTR-3B exports (CSV + Excel), Tally XML export, e-way bill data export
- PDF invoices: 4 original A4 templates + 58/80 mm thermal ESC/POS; logo, signature, UPI QR, amount-in-words
- Dashboard with charts; POS billing screen with camera barcode scan
- Recurring invoices, payment reminders (local notifications + WhatsApp share)
- Loyalty points, credit limits, price levels (retail/wholesale)
- Multi-firm; multi-user with owner/admin/salesman roles
- Cloud accounts (Firebase Auth email/password), Firestore storage with offline persistence and multi-device sync
- JSON backup/restore; English UI with l10n scaffolding

### Platforms
- **Release:** Android APK (minSdk 23, target 34)
- **Dev:** Chrome (Firebase-connected) and Windows desktop (UI iteration)

## Out of scope (v1)
- iOS build (Flutter code is compatible; no macOS build machine)
- Government API integrations (e-invoice IRP, live e-way bill/GSTIN APIs) — file exports instead
- Online store, WhatsApp Business API automation, payroll, manufacturing
- Server-side jobs (free tier has no Cloud Functions) — recurring/reminders run client-side

## Constraints
- Flutter 3.24 / Dart 3.5 toolchain (pinned dependency matrix)
- Firebase Spark free tier only: no card, quotas 50K reads / 20K writes per day, no Cloud Storage → images stored as compressed base64 (≤ 60 KB) inside Firestore documents
- All report aggregation client-side over the Firestore local cache
- Single developer machine: Windows 11, no physical Android device guaranteed during build (emulator/manual install at the end)

## Deliverables
1. Source repository with full test suite
2. Signed release APK (`flutter build apk --release --split-per-abi`)
3. SDLC docs (`docs/01…05`) + manual test checklist
4. Firebase project config (rules, indexes) deployable via `firebase deploy`
