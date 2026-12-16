---
title: "Index, Role Matrix & Study Plan"
moduleNumber: "00"
track: "Core"
readingMinutes: 12
summary: "POS vs. CIP comparison, 7-day & 48-hour plans, NovaTech reference card, and topic jump map."
prevSlug: null
nextSlug: "01-domain"
---

# Genpact Analyst Mastery Guide

## Point of Sales (POS) Programs Analyst & Customer Incentive Program (CIP) Analyst
### Your navigation hub, study plan, and NovaTech Electronics reference card
---

## 1. Title & How To Use This Guide
### 1.1 Who this guide is for
- Candidates preparing for **both** Genpact roles:
  - **Analyst - Point of Sales (POS) Programs**
  - **Analyst - Customer Incentive Program (CIP)**
- Candidates targeting, in order:
  1. **Online Assessment (OA)** - Excel, SQL, data interpretation, calculations, attention to detail
  2. **Technical Interview Round 1** - Domain reasoning, scenario/RCA narration, Excel/SQL/Power BI proof
- Candidates who can spare **1-2 deep reading passes** through Modules `01` to `07`, not a casual skim.
- Beginners to commercial operations who need the full sell-in to sell-through story, and
  experienced analysts who need the NovaTech numbers locked before they walk in.
### 1.2 The one-line promise
Learn one manufacturer, four distributors, three end buyers, and five SKUs so deeply
that every Excel formula, SQL query, Power BI measure, and interview answer sounds
like work you have already done at NovaTech Electronics Inc.
### 1.3 How the two passes work
**Pass 1 - Understand (Days 1-4 of the 7-Day Plan):**
- Read for comprehension. Do not memorise formulas yet.
- Follow the money: sell-in, POS, chargeback, rebate, clawback, payable.
- After each module, write one line: "What breaks if this step is skipped?"
- Star every NovaTech incident you meet. Interviewers probe incidents, not definitions.
**Pass 2 - Perform (Days 5-7 of the 7-Day Plan):**
- Re-open each module and reproduce the work closed-book.
- Rebuild the Excel grids, re-write the SQL, re-state the DAX logic in words.
- Practise saying the RCA aloud in 60-90 seconds per scenario.
- Finish with Module `07` under timed conditions. No notes in the final mock.
### 1.4 Rules that apply in every module
1. Use the exact NovaTech IDs, SKUs, and dollar figures from the Reference Card in Section 4.
2. Never quote a payout, a payable, or a variance you have not re-added.
3. Separate **clean**, **corrected**, and **quarantined** records explicitly - always.
4. State the assumption behind every rate, tier, FX conversion, and pack-size conversion.
5. In an interview answer: define, calculate, reconcile, decide, prevent. In that order.
6. If a number appears in Modules `01`-`07` differently from Section 4, Section 4 wins and
   the module text must be challenged — Section 4 is the single source of truth.
### 1.5 What "ready" looks like
- OA-ready: You can clean messy POS, join SAP to POS, check a 3-way match, and price a
  rebate tier without pausing to decide which formula the question wants.
- Interview-ready: You can walk an interviewer from a duplicate POS batch or a tier-drop
  clawback to a control that stops it next month, with the dollar impact named.
- Role-ready: You can explain, without notes, why POS and CIP are two halves of one
  commercial truth - and where your owned KPI sits in the handoff between them.
### 1.6 How to use the 48-hour plan instead
- Use Section 3.2 only if the OA or interview is genuinely within two days.
- The 48-hour plan is triage, not mastery. It prioritises calculations, one SQL join
  pattern, one Excel cleaning pattern, and the six interview scenarios.
- After the 48-hour push, immediately schedule Pass 2 on the 7-Day Plan. Do not stop at triage.
---

