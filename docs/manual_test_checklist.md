# Manual Test Checklist — LedgerLeap

Run this checklist before shipping a build to real users. Automated tests
(`flutter test`) cover engine correctness and a few key UI flows; this
checklist covers everything that needs a human — hardware, multi-device
timing, and end-to-end judgment calls automated tests can't make.

Mark each row ✅ pass / ❌ fail / ⏭️ skipped (note why) as you go.

## Setup
- [ ] Fresh install on a physical Android device (not just emulator)
- [ ] Sign up with a new email; confirm you land on onboarding (no firm yet)
- [ ] Create a firm (name, GSTIN, state); confirm it lands on Dashboard
- [ ] Sign out, sign back in; confirm the same firm loads automatically

## Auth & firm management
- [ ] Forgot-password email arrives and the reset link works
- [ ] Google sign-in works (after SHA-1 fingerprint is registered — see CLAUDE.md)
- [ ] Create a second firm; firm switcher shows both, switching updates the
      whole app (parties/items/dashboard all reflect the new firm)
- [ ] Generate an invite code as owner; redeem it on a second device/account
      as salesman; confirm the salesman **cannot** see Settings, Reports, or
      edit another user's transactions
- [ ] Revoke a member; confirm they lose access on next app open

## Parties & items
- [ ] Create a party with a valid GSTIN; state auto-fills correctly
- [ ] Create a party with an invalid GSTIN; save is blocked with a clear error
- [ ] Set an opening balance (both "you'll get" and "you'll give"); confirm
      it appears correctly on the Dashboard and Receivables/Payables screen
- [ ] Create a product with secondary unit + conversion rate; create a
      service item; confirm services never show a stock quantity
- [ ] Set a low-stock threshold; confirm the item appears in Dashboard's
      "Low stock" list once stock drops to/under it

## Billing — the core flow
- [ ] Create a sale invoice: pick a party, add 2+ items, apply an item
      discount and a bill discount, confirm totals match hand-calculation
- [ ] Switch place-of-supply to a different state; confirm CGST/SGST
      switches to IGST automatically
- [ ] Edit the saved invoice (change qty); confirm stock and party balance
      reflect only the **new** quantity, not double-counted
- [ ] Delete the invoice; confirm stock and party balance return exactly to
      their pre-invoice values
- [ ] Repeat create/edit/delete for: purchase, credit note, debit note
- [ ] Create a quotation, then use "Convert to Sale"; confirm the new
      invoice pre-fills correctly and the quotation shows "Converted"
- [ ] Repeat conversion for: sale order → sale, purchase order → purchase,
      delivery challan → sale

## Payments & banking
- [ ] Add a cash account and a bank account with an opening balance
- [ ] Record a payment-in against an open invoice; confirm FIFO
      auto-allocation suggests the oldest invoice first
- [ ] Manually override the allocation split across two invoices; confirm
      it's rejected if it exceeds either invoice's balance or the payment
      amount
- [ ] Record a cheque payment; confirm the bank balance does **not** change
      until you mark it "Deposited"; then bounce it and confirm the bank
      balance and party balance both reverse correctly
- [ ] Record an expense against an account; confirm the account balance drops
- [ ] Transfer between two accounts; confirm both balances update correctly

## POS / quick sale
- [ ] Open Quick Sale, tap several items into the cart, confirm the running
      total matches item prices + GST
- [x] Scan a barcode with the camera (real device, real barcode) and confirm
      the matching item is added to the cart
- [x] Scan a barcode with no matching item; confirm a clear "not found" message
- [ ] Charge the cart; confirm a fully-paid sale invoice is created and stock
      dropped correctly

## PDF / printing
- [x] Open a sale invoice → Share/print → Preview & print; confirm the PDF
      renders correctly (logo if set, party details, line items, tax
      summary, amount in words, terms) — verified via Android's print
      preview + "Save as PDF" virtual printer (real printer not available)
- [ ] Switch template (Classic ↔ Modern) in Firm Settings; regenerate the
      PDF and confirm the layout changes
- [ ] Share the PDF via WhatsApp (or any share target) and confirm it opens
      correctly on the receiving end
- [ ] **Hardware-dependent:** pair a real Bluetooth thermal printer (58mm or
      80mm), print a receipt, confirm formatting fits the paper width and
      the ₹ amounts/qty/totals are legible
- [ ] Set a UPI ID in Firm Settings; confirm the QR code appears on the PDF
      and scans correctly with a UPI app

## Reports & GST
- [ ] Day book for a date range matches the sum of that range's transactions
- [ ] P&L numbers match a hand-calculation for a small seeded dataset
- [ ] Party statement running balance matches the party's current balance
      on the Parties screen
- [ ] GSTR-1 B2B/B2CL/B2CS/CDNR sections classify sample invoices correctly
      (registered vs. unregistered, inter vs. intra-state, over/under the
      B2CL threshold)
- [ ] Export a GSTR-1 CSV and open it in a spreadsheet — columns line up,
      no corrupted characters
- [ ] GSTR-3B outward/ITC totals match the sum of the underlying invoices

## Recurring, reminders, loyalty
- [ ] Schedule a recurring invoice with tomorrow's date; force the date
      forward (or wait) and reopen the app; confirm a new invoice is issued
      automatically and the schedule advances
- [ ] Send a WhatsApp reminder from an unpaid invoice; confirm the message
      pre-fills with the correct party name, amount, and invoice number
- [ ] Set a loyalty rate in Firm Settings; create a sale, confirm points
      earned are shown; on a new sale, redeem points and confirm the
      discount amount is correct and capped at the available balance

## Backup & restore
- [ ] Export a backup; confirm the shared JSON file contains parties,
      items, accounts, and transactions
- [ ] Restore that backup into the same firm; confirm no duplicate
      documents are created (same IDs overwrite, not duplicate)

## Offline & multi-device sync
- [ ] Turn on airplane mode; create a sale invoice; confirm it saves locally
      without error (provisional number banner may appear)
- [ ] Turn airplane mode off; confirm the invoice syncs and appears on a
      second signed-in device within a few seconds
- [ ] With two devices online simultaneously, create invoices on both at
      the same time; confirm no data is lost and numbers don't silently
      collide (or the duplicate-number banner appears if they do)

## Release build
- [ ] Install `app-arm64-v8a-release.apk` (or the correct ABI for the test
      device) — confirm it installs and runs identically to the debug build
- [ ] Confirm the app is signed with the release key, not debug
      (`keytool -printcert -jarfile <apk>` shows `CN=LedgerLeap`)
