# Feature Research — GST Billing App Market (Vyapar feature parity)

**Date:** 2026-07-06
**Goal:** Catalogue the complete feature surface of the market-leading Indian GST billing app (Vyapar) — free and premium tiers — as the requirements baseline for LedgerLeap, an original app with feature parity.

## 1. Market context

Indian small businesses (kirana stores, wholesalers, distributors, service providers) need GST-compliant invoicing, inventory, receivables tracking, and GSTR filing exports. The dominant mobile-first product is Vyapar (`in.android.vyapar` on Google Play). Its free tier covers basic mobile billing; premium tiers gate sync, multi-user, advanced reports, and desktop.

## 2. Feature inventory (baseline = free tier, ★ = premium tier in the reference product; ALL features are included in LedgerLeap at no cost)

### 2.1 Billing & documents
- Sale invoices (GST tax invoice / bill of supply for composition dealers)
- Purchase bills
- Credit notes (sale returns), debit notes (purchase returns)
- Quotations / estimates, proforma invoices
- Sale orders, purchase orders (open → closed lifecycle)
- Delivery challans ★ (convertible to invoice, amounts optionally hidden)
- Recurring invoices ★
- Invoice numbering schemes with prefixes, per financial year
- Item-level and bill-level discounts (% or flat)
- GST slabs 0 / 0.25 / 3 / 5 / 12 / 18 / 28 %, cess (% and per-unit)
- CGST/SGST vs IGST split by place of supply; reverse charge flag
- HSN/SAC codes, tax-inclusive or exclusive pricing, round-off
- Payment terms and due dates
- POS-style quick billing screen ★

### 2.2 Parties (customers & suppliers)
- Party master with GSTIN (validated), billing/shipping address, state
- Opening balances, receivables/payables, credit limits ★
- Wholesale/retail price levels per party ★
- Party ledger / statement, aging analysis
- Loyalty points ★

### 2.3 Items & inventory
- Products and services, categories, images
- Stock tracking with opening stock, low-stock alerts
- Units with secondary unit + conversion factor
- Batch numbers, expiry/mfg dates ★
- Barcode generation and camera scanning ★
- Wholesale price, purchase price, MRP

### 2.4 Payments & banking
- Payment-in / payment-out, modes: cash, UPI, card, bank, cheque
- Partial payments, allocation against multiple invoices
- Cash and bank accounts, bank-to-bank transfers
- Cheque lifecycle tracking (open → deposited → bounced)
- UPI QR code on invoices

### 2.5 Accounting & reports
- Dashboard: sales trend, receivables/payables, low stock ★
- Day book, sales/purchase registers, party statements
- Profit & loss, bill-wise profit ★, cash flow, balance-sheet basics
- Stock summary and item-wise reports
- Expense tracking with categories
- GSTR-1, GSTR-2, GSTR-3B exports (CSV/Excel) ★
- Tally XML export ★
- E-way bill data export ★

### 2.6 Platform & collaboration
- Multi-firm support ★
- Multi-user with roles (owner/admin/salesman) via cloud sync ★
- Offline-first billing with automatic cloud sync ★
- Backup/restore (JSON export/import)
- PDF invoice themes (multiple templates, logo, signature, colors) ★
- Thermal printer (ESC/POS Bluetooth, 58/80 mm) ★
- WhatsApp sharing of invoices and payment reminders
- Local notification payment reminders

## 3. Explicit non-goals (v1)

- Government API integrations (e-invoice IRP, live e-way bill, GSTIN lookup) — exports are file-based; portals change and require registered API credentials
- Online store / catalogue hosting (needs public web hosting)
- Automated WhatsApp Business API messaging (paid API) — replaced with share-intent + `wa.me` links
- Payroll, manufacturing/BOM modules