## 2. Role Comparison Matrix: POS Analyst vs CIP Analyst
| Dimension | Analyst - Point of Sales (POS) Programs | Analyst - Customer Incentive Program (CIP) |
| :--- | :--- | :--- |
| Core Mission | Prove what actually sold through the channel, to whom, at what price, and whether channel inventory is healthy | Prove what incentive is owed, at what tier and rate, and whether it was paid, accrued, or clawed back correctly |
| Primary Data Inputs | Partner POS submissions (`partner_pos_submissions`), SAP sell-in invoices (`sap_invoices`), product/customer masters, contracts | Validated net eligible sales from POS, `incentive_tiers` for `CIP-2026-Q1`, chargeback claims, credit memos, returns after payout |
| Systems Used | SAP ERP (sell-in), Salesforce CRM (contracts/partners), Excel, SQL, Power BI | SAP ERP (credit memos/invoices), Salesforce CRM (contracts), Excel, SQL, Power BI |
| Daily Rhythm | Ingest POS, clean and standardise text/date/qty/price, match to SAP, quarantine exceptions, chase late filers | Check accruals, validate tier attainment, review pending claims, release or block payouts, log clawback receivables |
| Monthly Rhythm | Close the POS month by the `5th` SLA, publish sell-through and inventory views, explain sell-in vs sell-out gaps | Close the incentive period, publish tier-wise liability, reconcile paid vs earned, process post-payout returns |
| Top Failure Modes | Duplicate batches, unmapped SKUs, pack/UoM traps, mirrored case/whitespace, late submission, returns signed as sales | Retroactive vs incremental misapplied, tier-drop clawback missed, chargeback overclaimed, wrong contract price, accrual at the wrong rate |
| Key KPIs Owned | POS timeliness, match rate, data-quality rejects, sell-through rate, weeks of channel inventory | Rebate accuracy, accrual coverage, clawback recovery, chargeback validity rate, payout cycle time |
| How They Collaborate | POS certifies the net sales base; CIP prices that base. CIP returns disputed claims to POS for re-validation | CIP consumes POS-certified sales; POS consumes CIP contract prices and claim outcomes for the next cycle |
### 2.1 Read the matrix as a handoff, not a border
- NovaTech sells in through SAP at wholesale. Distributors sell out and report POS.
- POS Analyst answers: "Is the reported sell-through complete, clean, and reconcilable?"
- CIP Analyst answers: "Given certified sell-through, what is earned, paid, and recoverable?"
- A CIP payout built on uncertified POS is the classic month-end failure. Say so in interviews.
- A POS report that ignores contract price is incomplete. Chargebacks live in that gap.
- The shared controls are the masters: `customer_master`, `product_master`, contract dates.
### 2.2 The same NovaTech facts, two different questions
- `SKU-NT-202` at wholesale `$350.00` and NIT contract `$300.00`:
  - POS asks: did 100 units really move to `END-901` NIT University?
  - CIP asks: is the `$50.00 x 100 = $5,000.00` chargeback on `CB-2026-014` valid?
- Apex Q1 net sales of `$120,000.00`:
  - POS asks: is every dollar of that `$120,000.00` clean, deduplicated, and in-period?
  - CIP asks: does `CIP-2026-Q1` pay `$7,200.00` retroactively or `$4,200.00` incrementally?
- Returns after payout:
  - POS asks: was the return reported, signed correctly, and in the right period?
  - CIP asks: does the investor-tier entitlement fall, and does a clawback arise?
---

## 3. Study Schedules
### 3.1 The 7-Day Deep Mastery Plan (Pass 1 + Pass 2)
**Pass 1 - Understand on Days 1-4. Pass 2 - Perform on Days 5-7.**
**Day 1 - Domain and lifecycles (Pass 1)**
- Read `/genpact-learner/modules/01-domain` fully. Draw the sell-in to sell-out chain from memory.
- Learn POS, chargeback, rebate/incentive, clawback, accrual, credit memo, and 3-way match.
- Memorise the NovaTech cast: `CUST-101` to `CUST-104`, `END-901` to `END-903`, five SKUs.
- Gate: you can narrate Apex, Metro, Vertex, and Horizon incidents without looking.
**Day 2 - Excel mastery (Pass 1 + start Pass 2)**
- Read `/genpact-learner/modules/02-excel`. Rebuild every grid with NovaTech rows, not toy rows.
- Drill: trimming/casing, date parsing, qty extraction, lookup to masters, duplicate flags.
- Drill: tier lookup, retroactive vs incremental rebate, and the tier-drop clawback.
- Gate: closed-book, you reproduce the Apex `$7,200.00` vs `$4,200.00` and Metro `$1,300.00`.
**Day 3 - SQL mastery (Pass 1 + start Pass 2)**
- Read `/genpact-learner/modules/03-sql` against the exact DDL: `customer_master`, `product_master`,
  `sap_invoices`, `partner_pos_submissions`, `incentive_tiers`.
