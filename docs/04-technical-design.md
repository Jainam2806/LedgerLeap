# Technical Design Document — LedgerLeap

**Date:** 2026-07-06

## 1. Architecture overview

```
┌─────────────────────────────────────────────────────────┐
│ Flutter app (Android release; Chrome/Windows for dev)   │
│                                                         │
│  features/*  (screens, Riverpod providers, go_router)   │
│      │                                                  │
│  domain/engine/*  (pure Dart: GST, ledger, reports,     │
│      │             numbering — zero Flutter imports)    │
│      │                                                  │
│  data/repositories + data/txn_writer.dart               │
│      │  (single atomic WriteBatch choke point)          │
└──────┼──────────────────────────────────────────────────┘
       │ cloud_firestore SDK (offline persistence ON)
┌──────▼──────────────────────────────────────────────────┐
│ Firebase (Spark free tier)                              │
│  Auth (email/password) · Firestore (rules + indexes)    │
└─────────────────────────────────────────────────────────┘
```

**Key decisions**
- **Firestore as single source of truth, no local SQL.** Built-in offline queue + multi-device sync eliminates the highest-risk custom component (a hand-rolled sync engine). Reports aggregate client-side over the local cache (cache hits are not billed against quota).
- **Self-contained transaction documents.** Each txn embeds its line items and snapshots of party/item fields at time of entry — historically accurate reporting, no joins.
- **Denormalized running balances** (`party.currentBalance`, `item.stockQty`, `account.currentBalance`, monthly `stats/` rollups) maintained atomically in the same `WriteBatch` as every transaction by `TxnWriter`. Edits/deletes post reversal deltas through the same path.
- **Money as integer paise** end-to-end; `decimal` package only inside the GST engine at defined rounding points.

## 2. Firestore schema

```
/users/{uid}                          displayName, email, defaultFirmId, firmIds[]
/invites/{code}                       firmId, role, status, expiresAt
/firms/{firmId}                       profile, address.stateCode, settings{numbering, pdf, roundOff, upiId, ...}
  /members/{uid}                      role: owner|admin|salesman, status
  /parties/{id}                       type, gstin, gstType, stateCode, addresses, openingBalance,
                                      creditLimit, priceLevel, currentBalance*, loyaltyPoints
  /items/{id}                         type, code, hsn, units+conversionRate, prices, gstRateBp, cess,
                                      minStock, stockQty*, batchTrackingEnabled, imageBase64
    /batches/{id}                     batchNo, expiryDate, mrp, qty
  /accounts/{id}                      cash|bank, bank details, currentBalance*
  /txns/{id}                          type (13 kinds), number+fy, date, partyId+partySnapshot,
                                      lines[] (embedded), taxSummary[] (rate-wise), totals,
                                      settlement fields, allocations[], cheque fields, linkage
  /stockMoves/{id}                    txnId, itemId, qtyDelta, rate, date  (same WriteBatch as txn)
  /counters/{type_fy}                 next
  /recurring/{id}                     templateTxn, frequency, nextRunDate
  /stats/{yyyyMM}                     saleTotal, purchaseTotal, expenseTotal, ...
      (* = denormalized, TxnWriter-maintained)
```

**Indexes:** `txns(type,date)`, `txns(partyId,date)`, `txns(type,status,dueDate)`, `stockMoves(itemId,date)`, `txns(type,fy,number)`.

**Security rules:** membership check on every firm path; role gates — salesman may create sales/parties but not update settings, others' txns, or read-sensitive paths; owner manages members. Soft delete (`isDeleted`) everywhere so deletions sync.

**Offline numbering:** counter transaction when online; offline saves take a provisional number + `numberProvisional` flag; duplicate detection banner after sync; numbers always editable.

## 3. Engines (pure Dart)

### GST engine (`domain/engine/gst/`)
Order of operations per transaction:
1. `isInterState = placeOfSupply != firm.stateCode`
2. Per line: effective price (price level, unit conversion) → strip tax if inclusive → gross → item discount → taxable value → tax (intra: CGST=SGST=rate/2; inter: IGST=rate) + cess(% + per-unit)
3. Bill discount prorated across lines by taxable value (largest-remainder so proration sums exactly), taxes recomputed
4. Rate-wise `taxSummary` persisted on the doc (GSTR reads this, never recomputes)
5. Round-off to nearest rupee (optional), composition = no tax lines ("Bill of Supply")

GSTIN validation: structure regex + mod-36 checksum + state-code consistency.

### Ledger engine
FIFO payment allocation with manual override; partial payments update invoice `status/balance`; settlement discount; cheque bounce = reversal posting; party statement = opening balance + chronological effects with running balance.

### Report engine
Streams date-filtered `txns` from cache, aggregates in memory: day book, registers, P&L (COGS = weighted-average purchase rate from `stockMoves`), stock summary, cash flow, GSTR-1 (B2B/B2CL/B2CS/CDNR/HSN/DOCS in GST-offline-tool CSV layout), GSTR-2, GSTR-3B. Exports via `csv`/`excel` + share.

## 4. UI architecture

- **Riverpod 2** with codegen; `StreamProvider.family` per firm-scoped collection
- **go_router 14**: `StatefulShellRoute.indexedStack`, 5 tabs (Dashboard / Parties / +New / Items / Menu); auth + firm-select redirect guards
- **One parameterized `InvoiceFormScreen`** driven by a `TxnTypeConfig` per voucher type (which sections/fields show, stock/balance effects) — the main reuse lever
- Feature-first folders: `lib/features/<area>/`, shared widgets in `lib/core/widgets/`
- l10n via `gen_l10n` (`app_en.arb`), Material 3, original branding/theme

## 5. PDF / printing

`InvoiceRenderModel` (pre-formatted projection) → template registry:
- A4: `classic`, `modern`, `minimal`, `stub` (pw.Document via `pdf`)
- Thermal: 58/80 mm ESC/POS byte builders (`esc_pos_utils_plus` → `print_bluetooth_thermal`)
- Bundled Noto Sans TTFs (₹ glyph), amount-in-words (Indian numbering), UPI QR (`upi://pay?...`)
- Outputs: print dialog, save, share (WhatsApp via share sheet / `wa.me` link)

## 6. Toolchain

Flutter 3.24 / Dart 3.5 · JDK 17 (Temurin) · Android SDK 34, build-tools 34.0.0 · Gradle 8.3 / AGP 8.1 / Kotlin 1.8.22 · minSdk 23, targetSdk 34 · firebase-tools + FlutterFire CLI (Node).
Resolved key packages: firebase_core 3.15.2, firebase_auth 5.7.0, cloud_firestore 5.6.12, pdf 3.11.1, printing 5.13.2, mobile_scanner 5.2.3, share_plus 10.0.2, file_picker 8.1.2, excel 4.0.3, fl_chart 0.68.0, go_router 14.2.7, flutter_riverpod 2.5.1, freezed 2.5.7.

## 7. Risks & mitigations

| Risk | Mitigation |
|---|---|
| Dart 3.5 package ceiling | Pinned matrix, resolved & committed lockfile |
| Firestore quota vs reports | Cache-served aggregation, `stats/` rollups, shared listeners |
| No Functions/Storage on free tier | Client-side logic; base64 images ≤ 60 KB enforced |
| Offline number collisions | Provisional numbers + post-sync detection + editable numbers |
| Balance corruption on edits | All mutations through `TxnWriter`; invariant tests |
| Thermal/barcode need hardware | Abstract services, no-op desktop impls, unit-tested byte output |
