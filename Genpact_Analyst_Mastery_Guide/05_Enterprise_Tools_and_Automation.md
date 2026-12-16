# Module 5 — Enterprise Ecosystem & Process Automation
## Salesforce CRM, SAP ERP, Power Automate, VBA & n8n Automation Bridge

> **Navigation:** [← Module 4: Power BI & KPIs](./04_PowerBI_and_KPIs.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | **Module 5: Enterprise Tools** | [Next: Module 6 — Scenarios & Interview Prep →](./06_Scenarios_RCA_and_Interview_Prep.md)

Owner context: NovaTech Electronics Inc. — Commercial IT hardware manufacturer
Role lens: B2B Channel Operations / POS & CIP (Channel Incentive Program) Analyst
Candidate profile: B.Tech CSE, already built automation with n8n + PostgreSQL + REST APIs

This module connects the work you already know — Excel conditioning, PostgreSQL
reconciliation, Power BI reporting — to the enterprise systems those files sit
between. At Genpact you will rarely own SAP or Salesforce. You will own the
data flow, the checks, the exception queue, and the audit trail around them.

All names, IDs, prices, and amounts below match the NovaTech Master Storyline ([00_INDEX_AND_STUDY_PLAN.md](./00_INDEX_AND_STUDY_PLAN.md)).

---

## Learning Objectives

By the end of this module you will be able to:

1. Trace one NovaTech transaction end to end across Salesforce, SAP, partner
   POS submission, PostgreSQL reconciliation, and Power BI — stating at each
   step which system is the system of record and which is only a copy.
2. Explain, in plain English, what Salesforce (front office) and SAP
   (back-office finance) each own, without confusing a CRM record with a
   billing document.
3. Map SAP objects — customer/material masters, sales orders, delivery and
   goods issue (PGI), billing documents, condition contracts, credit memos,
   and settlement runs — to SQL tables and Excel ranges you already use.
4. Use five interview-safe SAP phrases correctly, hook, line, and sinker,
   and avoid the five misstatements interviewers listen for.
5. Choose correctly between VBA macros, Power Automate, and Power Apps for
   a given POS/CIP automation task — and defend the choice on auditability,
   not just speed.
6. Present your n8n + PostgreSQL + REST API project as a direct precursor to
   enterprise workflow automation: webhook intake, tolerance gate, exception
   queue, human-in-the-loop approval, and an immutable audit log.
7. Quantify one automation win the way operations managers trust:
   "6 hours per week of manual Excel" becomes "a 5-minute event-driven
   pipeline with a tolerance gate and human approval" — with the control
   points named, not hand-waved.

---

## Section 1: How the Enterprise Stack Connects (End-to-End Architecture)

### 1.1 One sentence to remember

Salesforce records what was *agreed*. SAP records what was *billed and paid*.
Partner POS reports what was *sold through*. Excel and PostgreSQL prove
whether those three stories agree. Power BI shows the result.
Automation moves the work and raises the exception before a human is paged.

If you swap any two of those roles in an interview, you lose the room.
Keep them in that order.

### 1.2 The stack as a data-flow diagram

```text
                    FRONT OFFICE                     BACK OFFICE / MONEY
  ┌─────────────────────────────────┐      ┌──────────────────────────────────┐
  │        SALESFORCE (CRM)         │      │              SAP (ERP)           │
  │  Agreements, accounts, cases   │      │  Orders, PGI, billing, credit    │
  │  CON-NIT-2026, CB-2026-014 case │----->│  memos, rebate accrual/settlement│
  └────────────────┬────────────────┘      └──────────────┬───────────────────┘
                   │ contract terms,                      │ sap_invoices,
                   │ approved prices                      │ wholesale billing
                   │                                      │ $350.00 x 100
                   ▼                                      ▼
  ┌──────────────────────────────────────────────────────────────────────────┐
  │              PARTNER POS PORTAL / EDI  (sell-through evidence)           │
  │  Apex CUST-101, Metro CUST-102, Vertex CUST-103, Horizon CUST-104       │
  │  Batch files due 5th of month: BATCH-2026-04A / BATCH-2026-04B           │
  └──────────────────────────────┬───────────────────────────────────────────┘
                                 │ reported_qty, reported_unit_price,
                                 │ end_buyer_id, tx_date
                                 ▼
  ┌──────────────────────────────────────────────────────────────────────────┐
  │          EXCEL & PostgreSQL  CONDITIONING / RECONCILIATION               │
  │  partner_pos_submissions  JOIN  sap_invoices  JOIN  product_master       │
  │  Clean case/whitespace/dates/UoM, de-dupe batch, 3-way price/qty check   │
  └──────────────────────────────┬───────────────────────────────────────────┘
                                 │ validated net sales, variances, exceptions
                                 ▼
  ┌──────────────────────────────────────────────────────────────────────────┐
  │                 POWER BI GOVERNANCE  (one governed number)               │
  │  Q1 Apex net eligible sales $120,000.00 | CIP-2026-Q1 tier 6.0%           │
  │  SLA adherence, chargeback exposure, clawback watchlist                  │
  └──────────────────────────────┬───────────────────────────────────────────┘
                                 │ alert / exception queue
                                 ▼
  ┌──────────────────────────────────────────────────────────────────────────┐
  │     AUTOMATION LAYER  Power Automate / VBA / n8n + REST APIs + webhooks  │
  │  Ingest -> validate -> tolerance gate -> Teams/email alert -> approval   │
  │  Human approves BEFORE any SAP credit memo is released                   │
  └──────────────────────────────────────────────────────────────────────────┘

  MONEY FLOW (reverse of the POS evidence flow):
  NIT University pays Apex $300.00/unit  ->  Apex claims $50.00/unit gap
  -> NovaTech issues Apex a $5,000.00 Credit Memo in SAP  (CB-2026-014)
  -> NovaTech net revenue on that lot = $30,000.00, not $35,000.00
```

Read the diagram twice: once top-down for *data* (agreement flows right and
down into evidence and reporting), once bottom-up in the money note for
*value* (the end buyer's payment is what triggers the distributor's claim
back to NovaTech).

### 1.3 System-of-record rules (say these out loud in interviews)

| Question | System of record | NOT the system of record |
|---|---|---|
| What price did NIT agree? | Salesforce contract `CON-NIT-2026` ($300.00 for `SKU-NT-202`) | The partner's Excel POS file |
| What did NovaTech bill Apex? | SAP billing document in `sap_invoices` ($350.00 wholesale) | The Power BI tile |
| What did Apex say it sold? | Partner POS submission (`partner_pos_submissions`) | SAP — SAP never sees sell-through |
| What is the agreed Q1 rebate? | `incentive_tiers` for `CIP-2026-Q1` applied in reconciliation | A manually typed Excel accrual |
| Was the exception handled? | Salesforce Case + PostgreSQL audit log | A sent email nobody tracked |

### 1.4 Worked walkthrough — one transaction, five systems

Transaction: **Apex Distributors (`CUST-101`) sells 100 units of
`SKU-NT-202` (UltraView 27" 4K Monitor) to NIT University (`END-901`)
under `CON-NIT-2026`. Chargeback `CB-2026-014` = $5,000.00 Credit Memo.**

Step 1 — Salesforce: the agreement exists before any unit moves.
`CON-NIT-2026` runs 2026-01-01 to 2026-12-31. It sets the NIT contract
price for `SKU-NT-202` at $300.00/unit (and `SKU-NT-101` at $850.00/unit).
Account `CUST-101` Apex Distributors, Tier-1 National, North region, is
linked to this contract. Nothing has been billed yet. Salesforce owns the
*promise*, not the money.

Step 2 — SAP sell-in: Apex buys the lot from NovaTech.
SAP creates the customer master entry for `CUST-101`, the sales order, and
the delivery. On goods issue (PGI) the units leave NovaTech stock, and the
billing document lands in `sap_invoices` at wholesale:
100 units x $350.00 = $35,000.00. This is *sell-in* — NovaTech sold to a
distributor, not yet to NIT. Confusing sell-in with sell-through is the
single most common POS-analyst error.

Step 3 — Apex sells through to NIT and files the claim.
Apex sells the 100 units to NIT University at the contracted $300.00/unit
= $30,000.00. Apex has paid NovaTech $35,000.00 but can only realise
$30,000.00 from the end buyer under the contract. The $50.00/unit gap is
legitimate — it is the whole point of a contracted end-user price — so
Apex files chargeback `CB-2026-014`:
($350.00 − $300.00) x 100 units = $5,000.00, claimed as a Credit Memo.

Step 4 — POS Portal / EDI evidence arrives.
Apex submits its monthly POS batch (due the 5th) reporting the 100 units,
`SKU-NT-202`, end buyer `END-901`, at $300.00. This file is *evidence*, not
truth. Metro (`CUST-102`) submits late and messy; Horizon (`CUST-104`)
once submitted `INV-2026-8809` twice in `BATCH-2026-04A` and
`BATCH-2026-04B`. The portal accepts files; it does not validate value.

Step 5 — Excel & PostgreSQL conditioning and reconciliation.
Raw POS rows are cleaned (trim/case-fold names, parse dates like
14/04/2026, convert "1 Box (10)" pack units, split "QTY: 5 pcs"), then
joined: `partner_pos_submissions` to `sap_invoices` on partner + SKU +
invoice, and to `product_master` for the approved contract price.
For `CB-2026-014` the check is exact: reported end price $300.00 equals
approved $300.00, quantity 100 ties to the SAP billing quantity, contract
`CON-NIT-2026` is in validity. Variance = $0.00. Claim passes the gate.

Step 6 — SAP issues the Credit Memo (after approval, Step 8).
Because the claim is approved, SAP posts a $5,000.00 Credit Memo to Apex
in favour of the customer, referencing the original billing document.
NovaTech's net revenue on this lot is now $30,000.00. The distributor's
margin gap is funded by NovaTech by design — that is what a contract
price means. Note this is *not* the CIP rebate: the Q1 rebate on Apex's
$120,000.00 net eligible sales is a separate $7,200.00 retroactive payout
at Tier 3 (6.0%). Two money flows, two approvals, never net them in one
Excel cell.

Step 7 — Power BI governance shows the governed picture.
Power BI does not create the numbers; it publishes the reconciled ones:
Apex Q1 net eligible sales $120,000.00, Tier 3 at 6.0%, chargeback
`CB-2026-014` approved at $5,000.00, POS submitted on time against the
5th-of-month SLA. Anyone opening the dashboard sees the same $120,000.00
that PostgreSQL computed — no private spreadsheet variants.

Step 8 — Automation raises the alert and routes the approval.
The reconciliation job fires on POS ingest (webhook / scheduled flow).
`CB-2026-014` passes with $0.00 variance, so the automation posts a
ready-for-approval notification to the approver queue with the audit
packet: contract, SAP billing reference, POS lines, match result.
A human approves. Only then is the Credit Memo released in SAP.
Contrast Vertex (`CUST-103`): it claimed a $280.00 contract price —
($350.00 − $280.00) x 100 = $7,000.00 one hundred units instead of the
approved ($350.00 − $300.00) x 100 = $5,000.00. The gate flags a
$2,000.00 overclaim, the flow blocks auto-approval, and the case goes to
a human. Same pipeline, opposite outcome — that is the control working.

The lesson of the walkthrough: no single system "did" the $5,000.00.
Salesforce authorised the price, SAP billed and credited, POS evidenced
the sell-through, PostgreSQL proved the match, Power BI governed the
story, and automation made sure a human saw the packet before money moved.

---

## Section 2: Salesforce (CRM) Essentials for POS & CIP Analysts

### 2.1 Plain-English purpose

Salesforce is NovaTech's front-office memory for *relationships and
agreements*. SAP cannot tell you that NIT University is entitled to
$300.00 on `SKU-NT-202`, that Apex is Tier-1 National, or that a dispute
has been open for nine days against an SLA. Salesforce can.

For Channel Ops, Salesforce answers three questions: Who is the partner
and what did we promise them? What program are they enrolled in? Is any
dispute about money still open, and who owns it?

It does **not** hold the payable. A Salesforce amount is a negotiated
expectation until SAP bills it and PostgreSQL reconciles the POS proof.

### 2.2 The 5 core objects — NovaTech cheat table

| Object | Plain English | NovaTech example | What the POS/CIP analyst does with it |
|---|---|---|---|
| `Account` | The company record | Apex Distributors `CUST-101`, Tier-1 National, North; also NIT University `END-901` as end-buyer account | Confirms partner identity, tier, region, SLA due day 5 before trusting any POS file name variant such as `"  metro   wholesale "` |
| `Opportunity` | A live commercial motion | Renewal of `CON-NIT-2026` with NIT University ahead of its 2026-12-31 expiry; or Apex Mart `CON-AM-2026` (valid to 2026-06-30) | Tracks pipeline and expiry risk; an expired contract price must never auto-approve a chargeback |
| `Contract` | The signed price promise | `CON-NIT-2026`: `SKU-NT-202` at $300.00, `SKU-NT-101` at $850.00, valid 2026-01-01 to 2026-12-31 | Source of the approved price used in every chargeback and POS price check |
| `Case` | A tracked problem with an owner and a clock | Dispute Case for `CB-2026-014` ($5,000.00 Apex/NIT claim); Vertex overclaim case ($7,000.00 claimed vs $5,000.00 approved, $2,000.00 short-paid) | SLA-tracked escalation: status, owner, due date, next action — no dispute lives in email |
| `Campaign` | The program enrolment wrapper | `CIP-2026-Q1` with tiers T1 Bronze 2.0%, T2 Silver 4.0%, T3 Gold 6.0% | Enrols partners (e.g. Apex at Tier 3 on $120,000.00 Q1 net sales) and defines the rebate rules SAP accrues against |

### 2.3 How the three recurring Salesforce motions work

**Business requests.** A partner or sales rep raises a structured request
— a price exception, a contract extension, a POS format change. In
Salesforce this lands as a Case or request record linked to the Account,
not as a forwarded spreadsheet. For Channel Ops the rule is: if it is not
on the Account/Contract record, it did not happen. Metro Wholesale
(`CUST-102`) asking for messy-file leniency by email changes nothing
systemically; the same ask on the Metro Account, with an owner and a due
date, is auditable.

**Program enrollments.** When `CIP-2026-Q1` launches, enrolment is a
Campaign membership on each Account: Apex `CUST-101`, Metro `CUST-102`,
Vertex `CUST-103`, Horizon `CUST-104`. Enrolment is what makes a partner
eligible for settlement at all. A partner selling $55,000.00 in Q1 (Metro's
figure) only earns the Tier 2 Silver 4.0% accrual of $2,200.00 because
enrolment + `incentive_tiers` rules exist before the quarter ends. You
cannot retro-enrol your way out of a missed quarter in an audit.

**SLA-tracked dispute escalations.** `CB-2026-014` becomes a Case the
moment the $5,000.00 claim is disputed or routed for verification. The
Case carries: Account `CUST-101`, related Contract `CON-NIT-2026`,
claimed amount, approved amount, variance ($0.00 for Apex; $2,000.00 for
the Vertex variant), owner, priority, and due date tied to the partner's
monthly rhythm (POS due the 5th). Status moves
Open -> Working -> Pending Partner -> Escalated -> Resolved, and every
move is timestamped. That timestamp trail is exactly what an automation
audit log replicates in Section 4 — same discipline, different tool.

Interview line that lands: "Salesforce is where the promise and the
dispute live; my reconciliation is where the promise gets proven against
SAP billing and partner POS before finance pays it."

---

## Section 3: SAP (ERP) Essentials — Sound Fluent Without Years of SAP Hands-On

### 3.1 Plain-English explanation

SAP is NovaTech's financial system of record — the ERP. If money moved,
SAP has a document for it: an order, a delivery, a billing document, a
credit memo, a settlement. Salesforce can promise $300.00; only SAP can
bill $350.00, credit $50.00 back, and accrue a rebate liability that
finance can audit.

You do not need to configure SAP. You need to *read* its documents the way
you read tables: every SAP object below already has a twin in the
PostgreSQL schema from Module 3 or a range in your Excel workbook.

### 3.2 Core SAP objects translated to SQL / Excel mental models

| SAP object / concept | What it means in business words | Your SQL / Excel twin |
|---|---|---|
| Customer Master | The governed record for who Apex is: `CUST-101`, tier, region, billing terms | `customer_master` table; the partner-name lookup that resolves `"  metro   wholesale "` to `CUST-102` |
| Material / Product Master | The governed record for what is sold: `SKU-NT-202`, prices, COGS $220.00, active flag `Y` | `product_master` table; the price source for every VLOOKUP/XLOOKUP check |
| Sales Order | NovaTech accepts Apex's order to buy 100 x `SKU-NT-202` | One row-group in `sap_invoices` before billing; the "PO" side of the match |
| Delivery / Goods Issue (PGI) | Stock physically leaves; revenue event starts; the "GR" evidence | The quantity/date authority — PGI quantity is what POS and billing are checked against |
| Billing Documents / Invoices | The legal claim for $35,000.00 (100 x $350.00 wholesale); may be blocked/released | `sap_invoices` rows (`SALE`), `invoice_date`, `unit_wholesale_price` |
| Condition Contracts / Rebate Accruals | SAP estimates the rebate owed during the quarter under `CIP-2026-Q1` tiers | `incentive_tiers` + an accrual column: Apex $120,000.00 at 6.0% accrues $7,200.00 retroactively |
| Credit Memo / Debit Memo | Credit Memo `CB-2026-014` gives Apex $5,000.00 back; a Debit Memo charges money back (e.g. a clawback billed to the partner) | A negative `SALE` / `RETURN` adjustment row referencing the original billing document — never an edited cell |
| Settlement Run | The periodic batch that turns accruals into an actual payout/credit per partner tier | The quarterly job that pays Apex $7,200.00 (retroactive) — and the run that would wrongly pay $4,200.00 if someone applied incremental brackets |

Two translations worth memorising:

- **Accrual is an estimate; settlement is the payment.** Finance books an
  accrual as sales happen so the quarter is not overstated. The settlement
  run at quarter-end pays the *entitled* amount. Apex illustrates the
  trap: retroactive (all-dollar) entitlement is $120,000.00 x 6.0% =
  $7,200.00, but incremental (marginal-bracket) maths gives
  ($50,000.00 x 2.0%) + ($50,000.00 x 4.0%) + ($20,000.00 x 6.0%) =
  $4,200.00. The $3,000.00 gap is a *rule* difference, not an arithmetic
  slip. An analyst who cannot state which basis `CIP-2026-Q1` uses will
  "reconcile" to the wrong number with perfect confidence.
- **Clawbacks are Credit/Debit Memo logic after payout.** Apex returned
  50 x `SKU-NT-202` at $350.00 = $17,500.00 on May 2, after the $7,200.00
  payout. Revised net sales $102,500.00 stay Tier 3, revised entitlement
  $6,150.00, clawback due $1,050.00. Metro's is harsher: $55,000.00 paid
  at 4.0% = $2,200.00, a $10,000.00 return drops it to $45,000.00 / Tier 1
  at 2.0% = $900.00, clawback $1,300.00 — not 4% x $10,000.00 = $400.00.
  Tier recomputation, not return-times-rate, is the SAP settlement logic.

### 3.3 Five phrases that make you sound fluent

1. "Has the PGI posted for that delivery, or are we looking at an open
   delivery quantity?" — Shows you know goods issue, not the invoice, is
   the physical truth. PGI posted means stock and COGS have moved.
2. "The billing document is released for the $5,000.00 credit memo
   referencing the original invoice — not a free-standing adjustment."
   — Credit memos cite their origin billing document. Auditors ask for
   that reference first.
3. "During the quarter we accrue under the condition contract; the
   settlement run pays the entitled amount at tier." — Accrual vs
   settlement in one line, with `CIP-2026-Q1` Tier 3 at 6.0% behind it.
4. "Sell-in is the SAP billing at $350.00 wholesale; sell-through is the
   partner POS at the $300.00 contract price. The $50.00 gap is the
   chargeback, `CB-2026-014`." — Sell-in vs sell-through, priced exactly.
5. "Show me the variance decomposition — quantity versus price."
   — The 3-way match habit: PO 100 x $950.00 = $95,000.00, GRN 95 intact,
   invoice `INV-2026-8805` 100 x $965.00 = $96,500.00, approved payable
   95 x $950.00 = $90,250.00, blocked variance $6,250.00. SAP-literate
   analysts decompose; juniors just say "it doesn't match."

### 3.4 Common interview pitfalls (and the fix)

| Pitfall | Why it fails you | Say instead |
|---|---|---|
| "Salesforce billed Apex $35,000.00" | Billing is SAP's job; Salesforce holds the contract | "SAP billed $35,000.00 at wholesale under the `CON-NIT-2026` terms recorded in Salesforce" |
| Calling POS sell-through "sales" without qualifier | Mixes $350.00 sell-in with $300.00 sell-through; every total after that is wrong | Always qualify: sell-in (SAP) vs sell-through (POS) vs net eligible (reconciled) |
| Using invoice date as the sales date | Period cut-off errors; PGI/billing dates drive recognition | "Which date — PGI, billing, or POS `tx_date`? They land in different periods" |
| Treating the $5,000.00 chargeback and the $7,200.00 rebate as one payout | Two programs, two approvals, two SAP flows; netting them hides both controls | Name them separately every time: `CB-2026-014` credit memo vs `CIP-2026-Q1` Tier 3 settlement |
| Editing the "SAP number" in Excel to make it tie | Destroys the audit trail; SAP is never edited downstream | "I correct the POS staging copy and leave an exception note; SAP changes only via its own memo documents" |

---

## Section 4: Process Automation & Continuous Improvement

### 4.1 Decision matrix — VBA vs Power Automate vs Power Apps

| Dimension | VBA Macros (Excel) | Microsoft Power Automate | Microsoft Power Apps |
|---|---|---|---|
| Best at | Transforming one workbook on one desktop: split, clean, pivot | Moving work between systems on a trigger: file arrives, email due, approval needed | Structured human intake: a form with validation instead of a free-form email |
| POS/CIP use case | Auto-splitting a partner Excel template into one sheet per SKU/partner; cleaning `"QTY: 5 pcs"` and `"1 Box (10)"` inside the workbook | SLA reminders (POS due the 5th), Teams/email alerts on variance, routing `CB-2026-014` packet for approval | Exception intake form for chargebacks: partner, contract, claimed price, evidence upload — replaces inbox archaeology for Vertex-style $280.00 claims |
| Runs when | A human opens the file and clicks Run | An event fires: file lands, row inserted, schedule hits | A human opens the app and submits |
| Audit trail | Weak — depends on the macro author's discipline; version chaos across desktops | Strong — run history, who approved what, timestamps per step | Strong — every submission is a structured record with owner and status |
| Scaling | One analyst, one laptop; breaks silently on a new column | Scales across teams, SharePoint, Teams, mail, approvals | Scales intake; the data still needs a reconciliation pipeline behind it |
| Failure mode | Silent wrong total at 2 a.m.; nobody knows the macro ran | Over-automating before the rules are clean (automating mess) | A beautiful form feeding unvalidated data into the same dirty table |
| Choose it when | The task is *inside* a workbook and the owner is one analyst | The task is *between* systems and needs a trigger, alert, or approval | The task is *collecting* exceptions from many humans consistently |

Rule of thumb for interviews: **VBA transforms, Power Automate moves,
Power Apps collects.** Mature teams use all three in that order — a form
collects the claim, a flow moves it, a macro (or better, SQL) transforms
the evidence. And none of them replace the tolerance gate in 4.2.

### 4.2 The Candidate Competitive Bridge (n8n -> Genpact automation)

Your Project 1 architecture — **n8n + webhooks + REST APIs + PostgreSQL +
audit logs** — is not a side hobby to apologise for. It is the same shape
as enterprise workflow automation, with different brand names on the boxes:

| Your Project 1 component | Enterprise equivalent at NovaTech/Genpact | What stays identical |
|---|---|---|
| n8n workflow (trigger -> nodes -> action) | Power Automate flow (trigger -> actions -> approval) | Event-driven steps, branching on conditions, retry-safe runs |
| Webhook intake endpoint | POS Portal / EDI file-arrival event; Power Apps form submit | Work starts because something *happened*, not because a human remembered |
| REST API calls (GET/POST JSON) | Calling staging services / reading SAP & Salesforce extracts via API or file | Contract-first payloads; you validate shape before you trust content |
| PostgreSQL staging tables with audit columns | `partner_pos_submissions` + `sap_invoices` reconciliation schema | Raw copy preserved, cleaned copy versioned, every row traceable to batch/source |
| Audit log table (who/what/when/result) | Salesforce Case history + flow run history + approval record | An exception can be replayed months later and still make sense |

The translation sentence for interviews: "I built event-driven intake
with a database-backed audit trail and an approval gate. In the enterprise
stack that pattern runs as Power Automate over PostgreSQL staging, with
Salesforce Cases as the human-facing audit record and SAP postings only
after approval." Same engineering, enterprise nouns.

That is also Genpact's continuous-improvement culture in one pattern.
Lean automation there does not mean "fewer humans at any cost." It means:
remove the repetitive copying, keep the judgement. The analyst stops
retyping Metro's messy file for six hours a week and starts reviewing
only the exceptions a tolerance gate could not clear — Horizon duplicate
batches, Vertex $2,000.00 overclaims, tier-drop clawbacks. Automation
absorbs the volume; expertise absorbs the variance.

### 4.3 Before vs After — the comparison interviewers remember

| | Before automation (manual Excel) | After automation (event-driven pipeline) |
|---|---|---|
| Trigger | Analyst remembers POS is due on the 5th and goes hunting for files | POS file arrival fires a webhook/flow; the 5th-of-month SLA is a scheduled check as backstop |
| Intake | Download 4 partner files; copy-paste into one workbook; 6 hrs/week of reformatting | Files land in staging (`partner_pos_submissions`) untouched; raw batch preserved (`BATCH-2026-04A` vs `BATCH-2026-04B`) |
| Conditioning | Manual find/replace for `"  metro   wholesale "`, `"sku-nt-202"`, `14/04/2026`, `"QTY: 5 pcs"` | Deterministic clean rules run once, versioned: trim/case-fold, date parse, pack-UoM conversion (`"1 Box (10)"` -> 10 only when mapped, flagged when SKU is `SKU-NT-999` unmapped) |
| Reconciliation | VLOOKUP chains rebuilt monthly; Apex $120,000.00 Q1 net re-typed per audience | One SQL join: POS vs `sap_invoices` vs `product_master` approved prices; Power BI publishes the single governed result |
| Control gate | Analyst eyeballs totals; Vertex $7,000.00 claim vs $5,000.00 approved can slip into a payment run | **Tolerance gate:** price variance $0.00 and qty tied -> `CB-2026-014` passes at $5,000.00; variance > tolerance -> blocked, exception record created, no auto-approval |
| Human role | Human does everything, including the typing | **Human-in-the-loop:** approver sees the packet (contract, SAP billing ref, POS lines, variance) and releases the SAP Credit Memo |
| Alerting | "Did anyone email Metro?" — POS late past the 5th discovered by accident | Teams/email SLA reminder fires before the 5th; breach opens a Salesforce Case automatically |
| Duplicate defence | Horizon `INV-2026-8809` (20 x `SKU-NT-305` at $90.00) double-counted if both batches are pasted | Idempotency key on partner + invoice + batch content; second submission flagged, not double-paid — 5-minute pipeline, zero double-count |
| Audit trail | A workbook named `final_v7_REAL.xlsx` | Every run logged: source batch, rows in/out, variances, approver, SAP memo reference |
| Analyst time | ~6 hours/week on copying and cleaning | ~5 minutes of pipeline runtime; analyst time moves to exceptions and RCA (Module 6) |

Notice what did *not* change: the business rules. Approved price is still
$300.00, wholesale is still $350.00, Tier 3 is still 6.0% retroactive,
the SLA is still the 5th. Automation changed *who applies the rules and
how provably* — that is the Genpact pitch, and it is why a CSE candidate
with n8n/PostgreSQL depth is a fit rather than a detour.

### 4.4 How to answer "So what would you automate first?"

1. **Intake integrity first.** Webhook/form-based POS submission with
   batch IDs and duplicate detection. Kills the Horizon double-upload
   class of error before reconciliation even starts.
2. **The tolerance gate second.** Price and quantity checks against
   `product_master` contract prices and `sap_invoices`, with variance
   decomposition (price vs quantity) on every failure — the Vertex
   $2,000.00 overclaim is the poster case.
3. **Approval routing third.** Human-in-the-loop release of credit memos
   and settlement exceptions, logged against the Salesforce Case.
4. **SLA nudges last.** Reminders are cheap once the data above is
   trustworthy; automating reminders on dirty data just sends polite
   wrong emails faster.

Never lead with a dashboard. Lead with intake, gate, approval — then the
Power BI layer has something governed worth showing.

### 4.5 Automation guardrails — what never gets auto-approved

Automation earns trust by refusing certain work, not only by speeding
the rest. Name these refusals in interviews; they separate an engineer
who can build a flow from an operations analyst who can run one.

1. **No auto-release of money on a failed gate.** Vertex claiming
   $280.00 against an approved $300.00 contract price stops the flow.
   The $2,000.00 shortfall is a Case decision, never a rounding setting.
2. **No silent overwrite of raw POS.** `BATCH-2026-04A` and
   `BATCH-2026-04B` both stay in staging. Horizon `INV-2026-8809`
   submitted twice is flagged by idempotency key, not deleted quietly.
3. **No unmapped data passes through.** `SKU-NT-999` on a Vertex row or
   `"1 Box (10)"` without a confirmed pack conversion routes to an
   exception queue. Guessing a UoM is how quantities inflate.
4. **No settlement without a stated basis.** Retroactive $7,200.00 and
   incremental $4,200.00 cannot both be "the system number." The flow
   stamps the `CIP-2026-Q1` rule applied onto every settlement record.
5. **No approval without the packet.** The approver sees contract,
   SAP billing reference, POS lines, and variance decomposition before
   releasing a Credit Memo — the same packet described in Step 8.
6. **Every run is replayable.** Raw batch, clean rules version, match
   result, approver identity, and SAP document reference persist in the
   audit log. If finance asks in August about a May clawback — Apex
   $1,050.00 or Metro $1,300.00 — the answer is a query, not a memory.

These guardrails are the continuous-improvement mindset in operational
form: make the right path fast, make the wrong path visibly hard, and
keep a human signature on the money.

---

## End-of-Module Summary

- Salesforce owns promises (Account, Opportunity, Contract `CON-NIT-2026`,
  Case `CB-2026-014`, Campaign `CIP-2026-Q1`); SAP owns money (billing
  $35,000.00, Credit Memo $5,000.00, accrual and settlement runs).
- POS is evidence, PostgreSQL/Excel is proof, Power BI is governance.
  `CB-2026-014` passes at $0.00 variance; Vertex's $280.00 claim fails by
  $2,000.00. Same gate, opposite outcomes.
- Retroactive vs incremental is a $3,000.00 rule difference on Apex's
  $120,000.00 ($7,200.00 vs $4,200.00). State the basis before the number.
- VBA transforms, Power Automate moves, Power Apps collects. Your n8n +
  webhook + REST + PostgreSQL + audit-log stack is the same architecture
  with enterprise labels — say so, with the mapping table ready.
- Automation target state: 6 hrs/week manual Excel -> 5-minute
  event-driven pipeline, tolerance-gated, human-approved, fully audited.

---

**Navigation:** [← Module 4: Power BI & KPIs](./04_PowerBI_and_KPIs.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | [Next: Module 6 — Scenarios, RCA & Interview Prep →](./06_Scenarios_RCA_and_Interview_Prep.md)