- Drill: standardise raw POS in SQL, join POS to SAP, anti-join exceptions, dedupe batches.
- Drill: `CASE` for tier assignment under `CIP-2026-Q1` and net sales net of `RETURN`.
- Gate: you can write the POS-to-SAP match query and name every quarantined row class.
**Day 4 - Power BI, KPIs, and enterprise tools (Pass 1)**
- Read `/genpact-learner/modules/04-powerbi`, then `/genpact-learner/modules/05-enterprise`.
- Map each KPI to its owner: POS timeliness/match rate vs CIP accrual/clawback recovery.
- Learn the NovaTech stack honestly: SAP ERP + Salesforce CRM at the core, Excel/SQL/BI around it.
- Gate: you can sketch the star schema and defend one DAX measure per KPI family aloud.
**Day 5 - Scenarios, RCA, and interview narration (Pass 2)**
- Read `/genpact-learner/modules/06-scenarios`. Perform every scenario out loud.
- Non-negotiables: duplicate batch, messy Metro POS, Vertex overclaim, Apex same-tier
  clawback, Metro tier-drop clawback, and the `PO-2026-441` 3-way match block.
- For each: impact in dollars, root cause, immediate fix, preventive control, owner.
- Gate: each RCA fits in 60-90 seconds with the locked dollar figure stated first.
**Day 6 - Full reproduction day (Pass 2)**
- Closed-book: rebuild the messy-POS cleanse in Excel and in SQL for `BATCH-2026-04A/B`.
- Closed-book: reprice `CB-2026-014`, both clawbacks, and the 3-way match payable.
- Re-read only the sections you got wrong. Do not re-read what you already reproduced.
- Gate: zero borrowed numbers. Every figure in Section 4 re-derived by hand.
**Day 7 - Mock OA + mock interview (Pass 2)**
- Read `/genpact-learner/modules/07-cheatsheet` and sit it timed, closed-book.
- Mark against the answer key. Log every miss by type: formula, join, tier, sign, date.
- Re-drill only the miss types. Then give the 2-minute POS-vs-CIP comparison answer.
- Gate: you can switch roles on demand and state which KPI you own in each role.
### 3.2 The 48-Hour Rapid Revision Plan
**Use only under deadline. Hours 1-24 build calculation muscle. Hours 25-48 build interview voice.**
**Hours 1-4 - Lock the storyline and the four benchmarks**
- Memorise Section 4 of this index word for word: cast, SKUs, prices, four benchmarks.
- Re-add all four benchmarks by hand. Kills the most common OA arithmetic traps.
**Hours 5-10 - Excel and SQL triage**
- From `/genpact-learner/modules/02-excel`: cleanse, lookup, dedupe, tier, rebate, clawback formulas.
- From `/genpact-learner/modules/03-sql`: standardise, join POS to SAP, tier `CASE`, returns netting.
- Practise on the `BATCH-2026-04A` / `BATCH-2026-04B` rows only. They contain every trap.
**Hours 11-16 - KPIs, tools, and the 3-way match**
- From `/genpact-learner/modules/04-powerbi`: one KPI definition and one measure per KPI family.
- From `/genpact-learner/modules/05-enterprise`: SAP vs Salesforce vs Excel/SQL/BI roles.
- Re-price `PO-2026-441` / `GRN-2026-441` / `INV-2026-8805` until `$6,250.00` is automatic.
**Hours 17-24 - Scenarios at speed**
- From `/genpact-learner/modules/06-scenarios`: six core RCAs, timed at 90 seconds each.
- Template every answer: dollar impact, cause, containment, prevention, owner, system.
**Hours 25-36 - Timed mock**
- Sit `/genpact-learner/modules/07-cheatsheet` in two timed blocks.
- OA block: Excel/SQL/calculation questions. Interview block: scenario narration aloud.
- Mark immediately. Write each miss as a one-line rule you will not break again.
**Hours 37-48 - Patch and polish**
- Re-drill only miss types from the mock. Re-read nothing else.
- Rehearse: POS-vs-CIP matrix, one strength story per role, and your Horizon duplicate
  batch control story with `INV-2026-8809` named explicitly.
