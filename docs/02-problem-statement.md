# Problem Statement

**Date:** 2026-07-06

## The problem

Indian small-business owners need one tool that handles daily billing, GST compliance, inventory, and money tracking. Existing options force a trade-off:

1. **P1 — Fragmented workflow.** Billing in one app, stock in a notebook, dues in memory, GSTR data assembled manually at filing time. Errors and hours lost every month.
2. **P2 — GST complexity.** Correct CGST/SGST vs IGST split, inclusive/exclusive pricing, cess, composition rules, and rate-wise GSTR summaries are easy to get wrong by hand and expensive to get wrong at filing.
3. **P3 — Paywalled essentials.** In market-leading apps, sync, multi-user, barcode, batch tracking, GSTR exports, and invoice themes sit behind subscription tiers.
4. **P4 — Connectivity reality.** Shop counters have unreliable internet; billing must never block on the network, yet data must reach the owner's second device and survive phone loss.
5. **P5 — Trust in numbers.** Receivables, stock on hand, and profit must always reconcile with the underlying transactions; a tool the owner cannot trust is abandoned.

## Who is affected

- Retailers/wholesalers billing 5–50 invoices a day, one owner + optionally 1–3 staff
- Service providers issuing GST invoices with SAC codes
- Owners' accountants who need clean GSTR-1/2/3B data monthly

## Success criteria

- S1: An invoice can be created, priced, taxed, and shared as a PDF in under 30 seconds, fully offline.
- S2: GST math is provably correct (golden unit tests to the paisa) for every slab × inter/intra × inclusive/exclusive × discount × cess combination.
- S3: All features are free: no tiering, no locked screens.
- S4: Data syncs automatically across devices when online; a second device sees an offline-created invoice after reconnect.
- S5: GSTR-1/2/3B exports load into the GST offline tool without manual column fixing.
- S6: Denormalized balances (party, stock, cash/bank) always equal the sum of underlying transactions (invariant-tested).
