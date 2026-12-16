# Module 1: Commercial Operations & Domain Mastery
## Domain Language for Commercial Operations at NovaTech Electronics Inc.

> **Navigation:** [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | **Module 1: Domain & Lifecycles** | [Next: Module 2 — Excel Mastery →](./02_Excel_Mastery.md)

---

## Learning Objectives

By the end of **Module 1**, you will be able to:

1. Draw and explain the NovaTech channel in under two minutes: NovaTech sells in to four distributors; distributors sell out to end buyers.
2. State, without hesitation, the difference between **Sell-In** and **Sell-Out** in goods, money, price basis, and system of record.
3. Explain why NovaTech needs distributor POS reports even though SAP already contains every Sell-In invoice NovaTech issued.
4. Walk the end-to-end **POS Program Lifecycle** and **CIP Lifecycle** in order, naming inputs, outputs, owners, and failure modes.
5. Execute the **6-Step Data Conditioning Checklist** on dirty partner files (`INV-2026-8801`..`8811`) without altering business meaning.
6. Compute all five incentive mechanics—including **Retroactive (`$7,200`) vs. Incremental (`$4,200`)** tiered rebates—with zero arithmetic drift.
7. Calculate **Chargebacks (`CB-2026-014` `$5,000` Credit Memo)**, reject unapproved overclaims (`$2,000`), and execute **Post-Payout Clawbacks** including the **Tier-Drop Clawback Trap (`$1,300` vs. naive `$400`)**.
8. Explain how **Master Data Management (MDM)**, **3-Way Match (`$6,250` variance)**, **Credit/Debit Memos**, **O2C/P2P**, and **AP/AR** work together in Commercial Operations.

Prerequisite mindset: you are entering Commercial Operations for the first time. Assume nothing about how a distributor file arrives. Partner files are Excel extracts, CSV exports, portal downloads, and re-sent batches — in that order of tidiness. Your job is to make them machine-trustworthy without ever changing their business meaning.

---

## Section 1: The Big Picture Visualized

### 1.1 The channel in one diagram

Read the diagram left to right for goods, right to left for money, and back to NovaTech along the dashed lines for POS data.

```
                        NOVATECH ELECTRONICS INC.  (Manufacturer)
                        SAP ERP (Sell-In) + Salesforce CRM (contracts)
                        +----------------------------------------------+
                        |  Sells at WHOLESALE PRICE to distributors    |
                        |  Negotiates CONTRACTED PRICE with big buyers |
                        +-----------------------+----------------------+
                                                |
             SELL-IN: goods  ===================v=======================
                                      invoice in SAP, e.g.
                        SKU-NT-202 UltraView 27" 4K at $350.00 wholesale
                        SKU-NT-101 NovaBook Pro 14 at $950.00 wholesale
                                                |
        +-------------------+-------------------+-------------------+-------------------+
        |                   |                   |                   |                   |
        v                   v                   v                   v
  +-----------+       +-----------+       +-----------+       +-----------+
  | Apex      |       | Metro     |       | Vertex    |       | Horizon   |
  | CUST-101  |       | CUST-102  |       | CUST-103  |       | CUST-104  |
  | Tier-1    |       | Tier-2    |       | Tier-1    |       | Tier-2 B2B|
  | North     |       | South     |       | E-Com/West|       | East      |
  +-----+-----+       +-----+-----+       +-----+-----+       +-----+-----+
        |                   |                   |                   |
        |  SELL-OUT: goods + POS data           |                   |
        |  at CONTRACTED / MARKET price         |                   |
        v                   v                   v                   v
  +-----------+       +-----------+       +-----------+       +-----------+
  | NIT       |       | Apex Mart |       | EduCore   |       | (other    |
  | END-901   |       | END-902   |       | END-903   |       |  buyers)  |
  |Uni., CON- |       |Chain, CON-|       | Schools,  |       |           |
  |NIT-2026   |       |AM-2026    |       |CON-EDU-26 |       |           |
  +-----------+       +-----------+       +-----------+       +-----------+

  MONEY (opposite to goods, first leg):
  End buyer --pays contracted/market price--> Distributor
  Distributor --pays wholesale price--> NovaTech   (SAP receivable)

  DATA (POS Program territory, dashed return path):
  Distributor --POS report: what was sold, to whom, when, at what
  reported price--> NovaTech Commercial Ops --validates & conditions-->
  feeds CIP accruals, chargeback verification, demand planning

  MONEY BACK (CIP territory, after validation -- never at file receipt):
  NovaTech --rebate under CIP-2026-Q1 / approved chargeback credit--> Distributor
```

### 1.2 Territory markers: POS Program vs CIP

These two NovaTech programs sit on the same channel but do different jobs. Confusing them is the fastest way to fail a Commercial Ops interview.

| Dimension | POS Program | CIP (Channel Incentive Program `CIP-2026-Q1`) |
|---|---|---|
| Core question | "What did the distributor actually sell onward, to whom, when, and at what reported price?" | "How much rebate has the distributor earned on eligible net sales?" |
| Direction | Data flows distributor -> NovaTech | Money flows NovaTech -> distributor, after proof |
| Price basis tracked | Reported sell-out price; compared with contract price | Eligible net sales value drives Bronze/Silver/Gold tiers |
| Key partners here | All four: `CUST-101`..`CUST-104` | Tiered by net sales (2% / 4% / 6% — detailed in Section 5.2) |
| Output | Clean, conditioned, validated POS dataset | Accrual, payout, later clawback if returns arrive |
| Failure if skipped | NovaTech flies blind on true demand and contract pricing | Money paid on unverified or mis-tiered sales |

Boundary rule to memorize: **POS proves the sale; CIP pays on the proven sale.** A distributor file arriving in Commercial Ops is not yet money. It is an unproven claim about a sell-out transaction, and the rest of this module is about turning that claim into evidence.

### 1.3 Sell-In vs Sell-Out, line by line

| Aspect | Sell-In (NovaTech -> distributor) | Sell-Out (distributor -> end buyer) |
|---|---|---|
| Seller | NovaTech Electronics Inc. | Apex / Metro / Vertex / Horizon |
| Buyer | `CUST-101` `CUST-102` `CUST-103` `CUST-104` | `END-901` NIT University, `END-902` Apex Mart, `END-903` EduCore |
| Price basis | **Wholesale Price** from `product_master` | **Contracted Price** if a contract applies, else market/list basis |
| Example | `SKU-NT-202` at $350.00 wholesale | `SKU-NT-202` to NIT at $300.00 under `CON-NIT-2026` |
| System of record | SAP invoice (`sap_invoices`) | Distributor POS submission (`partner_pos_submissions`) |
| NovaTech visibility | Perfect: NovaTech issued the invoice | None until the distributor reports it |

Contract prices you must know cold (from `product_master`):

- `SKU-NT-101` NovaBook Pro 14 Laptop: wholesale `$950.00`, NIT contract `$850.00`
- `SKU-NT-202` UltraView 27" 4K Monitor: wholesale `$350.00`, NIT contract `$300.00`
- `SKU-NT-305` ErgoDock USB-C Hub: wholesale `$90.00`, Apex Mart contract `$75.00`
- `SKU-NT-409` MechKey Pro Keyboard: wholesale `$110.00`, Apex Mart contract `$95.00`
- `SKU-NT-512` SecureCam 4K Webcam: wholesale `$75.00`, EduCore contract `$65.00`

Notice the deliberate gap: for `SKU-NT-202`, the distributor buys at `$350.00` wholesale but resells to NIT University at the negotiated `$300.00` contract price. That `$50.00`-per-unit gap is not a loss to absorb silently — it is the seed of the **chargeback** mechanism you will work in **Section 6**: NovaTech reimburses the approved gap by credit memo, *provided POS proves the sale happened at the approved contract price*.

### 1.4 Why POS reports, if SAP already has every Sell-In invoice?

Interviewers love this question because the naive answer — "duplicate data" — is exactly wrong. SAP Sell-In tells NovaTech what it *shipped to the channel*. POS tells NovaTech what the channel *sold to the market*. Those are different truths, and the gap between them is where money leaks.

1. **Inventory is not demand.** A pallet sitting in Metro Wholesale's South warehouse is Sell-In revenue today but zero end-customer demand. POS reveals true sell-through by SKU, buyer, region, and week — the only honest input for production and replenishment planning.
2. **Contract price verification.** NovaTech negotiated `CON-NIT-2026`, `CON-AM-2026`, and `CON-EDU-2026` directly with end buyers. Without POS, NovaTech cannot know whether Apex actually sold `SKU-NT-202` to NIT University (`END-901`) at the approved `$300.00` — or at some other price, to some other buyer. Chargebacks (`CB-2026-014` in Section 6) live or die on this evidence. Vertex (`CUST-103`) claiming a `$280.00` contract price instead of the approved `$300.00` is precisely a POS-verification fight.
3. **Preventing channel stuffing.** At quarter-end, a manufacturer tempted to hit a revenue target can push ("stuff") excess stock into distributor warehouses. SAP revenue spikes; warehouses fill; sell-out does not move. Comparing Sell-In against POS Sell-Out exposes stuffing immediately: shipments up, POS flat, distributor inventory ballooning.
4. **Returns and mix visibility.** Sell-In nets nothing downstream. POS is where you see the return (`INV-2026-8804`, Metro, `-4` units) and the real product mix — information that later drives net-sales and clawback maths in the CIP.

One-sentence answer for any interviewer: *"SAP proves NovaTech sold to the channel; POS proves the channel sold to the market — and payouts, contract honouring, and production planning all depend on the second proof, not the first."*

---

## Section 2: Point of Sales (POS) Program Lifecycle (End-to-End)

### 2.1 The lifecycle flowchart

```
  +---------------------------------------------------------------+
  | 1. PROGRAM SETUP                                              |
  |    Define SKUs, contracts, prices, SLA, file spec, tier rules |
  +------------------------------v--------------------------------+
  | 2. PARTNER ONBOARDING & SLA COLLECTION                        |
  |    Portal/endpoint access, test file, calendar, cutoff, contacts |
  +------------------------------v--------------------------------+
  | 3. AUTOMATED & MANUAL VALIDATION (first pass)                 |
  |    Schema, row counts, master lookups, price/qty sanity        |
  +------------------------------v--------------------------------+
  | 4. DATA CONDITIONING                                          |
  |    6-step cleanup (Section 3) -> clean standardized rows       |
  +------------------------------v--------------------------------+
  | 5. EXCEPTION HANDLING & PARTNER FOLLOW-UP                     |
  |    Quarantine, evidence requests, correction files, escalation |
  +------------------------------v--------------------------------+
  | 6. PROGRAM CLOSEOUT & ACCRUAL TRUE-UP                         |
  |    Lock dataset, accrue/pay CIP & chargebacks, variance log    |
  +---------------------------------------------------------------+
        ^                                            |
        +---- failed conditioning / validation ------+
              (return to partner; never silently fix
               a business-meaning error in-house)
```

Two structural lessons are hidden in that loop-back arrow:

- Validation appears *before* conditioning because the first automated pass tells you what is broken; conditioning then repairs format only; the dataset is then **re-validated** before any exception reaches a human.
- Conditioning never invents business meaning. If a SKU does not exist or a price is disputed, that row leaves the fast lane and enters exception handling with the partner — it is not quietly repaired by Commercial Ops.

### 2.2 Stage-by-stage deep explanation

**Stage 1 — Program Setup.** Commercial Ops, with Sales and Finance, defines the program on paper before any file moves: eligible SKUs from `product_master`, contracted prices per end buyer, the CIP tier table for `CIP-2026-Q1`, submission channels, file layout, and the SLA calendar. Output: a signed program letter per partner. Failure mode: vague specs — every ambiguity here becomes a dispute with Vertex or Metro later.

**Stage 2 — Partner Onboarding & SLA Collection.** Each distributor is onboarded individually: system access, a test POS file, a named contact, and a hard submission deadline. NovaTech's canonical rule in `customer_master` is `sla_due_day = 5` for **all four** partners — Apex (`CUST-101`, North), Metro (`CUST-102`, South), Vertex (`CUST-103`, West), and Horizon (`CUST-104`, East). Output: a partner who can submit a parseable file on time, every cycle. Failure mode: assuming a Tier-1 partner needs no testing. Apex, cleanly on time in `INV-2026-8801`, still submits through the same controls as everyone else — trust is earned per file, not per brand.

**Stage 3 — Automated & Manual Validation (first pass).** On receipt, systems check schema (are the expected columns present?), row counts, file totals, master-data lookups (does this SKU or partner exist?), and basic sanity (quantities numeric? prices positive? dates inside the program window?). Humans sample-review anything the automation flags. Output: a defect list, not yet a clean dataset. Failure mode: treating "file received" as "file accepted." Receipt is a timestamp; acceptance is a verdict.

**Stage 4 — Data Conditioning.** The core craft of POS Ops, detailed in Section 3: normalize every received row into the standard NovaTech shape without altering what the partner reported. Output: clean standardized rows plus a quarantine queue. Failure mode: conditioning that silently rewrites business meaning — e.g. overwriting a reported price with the contract price. Conditioning fixes *format*; validation and exception handling judge *meaning*.

**Stage 5 — Exception Handling & Partner Follow-up.** Quarantined rows (unmapped SKU `SKU-NT-999` on `INV-2026-8803`, duplicate batch on `INV-2026-8809`, late submission flagged on `INV-2026-8804`) go back to the partner with a specific, evidence-based query: correct and resubmit, or confirm in writing and accept exclusion from this cycle's payout base. NovaTech chases; the partner owns correction. Output: resolved rows or documented exclusions. Failure mode: Commercial Ops guessing a correction and paying on the guess — that is how a $2,000.00 overclaim becomes a paid $2,000.00 loss.

**Stage 6 — Program Closeout & Accrual True-Up.** When the cycle locks, Commercial Ops freezes the validated POS dataset, trues up the accrual (Finance accrued an estimate during the quarter; closeout replaces estimate with evidence), pays or credits approved amounts, and logs every variance for audit. Late-arriving returns after payout are not embarrassment — they are the clawback cases of **Section 6.3**, handled by rule, not by argument.

### 2.3 Partner SLA timelines — the 5th-of-month rule in practice

Canonical NovaTech SLA (`customer_master.sla_due_day`): **day 5** for every partner. `tx_date` (when the sell-out happened) and `submitted_date` (when the file arrived) are separate fields forever — lateness is judged on submission, never on transaction date.

```
Selling month M              Month M+1
Apr 1 ................ Apr 30 | May 1-5 ......... May 5 | May 6+ .....
|<-- transactions happen --->| |<-- submission --->| |<- late zone ->|
                              |   window (all       |   grace only if
                              |   partners due)     |   pre-approved
                              |                     |
                         CUTOFF: file must be   Escalation ladder:
                         RECEIVED & parseable   T+1 late notice to partner
                         by 5th; lock time      T+2 ops-lead escalation
                         in program letter      Repeat lateness: payout
                                                flagged UNVERIFIED, CAP filed
```

Operating cadence around the cutoff (confirm the exact business-day calendar and lock time in each cycle's program letter — never assume a weekend roll):

- **5th business-day cutoff:** the submission deadline is anchored on day 5; if that cycle's published calendar defines the cutoff as the 5th *business* day, the lock timestamp in the program letter governs. When in doubt, the written calendar beats habit.
- **Grace window:** a short, pre-agreed grace (e.g. for a documented portal outage) may be granted by Commercial Ops *in writing before expiry*. Grace is an exception with a name and a timestamp attached — not a silent habit of "their file usually lands on the 8th."
- **Escalation:** reminder before the deadline, late notice at T+1, ops-lead escalation at T+2, and chronic lateness (Metro `CUST-102` is the canonical case — messy formatting *and* submissions landing around the 8th) escalates to a corrective-action discussion with the partner's operations lead.
- **Consequence, correctly stated:** late POS does not automatically forfeit earned money unless program rules say so; it delays verification, so the related accrual stays flagged unverified and any payout waits for evidence. Precision here protects NovaTech in a dispute.

---

## Section 3: Data Conditioning Deep Dive (The Core of POS Ops)

### 3.1 What Data Conditioning actually is

**Data Conditioning is the disciplined transformation of a partner's file — exactly as received — into NovaTech's standard shape, without changing any business meaning.**

Every received field stays traceable: raw value preserved in the audit layer, clean value loaded to the standardized dataset, transformation logged. If Finance asks in six months "why is this row $350.00?", you must be able to replay the journey from `"350"` (text, in quotes, from Metro's file) to `350.00 USD` (numeric) — and prove nothing else changed on the way.

Dirty files break analytics and payouts through three mechanisms:

1. **Silent exclusion.** A lookup that fails on trailing spaces does not error loudly in a pivot — the row simply vanishes from every total. Net sales are understated; the distributor is underpaid; nobody knows. 2. **Silent inflation.** A quantity read as boxes instead of units, or a duplicated batch loaded twice, inflates net sales with no visible anomaly — and the CIP pays a rebate on sales that never happened. 3. **Silent mispricing.** Text prices (`"350"`), foreign-currency amounts, and sign/type double-negatives corrupt every downstream SUM, tier test, and chargeback claim that touches them.

Conditioning exists to kill all three silences before validation, accrual, and payout ever see the data.

### 3.2 The 6-Step Conditioning Checklist

Apply in order, to every row, every partner, every cycle. No step is optional because a partner "usually sends clean files."

**Step 1 — Whitespace & Casing Normalization.** Trim leading/trailing spaces, collapse repeated internal spaces, standardize case. `"  metro   wholesale "` becomes `Metro Wholesale` for matching; `"sku-nt-202"` becomes `SKU-NT-202`. Why: downstream joins and lookups are exact-match machines. One trailing space is a failed lookup wearing a disguise (see Trap 1).

**Step 2 — Date ISO Normalization.** Parse every partner date format into ISO `YYYY-MM-DD`. `"14/04/2026"` parses under the partner's declared `DD/MM/YYYY` format as `2026-04-14`; `"Apr 04, 26"` parses as `2026-04-04` (two-digit year under the program's century rule). Keep `tx_date` and `submitted_date` as separate fields. Ambiguous formats (`04/05/2026`) are resolved from the partner's declared file spec — never from the analyst's guess — and ambiguous-and-undeclared formats go to exception handling.

**Step 3 — Currency/FX Normalization & Number-as-Text Repair.** Strip currency symbols and thousands separators, convert number-as-text (`"350"`, `"$900"`) to true numerics, and convert foreign-currency amounts to USD at the approved FX rate for the cycle (worked in Section 3.4). The raw currency and raw amount are always retained in audit columns; the clean row carries `reported_unit_price_usd`. Conditioning converts currency — it never reprices a row to the contract price; that judgement belongs to validation and chargeback review.

**Step 4 — Unit-of-Measure / Pack-Size Unpacking.** Extract the numeric quantity from text (`"QTY: 5 pcs"` -> `5`), and unpack pack quantities using the authoritative pack size for that SKU: `"1 Box (10)"` -> 1 box x 10 units = `10` units. The pack multiplier must come from master data or the partner's declared spec — every SKU's box contents are confirmed, never assumed to be 10 by default. Record both the reported UoM string and the unpacked unit quantity.

**Step 5 — SKU & Customer Master Mapping.** Map every free-text partner name and every SKU string to canonical master keys: `"  metro   wholesale "` -> `CUST-102` Metro Wholesale; `"sku-nt-202"` -> `SKU-NT-202` (active_flag `Y`). A SKU with no master row — `SKU-NT-999` on `INV-2026-8803` — is **quarantined, never fuzzy-matched into a payout**. Mapping resolves identity; it does not invent products.

**Step 6 — Batch Deduplication.** Detect resubmitted batches and duplicate rows before loading. The dedupe key is composite: partner + invoice + SKU + tx_date + qty + price + tx_type, checked against `batch_id` and `submitted_at`. Canonical case: `INV-2026-8809` (Horizon `CUST-104`, `SKU-NT-305`, qty 20, $90.00) submitted in `BATCH-2026-04A` at 10:00 and again in `BATCH-2026-04B` at 16:30 — load once, reject the duplicate, keep both timestamps in audit. A full-batch resubmission must be investigated as a batch event, not row-by-row.

Reconciliation after all six steps (non-negotiable QA): `rows received = rows loaded clean + rows quarantined + duplicates rejected`. Quantity sums must reconcile before and after UoM unpacking, every transformation must be field-level logged, and the unmatched-SKU count for payout-loaded rows must be exactly zero.

### 3.3 Full Before-and-After Table — the six canonical messy rows

Batch context for all six rows: the messy POS batch spanning `BATCH-2026-04A` and `BATCH-2026-04B`. Clean output columns follow the standardized shape: partner_id, sku_id, tx_date (ISO), qty_units, tx_type, reported_unit_price_usd, status. Prices are preserved as reported (currency- normalized only) — repricing is a later validation/chargeback decision.

| Invoice | Exact Raw Input | Issues Detected | Conditioning Transformation Applied | Clean Standardized Output Row |
|---|---|---|---|---|
| `INV-2026-8801` | `Apex Distributors` \| `SKU-NT-101` \| `2026-04-03` \| `10` \| `$950.00` | None. Clean, on-time baseline row. | Steps 1-6 pass with no change: trim/case already standard; date already ISO; price already USD numeric; qty already units; `CUST-101`/`SKU-NT-101` both map; no duplicate found. | `CUST-101` Apex Distributors \| `SKU-NT-101` \| `2026-04-03` \| qty `10` \| `SALE` \| `$950.00` USD \| **LOADED** |
| `INV-2026-8802` | `"  metro   wholesale "` \| `"sku-nt-202"` \| `"14/04/2026"` \| `"QTY: 5 pcs"` \| `"350"` | Whitespace + internal-space noise; lowercase SKU; text date; quantity embedded in text with UoM; price stored as text without currency. Four of the six steps trip on one row. | Step 1: trim + collapse spaces, uppercase SKU. Step 2: parse `DD/MM/YYYY` -> `2026-04-14`. Step 4: extract `5 pcs` -> qty `5` units. Step 3: `"350"` -> numeric `350.00` USD. Step 5: map to `CUST-102` / `SKU-NT-202`. Step 6: no duplicate. | `CUST-102` Metro Wholesale \| `SKU-NT-202` \| `2026-04-14` \| qty `5` \| `SALE` \| `$350.00` USD \| **LOADED** |
| `INV-2026-8803` | `Vertex Retail Group` \| `SKU-NT-999` \| `"Apr 04, 26"` \| `"1 Box (10)"` \| `"$900"` | **Unmapped SKU** (`SKU-NT-999` has no `product_master` row); text-style date; pack-UoM quantity; price matches no known wholesale/list/contract value for a mapped SKU. | Step 2: `"Apr 04, 26"` -> `2026-04-04`. Step 4: candidate unpack 1 box x 10 = `10` units (physical count only). Step 3: `"$900"` -> `900.00` USD. Step 5: **FAILS** — no master match; row quarantined. No fuzzy mapping, no repricing, no payout. | `CUST-103` Vertex Retail Group \| `SKU-NT-999` (UNMAPPED) \| `2026-04-04` \| qty `10` unpacked-candidate \| `SALE` \| `$900.00` USD \| **QUARANTINED — DO NOT PAY** |
| `INV-2026-8804` | `Metro Wholesale` \| `SKU-NT-409` \| `2026-04-08` \| `-4` \| `$110.00` | Negative quantity with no explicit type flag (return semantics hidden in the sign); flagged in the canonical batch as a **return with late submission** (Metro's chronic ~8th-of-month pattern). `tx_date` alone cannot prove lateness. | Step 1/2/3/5: values already standard; map `CUST-102` / `SKU-NT-409`; $110.00 matches wholesale for `SKU-NT-409`, preserved as reported. Step 4/type rule: single source of truth — store `tx_type = RETURN`, `reported_qty = 4` (absolute), derived `net_qty = -4`. Never store both a negative qty *and* a RETURN type (double-negative trap). `submitted_date` carried separately from file header for SLA judgement. | `CUST-102` Metro Wholesale \| `SKU-NT-409` \| `2026-04-08` \| qty `4` \| `RETURN` (net `-4`) \| `$110.00` USD \| **LOADED as RETURN; SLA flag follows submitted_date** |
| `INV-2026-8809` | `Horizon Tech Solutions` \| `SKU-NT-305` \| `2026-04-05` \| `20` \| `$90.00` — submitted **twice**: `BATCH-2026-04A` 10:00 and `BATCH-2026-04B` 16:30 | **Duplicate batch submission.** Same partner/invoice/SKU/date/qty/price arriving in two batches on the same day. Loading both doubles the sale: 40 units / $1,800 instead of 20 units / $900 at wholesale value. | Steps 1-5: normalize and map once -> `CUST-104` / `SKU-NT-305`, `2026-04-05`, qty `20`, `$90.00` (wholesale for `SKU-NT-305`). Step 6: composite-key match on second arrival -> reject `BATCH-2026-04B` copy as duplicate, retain first (10:00) as loaded row, keep both batch IDs + timestamps in audit, raise batch-resubmission query to Horizon. | `CUST-104` Horizon Tech Solutions \| `SKU-NT-305` \| `2026-04-05` \| qty `20` \| `SALE` \| `$90.00` USD \| **LOADED ONCE; duplicate rejected (audit: 2 received, 1 loaded)** |
| `INV-2026-8811` | `Apex Distributors` \| `SKU-NT-512` \| `2026-04-04` \| `50` \| `€68.75` (EUR variant) or `₹6,225` (INR variant) | Foreign-currency reporting. A USD SUM over raw `68.75` or `6225` corrupts every downstream total; symbols remain embedded in the amount. | Step 3 (FX normalization, Section 3.4): convert at the cycle's approved rate -> `$75.00` USD per unit; raw currency + raw amount preserved in audit columns. Steps 1/2/4/5/6: standardize and map `CUST-101` / `SKU-NT-512`, `2026-04-04`, qty `50`, no duplicate. | `CUST-101` Apex Distributors \| `SKU-NT-512` \| `2026-04-04` \| qty `50` \| `SALE` \| `$75.00` USD \| **LOADED** (extended reported value 50 x $75.00 = $3,750.00) |

Row-reading discipline: `INV-2026-8801` is your control row — conditioning that would "improve" a clean row has already failed. `INV-2026-8802` shows format dirt on a legitimate sale. `INV-2026-8803` shows why conditioning must know when to stop: a quarantined row is a *successful* conditioning outcome when the alternative is paying on an invented SKU. `INV-2026-8804` teaches type/sign discipline, `INV-2026-8809` batch discipline, and `INV-2026-8811` currency discipline.

### 3.4 Multi-currency FX normalization — worked example `INV-2026-8811`

Apex Distributors (`CUST-101`) reports 50 units of `SKU-NT-512` on `2026-04-04` in foreign currency: `€68.75` per unit (EUR variant) or `₹6,225` per unit (INR variant). NovaTech standardizes every POS line to USD so CIP accruals, chargebacks, and dashboards sum one currency only.

```
EUR variant:   EUR 68.75  x  1.090909 USD/EUR   =  $75.00 USD per unit
INR variant:   INR 6,225  /  83.00 INR/USD      =  $75.00 USD per unit

Clean row:     INV-2026-8811 | CUST-101 | SKU-NT-512 | 2026-04-04
               | qty 50 | SALE | reported_unit_price_usd = 75.00
Extended:      50 x $75.00 = $3,750.00
Audit columns: reported_amount_raw = 68.75 EUR (or 6,225 INR),
               fx_rate_used, fx_source, conversion_timestamp
```

Three rules make FX conditioning interview-proof:

1. **Rate provenance.** The rates above are the worked-example rates that land exactly on $75.00 (the wholesale price of `SKU-NT-512`). In live cycles you apply NovaTech Finance's approved rate for that cycle per policy — you never pick a rate off a website, and you always log `fx_rate_used` + source on the row. 2. **Convert the unit price, preserve the raw.** The clean dataset carries USD; the audit layer carries both raw amount and currency. Re-running conditioning with a corrected rate must reproduce the row, not overwrite history silently. 3. **Sanity-check after conversion.** $75.00 exactly equals the `SKU-NT-512` wholesale price — a comforting cross-check that the FX step landed on a real NovaTech price point. A converted price matching *no* known price point is not auto-corrected; it is flagged for validation, exactly like the $900.00 on unmapped `INV-2026-8803`.

### 3.5 The 3 Common Interviewer Traps on POS Data Conditioning

**Trap 1 — "The VLOOKUP worked in my sample." (Silent lookup failure on trailing spaces and case.)**

Your formula returns values for the rows you happened to inspect, so you declare the file clean. Meanwhile `"sku-nt-202"` and `"Metro Wholesale "` fail exact-match lookups down the sheet: `#N/A` rows get filtered, ignored, or — worst of all — excluded from a pivot without anyone noticing. The partner is under-credited, net sales are understated, and tier tests later run on a denominator nobody can defend. Correct habit: TRIM + UPPER (or better, master mapping through a controlled key), then **count and list every unmatched row**. Zero unexplained `#N/A` is the acceptance bar; "the sample looked fine" is not a control.

**Trap 2 — "Quantity is quantity." (Box-vs-unit UoM inflation and collapse.)**

A file reports `"1 Box (10)"`. Read naively as qty 1, you understate the sale by 90%. Read a *different* partner's "10" — meaning 10 boxes of 10 — as 10 units and you understate by 100 units. Reverse the error (multiply a file that already reported units) and you invent stock that never moved. Every variant lands in net sales, tier achievement, and payout. Correct habit: unpack only with an authoritative pack size per SKU, always display reported-UoM string beside unpacked units, and on `INV-2026-8803` remember the deeper lesson — when the SKU itself (`SKU-NT-999`) is unmapped, you cannot even confirm the pack size, so the row is quarantined, not unpacked into a payout.

**Trap 3 — "I'll dedupe on invoice id." (Duplicate batches hiding behind new timestamps.)**

`INV-2026-8809` arrives in `BATCH-2026-04A` at 10:00 and again in `BATCH-2026-04B` at 16:30. Dedupe on invoice-plus-date at load-host level may catch it; dedupe that trusts "new batch = new sales" pays Horizon twice: 20 units become 40, $900.00 of wholesale value becomes $1,800.00, and every downstream accrual inherits the fiction. The mirror-image error is dedupe on invoice id *alone*, which can kill a legitimate second line (different SKU or date under one invoice). Correct habit: composite dedupe key (partner + invoice + SKU + date + qty + price + type), batch_id and submitted_at retained in audit, and any duplicate batch treated as a partner process incident to investigate — was the whole batch rerun?

---

### 3.6 Conditioning QA Gates — Prove the File Before You Trust It

Conditioning is not finished when the columns look tidy.
It is finished when the following gates pass, in order:

| Gate | Test | Canonical example | Pass condition |
|---|---|---|---|
| G1 Row reconciliation | Count every received row | All six messy rows | Received = loaded + quarantined + duplicates rejected |
| G2 Master-match census | List every unmatched SKU/partner | `SKU-NT-999` on `INV-2026-8803` | Zero unexplained unmatched rows in loaded data |
| G3 Quantity reconciliation | Sum qty before/after UoM unpacking | `INV-2026-8802`: 5 pcs -> 5 units | Difference fully explained by pack multipliers |
| G4 Currency census | List every non-USD raw amount | `INV-2026-8811`: EUR/INR -> $75.00 | Every FX row carries rate, source, raw amount |
| G5 Sign/type consistency | Check qty sign vs `tx_type` | `INV-2026-8804`: RETURN, net -4 | No row is both negative-qty and RETURN-typed |
| G6 Duplicate census | Composite-key scan per partner/batch | `INV-2026-8809`: A 10:00 vs B 16:30 | Duplicates rejected once, investigated as batch event |
| G7 Price-point sanity | Compare converted prices to master prices | `SKU-NT-512` $75.00 = wholesale | Mismatches flagged for validation, never auto-repriced |
| G8 Date-window check | ISO dates inside program window? | `2026-04-14` on `INV-2026-8802` | Out-of-window dates quarantined with reason |

A file that fails a gate is not "mostly clean."
It is a file with a named defect, an owner, and a next action.

### 3.7 Running the Checklist: Analyst Workflow

In Excel, Python/pandas, or SQL, the order of operations is identical:

1. Land the raw file untouched in a raw/audit area. Never edit the only copy.
2. Profile it: row count, column names, distinct SKUs, distinct partners,
   min/max dates, currency symbols present, text-typed numeric columns.
3. Apply Steps 1-2 (whitespace/casing, ISO dates) and re-profile: unmatched
   lookups should fall sharply, visibly, and explainably.
4. Apply Step 3 (numeric repair, FX to USD) keeping raw amount + currency.
5. Apply Step 4 (UoM unpacking) per SKU pack master; log multiplier used.
6. Apply Step 5 (master mapping); export the unmatched list as the first
   exception queue — `SKU-NT-999` must appear there, not in a pivot total.
7. Apply Step 6 (batch deduplication) on the composite key, with
   `batch_id` + `submitted_at` retained for every surviving row.
8. Run Gates G1-G8. Only then hand the clean dataset to validation,
   accrual, and CIP reporting.

Common analyst error to avoid: applying mapping (Step 5) before casing
cleanup (Step 1) and concluding a partner is "not in the master."
Order exists because each step removes a class of false defects.

### 3.8 Self-Check — Answer Before Moving to Part B

Q1. SAP shows NovaTech shipped 100 units of `SKU-NT-202` to Apex (`CUST-101`)
in March. POS shows Apex sold 60 to NIT University (`END-901`) in March.
What do you conclude, and what do you not yet conclude?

Q2. Metro (`CUST-102`) sends `"  metro   wholesale "` with SKU `"sku-nt-202"`.
Your VLOOKUP returns `#N/A`. Name the step, the fix, and the QA gate.

Q3. A row reads `"1 Box (10)"` for a mapped SKU whose pack master says
10 units per box. What is the clean qty? What changes if the SKU is
`SKU-NT-999` instead?

Q4. `INV-2026-8809` arrives twice, 10:00 and 16:30, in different batches.
Why is "dedupe on invoice id alone" both too weak and too strong?

Q5. `INV-2026-8811` converts to $75.00. Why does matching the `SKU-NT-512`
wholesale price increase confidence without proving the sale is valid?

Q6. A transaction is dated 2026-04-08 but the file arrived 2026-05-08.
Is it late under `sla_due_day = 5`? Which field decides, and why?

Short answers: Q1 — 40 units remain in channel; demand is 60, not 100;
channel-stuffing and inventory risk must be investigated, but no fraud is
proven by arithmetic alone. Q2 — Step 1, then Step 5; Gate G2.
Q3 — 10 units; unmapped SKU means quarantine, because pack size and
identity are both unconfirmed. Q4 — invoice-only misses legit multi-line
invoices and can still miss same-invoice different-SKU duplicates; see
Trap 3 for the composite key. Q5 — FX landed on a real price point (sanity),
but validity needs validation: buyer, contract window, and duplicate checks.
Q6 — Yes, on `submitted_date` (May 8 vs due May 5); `tx_date` is the selling
date and never proves submission timeliness.

---

## Part A Key Takeaways

- Goods flow NovaTech -> distributor -> end buyer; money flows back; POS data flows distributor -> NovaTech. Sell-In (SAP, wholesale) proves the first leg; POS proves the second. Never confuse them. - POS proves the sale; CIP (`CIP-2026-Q1`) pays on the proven sale. File receipt is never payout eligibility. - The POS lifecycle runs Setup -> Onboarding & SLA Collection -> Automated & Manual Validation -> Data Conditioning -> Exception Handling & Partner Follow-up -> Program Closeout & Accrual True-Up, with a loop back whenever conditioning fails. All four partners carry `sla_due_day = 5`; lateness is judged on `submitted_date`, never `tx_date`. - Data Conditioning = format repair with full audit, zero meaning change: (1) whitespace/casing, (2) ISO dates, (3) currency/FX + number-as-text, (4) UoM/pack unpacking, (5) SKU/customer master mapping, (6) batch deduplication — then reconcile rows in = loaded + quarantined + rejected. - Canonical conditioning outcomes: `8801` clean load; `8802` format-repaired load; `8803` quarantined (unmapped `SKU-NT-999`); `8804` loaded as RETURN with single-source sign discipline; `8809` loaded once, duplicate batch rejected; `8811` FX-normalized EUR/INR -> $75.00 USD with raw preserved.

---

## 4. Customer Incentive Program (CIP) Lifecycle

### 4.1 What a CIP Is — and Why It Is Not a Discount
A Customer Incentive Program (CIP) is a formal, contract-governed programme under which NovaTech Electronics Inc. pays a channel distributor an amount *after* performance is proven, calculated from verified net sales.
It is deliberately different from three things it is often confused with:
- It is NOT the wholesale price. The distributor buys at wholesale on the SAP invoice first (for example `SKU-NT-202` at $350.00/unit), and any CIP amount is settled later.
- It is NOT a chargeback. A chargeback re-prices a specific named end-user sale to a contracted price (see Section 6). A CIP rewards aggregate distributor performance against a programme rule.
- It is NOT an automatic deduction. The distributor cannot simply short-pay an invoice by the expected rebate. NovaTech must validate, accrue, approve, and then settle by payout or credit memo.
In plain English: the CIP is a promise with conditions attached — "If you sell this much eligible product, in this window, while active, we will pay you X% — but only on sales we can verify as net, eligible sales."
That conditional structure is why Commercial Operations sits between Sales, Finance, and the distributor. Sales negotiates the promise, Finance funds it, Operations proves whether the promise was earned.

### 4.2 The Six-Stage CIP Lifecycle at a Glance
```
+------------------------------------------------------------------+
| 1. PROGRAM PLANNING & CONTRACT SETUP                             |
|    Define tiers/rates, window, eligible SKUs, budget, owner     |
+------------------------------------------------------------------+
                         |
                         v
+------------------------------------------------------------------+
| 2. PARTNER ENROLLMENT & ELIGIBILITY                              |
|    Enrol distributor, check active status + contract, publish   |
+------------------------------------------------------------------+
                         |
                         v
+------------------------------------------------------------------+
| 3. ONGOING TRACKING & ACCRUAL ESTIMATION                         |
|    Sell-in (SAP) + POS tracking, forecast accrual each month    |
+------------------------------------------------------------------+
                         |
                         v
+------------------------------------------------------------------+
| 4. VALIDATION & RECONCILIATION AGAINST NET SALES                 |
|    3-way check: SAP invoices vs POS vs credits/returns          |
|    Apply eligibility gates -> Net Eligible Sales                |
+------------------------------------------------------------------+
                         |
                         v
+------------------------------------------------------------------+
| 5. PAYOUT / CREDIT MEMO SETTLEMENT                               |
|    Calculate per programme rule, approve, pay or issue credit   |
+------------------------------------------------------------------+
                         |
                         v
+------------------------------------------------------------------+
| 6. REPORTING & CLOSEOUT                                          |
|    Performance report, audit trail, clawback watch, lessons     |
+------------------------------------------------------------------+
                         |
                         +----> Returns after payout? -> Section 6.3
```
No stage may be skipped. Most CIP disputes arise because Stage 5 was treated as arithmetic alone, when in fact Stages 2-4 determine whether the arithmetic is even allowed to run on those sales.

### 4.3 Stage 1 — Program Planning & Contract Setup
NovaTech designs each programme before a single unit is sold:
- Programme identity: for example `CIP-2026-Q1`.
- Target partners: which partner_ids are invited (`CUST-101` Apex Distributors, `CUST-102` Metro Wholesale, `CUST-103` Vertex Retail Group, `CUST-104` Horizon Tech Solutions).
- Performance window: exact start/end dates. Sales outside the window earn nothing.
- Eligible SKUs/categories: the `product_master` scope.
- Rate structure: flat %, tiered slabs, growth gate, or other rule (Section 5).
- Budget envelope and accrual owner in Finance.
- Settlement method: cash payout, credit memo against future invoices, or offset — documented up front.
- Evidence required: SAP sell-in invoice, distributor POS report, returns/credit-note file, and (for MDF) proof of performance.
The output of Stage 1 is a signed programme rule sheet. The single most expensive paragraph is the tier rule: does the higher rate apply to *all* dollars once a threshold is crossed, or only to dollars *inside* that bracket? Section 5, Type 2 proves that one sentence is worth $3,000.00 on Apex Distributors' Q1 alone.

### 4.4 Stage 2 — Partner Enrollment & Eligibility
Enrollment confirms, in writing, that a named distributor is in the programme for a named window. The analyst checks the four gates in Section 4.8 before any sales can count: (1) partner active in `customer_master`, (2) SKU active and in scope, (3) transaction date inside the window, (4) valid contract/programme enrolment covering that distributor for that window.
Enrollment also sets operational expectations: POS submission format, submission deadline (NovaTech distributors carry an SLA due day of the 5th of the month), dispute contact, and the rule that late or malformed POS creates no entitlement until corrected.
A distributor who *would have* qualified but was never enrolled has no claim. A distributor who was enrolled but ships an excluded SKU has no claim on those units. Eligibility is binary at gate level, even though the sales total is continuous.

### 4.5 Stage 3 — Ongoing Tracking & Accrual Estimation
During the window, Operations tracks performance monthly, not just at quarter-end: the distributor needs a mid-period signal ("you are at $48,000; $2,000.01 more reaches the next tier"), and Finance must accrue the expected liability in the correct period — revenue is recognised on sell-in, so the rebate that will reduce that revenue must be accrued at the same time, not discovered at payout.
Accrual estimation is a forecast, clearly labelled as such: `Estimated accrual = Forecast Net Eligible Sales to date x Indicative rate from the programme rule`, using SAP invoices posted, returns credited, and POS received so far, trued up at validation. An accrual is an estimate for the ledger — never a payment promise, never paid out directly.
Worked intuition: if Apex Distributors (`CUST-101`) has billed $120,000.00 of eligible net sales in Q1 under `CIP-2026-Q1`, Finance accrues a liability during Q1 and Operations validates the final figure after the window closes. The accrual method (retroactive versus incremental, Section 5.2) must match the contracted rule, or the quarter-end true-up itself becomes a dispute.

### 4.6 Stage 4 — Validation & Reconciliation Against Net Sales
Validation is the control stage. Before any rate is applied, the analyst reconciles three sources:
1. **SAP sell-in invoices** — what NovaTech actually billed the distributor, at wholesale price, by SKU and date.
2. **Distributor POS submissions** — what the distributor reports having sold onward, by invoice, SKU, date, quantity, and price.
3. **Returns and credit notes** — what came back, in units and value.
The reconciliation asks, line by line: Does this POS line match a real SAP invoice (same partner, SKU, quantity compatible, date inside the window)? Is the SKU mapped in `product_master`, active, and in scope? Is a return hiding as a negative quantity, a duplicate batch, or a "1 Box (10)" pack-size trap? Has the same sale been submitted twice in two batches?
Only lines that pass become Net Eligible Sales. Everything else is excluded with a reason code, not silently dropped — the distributor must be able to see *why* a dollar did not count.

### 4.7 Stage 5 — Payout / Credit Memo Settlement
Once Net Eligible Sales are locked, the payout is pure programme arithmetic (Section 5), followed by approval and settlement: (1) calculate entitlement per the contracted rule, (2) compare with the Stage 3 accrual and post the true-up, (3) route for approval (Operations validates, Finance approves funds), (4) settle by the agreed method — cash payout or credit memo reducing amounts owed to NovaTech, (5) issue the payout statement showing gross sales, returns, exclusions, net eligible sales, tier/rate applied, entitlement, prior offsets, and net amount settled.
The payout statement is the contract between the arithmetic and the cash. If a distributor cannot re-perform the calculation from the statement, the statement has failed, even if the total is right.
Settlement does not end the story. Returns can arrive after payout (Section 6.3), and the programme must state in advance how overpayments are recovered: offset against the next payout, or a formal debit memo.

### 4.8 Eligibility Gates — The Four Questions Every Dollar Must Pass
Eligibility is applied *before* the rate. A dollar that fails any gate contributes $0.00 to Net Eligible Sales, however impressive the distributor's total shipments were.
| Gate | Question asked | Fails when (NovaTech example) |
|---|---|---|
| 1. Active partner | Was the distributor an active, enrolled partner on the transaction date? | Partner_id not in `customer_master`, enrolment expired, or sales booked to a non-enrolled entity |
| 2. Active SKU | Is the SKU active (`active_flag = Y`) and inside programme scope? | Unmapped SKU such as `SKU-NT-999` on a POS line; discontinued or out-of-scope SKU |
| 3. Date window | Is `tx_date` inside the programme start-end dates, inclusive? | Sale shipped 2026-04-01 counted in a Q1 (Jan-Mar) programme; backdated POS line |
| 4. Net Sales basis | Is the value a genuine, non-returned, mapped sale at the agreed value basis? | Return not yet deducted; value in "Box" units, wrong currency, or retail price instead of wholesale basis |
The formula that summarises all four gates is:
```
Net Eligible Sales
  = Gross Sales (eligible scope, wholesale basis)
    - Returns / Credits (in window, validated)
    - Unmapped or Excluded SKUs
    - Out-of-window and ineligible-partner lines
  = Gross Sales - Returns - Unmapped/Excluded SKUs
    (after Gates 1-4 have been applied to every line)
```
Reading the formula operationally: **Gross Sales** is the starting pile — eligible-scope sell-in at wholesale value in the window; a starting point, never the payout base. **Returns** are deducted at the same value basis they were billed (wholesale), in the period the return is validated under the programme rule — which is precisely how a post-payout return creates a clawback in Section 6.3. **Unmapped/Excluded SKUs** are removed entirely, not repriced — `SKU-NT-999` on Vertex Retail Group's POS cannot be treated as its nearest mapped neighbour. The result, **Net Eligible Sales**, is the *only* number the programme rate is allowed to touch.

### 4.9 Stage 6 — Reporting & Closeout
Closeout converts a paid programme into organisational learning:
- Final performance report per partner: net eligible sales, tier achieved, entitlement paid, accrual true-up variance.
- Exception log: every excluded line with its gate reason, kept so the same dispute is not re-argued next quarter.
- Clawback watchlist: partners paid near a tier boundary, or with historically high return rates (`CUST-103` Vertex Retail Group is the standing example), flagged for post-payout return monitoring.
- Programme review: did the tier thresholds change behaviour? Was budget spent on incremental sales or on sales that would have happened anyway?
- Lessons fed into the next programme design (Stage 1 of the next cycle), including any rule wording that caused a dispute.
A CIP that is paid but never closed out is an open liability with a filing problem. Closeout is what makes the next cycle auditable.

---

## 5. Incentive Types Explained with Worked NovaTech Math
Five incentive types cover almost every channel programme NovaTech will ever run. Each follows the same discipline: why it exists, worked math on NovaTech data, and the trap that catches analysts.

### 5.1 Type 1 — Flat Volume Rebate
#### (a) Why it exists in real life
The simplest possible promise: "Sell eligible product, earn X% back on everything you sell." It exists because it is easy to communicate, easy to accrue, and fair to small partners — a Tier-2 distributor selling $30,000 gets the same rate as a national selling $300,000. Manufacturers use it to reward loyalty and share-of-wallet without tier negotiations. Its weakness is equally simple: it pays the same rate on the first dollar as on the millionth, so it gives no extra push to grow.
#### (b) Worked mini-dataset & exact math
Illustrative flat programme on Horizon Tech Solutions (`CUST-104`), flat rate 3.00% on Net Eligible Sales for the quarter.
| Line | SKU | Qty | Wholesale unit price | Line value |
|---|---|---:|---:|---:|
| Sale | `SKU-NT-101` NovaBook Pro 14 Laptop | 10 | $950.00 | $9,500.00 |
| Sale | `SKU-NT-202` UltraView 27" 4K Monitor | 20 | $350.00 | $7,000.00 |
| Sale | `SKU-NT-305` ErgoDock USB-C Hub | 50 | $90.00 | $4,500.00 |
| Gross Sales | | | | $21,000.00 |
| Less: return | `SKU-NT-202` x 2 units @ $350.00 | -2 | $350.00 | -$700.00 |
| Less: excluded | `SKU-NT-999` (unmapped, Gate 2 fail) | — | — | $0.00 counted |
| **Net Eligible Sales** | | | | **$20,300.00** |
```
Flat rebate = Net Eligible Sales x Flat rate
            = $20,300.00 x 3.00%
            = $609.00
```
One rate, one multiplication — but only *after* the Section 4.8 gates have removed the $700.00 return. Applying 3% to the $21,000.00 gross figure would overpay by $21.00 ($700.00 x 3%) and overstate the accrual by the same amount.
#### (c) Common edge case / trap
**Trap: paying on gross shipments because "the rebate is only 3%, it hardly matters."** It matters twice over. First, the distributor who ships-and-returns (channel stuffing at quarter-end) is rewarded for goods that came straight back. Second, the error compounds across partners and quarters and destroys trust in every payout statement. Rule: the rate is simple; the base is not. Always prove Net Eligible Sales first. A second flat-rate trap is the silent rate change — Operations applies last quarter's 3% to a programme re-issued at 2.5%. Pull the rate from the rule sheet for *this* window, every time.

### 5.2 Type 2 — Tiered / Slab Rebates: Retroactive vs Incremental
#### (a) Why it exists in real life
Tiered rebates exist to buy *stretch*. A flat rate rewards whatever the distributor was going to sell anyway. A tiered structure says: "Reach $50,000 and we pay you better; reach $100,000 and we pay you better still." The escalating rate is a behavioural lever — the distributor fights for the last dollars before a threshold because those dollars are worth more than the earlier ones. That lever only works if everyone agrees, in writing, on what the higher rate applies to. There are exactly two industry-standard answers, and they produce wildly different money.
#### (b) Worked mini-dataset & exact math — Apex Distributors
Programme `CIP-2026-Q1`, Apex Distributors (`CUST-101`), Q1 Net Eligible Sales = **$120,000.00**.
| Tier | Name | Net Sales band | Rebate rate |
|---|---|---|---:|
| `T1` | Bronze | $0.00 – $50,000.00 | 2.0% |
| `T2` | Silver | $50,000.01 – $100,000.00 | 4.0% |
| `T3` | Gold | $100,000.01 and above | 6.0% |
Apex at $120,000.00 sits in Tier 3 (Gold). Now the fork:
**Method 1 — Retroactive (All-Dollar / Cliff):** the achieved tier rate applies to *every* dollar of Net Eligible Sales.
```
Retroactive payout = $120,000.00 x 6.0%
                   = $7,200.00
```
Every dollar earns 6%, including the first $50,000.00 sold when Apex was, at that moment, only a Bronze performer.
**Method 2 — Incremental (Marginal Bracket):** each rate applies only to the dollars *inside its own bracket*, like income-tax bands.
```
Incremental payout
  = (First $50,000.00  x 2.0%)   Tier 1 slice
  + (Next  $50,000.00  x 4.0%)   Tier 2 slice
  + (Final $20,000.00  x 6.0%)   Tier 3 slice
  = $1,000.00 + $2,000.00 + $1,200.00
  = $4,200.00
Effective rate = $4,200.00 / $120,000.00 = 3.5%
```
**The variance:** $7,200.00 − $4,200.00 = **$3,000.00**. That is not rounding — it is 71% more money under the retroactive reading ($3,000.00 / $4,200.00). On a single partner, in a single quarter, one ambiguous sentence ("6% for sales over $100k") creates a $3,000.00 dispute: Finance either over-accrues by $3,000.00 or the distributor is short-paid by $3,000.00, depending on which reading each side assumed. This is the rule-misapplication risk the Data Bible flags, and it is why NovaTech's programme sheet must state in so many words: "Retroactive (all-dollar) OR Incremental (marginal bracket)."
| Question | Retroactive (Cliff) | Incremental (Bracket) |
|---|---|---|
| Base for 6% | All $120,000.00 | Only $20,000.00 above $100,000.00 |
| Payout on $120,000.00 | $7,200.00 | $4,200.00 |
| Effective rate | 6.0% | 3.5% |
| Behavioural push at threshold | Enormous: +$1 earns ~$2,000 | Smooth: +$1 earns 6 cents more |
| Clawback behaviour on returns | Brutal if tier drops (Section 6.3) | Proportional, gentler |
Note the last row: retroactive structures create cliff-edge clawbacks; incremental structures do not reprice earlier brackets when sales fall. The choice of method is also a choice of how painful Section 6.5 Case B will be.
#### (c) Common edge case / trap
**Trap 1 — the boundary dollar.** Tiers are written as $50,000.00 / $50,000.01 and $100,000.00 / $100,000.01 for a reason. Apex at exactly $100,000.00 is Tier 2; one cent more is Tier 3. Under a retroactive rule that one cent reprices $100,000.00 of sales from 4% to 6% — a $2,000.00 jump for $0.01 of sales. Implement boundaries with `>=` / `>` exactly as tabulated, never with rounded thresholds.
**Trap 2 — assuming the method from habit.** An analyst who paid "6% of everything" last year (retroactive) and applies the same reflex to an incremental programme overpays Apex by $3,000.00 in one stroke. The method is a programme attribute, not an analyst preference. Read it, every time.

### 5.3 Type 3 — Growth Incentives (QoQ / YoY Baseline Gate)
#### (a) Why it exists in real life
Volume rebates pay for size. Growth incentives pay for *improvement*. A large distributor coasting at $120,000.00 a quarter earns nothing extra for standing still, while a smaller distributor growing fast earns a reward — exactly the behaviour NovaTech wants to buy. The structure is always two-part: a **baseline** (the comparison period's net sales) and a **gate** (minimum growth required before any growth money flows). No gate passed, no payout — however large the absolute sales.
#### (b) Worked mini-dataset & exact math — Horizon Tech Solutions
Horizon Tech Solutions (`CUST-104`), growth programme rule (illustrative terms stated in full so the math can be re-performed): baseline gate (QoQ) — current-quarter Net Eligible Sales must be at least **10.00% above** the prior quarter's Net Eligible Sales; if the gate passes, payout = **2.00% x current-quarter Net Eligible Sales**; if the gate fails, payout = $0.00.
| Period | Net Eligible Sales | Role |
|---|---:|---|
| Q4 2025 (prior quarter) | $80,000.00 | QoQ baseline |
| Q1 2025 (same quarter, prior year) | $78,000.00 | YoY baseline (reported for context) |
| Q1 2026 (current quarter) | $92,000.00 | Measured period |
QoQ test:
```
Growth $  = $92,000.00 - $80,000.00 = $12,000.00
Growth %  = $12,000.00 / $80,000.00  = 15.00%
Gate (10.00%) passed: 15.00% >= 10.00%  ->  YES
```
YoY context (same gate logic, year-on-year window):
```
YoY growth = ($92,000.00 - $78,000.00) / $78,000.00
           = $14,000.00 / $78,000.00 = 17.95%
```
Payout (gate passed):
```
Growth incentive = 2.00% x $92,000.00 = $1,840.00
```
Had Q1 2026 been $86,000.00 instead, growth would be ($86,000.00 − $80,000.00) / $80,000.00 = 7.50% — gate failed — and the payout would be **$0.00**, despite $86,000.00 of perfectly real sales. That all-or-nothing gate is the defining feature of this type: below the gate, size earns nothing; above it, the rate applies as contracted.
Why report YoY at all if the contract pays on QoQ? Because a distributor can "grow" QoQ merely by recovering from a seasonally weak Q4 (holiday stock-outs, a lost tender). The YoY line is Operations' sense-check that growth is real momentum, not calendar noise — and a programme designer may legitimately choose YoY as the *paid* gate instead. The analyst's job is to test the gate the contract actually specifies, and to label which comparison was used.
#### (c) Common edge case / trap
**Trap: a contaminated baseline.** The gate is only as honest as its baseline. If Q4's $80,000.00 still contains a $10,000.00 unmapped-SKU pile or un-deducted returns, true baseline net is $70,000.00 and the growth test must be rerun against the cleaned base — the gate may flip. Equally, a one-off bulk deal in the current quarter (a single school-network tender) can vault a distributor over the gate without underlying momentum. Rules: compute baseline and current period with *identical* eligibility gates, deduct returns in both periods, and require support from the monthly trend (three months of steady growth) before celebrating a gate pass driven by one week.

### 5.4 Type 4 — Promotional Discounts: Off-Invoice vs Back-End Rebate
#### (a) Why it exists in real life
Both mechanisms give the distributor a lower effective price for a promotion. They differ in *when* the money moves and *what proof* NovaTech demands. Off-invoice, the discount is on the SAP invoice itself — the distributor pays less, immediately, with no later claim. Back-end, the distributor pays full wholesale and earns the discount back later, conditional on evidence (sell-through POS, promotional compliance, stock movement). Manufacturers choose off-invoice for speed and simplicity, and back-end when they want leverage: pay now only for performance provable later.
#### (b) Worked mini-dataset & exact math
Worked SKU: `SKU-NT-305` ErgoDock USB-C Hub, wholesale $90.00/unit. Promotional offer: 10.00% off, on 200 units.
| | Off-Invoice Discount | Back-End Rebate |
|---|---|---|
| Unit price on SAP invoice | $90.00 − 10% = $81.00 | $90.00 (full wholesale) |
| Invoice total, 200 units | 200 x $81.00 = $16,200.00 | 200 x $90.00 = $18,000.00 |
| Later claim / credit | None — discount already taken | 200 x $9.00 = $1,800.00, paid after validation |
| Cash paid by distributor at invoice | $16,200.00 | $18,000.00 |
| Effective net price if fully earned | $81.00/unit | $81.00/unit |
| NovaTech accrual at shipment | $0.00 (already netted in revenue) | $1,800.00 rebate accrual liability |
```
Off-invoice saving  = 200 x ($90.00 - $81.00) = 200 x $9.00 = $1,800.00
Back-end entitlement (if fully validated)
                    = 200 x $9.00             = $1,800.00
```
Identical $1,800.00 economics; completely different cash timing and risk. Off-invoice, NovaTech funds the promotion instantly and can never recover it if the distributor shelves the stock. Back-end, NovaTech holds the $1,800.00 until POS proves the units moved during the promotional window — and the obligation sits on the balance sheet as an accrued liability in the meantime.
| Dimension | Off-Invoice | Back-End Rebate |
|---|---|---|
| Price seen on invoice | Discounted ($81.00) | Full wholesale ($90.00) |
| Distributor cash out, day 1 | Lower | Higher (funds NovaTech until claim) |
| Proof required | None after the fact | POS / sell-through proof before payout |
| Ledger treatment | Netted against revenue at billing | Accrued liability, trued up at payout |
| Misuse risk | Stockpiling at promo price, grey diversion | Inflated or duplicated POS claims |
| Best for | Fast retail promos, trusted partners | Conditional, auditable promotions |
#### (c) Common edge case / trap
**Trap: double-dipping.** A distributor receives the off-invoice price *and* submits a back-end claim for the same units, collecting $9.00 twice per unit — $1,800.00 on this example. The control is to check the SAP invoice's unit price before validating any back-end claim: if the invoice already shows $81.00, the back-end claim for those units is $0.00. A related trap is claiming the back-end rebate on units still in the distributor's warehouse at promo end — no sell-through, no entitlement, however genuine the purchase was.

### 5.5 Type 5 — Co-Op / Marketing Development Funds (MDF)
#### (a) Why it exists in real life
Co-op / Marketing Development Funds (MDF) are money NovaTech sets aside so distributors can market NovaTech products locally: demo units, in-store displays, local advertising, partner events. The manufacturer funds the marketing because the distributor's local presence sells what a national campaign cannot. But MDF is not a blank cheque folded into the rebate. It is funded by an accrual (a percentage of purchases, usually capped), spent against approved activities, and reimbursed only against **Proof of Performance** — evidence the activity actually happened as claimed.
#### (b) Worked mini-dataset & exact math
Illustrative MDF terms, Apex Distributors (`CUST-101`): accrual rate 2.00% of Net Eligible Sales; accrual cap for the quarter $2,400.00; reimbursement only for pre-approved activities, with proof.
Accrual calculation on Apex's Q1 Net Eligible Sales of $120,000.00:
```
Uncapped accrual = $120,000.00 x 2.00% = $2,400.00
Accrue (cap applies) = min($2,400.00, $2,400.00) = $2,400.00
```
Claims submitted in the quarter:
| # | Claim | Amount claimed | Proof-of-Performance audit | Amount approved |
|---|---|---:|---|---:|
| 1 | In-store demo displays, North region stores | $1,800.00 | Dated store photos + retailer sign-off on file | $1,800.00 |
| 2 | Local flyer campaign + radio spots | $900.00 | Flyer copy supplied; radio invoices missing | $0.00 until cured |
| | **Totals** | **$2,700.00** | | **$1,800.00 approved** |
```
Total claimed            = $1,800.00 + $900.00 = $2,700.00
Approved (claim 1 only)  = $1,800.00
Remaining MDF balance    = $2,400.00 - $1,800.00 = $600.00
Claim 2 outcome          = $0.00 now; up to $600.00 of it may be
                           paid IF proof is cured AND only within
                           the remaining capped balance
```
Note the two independent brakes, either of which alone stops payment: the **accrual cap** ($2,400.00 — claims beyond the funded balance are the distributor's own cost) and the **proof audit** (claim 2 fails today no matter what the balance is, because the radio spend cannot be evidenced). MDF governance is applying both, in writing, claim by claim.
Proof-of-Performance minimums NovaTech should insist on: dated photographic evidence of displays/demos, third-party invoices for media or print, retailer or venue confirmation, and a claim form tying each item to a pre-approved activity code. "We ran it" is not evidence. An invoice addressed to someone else is not evidence.
#### (c) Common edge case / trap
**Trap 1 — accrual without spend, and spend without accrual.** A distributor who under-spends leaves funded MDF unused (usually expired at quarter-end — it is not a rebate top-up). A distributor who over-claims against an exhausted cap is asking NovaTech to fund marketing the programme never budgeted. Both errors come from treating MDF as a percentage rebate with extra paperwork; it is a capped fund with an audit gate.
**Trap 2 — retroactive approval.** Activity run in March is submitted for approval in May, after the fund is exhausted. Pre-approval exists precisely to prevent this. No prior approval, no reimbursement — a rule that feels harsh until the first $900.00 flyer that never existed.

---

## 6. Chargebacks & Clawbacks (Deep Dive)
Rebates (Section 5) reward the distributor for *its own* performance. This section covers the two reverse-flowing mechanisms: money NovaTech owes the distributor for honouring a special end-user price (chargebacks), and money the distributor owes NovaTech back after an overpayment (clawbacks). Confusing the two is a classic on-the-job error — they have different triggers, different documents, and different math.

### 6.1 Chargeback Lifecycle — Concept First
NovaTech sells to distributors at **Wholesale Price**. Separately, NovaTech negotiates a **Contracted End-User Price** — a special, lower price — directly with a large end buyer named in a contract (for example NIT University under `CON-NIT-2026`, valid 2026-01-01 to 2026-12-31, the contract Apex Distributors holds). When the distributor fulfils that end buyer's order, it must sell at the contracted price, even though it bought at wholesale. The gap is made whole by NovaTech through a **chargeback**: the distributor "charges back" the difference.
Worked price stack for `SKU-NT-202` (UltraView 27" 4K Monitor) under `CON-NIT-2026`:
| Price | Value | Meaning |
|---|---:|---|
| List price | $450.00 | Catalogue headline — used by neither party here |
| Wholesale price (distributor buys from NovaTech) | $350.00 | SAP invoice price to Apex |
| Contracted end-user price (Apex sells to NIT University) | $300.00 | Approved contract price |
| **Chargeback per unit** | **$350.00 − $300.00 = $50.00** | NovaTech reimburses the gap |
The distributor is kept whole on margin *on that named deal*; it is not given a general discount. That is why chargebacks are validated deal-by-deal against a named contract, a named end buyer, and evidenced onward sale — never from the distributor's say-so.

### 6.2 Chargeback Lifecycle — ASCII Flow + Math (`CB-2026-014`)
```
+------------------------------------------------------------------+
| 1. CONTRACT SETUP                                                |
|    NovaTech <-> NIT University: CON-NIT-2026, SKU-NT-202 @ $300  |
+------------------------------------------------------------------+
                         |
                         v
+------------------------------------------------------------------+
| 2. DISTRIBUTOR BUYS AT WHOLESALE                                 |
|    Apex CUST-101 buys 100 x SKU-NT-202 @ $350.00 = $35,000.00    |
+------------------------------------------------------------------+
                         |
                         v
+------------------------------------------------------------------+
| 3. DISTRIBUTOR SELLS TO NAMED END BUYER AT CONTRACT PRICE        |
|    Apex sells 100 units to NIT University @ $300.00 = $30,000.00 |
+------------------------------------------------------------------+
                         |
                         v
+------------------------------------------------------------------+
| 4. CHARGEBACK CLAIM SUBMITTED (CB-2026-014)                      |
|    Apex claims (Wholesale - Contract) x Qty evidenced            |
+------------------------------------------------------------------+
                         |
                         v
+------------------------------------------------------------------+
| 5. VALIDATION (3 checks)                                         |
|    [ ] Contract valid on tx_date?  CON-NIT-2026: 2026 full year  |
|    [ ] End buyer matches contract? NIT University = END-901      |
|    [ ] Claimed price = approved $300.00 (not $280, not $350)?     |
+------------------------------------------------------------------+
                         |
                         v
+------------------------------------------------------------------+
| 6. CREDIT MEMO ISSUED                                            |
|    Approved amount credited against distributor's balance        |
+------------------------------------------------------------------+
```
Exact math for `CB-2026-014` (Apex Distributors `CUST-101` selling to NIT University under `CON-NIT-2026`):
```
Apex purchased   : 100 units x $350.00 wholesale = $35,000.00
NIT contract sale: 100 units x $300.00 contract  = $30,000.00
Approved chargeback
  = ($350.00 - $300.00) x 100 units
  = $50.00 x 100
  = $5,000.00  -> issued as a Credit Memo
```
The $5,000.00 credit memo reduces what Apex owes NovaTech. Apex has effectively paid $35,000.00 − $5,000.00 = $30,000.00 for stock it sold for $30,000.00 — whole on the pass-through, with its normal deal margin handled outside the chargeback mechanism itself.
**The overclaim trap — Vertex Retail Group (`CUST-103`).** Vertex submits the same shape of claim but at a contract price of $280.00 instead of the approved $300.00:
```
Vertex claimed   : ($350.00 - $280.00) x 100 = $70.00 x 100 = $7,000.00
Approved correct : ($350.00 - $300.00) x 100 = $50.00 x 100 = $5,000.00
Overclaim        : $7,000.00 - $5,000.00 = $2,000.00
Outcome          : $5,000.00 approved; $2,000.00 SHORT-PAID / REJECTED
```
Validation is price-by-price against the contract master, never acceptance of the claimed end-user price. A $20.00/unit "error" across 100 units is a $2,000.00 overclaim, and paying it would both lose money and teach the channel that claimed prices are negotiable after the fact. The correct handling is to short-pay to the validated $5,000.00 and show the $2,000.00 rejection line on the statement, with the contract price cited as evidence.

### 6.3 Clawback / Payout Adjustment — Why Post-Payout Returns Create Liability
A CIP payout (Stage 5, Section 4.7) is calculated on Net Eligible Sales *known at payout time*. Returns validated after payout cannot retroactively un-pay themselves. They create an **overpayment liability**: the distributor was paid on sales that, correctly stated, never fully happened. A **clawback** (payout adjustment) recalculates entitlement on the corrected net sales and recovers the difference.
The universal clawback formula:
```
Clawback due = Amount originally paid
             - Revised entitlement on (Original net - Post-payout returns)
Revised entitlement = Revised Net Eligible Sales x Rate(s) under
                      the SAME programme rule, re-applied to the
                      corrected total
```
That last line is where the money hides. Under an incremental (bracket) programme, removing returns usually just removes that slice's rebate. Under a **retroactive (cliff)** programme, removing returns can also *change the rate* on every remaining dollar. Both cases below use retroactive payouts, deliberately, because that is where naive arithmetic fails expensively.

### 6.4 Clawback Case A — Same-Tier Return (Apex Distributors)
Facts: Apex (`CUST-101`) was paid on Q1 Net Eligible Sales of $120,000.00 at the retroactive Tier 3 rate of 6.0% = $7,200.00 (Section 5.2). On May 2, a post-payout return is validated: 50 units of `SKU-NT-202` at wholesale $350.00/unit = $17,500.00.
```
Return value         = 50 x $350.00           = $17,500.00
Revised Net Sales    = $120,000.00 - $17,500.00 = $102,500.00
Tier check           : $102,500.00 >= $100,000.01 -> still Tier 3 @ 6.0%
Revised entitlement  = $102,500.00 x 6.0%      = $6,150.00
Clawback due         = $7,200.00 - $6,150.00   = $1,050.00
```
Cross-check the shortcut: because Apex stayed in the same tier, the clawback equals the naive `6.0% x $17,500.00 = $1,050.00`. Same-tier means the rate never moved, so the simple slice calculation happens to be right. "Happens to be" is doing real work in that sentence — Case B shows what happens when it is not.

### 6.5 Clawback Case B — Tier-Drop Clawback Trap (Metro Wholesale)
Facts: Metro Wholesale (`CUST-102`) Q1 Net Eligible Sales were $55,000.00 — Tier 2 (Silver) under `CIP-2026-Q1` (Silver band $50,000.01-$100,000.00 @ 4.0%). Paid retroactively:
```
Originally paid = $55,000.00 x 4.0% = $2,200.00
Post-payout return (validated)     = $10,000.00
Revised Net Sales = $55,000.00 - $10,000.00 = $45,000.00
Tier check: $45,000.00 falls in Tier 1 (Bronze, $0-$50,000) @ 2.0%
Revised entitlement = $45,000.00 x 2.0% = $900.00
Clawback due = $2,200.00 - $900.00 = $1,300.00
```
Now the trap, isolated:
```
NAIVE (WRONG) clawback = 4.0% x $10,000.00 return = $400.00
CORRECT clawback                                 = $1,300.00
Under-recovery if naive = $1,300.00 - $400.00    =   $900.00
```
**Why the naive $400.00 is wrong — in one paragraph.** The return did not just remove $10,000.00 of sales; it removed Metro's *right to the 4% rate on the other $45,000.00*. Under a retroactive rule the rate is a property of the final total. At $55,000.00 the whole pile earned 4%; at the corrected $45,000.00 the whole pile earns 2%. The $900.00 gap decomposes exactly: $400.00 is 4% of the returned $10,000.00, and the remaining $900.00 is the 2-point rate drop (4% − 2%) repricing the surviving $45,000.00 ($45,000.00 x 2.00% = $900.00). $400.00 + $900.00 = $1,300.00. Any clawback calculation that multiplies the return by the old rate without re-testing the tier is wrong under a retroactive programme — and it silently gifts the distributor $900.00.
```
+------------------------------------------------------------------+
| CLAWBACK FLOW (both cases)                                       |
|                                                                  |
| Post-payout return validated                                     |
|        -> Revised Net Eligible Sales = Original Net - Returns    |
|        -> Re-apply programme rule to REVISED total (tier test!)  |
|        -> Revised entitlement                                    |
|        -> Clawback = Paid - Revised entitlement                  |
|        -> Recover (Section 6.6)                                  |
|        -> Issue adjustment statement showing BOTH calculations   |
+------------------------------------------------------------------+
```

### 6.6 Recovery Mechanisms — Offset vs Debit Memo
NovaTech must recover $1,050.00 from Apex (Case A) and $1,300.00 from Metro (Case B). Two standard mechanisms, chosen by programme terms and by whether future money is flowing:
| | Offset Against Next Payout | Formal Debit Memo |
|---|---|---|
| How it works | Clawback deducted from the next CIP payout/credit due | NovaTech invoices the distributor for the amount owed |
| Cash effect | No cash moves; net settlement shrinks | Distributor pays (or owes) the invoiced amount |
| Best when | Partner is active with upcoming entitlements | Programme ended, partner inactive, or amount is large |
| Risk | Partner disputes or earns nothing next period — nothing to offset | Collection effort; credit risk if partner defaults |
| Documentation | Shown as a line on the next payout statement | Standalone debit memo referencing the original payout |
Offset worked example (Case A carried forward): if Apex's next programme entitlement is $8,000.00, NovaTech settles $8,000.00 − $1,050.00 = $6,950.00 and shows the $1,050.00 clawback line explicitly. The distributor still receives the statement treatment owed to it in Section 4.7 — an offset without a statement line is just a short-payment wearing a disguise.
Debit memo worked example (Case B pattern): Metro is invoiced $1,300.00 by debit memo citing: original payout $2,200.00 on $55,000.00 @ 4.0%; validated return $10,000.00; revised net $45,000.00 @ Tier 1 2.0% = $900.00; balance due $1,300.00. If Metro also has a future entitlement, NovaTech may still elect offset — but the debit-memo calculation remains the audit record either way.
Standing rules for both mechanisms:
- Never net a clawback silently inside a new calculation. Show original paid, revised entitlement, and clawback as separate lines.
- Re-apply the *original* programme rule (rates, retroactive vs incremental, boundaries) to the revised total. No new rates, no rounding favours.
- Set a recovery deadline in the programme terms, and pursue debit memos promptly — an old, undocumented clawback is usually an unrecoverable clawback.
- Distinguish clawbacks from chargeback rejections (Section 6.2) in every report. A rejected overclaim was never paid; a clawback *was* paid and is now being recovered. Finance, audit, and the interviewer will all test whether you can tell them apart.

---

## 7. Master Data Management (MDM) — Why Broken Master Data Breaks Everything

### 7.1 Plain-English Definition

Master Data Management (MDM) is the discipline of keeping one trusted,
single version of the core reference data — customers, products, and
prices — so that every system, report, invoice, and partner submission
means the same thing by the same word.

Think of master data as the dictionary of the business:

- If the dictionary says `CUST-101` means Apex Distributors, every
  report must agree on that mapping.
- If the dictionary says `SKU-NT-101` is the NovaBook Pro 14 Laptop,
  POS, SAP invoices, warehouses, and chargeback claims must all point
  to that same SKU.
- If the dictionary says the approved NIT contract price for
  `SKU-NT-202` is `$300.00`, no partner claim at `$280.00` becomes
  payable just because a spreadsheet says so.

When master data is clean, POS and CIP (Channel Incentive Programs)
analysis is arithmetic. When master data is broken, the same analysis
becomes detective work — and every error flows downstream into
rebates, chargebacks, receivables, and payables.

A useful rule for this module:

> Transactions tell you what happened. Master data tells you what
> was supposed to happen. POS/CIP reconciliation is the comparison
> of the two.

### 7.2 The 3 Core Pillars for POS/CIP

#### Pillar A — Customer Master: Sold-To vs. Ship-To vs. Bill-To vs. End-User

One real-world company can appear in several roles at once. Confusing
those roles is one of the most expensive master-data errors in channel
sales, because POS credit, chargeback eligibility, and rebate tiers
all depend on *which* role performed which action.

| Role | Plain-English meaning | NovaTech example | Why the analyst cares |
|---|---|---|---|
| **Sold-To** | Who bought from NovaTech; who is invoiced at Wholesale Price and owes payment | `CUST-101` — Apex Distributors (Tier-1 National, Region `North`, SLA due day `5`) | POS submissions and SAP sell-in are credited to the Sold-To. Rebate tier (`CIP-2026-Q1`) is calculated on this party. |
| **Ship-To** | Where the goods were physically delivered | Apex warehouse serving the Northern region, or a drop-shipment directly to a campus | Ship-To proves delivery location for GRN/3-way match, but does not by itself create rebate eligibility. |
| **Bill-To** | Who receives the invoice and the contractual payment obligation | Often the same legal entity as Sold-To (`CUST-101`), sometimes a group head-office or shared-services centre | Wrong Bill-To = AR chases the wrong party, deductions pile up, and cash-application fails. |
| **End-User / End Buyer** | Who ultimately uses the product; may have a negotiated contract price | `END-901` — NIT University under `CON-NIT-2026` (valid `2026-01-01` to `2026-12-31`) | Only POS sales to an approved End-User under an active contract qualify for chargeback at Contract Price. |

Worked hierarchy — the `CON-NIT-2026` sale:

```text
NovaTech Electronics Inc. (Manufacturer, SAP ERP + Salesforce CRM)
        |
        |  Sell-In at Wholesale Price: SKU-NT-202 @ $350.00
        v
CUST-101  Apex Distributors  = Sold-To + Bill-To
        |  (customer_master: Tier-1 National, North, sla_due_day = 5,
        |   active_contract_id = CON-NIT-2026)
        |
        |  Ship-To: Apex distribution warehouse (physical delivery)
        |
        |  Sell-Through (POS) at Contract Price: SKU-NT-202 @ $300.00
        v
END-901  NIT University  = End-User / End Buyer
         (CON-NIT-2026, valid 2026-01-01 to 2026-12-31)
```

Read the economics, not just the labels:

1. NovaTech sells 100 units of `SKU-NT-202` to Apex at Wholesale
   `$350.00` = `$35,000.00`. This is NovaTech's Sell-In revenue and
   Apex's payable to NovaTech.
2. Apex sells those units on to NIT University at the negotiated
   Contract Price `$300.00` = `$30,000.00`, reported back to NovaTech
   as POS with `end_buyer_id = END-901`.
3. Because NovaTech negotiated that `$300.00` end-user price, NovaTech
   — not Apex — bears the `$50.00/unit` gap. That gap returns to Apex
   as the approved chargeback `CB-2026-014` (see Section 8.3).

If `END-901` were missing, misspelled, or mapped to the wrong
contract, step 3 breaks entirely: the POS looks like an ordinary
wholesale resale at `$350.00`, no chargeback is due, and Apex loses
`$5,000.00` it was contractually owed — or, in the reverse error,
NovaTech pays a chargeback on a sale that never qualified.

#### Pillar B — Product / SKU Master

The product master (`product_master`) is the single definition of
every sellable item. Its canonical columns are `sku_id`, `sku_name`,
`category`, `list_price`, `wholesale_price`, `contract_price`,
`unit_cogs`, and `active_flag`.

| `sku_id` | `sku_name` | `category` | `list_price` | `wholesale_price` | `contract_price` | `unit_cogs` | `active_flag` |
|---|---|---|---:|---:|---:|---:|---|
| `SKU-NT-101` | NovaBook Pro 14 Laptop | Compute | $1,200.00 | $950.00 | $850.00 (NIT) | $700.00 | `Y` |
| `SKU-NT-202` | UltraView 27" 4K Monitor | Display | $450.00 | $350.00 | $300.00 (NIT) | $220.00 | `Y` |
| `SKU-NT-305` | ErgoDock USB-C Hub | Accessories | $120.00 | $90.00 | $75.00 (Apex Mart) | $50.00 | `Y` |
| `SKU-NT-409` | MechKey Pro Keyboard | Peripherals | $150.00 | $110.00 | $95.00 (Apex Mart) | $60.00 | `Y` |
| `SKU-NT-512` | SecureCam 4K Webcam | Peripherals | $100.00 | $75.00 | $65.00 (EduCore) | $40.00 | `Y` |

Four fields decide almost every POS/CIP outcome:

1. **`sku_id` — the join key.** POS rows, SAP invoices, inventory,
   and chargeback claims all join on `sku_id`. A partner report of
   `"sku-nt-202"` (lowercase, quoted) or the unmapped `SKU-NT-999`
   cannot join until it is cleaned or rejected. Case, whitespace,
   and invented SKUs are not cosmetic issues — they are failed joins.

2. **UoM / Pack-size:** `1 Box = 10 units`; text such as `"QTY: 5 pcs"` must be converted explicitly.

3. **`active_flag` / EOL:** `Y` = sellable/claimable; inactive/EOL POS needs sell-through evidence before approval.

4. **Category:** Compute/Display/Accessories/Peripherals drives mix reporting; mis-mapping distorts category growth.

#### Pillar C — Pricing Master: The Price Hierarchy and Date Windows

Pricing master data answers three questions: *which* price applies,
*to whom*, and *when*. NovaTech uses a descending hierarchy:

```text
List Price          $450.00   SKU-NT-202 — published catalogue price
    |
    v
Wholesale Price     $350.00   Price NovaTech charges its distributors
    |                         (CUST-101..104 sell-in price)
    v
Contract Price      $300.00   Negotiated End-User price under
    |                         CON-NIT-2026 for END-901 NIT University
    v
Promo Price         (below contract, only inside an approved
                     promo window with valid_from / valid_to)
```

Two controls make the hierarchy safe:

- **Customer/contract specificity:** Contract Price applies only to the named End-User/contract (e.g. `$300.00` for `END-901` under `CON-NIT-2026`).
- **Date windows (`valid_from` / `valid_to`).** Every contract and
  promo price is valid only inside its window: `CON-NIT-2026` runs
  `2026-01-01` to `2026-12-31`, `CON-AM-2026` runs `2026-01-01` to
  `2026-06-30`, and `CON-EDU-2026` runs `2026-01-01` to `2026-12-31`.
  A POS transaction dated after `valid_to` must price at Wholesale
  (or be rejected), however genuine the sale was. Analysts therefore
  always validate `tx_date` against the window *before* validating
  the amount.

### 7.3 Concrete Breakdown Table — What Breaks When Each MDM Field Is Wrong?

| # | Broken MDM field | Symptom in POS / CIP | Root cause (NovaTech example) | Analyst fix |
|---|---|---|---|---|
| 1 | Customer mapping (`partner_id`) | POS fails to join; partner net sales understated; rebate tier missed | Metro submits `"  metro   wholesale "` with quotes/extra spaces (`INV-2026-8802`), which does not match `CUST-102` | Trim, lowercase-match, and map via `customer_master`; keep `raw_partner_name` for audit; never overwrite the raw value |
| 2 | End-User / contract link (`end_buyer_id`, `active_contract_id`) | Chargeback wrongly denied or wrongly paid; Contract Price cannot be proven | POS omits `END-901`, so Apex→NIT sale looks like a plain `$350.00` wholesale resale; or Vertex claims Apex Mart pricing it does not hold | Join POS → `customer_master.active_contract_id` → contract window; require `end_buyer_id` before pricing any row below Wholesale |
| 3 | SKU identity / `active_flag` | Row drops out of revenue, or revenue posts to a non-existent product | Vertex `INV-2026-8803` reports unmapped `SKU-NT-999`; an EOL SKU with `active_flag = N` still appears in POS | Validate `sku_id` against `product_master`; reject or park unmapped SKUs with a reason code; check EOL sell-through rules before approving |
| 4 | UoM / pack-size | Quantity and net sales off by 10×; rebate tier falsely reached or missed | `1 Box (10)` read as quantity `1` instead of `10` units; `QTY: 5 pcs` left as text and dropped | Apply the master conversion (`1 Box = 10 units`) in a documented cleaning step; store both raw and cleaned quantity |
| 5 | Pricing rung (List vs. Wholesale vs. Contract) | Chargeback overpaid; margin understated; partner disputes every payout | Vertex claims `$280.00` contract price (`$70 × 100 = $7,000`) instead of approved `$300.00` (`$50 × 100 = $5,000`) | Re-price every claim from `product_master`; pay only the approved rung; short-pay the `$2,000.00` difference with a written reason |
| 6 | Price validity window (`valid_from` / `valid_to`) | Correct price applied in the wrong month; contract revenue misstated at period-end | POS dated after `CON-AM-2026` expiry (`2026-06-30`) still priced at Apex Mart Contract Price | Test `tx_date` between `valid_from` and `valid_to` for every contract/promo row; re-price out-of-window rows to Wholesale and flag for contract renewal |
| 7 | `sla_due_day` / submission timing | Late POS excluded from the month's incentive base; partner alleges unfair denial | Metro `INV-2026-8804` (dated `2026-04-08`, submitted after the `5th`) breaches the SLA due day `5` held in `customer_master` | Compare `submitted_date` to `sla_due_day`; apply the published late-submission rule consistently, and report SLA adherence separately from sales validity |

---

## 8. Core Finance & Commercial Cycles (Strictly from a Commercial Analyst's Perspective)

You do not need to become an accountant to protect revenue. You need
to understand four cycles well enough to know: where money is blocked,
where it is released, and which document proves each step.

### 8.1 The 3-Way Match (PO vs. GRN vs. Invoice)

**Purpose in plain English:** NovaTech must never pay a supplier (or
recognise a partner claim) for goods that were not ordered, not
received intact, or billed at a price nobody agreed. The 3-way match
compares three independent documents before payment is released:

```text
PURCHASE ORDER (PO)          GOODS RECEIPT NOTE (GRN)        SUPPLIER INVOICE
"Order exactly this"         "We received exactly this"      "Bill exactly this"
-----------------------      --------------------------      ---------------------
SKU-NT-101                   SKU-NT-101                      SKU-NT-101
100 units                    95 units intact                 100 units billed
@ $950.00                    (5 damaged in transit)          @ $965.00
= $95,000.00                 = $90,250.00 at PO price        = $96,500.00
        \                            |                                /
         \                           |                               /
          +----------->  MATCH: qty? price? SKU?  <---------------+
                                      |
                    +-----------------+-----------------+
                    |                                   |
             MATCH OK: pay                     MISMATCH: block the
             approved amount                   variance, pay only
                                               the approved amount
```

**Worked discrepancy — `PO-2026-441` / `GRN-2026-441` / `INV-2026-8805`:**

| Document | Quantity | Unit price | Amount |
|---|---:|---:|---:|
| PO (`PO-2026-441`) | 100 units `SKU-NT-101` | $950.00 | $95,000.00 |
| GRN (`GRN-2026-441`) | 95 units intact (5 damaged) | $950.00 (PO price) | $90,250.00 |
| Invoice (`INV-2026-8805`) | 100 units billed | $965.00 | $96,500.00 |

Step-by-step resolution:

1. **Approved Payable Amount = `$90,250.00`**
   `95 units received intact × $950.00 (PO price) = $90,250.00`.
   Only goods actually received in usable condition, at the price
   actually ordered, are payable.
2. **Blocked Variance = `$6,250.00`**
   `$96,500.00 invoiced − $90,250.00 approved = $6,250.00` held
   unpaid pending supplier correction.
3. **Variance decomposition (explain it, don't just block it):**
   - Quantity variance: `5 damaged units × $950.00 = $4,750.00` —
     billed for goods never received intact.
   - Price variance: `100 units × ($965.00 − $950.00) = 100 × $15.00
     = $1,500.00` — billed above the PO price.
   - Check: `$4,750.00 + $1,500.00 = $6,250.00`. ✓

Next actions: AP blocks INV-2026-8805 variance in SAP, Procurement
raises the price breach with the supplier, the carrier/damage claim
covers the 5 units, and payment of `$90,250.00` proceeds on the
matched portion. The Commercial Analyst's contribution is the
evidence pack: PO price and quantity, GRN intact-quantity, and the
variance split above.

### 8.2 Credit Memo vs. Debit Memo

A memo is a correcting financial document that adjusts an amount
already billed. The direction of the money is the whole definition:

| Dimension | **Credit Memo** (NovaTech owes the partner) | **Debit Memo** (Partner owes NovaTech) |
|---|---|---|
| Definition | Reduces the amount the partner must pay NovaTech, or refunds an overcharge — a credit in the partner's favour | Increases the amount the partner must pay NovaTech — a debit to the partner for an amount NovaTech is owed back |
| Who issues | NovaTech (the supplier/seller) issues it to the distributor | NovaTech issues it to the distributor when recovering an overpayment (in supplier-led clawbacks); the mirror document is issued *by* the distributor when it bills NovaTech |
| Accounting effect | Decreases Accounts Receivable (AR) / recognised revenue adjustment; creates/settles a payable-equivalent credit to the partner | Increases AR (a new receivable from the partner) or reduces a rebate payable already recognised |
| Real POS/CIP trigger | **Chargeback `CB-2026-014` — `$5,000.00` Credit Memo:** Apex (`CUST-101`) sold 100 × `SKU-NT-202` to NIT University (`END-901`) at Contract `$300.00` after buying at Wholesale `$350.00`; approved claim `($350.00 − $300.00) × 100 = $5,000.00` credited to Apex | **Metro tier-drop clawback — `$1,300.00` Debit Memo:** Metro (`CUST-102`) was paid `$2,200.00` (4.0% on `$55,000`); a `$10,000.00` return cut net sales to `$45,000.00` (Tier 1 @ 2.0% = `$900.00` entitlement), so `$2,200.00 − $900.00 = $1,300.00` is debited back |

Memory aid: **Credit = "we credit you" (you owe us less).
Debit = "we debit you" (you owe us the clawback).** If reversing the
direction would pay the wrong party, stop and re-read the trigger
document before posting anything.

### 8.3 Order-to-Cash (O2C) vs. Procure-to-Pay (P2P)

```text
ORDER-TO-CASH (O2C) — NovaTech sells to distributors / end-users
-----------------------------------------------------------------
Demand & contract -> Distributor PO -> SAP Sell-In Invoice
(END-901/CON-NIT-2026)   (CUST-101)      (Wholesale $350.00)
                                                     |
POS sell-through --------+                             v
(CUST-101 reports     Chargeback /               Accounts Receivable
 END-901 sale @ $300)  Credit Memo   ------->    (cash due from CUST-101)
        |                ($5,000 CB-2026-014)
        v                             ^
CIP rebate accrual & payout ----------+  deductions netted here
        |
        v
   Cash collected

PROCURE-TO-PAY (P2P) — NovaTech buys from suppliers
-----------------------------------------------------------------
Need identified -> Purchase Order -> Goods Receipt (GRN)
                   (PO-2026-441:       (GRN-2026-441:
                    100 @ $950.00)       95 intact)
                                              |
                                              v
Supplier Invoice -> 3-Way Match ------- Accounts Payable
(INV-2026-8805:      (block $6,250      (pay approved
 100 @ $965.00)       variance)          $90,250.00 only)
                                              |
                                              v
                                         Cash paid out
```

Where POS & CIP Analysts sit — the exact touchpoints:

- **In O2C, at POS receipt and at chargeback/rebate settlement.**
  The analyst validates distributor POS against SAP Sell-In, proves
  End-User and contract price, and converts validated claims into
  Credit Memos (`CB-2026-014`, `$5,000.00`) or rebate accruals
  (`CIP-2026-Q1`). Errors here become AR deductions and disputes.
### 8.4 Accounts Payable (AP) vs. Accounts Receivable (AR)

- **AR (money partners owe NovaTech):** Sell-In invoices sit in AR until paid. Validated chargebacks/rebates net against AR via Credit Memos/deductions (e.g. `CB-2026-014`, `$5,000.00`); unvalidated claims leak cash — Vertex's `$2,000.00` overclaim (`$7,000.00` at `$280.00` vs `$5,000.00` approved at `$300.00`) is short-paid.
- **AP (money NovaTech owes):** Supplier payables are paid only post-3-way-match (`$90,250.00` on `INV-2026-8805`). Channel rebate accruals behave as AP-style liabilities until settled; post-payout returns reverse them via Debit Memo (Apex `$1,050.00`; Metro `$1,300.00`).

In short: **rebates credited to partners reduce AR collections;
rebates accrued for partners are AP-style liabilities; clawbacks
reverse both.** Netting (offsetting a credit against an open invoice
instead of paying cash) is legitimate only when the underlying POS
claim has been validated end-to-end — right partner, right SKU,
right price rung, right date window.

### 8.5 End-of-Module 1 Summary

- MDM is the dictionary: Customer Master (Sold-To / Ship-To / Bill-To /
  End-User, e.g. `CUST-101` → `END-901` under `CON-NIT-2026`), Product
  Master (`sku_id`, UoM such as `1 Box = 10 units`, `active_flag`,
  category), and Pricing Master (List `$450.00` → Wholesale `$350.00`
  → Contract `$300.00` → Promo, inside `valid_from`/`valid_to`).
- Broken master data does not stay a data problem: it becomes wrong
  POS revenue, wrong rebate tiers, overpaid chargebacks, and AR
  deduction disputes.
- The 3-way match pays only what was ordered *and* received intact
  at the agreed price: `PO-2026-441` / `GRN-2026-441` /
  `INV-2026-8805` approves `$90,250.00` and blocks `$6,250.00`
  (`$4,750.00` quantity + `$1,500.00` price variance).
- Credit Memos give money back (`CB-2026-014`, `$5,000.00`);
  Debit Memos claw it back (Metro, `$1,300.00`). Direction is destiny.
- O2C is where POS/CIP analysts validate claims into settlements;
  P2P is where their pricing evidence blocks bad payables. AR and AP
  are the two sides of the same channel wallets.
- Every calculation in this module re-appears, with real messy data,
  in the Excel work that follows.

---

**Navigation:** [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | [Next: Module 2 — Excel Mastery →](./02_Excel_Mastery.md)