- Final gate: state all four Section 4.4 benchmarks cold, in any order, with the rule named.
---

## 4. NovaTech Electronics Master Storyline Reference Card
### 4.1 The enterprise in one paragraph
NovaTech Electronics Inc. is the manufacturer. It sells commercial IT hardware to channel
distributors at wholesale price through SAP ERP, and negotiates contracted end-user prices
directly with large buyers held in Salesforce CRM. Distributors resell, submit POS, claim
chargebacks where a contract price sits below wholesale, and earn CIP rebates on net sales.
### 4.2 The four distributors (`customer_master`, SLA due day `5` for all)
| ID | Distributor | Tier | Region | Contract / Defining Trait |
| :--- | :--- | :--- | :--- | :--- |
| `CUST-101` | Apex Distributors | Tier-1 National | North | Holds `CON-NIT-2026`; Q1 rebate and same-tier clawback case |
| `CUST-102` | Metro Wholesale | Tier-2 Regional | South | Messy/late POS (8th vs due 5th); tier-drop clawback case |
| `CUST-103` | Vertex Retail Group | Tier-1 E-Commerce | West | Holds `CON-AM-2026`; high returns; `$280` vs `$300` overclaim |
| `CUST-104` | Horizon Tech Solutions | Tier-2 B2B | East | Holds `CON-EDU-2026`; duplicate batch `BATCH-2026-04A/B` |
### 4.3 The three end buyers and their contracts
| ID | End Buyer | Contract | Validity |
| :--- | :--- | :--- | :--- |
| `END-901` | NIT University | `CON-NIT-2026` | `2026-01-01` to `2026-12-31` |
| `END-902` | Apex Mart Retail Chain | `CON-AM-2026` | `2026-01-01` to `2026-06-30` |
| `END-903` | EduCore Schools | `CON-EDU-2026` | `2026-01-01` to `2026-12-31` |
Contract validity is a validation rule, not trivia: a claim dated outside validity fails,
even if the price arithmetic is perfect. Apex Mart's `2026-06-30` expiry is the trap to name.
### 4.4 The five SKUs (`product_master`, all `active_flag = Y`)
| SKU | Product | Category | List | Wholesale | Contract | COGS |
| :--- | :--- | :--- | ---: | ---: | ---: | ---: |
| `SKU-NT-101` | NovaBook Pro 14 Laptop | Compute | $1,200.00 | $950.00 | $850.00 (NIT) | $700.00 |
| `SKU-NT-202` | UltraView 27" 4K Monitor | Display | $450.00 | $350.00 | $300.00 (NIT) | $220.00 |
| `SKU-NT-305` | ErgoDock USB-C Hub | Accessories | $120.00 | $90.00 | $75.00 (Apex Mart) | $50.00 |
| `SKU-NT-409` | MechKey Pro Keyboard | Peripherals | $150.00 | $110.00 | $95.00 (Apex Mart) | $60.00 |
| `SKU-NT-512` | SecureCam 4K Webcam | Peripherals | $100.00 | $75.00 | $65.00 (EduCore) | $40.00 |
### 4.5 The four locked financial benchmarks - never drift from these
**Benchmark 1 - Retroactive vs incremental rebate, Apex Distributors, Q1 2026 (`CIP-2026-Q1`):**
- Q1 Net Eligible Sales = `$120,000.00`. Tiers: T1 Bronze `2.0%` to `$50,000.00`,
  T2 Silver `4.0%` to `$100,000.00`, T3 Gold `6.0%` above `$100,000.01`.
- Retroactive (all-dollar): `$120,000 x 6.0% = $7,200.00`.
- Incremental (marginal): `($50,000 x 2.0%) + ($50,000 x 4.0%) + ($20,000 x 6.0%)`
  `= $1,000 + $2,000 + $1,200 = $4,200.00` (effective rate `3.5%`).
- Rule-misapplication risk: `$3,000.00` variance. Always state which rule the contract uses.
**Benchmark 2 - Distributor chargeback `CB-2026-014`, Apex selling to NIT University:**
- Apex bought 100 units of `SKU-NT-202` at wholesale `$350.00` = `$35,000.00`.
- Approved contract `CON-NIT-2026` price: `$300.00/unit` = `$30,000.00`.
- Approved claim: `($350.00 - $300.00) x 100 = $5,000.00`, issued as a credit memo.
- Vertex (`CUST-103`) overclaim variant: claims `$280.00` (`$70 x 100 = $7,000.00`)
  vs approved `$300.00` (`$50 x 100 = $5,000.00`) -> `$2,000.00` short-paid/rejected.
**Benchmark 3 - Post-payout clawbacks (two cases, learn the difference):**
- Case A, same-tier (Apex `CUST-101`): paid `$7,200.00`; return 50 x `SKU-NT-202` at
  `$350.00` = `$17,500.00`; revised net `$102,500.00` (still T3 @ `6.0%`); revised
  entitlement `$6,150.00`; **clawback due `$1,050.00`**.
- Case B, tier-drop (Metro `CUST-102`): paid `$2,200.00` (T2 @ `4.0%` on `$55,000.00`);
  return `$10,000.00`; revised net `$45,000.00` -> T1 Bronze @ `2.0%`; revised entitlement
  `$900.00`; **clawback due `$1,300.00`** - NOT `4% x $10,000 = $400`.
**Benchmark 4 - 3-way match discrepancy (`PO-2026-441` / `GRN-2026-441` / `INV-2026-8805`):**
- PO: 100 units `SKU-NT-101` @ `$950.00` = `$95,000.00`.
- GRN: 95 units received intact (5 damaged in transit).
- Invoice `INV-2026-8805`: 100 units @ `$965.00` = `$96,500.00`.
- Approved payable: `95 x $950.00 = $90,250.00`. Blocked variance: `$6,250.00`
  (`5 x $950 = $4,750` quantity + `100 x $15 = $1,500` price variance).
### 4.6 The messy POS batch to recognise on sight (`BATCH-2026-04A` / `BATCH-2026-04B`)
- `INV-2026-8801` Apex, `SKU-NT-101`, `2026-04-03`, qty `10`, `$950.00` - clean, on-time.
- `INV-2026-8802` `"  metro   wholesale "`, `"sku-nt-202"`, `"14/04/2026"`, `"QTY: 5 pcs"`, `"350"`.
- `INV-2026-8803` Vertex, `SKU-NT-999` (unmapped), `"Apr 04, 26"`, `"1 Box (10)"`, `"$900"`.
- `INV-2026-8804` Metro, `SKU-NT-409`, `2026-04-08`, `-4`, `$110.00` - return, SLA-late.
- `INV-2026-8809` Horizon, `SKU-NT-305`, `2026-04-05`, `20`, `$90.00` - submitted twice:
  `BATCH-2026-04A` at `10:00` and `BATCH-2026-04B` at `16:30`. Dedupe on invoice, not batch.
- `INV-2026-8811` Apex, `SKU-NT-512`, `2026-04-04`, `50`, `$75.00` - FX example
  (`EUR 68.75` or `INR 6,225` -> `$75.00` at the stated FX rate). Always state the rate.
---

## 5. Complete Module Directory
Read in order on Pass 1. Re-read in miss-order on Pass 2. All module links are clickable.

### [Module 1: Commercial Operations & Domain Mastery](/genpact-learner/modules/01-domain)
- Domain map: manufacturer, distributor, end buyer, POS, chargeback, CIP lifecycle.
- 6-step Data Conditioning, Retroactive vs. Incremental rebates, Chargebacks, Tier-Drop Clawbacks, MDM, 3-Way Match, Credit/Debit Memos, O2C/P2P, and AP/AR.
- Interview payoff: the 2-minute "how NovaTech makes and shares money" answer.

### [Module 2: Microsoft Excel Mastery for Reconciliation & Payouts](/genpact-learner/modules/02-excel)
- POS cleanse: TRIM/CLEAN/case, date parsing, qty/price extraction, `VLOOKUP`/`XLOOKUP`/`INDEX-MATCH`, dedupe keys.
- Rebate maths: tier lookup, retroactive vs incremental, `SUMIFS`/`COUNTIFS`, PivotTables, Conditional Formatting, Data Validation, and 10 interview traps.
- Interview payoff: live-formula defence of `$7,200.00`, `$4,200.00`, `$1,050.00`, `$1,300.00`.

### [Module 3: SQL Mastery for Commercial & Data Analysts (PostgreSQL)](/genpact-learner/modules/03-sql)
- Exact DDL for `customer_master`, `product_master`, `sap_invoices`, `partner_pos_submissions`, `incentive_tiers`, plus Join Fan-Out Trap proof.
- 16 progressive PostgreSQL queries: `WHERE` vs `HAVING`, Reconciliation Joins (`LEFT IS NULL`, `FULL OUTER`), `CASE WHEN`, CTE pipelines, `ROW_NUMBER()` dedup, `RANK()` vs `DENSE_RANK()`, running `SUM()`, and `LAG()`/`LEAD()`.
- Interview payoff: writing the POS-to-SAP reconciliation query cold, with quarantine logic.

### [Module 4: Power BI, DAX & Executive KPI Governance](/genpact-learner/modules/04-powerbi)
- Star vs. Snowflake schema, `1:Many` single-direction filtering, Row vs. Filter Context, and DAX (`SUMX`, `DIVIDE`, `CALCULATE`, `FILTER`, `ALL`, `RELATED`, `TOTALYTD`, `SAMEPERIODLASTYEAR`).
- Full 5-KPI governance dictionary: SLA %, First-Pass Yield %, Rebate Payout %, Margin Erosion % & Promo ROI, and Dispute TAT.
- Interview payoff: defining one measure precisely and naming its grain, filter, and refresh rule.

### [Module 5: Enterprise Ecosystem & Process Automation](/genpact-learner/modules/05-enterprise)
- E2E Stack: `Salesforce (CRM) → SAP (ERP) → Excel/PostgreSQL → Power BI → Automation`.
- VBA vs. Power Automate vs. Power Apps decision matrix, plus bridging your `n8n`/Webhook/REST API/PostgreSQL project directly to Genpact automation.
- Interview payoff: a credible "which system, why, and what breaks at the handoff" answer.

### [Module 6: Case Scenarios, RCA, Behavioral & Resume Defense](/genpact-learner/modules/06-scenarios)
- 5-Whys & Ishikawa (Fishbone) RCA + **10 full structured exception scenarios** (late messy POS, post-payout clawbacks, duplicate batch, 510 vs 490 dispute, chargeback mismatch, VIP bypass, 4-hr closeout, PBI vs SAP mismatch, 6-hr automation, Sales vs Finance conflict).
- Personalized STAR scripts & tough cross-questions for your **3 resume projects** + **Rannlab internship** + HR fitment.
- Interview payoff: 60–90 second answers that lead with dollars and end with a control.

### [Module 7 (Bonus): Quick Revision Cheat Sheet & 25-Question Mock Assessment](/genpact-learner/modules/07-cheatsheet)
- 1-page rapid-fire cheat sheet: 15 domain terms, 12 Excel formulas, 10 SQL patterns, 8 DAX patterns, 5-step RCA checklist.
- Full 25-question timed OA + Live Interview mock assessment (10 MCQs + 5 Excel/SQL + 5 Math + 5 Scenarios) with complete step-by-step Answer Key.
- Interview payoff: your final closed-book proof. Sit it twice; pass it once, cold.

---

## 5B. Cross-Module Topic Jump Map & Practice Assets

| Core Interview Topic | Domain & Math | Excel Grid | PostgreSQL Query | Power BI / DAX | Live Scenario |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Data Conditioning** | [Mod 1 §3](/genpact-learner/modules/01-domain) | [Mod 2 §1](/genpact-learner/modules/02-excel) | [Mod 3 Q5, Q12](/genpact-learner/modules/03-sql) | [Mod 4 KPI #2](/genpact-learner/modules/04-powerbi) | [Mod 6 Scen #1](/genpact-learner/modules/06-scenarios) |
| **Retroactive vs. Incremental Rebate** | [Mod 1 §5.2](/genpact-learner/modules/01-domain) | [Mod 2 §3.2](/genpact-learner/modules/02-excel) | [Mod 3 Q11, Q15](/genpact-learner/modules/03-sql) | [Mod 4 KPI #3](/genpact-learner/modules/04-powerbi) | [Mod 7 Q6, Q16, Q21](/genpact-learner/modules/07-cheatsheet) |
| **Chargebacks (`CB-2026-014`)** | [Mod 1 §6.1–6.2](/genpact-learner/modules/01-domain) | [Mod 7 Q11](/genpact-learner/modules/07-cheatsheet) | [Mod 7 Q14](/genpact-learner/modules/07-cheatsheet) | [Mod 4 KPI #4](/genpact-learner/modules/04-powerbi) | [Mod 6 Scen #5](/genpact-learner/modules/06-scenarios) |
| **Tier-Drop Clawbacks (`$1,300`)** | [Mod 1 §6.3–6.6](/genpact-learner/modules/01-domain) | [Mod 2 §3.2](/genpact-learner/modules/02-excel) | [Mod 3 Q2, Q11](/genpact-learner/modules/03-sql) | [Mod 4 §5.2](/genpact-learner/modules/04-powerbi) | [Mod 6 Scen #2](/genpact-learner/modules/06-scenarios) |
| **2-Way / 3-Way Match (`$6,250`)** | [Mod 1 §8.1](/genpact-learner/modules/01-domain) | [Mod 2 §2.4](/genpact-learner/modules/02-excel) | [Mod 3 Q7, Q8, Q10](/genpact-learner/modules/03-sql) | [Mod 4 §5.3](/genpact-learner/modules/04-powerbi) | [Mod 6 §3.1](/genpact-learner/modules/06-scenarios) |
| **Duplicate Batches (`INV-2026-8809`)** | [Mod 1 §3.2](/genpact-learner/modules/01-domain) | [Mod 2 §1.3–1.4](/genpact-learner/modules/02-excel) | [Mod 3 Q13](/genpact-learner/modules/03-sql) | [Mod 4 §5.3](/genpact-learner/modules/04-powerbi) | [Mod 6 Scen #3](/genpact-learner/modules/06-scenarios) |

**Hands-On Practice Datasets (`practice_assets/`):**
- **PostgreSQL Seed & All 16 Queries:** [`practice_assets/novatech_postgres_seed.sql`](/genpact-learner/practice_assets/novatech_postgres_seed.sql)
- **Excel / Power BI Practice CSVs:** [`product_master.csv`](/genpact-learner/practice_assets/product_master.csv) · [`customer_master.csv`](/genpact-learner/practice_assets/customer_master.csv) · [`incentive_tiers.csv`](/genpact-learner/practice_assets/incentive_tiers.csv) · [`sap_invoices.csv`](/genpact-learner/practice_assets/sap_invoices.csv) · [`partner_pos_raw.csv`](/genpact-learner/practice_assets/partner_pos_raw.csv)
- **Interactive Browser Study App:** [`STUDY_COMPANION.html`](/genpact-learner/playground/rebate-simulator) (Quiz Runner, Math Checker, Flashcards & Rebate/Clawback Simulator)
---

## 6. Final Checklist Before You Walk In
- [ ] I can re-derive all four benchmarks in Section 4.5 without notes.
- [ ] I can clean `BATCH-2026-04A` / `BATCH-2026-04B` and name each quarantined row why.
- [ ] I can state the POS-vs-CIP handoff: POS certifies sales, CIP prices certified sales.
- [ ] I can run one Excel cleanse, one SQL join, and one KPI definition for each role.
- [ ] I have sat Module `07` timed, marked it, and re-drilled every miss type.
- [ ] I lead every interview answer with the dollar impact, then cause, fix, prevention.
End of index. Start at `/genpact-learner/modules/01-domain` on Day 1 - or Hour 1.
