# Module 6: Case Scenarios, RCA, Behavioral & Resume Defense
## Root-Cause Analysis, 10 Exception Scenarios, Resume Defense & HR Fitment

> **Navigation:** [← Module 5: Enterprise Tools & Automation](./05_Enterprise_Tools_and_Automation.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | **Module 6: Scenarios & Interview Prep** | [Next: Module 7 — Cheatsheet & Mock Test →](./07_Quick_Revision_Cheatsheet_and_Mock_Test.md)
>
> **Prerequisites:** Modules 1–5 (Sell-In vs. Sell-Out, SAP, POS, Chargebacks, Incentives, 3-Way Match, Excel/SQL/Power BI)

All partners, SKUs, invoices, batches, contracts and amounts in this module follow the canonical NovaTech Reference Card in [00_INDEX_AND_STUDY_PLAN.md](./00_INDEX_AND_STUDY_PLAN.md). If a number in an interview room differs from the contract/reference sheet, the master record wins — say so, show your check, and do not improvise a new figure.

---

## Module Header and Learning Objectives

### Why this module exists
Daily commercial-operations work is not clean reporting. It is exceptions: a late file, an unmapped SKU, a duplicate invoice, a disputed payout, a price someone insists is right. Interviewers for Commercial Operations / Business Analyst roles do not hire for reciting definitions. They give you a messy situation and watch how you contain damage, prove what happened in data, communicate without escalating a partner, and prevent recurrence.

This module turns the NovaTech storyline you already know into spoken, structured answers: triage first, arithmetic second, blame never, control last.

### Learning objectives
By the end of **Module 6**, you will be able to:

1. Run a 5-Whys analysis to a systemic root cause — not a person — using the Metro Wholesale (`CUST-102`) / `BATCH-2026-04A` repeated-validation failure as the worked example.
2. Build an Ishikawa (fishbone) diagram in ASCII across People, Process, Technology/Data, Policy/Contract, and Partner Behavior, for a sudden 35% spike in distributor chargeback disputes, with a NovaTech cause on every branch.
3. Handle all **10 exception scenarios** with the same repeatable 5-part playbook: Interviewer Intent; Immediate Triage and Containment; Root-Cause and Data Verification (exact Excel/SQL/SAP check); Resolution and Stakeholder Communication (exact framing); and a Preventive Control.
4. Defend your **3 resume projects** (`n8n` Invoice Reconciliation, 60k-row Quick-Commerce SLA Leakage, Competitor Pricing Intelligence) and **Rannlab internship** with crisp STAR scripts and handle HR/fitment probes cleanly.
5. Re-perform, out loud and without notes, the canonical money maths:
   - Apex (`CUST-101`) Q1 net eligible sales $120,000.00; retroactive Gold payout $120,000 x 6.0% = $7,200.00.
   - Incremental alternative: $1,000 + $2,000 + $1,200 = $4,200.00; rule-misapplication risk $7,200 - $4,200 = $3,000.00.
   - Chargeback `CB-2026-014`: ($350.00 - $300.00) x 100 = $5,000.00.
   - Vertex overclaim: $7,000.00 claimed vs. $5,000.00 approved; $2,000.00 rejected/short-paid.
   - Post-payout return, Case A: 50 x `SKU-NT-202` x $350.00 = $17,500.00; revised net $102,500.00; revised entitlement $6,150.00; clawback $7,200.00 - $6,150.00 = $1,050.00.
   - Tier-Drop Clawback, Case B (Metro, `CUST-102`): paid $2,200.00 (4.0% x $55,000.00); return $10,000.00; revised net $45,000.00 at Bronze 2.0% = $900.00; clawback $2,200.00 - $900.00 = $1,300.00. Note: NOT 4.0% x $10,000.00 = $400.00. Tier re-rating is the point.
5. Quote the canonical messy-POS facts on demand:
   - `INV-2026-8802`: `"  metro   wholesale "`, `"sku-nt-202"`, `"14/04/2026"`, `"QTY: 5 pcs"`, `"350"` — whitespace/case/date/qty text.
   - `INV-2026-8803`: Vertex, `SKU-NT-999`, `"Apr 04, 26"`, `"1 Box (10)"`, `"$900"` — unmapped SKU + pack-UoM trap.
   - `INV-2026-8804`: Metro, `SKU-NT-409`, `2026-04-08`, `-4`, $110.00 — return submitted after the 5th (SLA late).
   - `INV-2026-8809`: Horizon (`CUST-104`), `SKU-NT-305`, 20 units, $90.00, submitted twice — `BATCH-2026-04A` 10:00 and `BATCH-2026-04B` 16:30.
6. Name controls in SAP/Excel/SQL terms an interviewer can audit: uniqueness checks on invoice/batch, SKU master-match rate, SLA ageing, tier re-computation after returns, and contract-price validation against `CON-NIT-2026` / `CON-AM-2026` / `CON-EDU-2026`.

### The answer template (use it every time)
Interviewer Intent -> Step 1 Triage -> Step 2 Verify -> Step 3 Resolve ->
Step 4 Prevent. Keep each step 20-40 seconds spoken. Lead with the containment action, then the proof, then the money, then the control. Never open with an apology narrative or a guess about the partner's motive.

### Golden rules for every scenario
- Freeze the money before you debate the reason: hold payout/credit, do not reverse a settled item on a phone claim.
- One source of truth per fact: SAP for sell-in, validated POS for sell-through, contract master for price, incentive table for tier.
- Recompute from line level. Totals that "look right" hide the duplicate invoice and the wrong-tier clawback.
- Separate three buckets in every dispute: timing/cutoff, genuine error, and unmapped/unapproved data. Most NovaTech exceptions are one of each.
- Close the loop in writing: what was held, what was proved, what will be paid/adjusted by when, and what control changes next cycle.

---

## Section 1: Root-Cause Analysis Frameworks for Commercial Ops

RCA is not post-mortem theatre. In commercial operations it answers one question for Finance, Sales, and the partner: what systemic change stops this exception costing money next month? Two frameworks cover 90% of interview prompts. Use 5-Whys for a single chain of failure. Use Ishikawa when causes are parallel and unknown — e.g., a spike across partners.

### 1.1 The 5-Whys Framework — Worked Example: Metro Wholesale

Problem statement (say it precisely): Metro Wholesale (`CUST-102`, Tier-2 Regional, South, SLA due the 5th) Q1 POS batch `BATCH-2026-04A` failed validation repeatedly — the same file was rejected, resubmitted and re-rejected instead of clearing once.

Why 1 — Why did `BATCH-2026-04A` fail validation? Because lines carried unclean and unmappable values, e.g. partner name `"  metro   wholesale "`, SKU `"sku-nt-202"`, date `"14/04/2026"`, quantity `"QTY: 5 pcs"`, price `"350"` in `INV-2026-8802`, and a return `INV-2026-8804` (`SKU-NT-409`, qty -4, $110.00) submitted 2026-04-08, after the 5th-of-month SLA. Check: raw POS extract, COUNT of rows failing TRIM/UPPER/SKU-match; no line is "mostly clean" — validation is per-row.

Why 2 — Why did Metro submit unclean values in the first place? Because Metro generated POS from a local spreadsheet template, not the NovaTech template: free-text qty, DD/MM/YYYY dates, lower-case SKUs, leading/trailing spaces in names, and embedded units ("pcs", "Box"). Check: compare Metro column headers/types vs. the template spec; diff `INV-2026-8802` raw fields vs. canonical types in `partner_pos_submissions` (DATE, INT, NUMERIC, VARCHAR SKU).

Why 3 — Why was Metro still on an outdated local template in Q1? Because the template had been revised (SKU master, date format, UoM rules) but the revision was never re-onboarded to `CUST-102`. Metro entered the quarter on the old manual, so every submission reproduced the same defects. A one-off correction cannot fix a standing instruction error. Check: template version log / email thread; date of last partner acknowledgement vs. date of spec change; no signed re-onboarding record.

Why 4 — Why was there no MDM onboarding check to catch this? Because Master Data Management onboarding was a manual, one-time setup: partner name/SKU mapping was created at go-live and never re-validated when the template or product master changed. There was no check that `"  metro   wholesale "` resolves to `CUST-102`, that `"sku-nt-202"` resolves to `SKU-NT-202`, or that a new/unmapped code such as `SKU-NT-999` (cf. `INV-2026-8803`) is quarantined before it reaches validation — so dirty master data entered every batch downstream. Check: `customer_master` / `product_master` match report for `BATCH-2026-04A`; count unmatched SKUs; MDM change log for Q1.

Why 5 (root cause) — Why did the system allow a known-bad file to cycle? Because there was no pre-submission validation rule at partner or NovaTech intake: no schema check (types, date format, qty sign/UoM), no SKU/partner master-match gate, and no SLA warning before the 5th. Errors were discovered after submission, returned for full resubmission, and reintroduced because the source template was unchanged. Each cycle burned days, pushed Metro past SLA (cf. `INV-2026-8804` on the 8th), and delayed incentive/chargeback processing that depends on clean POS. That is systemic: outdated partner template + missing MDM onboarding check + no pre-submission validation rule.

Root-cause statement (interview-ready sentence): "Metro's repeated `BATCH-2026-04A` failures were not a typing error. Root cause: Metro was working to an outdated template, MDM had no re-onboarding/master-match check to force the new template, and intake had no pre-submission validation — so identical defects re-entered every cycle until those three controls were fixed."

Countermeasures mapped to each Why (do not stop at Why 5):
- Why 1-2: issue locked NovaTech template (dropdown partner/SKU, YYYY-MM-DD, numeric qty, SALE = positive / RETURN = negative); reject-at-upload with row-level error file, not whole-batch rejection.
- Why 3: versioned template with effective date; partner sign-off; old version hard-rejected with the new version attached.
- Why 4: MDM onboarding/re-onboarding checklist — partner_id, SKU list, contract link (`CUST-102` currently NULL — flag if a contract claim arrives), UoM/pack rules; quarterly master-match audit.
- Why 5: pre-submission validation rule set (see Scenario 1, Step 4) plus SLA-day-3 reminder and day-5 escalation; validation pass rate reported per partner per month.

Interview traps to avoid:
- Stopping at "Metro submitted bad data" (Why 1). That blames the partner and proposes no control — interviewers mark it down.
- Inventing a new cause (e.g., "SAP outage") with no evidence in the batch. Every Why must point to a check you can run.
- Confusing symptom (late submission) with cause. Lateness here is downstream of rework cycles caused by the template/MDM gap.

### 1.2 Fishbone (Ishikawa) Diagram — Chargeback Dispute Spike

Problem (head of fish, right-hand side): Sudden 35% Spike in Distributor Chargeback Disputes

Read bones right-to-left: each category is a family of possible causes; spines are specific, checkable NovaTech causes. In the room, draw this, then pick the two spines with data — do not present all five as equal.

```
 PEOPLE                         PROCESS
 - New/untrained partner        - No pre-submission price check
   ops contact uses old           vs contract master before claim
   template, free-text POS        - Manual claim review, no
 - NovaTech analyst approves      tolerance/threshold queue
   CB without re-performing       - Cutoff unclear: POS date vs
   (wholesale - contract) x qty   SAP invoice date mixed
 - Sales promises price           - No dispute ageing / SLA
   verbally not in contract        tracker, duplicates age unseen
        \                              /
         \                            /
          \                          /
 TECHNOLOGY / DATA                POLICY / CONTRACT
 - Unmapped SKU SKU-NT-999        - Expired/wrong contract applied
   blocks or misprices line         (e.g. CON-AM-2026 ended
 - Case/space/date/qty text       2026-06-30; CON-NIT-2026 &
   ("sku-nt-202", "QTY: 5 pcs")    CON-EDU-2026 full-year)
   fails cleanse                   - Wholesale vs contract price
 - No duplicate key on invoice/     confused ($350 vs $300 NIT;
   batch (INV-2026-8809 twice)      $280 claimed vs $300 approved)
 - POS qty != SAP shipped qty     - Retroactive tier applied
   (timing / in-transit / returns)  incrementally or vice versa
        \                              /
         \                            /        PARTNER BEHAVIOR
          \                          /         - Overclaim: Vertex
           \                        /            (CUST-103) claims $280
            \                      /             = $7,000 vs approved
             \                    /              $300 = $5,000
              +====================+  -------->  PROBLEM:
              |  Sudden 35% Spike  |             Sudden 35% Spike in
              |  in Distributor    |             Distributor Chargeback
              |  Chargeback        |             Disputes
              |  Disputes          |
              +====================+
```

Concrete NovaTech causes by category (say at least one per branch):

People:
- Partner ops turnover at a distributor (e.g., Vertex `CUST-103`, high return rates) — new handler claims $280.00 because nobody briefed them that approved NIT contract price is $300.00.
- NovaTech reviewer eyeballs the claim total instead of re-performing ($350.00 - $300.00) x 100 = $5,000.00 for `CB-2026-014`.

Process:
- Claims accepted without a contract-price lookup at intake; disputes surface weeks later as "short-paid" instead of a day-1 price query.
- No cutoff rule separating sell-in (SAP `sap_invoices`) from sell-through (validated POS) — the 510 vs. 490 units dispute (Scenario 4) is born here.
- No duplicate-claim check on invoice + partner + amount.

Technology/Data:
- `SKU-NT-999` has no product-master row: claim lines price at $0, at list, or at a guessed price depending on the analyst.
- Dirty POS (`"1 Box (10)"` read as qty 1 instead of 10) understates qty and overstates per-unit chargeback.
- Duplicate submission (`INV-2026-8809` in `BATCH-2026-04A` and `BATCH-2026-04B`) double-counts the base for rebate/chargeback.

Policy/Contract:
- Wrong contract variant applied: CON-NIT-2026 ($300.00 for `SKU-NT-202`), CON-AM-2026 ($75.00 `SKU-NT-305` / $95.00 `SKU-NT-409` for Apex Mart, valid to 2026-06-30), CON-EDU-2026 ($65.00 `SKU-NT-512`). Applying an out-of-date or wrong-buyer price creates a dispute even when arithmetic is perfect.
- Incentive rule ambiguity (retroactive 6.0% vs. incremental) turns a $120,000.00 quarter into a $3,000.00 disagreement by itself.

Partner Behavior:
- Deliberate or habitual overclaim (Vertex $280.00 vs. $300.00 = $2,000.00 excess on 100 units) — test, don't assume: check pattern across claims, not a single line.
- Late/duplicate/re-submitted batches (Metro on the 8th, Horizon double-upload) inflate dispute ageing and invite duplicate credits.

How to use the fishbone live (60-second spoken routine):
1. State problem + baseline ("35% spike — since when, which partners?").
2. Draw 5M bones; place one evidenced cause per bone from the list above.
3. Stratify the dispute log by partner/cause before theorising: price-variance vs. qty-variance vs. duplicate vs. unmapped SKU. The largest stratum is your first investigation, not your favourite.
4. For the top stratum, name the exact check (contract lookup, SQL duplicate scan, POS-to-SAP qty bridge) and the owner/date to close it.
5. End with the control: intake price validation + duplicate key + dispute-ageing SLA. A fishbone without a prioritised check is a drawing.

---

## Section 2: Business and Exception-Handling Scenarios (1–10)

Each scenario follows the identical playbook. Learn the playbook once; in interviews only the story and the numbers change.

### Scenario 1: Late POS File with Unmatched SKUs — Metro Wholesale

Situation: Metro Wholesale (`CUST-102`) submits POS 3 days late — on the 8th instead of the 5th SLA due day — and 10% of lines carry an unmatched SKU (`SKU-NT-999`), which exists in no product-master row.

Interviewer Intent: Tests SLA discipline, data-quality triage, and whether you protect the incentive/chargeback calendar without accepting unvalidated data. Competencies: operations rigor, partner management, escalation judgement.

Step 1: Immediate Triage and Containment
- Acknowledge receipt, do NOT validate or pay on the late file as-is.
- Quarantine the 10% `SKU-NT-999` lines; process only matched lines provisionally, clearly labelled "subject to clean file".
- Freeze the downstream clock honestly: tell Finance/Sales the POS cut-off slips; do not back-date `submitted_date` to the 5th.
- Log SLA breach (due 5th, received 8th = 3 days late) in the partner tracker the same day; start the day-3-late escalation note.

Step 2: Root-Cause and Data Verification (exact check)
- Excel: filter `partner_pos_submissions` for batch + `CUST-102`; SKU match rate = matched lines / total lines (expect 90%); list every `SKU-NT-999` line (invoice, qty, price) — pattern or one-off?
- SQL: `SELECT sku_id, COUNT(*) FROM partner_pos_submissions WHERE partner_id='CUST-102' GROUP BY sku_id` anti-joined to `product_master ON sku_id` to isolate unmatched SKUs.
- Cross-check `SKU-NT-999` against product master (no row; nearest trap is pack-UoM `"1 Box (10)"` in `INV-2026-8803`) — confirm with MDM whether it is a new SKU, a typo, or a pack code needing mapping.
- Verify lateness cause from Section 1.1: template version in use, validation rejections on the first (on-time?) attempt. Late because rejected-and-resubmitted is a different fix from never-submitted.

Step 3: Resolution and Stakeholder Communication (exact framing) Email/call script to Metro (firm, factual, no blame): "Received [date], 3 days after the 5th SLA. 90% of lines validate and will process; lines on `SKU-NT-999` are held — that SKU is not in the NovaTech master, so we cannot price or pay them. Please confirm by [tomorrow]: is `SKU-NT-999` a new item (send spec/pack), a typo for an existing SKU, or a pack code? Resend on the current template (YYYY-MM-DD, numeric qty). Clean matched lines will not be held up, but incentive timing follows the clean-file date, not the 8th." Internal note to Finance/Sales: "Metro Q1/M POS 3 days late, 10% lines held (`SKU-NT-999`). Payout timing at risk — no accrual on held lines."

Step 4: Preventive Control
- Pre-submission validation rule: upload-time SKU master-match = 100% required; unmatched SKU auto-quarantines with row-level error.
- SLA ladder: reminder day 3, escalation day 5, breach logged day 6; repeat breach (Metro is the chronic case) -> formal improvement plan.
- Monthly partner scorecard: on-time %, SKU match %, first-pass yield. Consequence stated in advance (held payout on unclean lines).
- MDM re-onboarding: confirm Metro template version + SKU list quarterly.

Interview soundbite: "I would not trade data integrity for an on-time headline. Process the clean 90%, quarantine `SKU-NT-999`, and make the template and validation fix the partner-facing deliverable — that is both the triage and the RCA from Section 1.1 applied live."

---

### Scenario 2: Post-Payout Return and Clawback — NIT University via Apex

Situation: NIT University (`END-901`, `CON-NIT-2026`) returns 50 units of `SKU-NT-202` worth $17,500.00 after the Q1 incentive payout of $7,200.00 was settled. Also address the $1,300.00 Tier-Drop Clawback case (Metro) so the interviewer sees you re-rate tiers, not just deduct.

Interviewer Intent: Tests accrual/payout-after-return logic, retroactive-tier maths, and recovery communication. This is the highest-value arithmetic scenario: candidates who compute "4% of the return" or "6% of the return" without re-rating the tier fail it.

Step 1: Immediate Triage and Containment
- Confirm the return is real in SAP (`tx_type='RETURN'`, 50 units, `SKU-NT-202`, $350.00 wholesale = $17,500.00) before touching money.
- Freeze further Apex (`CUST-101`) incentive releases pending re-rating; do not net off informally against the next invoice without a credit note.
- Diary the clawback receivable the same day; engage Finance before speaking to the partner, so the figure you quote is the settled figure.

Step 2: Root-Cause and Data Verification (exact check)
Case A — same-tier return (Apex / NIT pattern, canonical):
- Paid: Q1 net $120,000.00 at Gold 6.0% retroactive = $7,200.00.
- Return: 50 x $350.00 = $17,500.00. Revised net = $102,500.00.
- Revised tier: still Tier 3 (> $100,000.01), so 6.0% still applies.
- Revised entitlement: $102,500.00 x 6.0% = $6,150.00.
- Clawback due: $7,200.00 - $6,150.00 = $1,050.00 (equivalently 6.0% x $17,500.00, because the tier did not change).
- SQL/Excel check: re-sum `sap_invoices` SALE minus RETURN for Q1, re-join `incentive_tiers` (program `CIP-2026-Q1`), recompute — never adjust the payout by hand without the tier lookup.

Case B — tier-drop (Metro Wholesale `CUST-102`, must contrast):
- Paid: $55,000.00 at Silver 4.0% = $2,200.00.
- Return: $10,000.00. Revised net: $45,000.00 -> drops to Bronze 2.0%.
- Revised entitlement: $45,000.00 x 2.0% = $900.00.
- Clawback due: $2,200.00 - $900.00 = $1,300.00.
- Trap: 4.0% x $10,000.00 = $400.00 understates the clawback by $900.00. The extra $900.00 is the lost 2-point tier uplift on the surviving $45,000.00 (($4.0% - $2.0%) x $45,000.00). Say this sentence out loud.

Step 3: Resolution and Stakeholder Communication (exact framing) To Apex (`CUST-101`) on the $1,050.00 (Case A figures): "Q1 paid at $7,200.00 on net sales of $120,000.00 at 6.0%. The 50-unit `SKU-NT-202` return ($17,500.00, [date]) revises net sales to $102,500.00; entitlement recomputes to $6,150.00 — you remain Gold, so the adjustment is $1,050.00. We will recover it by [credit note / offset against next settlement, per policy] on [date]. Happy to walk through the tier table on a call." If Metro/tier-drop is the live case, substitute: "$2,200.00 paid on $55,000.00 at 4.0%; after the $10,000.00 return net sales are $45,000.00 at Bronze 2.0% = $900.00; clawback $1,300.00 — note this re-rates the whole quarter, which is why it exceeds 4% of the return." Internal: Finance journal — clawback receivable $1,050.00 (Apex) / $1,300.00 (Metro); release incentive accrual accordingly.

Step 4: Preventive Control
- Payout holdback / return-window rule: stagger final Q1 settlement or hold a reserve for the contractual return window; no payout is "final" until the returns cut-off passes.
- Automated tier re-rating: any post-payout RETURN triggers recompute of net sales + tier join; system blocks manual % -of-return maths.
- Monthly net-sales refresh (SALE-RETURN) per partner so accruals track reality; clawback ageing reported to Finance until recovered.

Interview soundbite: "First check: did the tier change? Apex stays Gold, so clawback is $1,050.00. Metro drops Silver-to-Bronze, so its $1,300.00 clawback is $900.00 more than a naive percentage of the return. Same event type, different maths — that distinction is the job."

---

### Scenario 3: Duplicate Invoice Across Two Batches — Horizon Tech

Situation: Horizon Tech Solutions (`CUST-104`, Tier-2 B2B, East) uploads invoice `INV-2026-8809` twice: `SKU-NT-305`, 20 units at $90.00 ($1,800.00), in `BATCH-2026-04A` (10:00) and again in `BATCH-2026-04B` (16:30), same day 2026-04-05.

Interviewer Intent: Tests duplicate detection, payment-integrity instinct, and calm partner handling. The wrong answer is paying twice and "sorting it later"; the right answer is prove duplication in data before anyone argues intent.

Step 1: Immediate Triage and Containment
- Hold the second occurrence only; do not reject the whole batch or the partner's other lines.
- Block any payout/credit referencing `INV-2026-8809` until the pair is resolved; flag both batch IDs in the exception log.
- Assume honest duplicate upload (same-day resubmission pattern) until data says otherwise — contain the money, not the relationship.

Step 2: Root-Cause and Data Verification (exact check)
- SQL duplicate scan: `SELECT invoice_id, partner_id, sku_id, tx_date, reported_qty, reported_unit_price, COUNT(*) FROM partner_pos_submissions GROUP BY 1,2,3,4,5,6 HAVING COUNT(*) > 1;` Expect: `INV-2026-8809 | CUST-104 | SKU-NT-305 | 2026-04-05 | 20 | 90.00 | 2`, batches `BATCH-2026-04A` / `BATCH-2026-04B`.
- Excel equivalent: remove duplicates on (partner + invoice + SKU + date + qty + price); SUMIF on invoice_id = $3,600.00 for 40 units vs. SAP sell-in for Horizon/`SKU-NT-305` on that date (expect 20).
- Check `submitted_at` timestamps (10:00 vs. 16:30) and file hashes / row counts per batch to confirm same file resent, not two shipments.
- Confirm no second SAP invoice/GRN supports 40 units — POS repetition without sell-in repetition is a duplicate, full stop.

Step 3: Resolution and Stakeholder Communication (exact framing) To Horizon (`CUST-104`): "`INV-2026-8809` (20 x `SKU-NT-305` @ $90.00 = $1,800.00) was received twice on 5 April — `BATCH-2026-04A` at 10:00 and `BATCH-2026-04B` at 16:30. We have validated one instance ($1,800.00) and held the duplicate. Please confirm the second upload was a resend and withdraw it at your end so your totals match ours; no other lines in either batch are affected. If this was a genuine second shipment, send the separate invoice/GRN and we will release immediately." Internal: post one $1,800.00; document duplicate key for audit trail.

Step 4: Preventive Control
- Intake uniqueness key: (partner_id + invoice_id [+ batch-independent]) — second submission auto-rejected as duplicate with pointer to the first batch/timestamp. Batch ID must NOT be part of the key.
- Partner-side checklist: hash/row-count confirmation per upload; "resend = same batch ID, reference original" rule in the POS SOP.
- Weekly duplicate scan (SQL above) on all partners until clean for a full cycle; report duplicate rate on the partner scorecard.

Interview soundbite: "One invoice, two batches, $1,800.00 at risk of double-counting in rebate and any chargeback base. Prove it with the six-field duplicate scan, pay once, and move the uniqueness key to intake so Horizon cannot physically submit it twice again."

---

### Scenario 4: Quantity Dispute — Partner Claims 510, SAP Shows 490

Situation: A distributor disputes its payout, claiming 510 units sold (POS/sell-through) while SAP shows 490 units (sell-in). Gap = 20 units. Do not concede either number until you bridge them line by line.

Interviewer Intent: Tests the most common commercial-ops dispute in the building: sell-in vs. sell-through reconciliation. Interviewers listen for a structured bridge (timing, returns, unmapped SKU) instead of "check SAP again".

Step 1: Immediate Triage and Containment
- Hold only the disputed delta's payout impact; release the undisputed 490-unit base (priced correctly) so the relationship is not held hostage.
- Freeze the population: exact partner, SKU(s), period, and the two sources (POS claim file vs. SAP invoice extract, with pull dates).
- Acknowledge in writing with a response date: "510 vs. 490 under reconciliation; undisputed base released; delta held pending bridge."

Step 2: Root-Cause and Data Verification (exact check) Build a unit bridge: 510 claimed - 490 SAP = 20 to explain. Test in order:
1. Timing / in-transit cutoff: POS `tx_date` in period but SAP `invoice_date` (sell-in) after period-end (or vice versa). SQL: list units by week; count POS lines in last 5 days of period with no matching SAP invoice until next period. In-transit at cut-off is timing, not error — it reverses next period.
2. Returns: POS reported gross 510; SAP net of RETURNs = 490. Check `tx_type='RETURN'` lines (cf. `INV-2026-8804` qty -4) and 3-way POS/SAP/SAP-return totals. Gross-vs-net is the classic trap.
3. Unmapped SKU: claimed qty includes `SKU-NT-999` or pack-UoM lines (`"1 Box (10)"` = 10, or 1?) that SAP prices/ships under a mapped SKU. Reconcile by mapped SKU only; quarantine the rest (Scenario 1). Then re-perform: POS-validated qty (clean, mapped, in-period) vs. SAP net shipped qty per SKU per week. Residual after 1-3 = genuine error. Excel version: POS pivot by SKU/week MINUS SAP pivot by SKU/week, conditional-format non-zero cells; drill only those cells to invoice.

Step 3: Resolution and Stakeholder Communication (exact framing) Bridge email (fill with your proved split — never send with blanks presented as facts; the structure is the interview answer): "Claimed 510; SAP net shipped 490; gap 20 units, now bridged as: [X] units timing/in-transit (POS [dates], SAP invoiced [next-period dates] — will count next period, not lost); [Y] units returns included in your gross figure (our base is net, per program rules); [Z] units on unmapped SKU `SKU-NT-999` held until mapped. Residual genuine variance: [R] units — we will adjust payout by [R x price] on [date]. Undisputed 490-unit base has been released." Call discipline: walk the bridge top-to-bottom; agree each bucket before discussing money; leave with owner + date per open bucket.

Step 4: Preventive Control
- Agreed cutoff SOP: POS date vs. SAP invoice date, in-transit rule, gross-vs-net (returns) rule — signed by partner, applied every period.
- Monthly POS-to-SAP reconciliation (by SKU/week) signed off before payout, exceptions aged > agreed days escalate automatically.
- Cut-off mini-close: partner submits day-5 file, NovaTech publishes "items in transit at period-end" list so next period starts clean.

Interview soundbite: "510 minus 490 is not one error, it is a bridge: timing, returns, and unmapped SKU first — in that order — because each bucket has a different payout consequence. Timing defers, returns net off, unmapped holds, and only the residual is a true adjustment."

---

### Scenario 5: Chargeback Price Mismatch — Vertex Claims $280, Contract $300

Situation: Vertex Retail Group (`CUST-103`, Tier-1 E-Commerce, West) claims a chargeback at $280.00/unit (100 units = $7,000.00). The approved contract price is $300.00/unit (`SKU-NT-202`, NIT University, `CON-NIT-2026`), so the approved claim is $5,000.00. Variance $2,000.00.

Interviewer Intent: Tests contract-price discipline and the canonical chargeback formula. Candidates who average the two prices, or pay the claimed $280.00 to "keep the partner happy", lose the $2,000.00 and the interview.

Step 1: Immediate Triage and Containment
- Short-pay/hold the $2,000.00 excess only; do not hold the approved $5,000.00 — Vertex sold, NovaTech's contract price is not in dispute with the end buyer, and delaying the valid base escalates needlessly.
- Place the claim in the price-variance queue with contract reference `CON-NIT-2026`; notify Finance of a $7,000.00 claim vs. $5,000.00 provision before settlement posting.
- Do not debate motive (error vs. overclaim) until Step 2 completes.

Step 2: Root-Cause and Data Verification (exact check)
- Re-perform from first principles (canonical `CB-2026-014` pattern): wholesale `SKU-NT-202` = $350.00; approved contract (NIT) = $300.00; approved chargeback = ($350.00 - $300.00) x 100 = $5,000.00 credit memo.
- Vertex claim: ($350.00 - $280.00) x 100 = $70.00 x 100 = $7,000.00. Excess = ($300.00 - $280.00) x 100 = $20.00 x 100 = $2,000.00.
- SQL/Excel check: claim unit price vs. `product_master.contract_price` joined on SKU + active contract for the end buyer and claim date. Confirm contract validity dates (CON-NIT-2026: 2026-01-01 to 2026-12-31 — live), end buyer, and that $280.00 appears in no approved contract/price list for this buyer. If Vertex holds a side letter, it must exist in CRM/contract master — verbal $280.00 does not pay.
- Pattern check: pull Vertex's other claims — one-off keying error ($280 vs $300) vs. systematic $20.00/unit overclaim. Pattern decides coaching vs. formal dispute handling in Step 3.

Step 3: Resolution and Stakeholder Communication (exact framing) Pay/short-pay advice (Finance-approved wording): "Claim `CB-[ref]`: 100 x `SKU-NT-202`. Wholesale $350.00, approved contract `CON-NIT-2026` price $300.00. Approved chargeback: ($350.00 - $300.00) x 100 = $5,000.00 credit memo issued. Your claim at $280.00 totals $7,000.00; the $2,000.00 difference is not approved under `CON-NIT-2026` and has been short-paid. If you hold an approved $280.00 price agreement, please share the signed reference and we will reassess immediately; otherwise please rebase future claims at $300.00." Tone: arithmetic, not accusation. "Short-paid with evidence" beats "rejected" in partner retention and audit alike.

Step 4: Preventive Control
- Intake contract-price validation: claim price auto-checked vs. contract master (SKU + buyer + date); variance > $0 routes to exception queue before approval — the $2,000.00 never posts.
- Partner price-table refresh each quarter (signed CON price list: `SKU-NT-202` NIT $300.00 etc.); claims on superseded prices rejected at intake with the current table attached (links to Scenario 1 MDM fix).
- Repeat-overclaim protocol: second occurrence -> formal notice + 100% pre-check on that partner's claims until two clean cycles.

Interview soundbite: "I pay the contract, not the claim. ($350 - $300) x 100 = $5,000.00 goes out as a credit memo; ($300 - $280) x 100 = $2,000.00 is short-paid with the contract clause attached — and intake validation makes sure Vertex cannot submit $280.00 next time either."

---

### Scenario 6: Urgent Sales Rep Request to Bypass Validation for a VIP Client

**Interviewer Intent**
- Tests whether you protect revenue integrity under commercial pressure from Sales and a Tier-1 partner.
- Checks that you understand SOX-style controls: no validated POS, no SAP sell-in match, no contract price, and no authorised approval means no payout.
- Tests whether you can say no without damaging the relationship with Apex Distributors (`CUST-101`, Tier-1 National, North).
- Distinguishes candidates who cave to a VIP label from candidates who offer a compliant fast path.
- Uses canonical Apex economics: Q1 2026 net eligible sales of $120,000.00 under `CIP-2026-Q1` are Tier 3 Gold at 6.0% retroactive = $7,200.00.
- Also tests the $3,000.00 rule-misapplication risk: the incremental bracket payout would be $4,200.00, so bypassing validation can also bury the wrong rebate rule.

**Step 1: Immediate Triage & Containment**
- Acknowledge the email within the hour, in writing, and do not promise an early payment date.
- Restate the request neutrally: Sales wants POS/3-way validation waived and Apex Distributors paid before month-end.
- Freeze the payout batch for Apex lines that are not yet validated; do not release a credit memo on verbal instruction.
- Freeze is containment, not rejection: tell Sales the clean, validated lines can still move on the normal control path.
- Log the request in the exception tracker with requester, timestamp, partner `CUST-101`, contract `CON-NIT-2026`, and amount at risk.
- Notify Finance Operations lead immediately if the request asks you to override a system control or post outside the close calendar.
- Do not let urgency change the evidence standard: Apex being Tier-1 and on the `5th of month` SLA does not waive POS submission, contract verification, or approval.
- If a payment file has already been queued, pull it and place it on hold pending validation; document who pulled it and when.
- Keep the partner-facing language calm: "validating for release" rather than "blocked because Sales asked to bypass."
- Containment goal in one sentence: nothing unvalidated leaves NovaTech, and nothing validated is delayed without a reason.

**Step 2: Root-Cause & Data Verification**
- Reconstruct exactly what Sales is asking to bypass: POS receipt, SAP invoice match, contract price check, tier calculation, and approval.
- For Apex/NIT University, verify `CON-NIT-2026` (valid 2026-01-01 to 2026-12-31) before touching any chargeback.
- Re-check the canonical chargeback: 100 units of `SKU-NT-202` bought at wholesale $350.00 = $35,000.00; approved NIT price $300.00 = $30,000.00; approved claim is ($350.00 - $300.00) x 100 = $5,000.00 by credit memo.
- If Sales wants that $5,000.00 early, the bypass question is timing only if the 100 units, $350.00 wholesale price, and $300.00 contract price all verify in SAP and POS.
- Re-perform the Q1 rebate: $120,000.00 net eligible sales reaches Tier 3 Gold (`T3`, $100,000.01 and above, 6.0%) under `CIP-2026-Q1`.
- Confirm the programme rule in writing before quoting a number: retroactive all-dollar payout is $120,000.00 x 6.0% = $7,200.00; incremental would be $4,200.00.
- Check for post-period returns before any early release, because Apex has a canonical clawback case: 50 units of `SKU-NT-202` at $350.00 = $17,500.00 returned on May 2 would revise net sales to $102,500.00 and entitlement to $6,150.00, a $1,050.00 clawback.
- Check the duplicate and hygiene risks from the messy POS batch before trusting a rush file: duplicates such as Horizon `INV-2026-8809` submitted in both `BATCH-2026-04A` and `BATCH-2026-04B` are exactly what validation exists to catch.
- Verify segregation of duties: requester (Sales), validator (Commercial Operations), approver (Finance), and payer (SAP payment run) must not collapse into one person under time pressure.
- Record what is proven, what is assumed, and what is missing; an assumption is never a basis for a credit memo.

**Step 3: Resolution & Stakeholder Communication**
- Offer three compliant options, in this order: (1) pay validated clean lines now, (2) hold unvalidated lines with a dated resolution path, (3) run a formal exception approval if timing truly cannot wait.
- Partial payout example using canonical data: release the verified $5,000.00 Apex/NIT chargeback on `SKU-NT-202` if SAP, POS, and `CON-NIT-2026` all tie; hold any line whose POS price, quantity, or buyer is unverified.
- For the Q1 rebate, do not pay $7,200.00 early on an email; pay it only after the retroactive rule, Tier 3 status at $120,000.00, and return cut-off are confirmed.
- If Sales insists on full early payment, convert the email into a formal exception request: business reason, amount, partner, contract, lines affected, expiry date, and compensating check.
- Exception approval workflow: Commercial Operations validates, Finance approves the accounting treatment, the business owner accepts the audit risk in writing, and Internal Audit/Compliance is notified above the delegated threshold.
- Set a same-day response SLA for the exception decision so "no bypass" does not become "no answer."
- Communicate to Apex through Sales with one message: validated amount, amount held, reason per held line, and the date each held line will be re-tested.
- Give Sales a partner-safe script: "Your validated lines are released; the held lines need POS/SAP tie-out before Finance can release them without a correction later."
- Never use VIP status as an approval criterion in the file notes; record evidence, not relationship pressure.
- Close the loop in writing with Sales and Finance on the same thread so there is a single version of the decision.

**Step 4: Preventive Control**
- Add a system hard stop: SAP credit memo creation requires POS batch ID, contract ID, and approver ID for chargebacks under `CON-NIT-2026`.
- Add a rebate release checklist for `CIP-2026-Q1` that forces the retroactive-versus-incremental rule to be evidenced before $7,200.00-type payouts are queued.
- Report monthly: number of bypass requests, amount held, amount partially released, exception approvals granted, and repeat requesters.
- Add a clawback reserve review when early payment is granted, using the Apex Case A logic ($17,500.00 return, $1,050.00 clawback) as the template.
- Train Sales on the compliant fast path: submit POS early, pre-agree exception criteria, and never ask Operations to skip 3-way validation by email.
- Review SOX evidence retention: request email, validation output, approval chain, SAP posting, and partner communication retained as one audit pack.
- Success metric: zero unvalidated payouts, no increase in Apex SLA breaches beyond the `5th of month`, and every VIP exception decided through the formal workflow.

- Additional control detail — exception approval workflow for Scenario 6 (apply before any VIP release):
- Step A: Sales submits the written exception request stating partner `CUST-101`, amount, business reason, and requested date.
- Step B: Commercial Operations attaches validation evidence or lists each missing item by invoice and SKU.
- Step C: Finance confirms accounting treatment, period (pre- or post-month-end), and whether a credit memo or accrual reversal is correct.
- Step D: Approver records approve / approve-partial / reject with reasons; verbal approval is converted to a logged approval the same day.
- Step E: SAP posting references the exception ID so Audit can trace email -> evidence -> approval -> posting -> partner notice.
- Partial payout versus hold decision rule:
- Pay now: lines with POS, SAP invoice, contract price, and tier all verified.
- Hold: lines missing any one of those four evidence points, regardless of partner tier.
- Escalate: lines where Sales claims commercial loss from delay; quantify that claim in the exception request.
- Worked check the interviewer may probe: 100 x `SKU-NT-202` at $350.00 wholesale is a $35,000.00 sell-in; at the $300.00 NIT contract price the approved chargeback is exactly $5,000.00.
- If Sales proposes paying the full $7,200.00 Q1 retroactive rebate early, ask which rule evidence and which return cut-off support releasing all $7,200.00 before validation.
- Script that protects both sides: "I can release verified Apex lines on the compliant path today; the unverified balance needs the exception workflow so Finance can post it cleanly."
- What not to say: do not say "VIP clients are exempt," do not promise a date before Finance approves, and do not delete the original bypass email from the audit pack.
- Metric to report after the incident: exception cycle time, percentage released as partial payout, and zero post-release corrections on the held lines.
- Follow-up owner and date must be named for every held line; "pending" without an owner is how exceptions become audit findings.
- If the exception is rejected, Sales owns partner communication and Operations owns the re-validation date; Finance owns the posting instruction.
- Retain the pack under the SOX evidence standard: who requested, who validated, who approved, what was paid, and what was held.

### Scenario 7: Month-End Closeout Deadline in 4 Hours, 3 Global Partners Have Not Submitted POS Data

**Interviewer Intent**
- Tests close discipline: can you close on time without inventing POS actuals or delaying Finance's accrual indefinitely?
- Checks whether you know the difference between an accrual estimate and a validated payable.
- Tests escalation design across Metro Wholesale (`CUST-102`), Vertex Retail Group (`CUST-103`), and Horizon Tech Solutions (`CUST-104`).
- Uses the canonical SLA: all four partners, including Apex Distributors (`CUST-101`), are due on the `5th of month`; Metro is the chronic late/messy case, submitting on the `8th`.
- Tests whether you protect the audit trail while giving Finance a defensible number for the close.
- Distinguishes "wait for perfect data" from "accrue transparently, true up to actuals next month, and log the breach."

**Step 1: Immediate Triage & Containment**
- Confirm the close clock: 4 hours to deadline, which partners are missing, and which lines are already validated and releasable.
- Freeze the validated population so late-arriving files after the cut-off do not silently change the current accrual.
- Open three partner tracks in parallel (Metro `CUST-102`, Vertex `CUST-103`, Horizon `CUST-104`) instead of one generic reminder.
- Send a same-hour escalation to each partner's named contact and copy the NovaTech account owner for that region (South, West, East).
- State clearly in each escalation: data needed, cut-off time, accrual consequence, and next-month true-up consequence.
- Alert Finance now, not at the deadline: missing POS means the close will carry an **Accrual Estimation**, not validated payables, for those partners.
- Preserve Apex Distributors (`CUST-101`) separately if its POS is in; do not let three missing partners stall a complete Tier-1 file.
- Log the incident start time and every reminder so SLA breach logging is evidence-based, not reconstructed later.
- Containment goal: the close proceeds on a labelled estimate for missing partners and on actuals for validated partners.

**Step 2: Root-Cause & Data Verification**
- Check SAP sell-in first: what did NovaTech actually invoice each missing partner in the month, by SKU, before any POS arrived?
- Check the last submission behaviour: Metro Wholesale (`CUST-102`) is the chronic case — `INV-2026-8802` arrived with `"  metro   wholesale "`, `"sku-nt-202"`, `"14/04/2026"`, `"QTY: 5 pcs"`, and `"350"`; `INV-2026-8804` for `SKU-NT-409` was submitted on 2026-04-08 after the 5th.
- Check Vertex (`CUST-103`) risk separately: high returns and the `SKU-NT-999` unmapped/`INV-2026-8803` pack-UoM trap mean a late Vertex file needs extra validation, not a faster rubber stamp.
- Check Horizon (`CUST-104`) risk separately: `INV-2026-8809` for `SKU-NT-305`, 20 units at $90.00, was submitted twice in `BATCH-2026-04A` at 10:00 and `BATCH-2026-04B` at 16:30, so duplicate-batch control matters on any late Horizon file.
- Determine prior-month run-rate per partner from validated POS, not from sell-in alone, because sell-in overstates sell-through when distributor inventory builds.
- Build the accrual trio for Finance: (a) SAP sell-in value this month, (b) prior-month validated POS run-rate, (c) chosen accrual basis with rationale.
- Apply contract logic only where a contract exists: Apex holds `CON-NIT-2026`; Vertex holds `CON-AM-2026` with Apex Mart Retail Chain (`END-902`, valid to 2026-06-30); Horizon holds `CON-EDU-2026` with EduCore Schools (`END-903`); Metro has `NULL` active contract in `customer_master`.
- Quantify uncertainty: show the accrual as an estimate range internally while booking one Finance-approved point estimate.
- Record root cause per partner: no file, late file, rejected file, or file received but unusable due to format/mapping.

**Step 3: Resolution & Stakeholder Communication**
- Escalation ladder: T+0 partner contact, T+1 hour NovaTech account owner plus partner operations lead, T+2 hours Commercial Operations manager and Finance close lead, T+3 hours business head if still missing.
- At T+4 hours, close with the labelled accrual: Finance books the estimate, Operations logs the breach, and no partner is paid on unvalidated POS.
- **Accrual Estimation** method: start from SAP sell-in for the month, cap or adjust by the prior-month validated POS run-rate, and document which basis Finance selected for each partner.
- Worked logic to state in the close pack: accrual is a timing estimate for revenue/rebate recognition; it is not approval to pay a chargeback or rebate.
- Next month, true up to actuals: replace the accrual with validated POS, post the delta as a true-up, and re-run tier logic on revised net sales.
- True-up example from canonical data: if a paid Tier 3 rebate is later reduced by a $17,500.00 Apex return, entitlement falls from $7,200.00 on $120,000.00 to $6,150.00 on $102,500.00, so the true-up/clawback is $1,050.00.
- Communicate one message to Finance: validated actuals, estimated accrual by partner, basis per partner, breach log reference, and true-up date.
- Communicate one message per missing partner: "We closed on an estimate because POS was not received by cut-off; payment follows validated POS next cycle."
- Log SLA breaches against the `5th of month` due day in `customer_master` terms, with actual receipt date/time from `partner_pos_submissions.submitted_at` once the file lands.
- Repeat-breach consequence: partners with chronic lateness (Metro `CUST-102` is the canonical case) move to enhanced monitoring and pre-close reminders at T-3/T-1 days.

**Step 4: Preventive Control**
- Move the control earlier: POS reminders at day 1, day 3, and day 5 (SLA due day), not during the close weekend.
- Add a pre-close checklist at T-3 days listing expected batches per partner so a missing file is visible while there is still time to chase it.
- Add intake validation on receipt (partner name normalisation, SKU mapping, date/qty parsing) so Metro-style files like `INV-2026-8802` are rejected to the partner immediately, not discovered at close.
- Add duplicate-batch detection using `batch_id` + `invoice_id` + `submitted_at`, as required by the Horizon `BATCH-2026-04A`/`BATCH-2026-04B` incident.
- Publish a monthly SLA scorecard: on-time rate, breach count, accrual-versus-actual variance, and true-up size by partner.
- Require Finance sign-off on accrual basis per partner when POS is missing; basis shopping after the variance is known is prohibited.
- Success metric: close met on time, every missing-POS amount labelled as an accrual, zero payments on unvalidated POS, and next-month true-up variance explained line by line.

- Additional control detail — accrual build for Scenario 7 (show this workings table in the close pack):
- Partner `CUST-102` Metro Wholesale: SAP sell-in this month, prior-month validated POS run-rate, chosen accrual, variance explanation.
- Partner `CUST-103` Vertex Retail Group: same three columns, plus a returns/chargeback caution flag because Vertex has high return rates.
- Partner `CUST-104` Horizon Tech Solutions: same three columns, plus a duplicate-batch caution flag from `BATCH-2026-04A`/`BATCH-2026-04B`.
- Basis rule: use prior-month validated POS run-rate when sell-in is distorted by distributor inventory build; use SAP sell-in only with a documented sell-through assumption.
- Never accrue a chargeback at a claimed contract price; accrue at the approved contract price in `product_master` (for example `SKU-NT-202` at $300.00 for NIT, not $280.00).
- SLA breach log fields: partner_id, SLA due day (5), actual submitted_at, breach hours, escalation tier reached, accrual booked (Y/N), true-up date.
- True-up entry next month: validated POS replaces the accrual; the difference posts as a true-up with the original accrual reference, never as an unexplained reboot of the rebate.
- Tier re-test on true-up: a revised net sales figure can change tier, as in Metro Case B where $55,000.00 at 4.0% ($2,200.00) falls to $45,000.00 at 2.0% ($900.00), creating a $1,300.00 clawback.
- Communication line to Finance at T+3 hours: "Three partners missing; accrual basis proposed per partner; validated population ready to close; breach log opened."
- Communication line to each missing partner: "Close will proceed on an estimate at cut-off; validated POS next cycle replaces it and payment follows validation."
- Interview trap to avoid: do not present the accrual to the partner as an amount owed; it is an internal Finance estimate until POS validates.
- Interview trap to avoid: do not delay the whole close for one missing partner when the other population is validated and the accrual is Finance-approved.
- Post-close review within 5 business days: accrual-versus-actual variance by partner, root cause, and whether reminders must move earlier.
- Success evidence: close pack shows accrual, breach log, escalation timestamps, and the scheduled true-up in one place.

### Scenario 8: Power BI Executive Dashboard ($120,000) Does Not Match Finance SAP Report ($114,500)

**Interviewer Intent**
- Tests data debugging, not dashboard defending: you must reconcile $120,000.00 to $114,500.00 before anyone presents either number.
- Checks whether you can separate data, model, filter, and presentation defects in Power BI.
- Uses the canonical Apex Q1 figure: $120,000.00 is Apex Distributors' Q1 net eligible sales reaching Tier 3 Gold at 6.0% = $7,200.00 retroactive.
- The $5,500.00 gap ($120,000.00 - $114,500.00) must be found, classified, and evidenced — not explained away as "timing."
- Tests control thinking: a tie-out query that Finance and Operations both sign beats a screenshot debate.
- Distinguishes candidates who check filters and measures from candidates who simply re-export SAP.

**Step 1: Immediate Triage & Containment**
- Freeze the executive deck: neither $120,000.00 nor $114,500.00 is presented until the $5,500.00 difference is classified.
- Record the exact definitions behind each number: partner scope, period, SALE/RETURN sign, SKU scope, and refresh timestamp.
- Ask Finance for the SAP query definition and ask BI for the Power BI model definition; most mismatches live in definition drift.
- Capture the dashboard state as-is: page, filters, slicers, bookmarks, and "show items with no data" settings.
- Set a same-day reconciliation owner and a Finance counterpart; one owner debugs, the other challenges.
- Containment goal: stop external use of an unreconciled number while the internal tie-out runs.

**Step 2: Root-Cause & Data Verification**
- Checklist item 1 — unmapped SKUs: check for `SKU-NT-999` (`INV-2026-8803`, Vertex) and any SKU failing the `product_master` join; unmapped lines may be dropped by an inner join in Power BI but retained in SAP.
- Checklist item 2 — refresh timestamp lag: compare the Power BI dataset refresh time against the SAP report run time and the latest `partner_pos_submissions.submitted_at`; a stale refresh is the first suspect in any executive mismatch.
- Checklist item 3 — return sign convention: verify RETURN rows are negative in both systems; a sign error on returns moves totals by twice the return value and is a classic $5,500-scale defect.
- Checklist item 4 — hidden slicer/filter: clear all slicers, check visual-level and page-level filters, and confirm no hidden filter (for example, a single `partner_id`, category, or `active_flag = 'Y'`) is silently scoping $120,000.00 down or $114,500.00 up.
- Checklist item 5 — bi-directional filter bug: inspect relationships between `partner_pos_submissions`, `sap_invoices`, `product_master`, and `customer_master` for bi-directional cross-filtering that propagates filters unexpectedly and duplicates or drops rows.
- Checklist item 6 — measure logic: verify the DAX measure uses net sales (SALE minus RETURN) at the correct price basis, and that the Tier 3 population is Apex `CUST-101` Q1 net eligible sales of $120,000.00, not gross sell-in.
- Reconcile by decomposition: total gap $5,500.00 = unmapped SKU value + refresh-lag value + return-sign value + filter-scoped value + residual, with each component evidenced to invoice/SKU level.
- Cross-check known hygiene traps from the messy batch: `INV-2026-8802` text qty/date from Metro, `INV-2026-8803` pack UoM ("1 Box (10)") from Vertex, and `INV-2026-8809` duplicate Horizon submission across `BATCH-2026-04A` and `BATCH-2026-04B`.
- Confirm duplicate handling: if Power BI sums both Horizon batches for `INV-2026-8809` (20 units of `SKU-NT-305` at $90.00 submitted twice), the dashboard overstates by the duplicated line value.
- Run the tie-out control query in PostgreSQL against `sap_invoices` and `partner_pos_submissions` grouped by `partner_id`, `sku_id`, and `tx_type`, then compare line-by-line to SAP and to the model output.

**Step 3: Resolution & Stakeholder Communication**
- Publish the reconciliation bridge: start $120,000.00, list each evidenced adjustment, land on $114,500.00 (or prove the reverse), with no unexplained residual.
- If the dashboard is wrong, fix the model (mapping, refresh, sign, filter, or relationship), republish, and re-run the tie-out before the executive pack is reissued.
- If SAP scope is wrong, Finance reissues with the agreed definition and both teams sign the definition note (net eligible sales, period, sign convention).
- Tell executives which number is now certified, what changed, and whether the Tier 3 conclusion survives: at $120,000.00 Apex is Tier 3 Gold at 6.0% ($7,200.00 retroactive); near a tier boundary, a $5,500.00 gap can change the payout, so the bridge matters commercially, not just cosmetically.
- Send Finance and Operations the same bridge file so the next meeting starts from one reconciliation, not two screenshots.
- Add the refresh timestamp and definition footnote directly on the dashboard page.
- Close with an explicit statement of residual: "$0.00 unexplained" or a dated owner for the residual — never "approximately reconciled."

**Step 4: Preventive Control**
- Add an automated tie-out control: daily PostgreSQL control query totals by partner/SKU/tx_type versus Power BI dataset totals, alerting on any variance.
- Add a data-quality panel to the dashboard: last refresh, unmapped SKU count (watch `SKU-NT-999`), duplicate invoice/batch count, and RETURN sign check.
- Lock certified measures: net eligible sales, gross sell-in, and chargeback value are three different measures with three different definitions, version-controlled in one DAX library.
- Prohibit bi-directional filtering on transactional relationships unless documented, tested, and approved.
- Require a signed definition note whenever Finance SAP scope and BI scope change in the same quarter.
- Add a pre-executive-pack checklist: refresh confirmed, filters cleared, bridge signed, tier impact checked against `CIP-2026-Q1` thresholds (T1 $0-$50,000.00 at 2.0%; T2 $50,000.01-$100,000.00 at 4.0%; T3 $100,000.01+ at 6.0%).
- Success metric: dashboard and SAP tie to $0.00 unexplained variance on the certified definition, refreshed within the agreed window every close.

- Additional control detail — tie-out query pattern for Scenario 8 (run it in PostgreSQL, not by eyeballing Power BI):
- Control query 1: sum SAP net value from `sap_invoices` by `partner_id`, `sku_id`, `tx_type`, with RETURN negated; this is the Finance-side population.
- Control query 2: sum validated POS value from `partner_pos_submissions` by `partner_id`, `sku_id`, `tx_type`, excluding duplicate `batch_id`/`invoice_id` pairs.
- Control query 3: Power BI certified measure output exported by the same partner/SKU/tx_type grouping; three-way compare to the cent.
- Boundary check: filter each query to Apex `CUST-101` Q1 and confirm whether the certified net eligible sales population is $120,000.00 before comparing to the $114,500.00 SAP variant.
- Gap decomposition for the $5,500.00: assign each dollar to unmapped SKU, refresh lag, RETURN sign, hidden filter, bi-directional filter effect, or residual.
- Refresh-lag test: re-run after a forced dataset refresh and record the new timestamp; if the gap moves, lag was a component and the refresh SLA must be tightened.
- Filter test: publish a copy of the page with all slicers cleared and visual filters removed; compare totals before concluding the data is wrong.
- Relationship test: set transactional relationships to single-direction and re-measure; any total change isolates a bi-directional filtering defect.
- DAX check: confirm the measure handles `tx_type = 'RETURN'` as a subtraction and uses wholesale versus contract price deliberately, not accidentally.
- Sign-off artifact: one-page bridge ($120,000.00 to $114,500.00, $5,500.00 explained, $0.00 residual) signed by Finance and BI/Operations.
- Executive-pack footnote after republication: certified definition, period, refresh time, and tie-out date on the page itself.
- Prevention: add the control query to the close calendar so the dashboard cannot be certified in a month when the tie-out has not run.
- Interview wording: "I would not defend the dashboard or the SAP number; I would decompose the $5,500.00 to invoice level and sign a bridge."

### Scenario 9: Recurring Manual Excel Reconciliation Takes 6 Hours Weekly — How Do You Automate It?

**Interviewer Intent**
- Tests end-to-end automation design: intake, staging, matching, tolerance, alerting, audit, and human approval.
- Checks whether you fix the data at intake before building clever tooling on top of messy files.
- Uses the canonical messy POS evidence: Metro `INV-2026-8802` text/whitespace/case/date defects and Vertex `INV-2026-8803` unmapped `SKU-NT-999` with pack UoM.
- Tests control awareness: automation must reduce the 6-hour manual effort without removing audit evidence or human judgement on exceptions.
- Distinguishes "macro that does the same weekly pain faster" from a controlled pipeline with staging, tolerance rules, and an audit log.
- Grounds the scenario in the 3-way match case `PO-2026-441`/`GRN-2026-441`/`INV-2026-8805`: 100 vs 95 units and $950.00 vs $965.00 produce a $6,250.00 blocked variance, with $90,250.00 approved.

**Step 1: Immediate Triage & Containment**
- Measure the current 6 hours before automating: time split across intake chasing, cleaning, matching, investigating, and reporting.
- Freeze the manual workbook as the interim control; version it, protect formula cells, and stop ad-hoc copies circulating by email.
- Inventory every input: partner POS files, SAP invoices (`sap_invoices`), contracts (`CON-NIT-2026`, `CON-AM-2026`, `CON-EDU-2026`), and tier table (`CIP-2026-Q1`).
- Inventory every manual decision: what the analyst checks, what tolerance is applied informally, and what gets escalated.
- Pick the first automation slice with the highest repeat volume and lowest judgement: POS intake cleaning and SAP-to-POS matching.
- Containment goal: keep this week's reconciliation controlled while the pipeline is built beside it, not instead of it.

**Step 2: Root-Cause & Data Verification**
- Standardize intake first with a locked template per partner: `partner_id`, `invoice_id`, `sku_id`, `end_buyer_id`, `tx_date`, `submitted_date`, `reported_qty`, `reported_unit_price`, `tx_type`.
- Template validation rules: SKU must exist in `product_master` (reject `SKU-NT-999` to Vertex for mapping), qty must be numeric (reject `"QTY: 5 pcs"` from `INV-2026-8802` until parsed), date must be ISO (reject `"14/04/2026"` and `"Apr 04, 26"` until converted), partner name is replaced by `partner_id` (`CUST-102` for Metro, never `"  metro   wholesale "`).
- Unit-of-measure rule: "1 Box (10)" on `INV-2026-8803` must convert to 10 units explicitly in the template logic, with the conversion logged, never assumed.
- Load raw files unchanged into a raw zone, then transform into PostgreSQL staging tables matching the canonical DDL: `partner_pos_submissions`, `sap_invoices`, `customer_master`, `product_master`, `incentive_tiers`.
- Power Query (Excel/Power BI layer) handles repeatable cleansing: trim/case normalisation, date parsing, qty extraction, and duplicate flagging on `batch_id` + `invoice_id`.
- Duplicate control: flag `INV-2026-8809` Horizon `SKU-NT-305` appearing in both `BATCH-2026-04A` and `BATCH-2026-04B`; second occurrence goes to exception, never to totals.
- Tolerance rules (documented, Finance-approved): quantity tolerance 0 units for chargeback lines; price tolerance $0.00 against contract price (`SKU-NT-202` NIT $300.00, not a claimed $280.00-type variant); value tolerance only where Finance sets a de minimis, applied per line and reported in aggregate.
- Matching keys: `partner_id` + `invoice_id` + `sku_id` + `tx_type`, with SAP wholesale price (`SKU-NT-101` $950.00, `SKU-NT-202` $350.00, `SKU-NT-305` $90.00, `SKU-NT-409` $110.00, `SKU-NT-512` $75.00) as the sell-in reference.
- 3-way tolerance example to encode: PO 100 x $950.00 = $95,000.00, GRN 95 units, invoice `INV-2026-8805` 100 x $965.00 = $96,500.00; approved payable 95 x $950.00 = $90,250.00; blocked $6,250.00 must route to exception, not auto-post.

**Step 3: Resolution & Stakeholder Communication**
- Pipeline flow: partner file -> template validation -> Power Query cleanse -> PostgreSQL staging -> automated match -> tolerance decision -> exception queue or clean payout file.
- Power Automate/n8n exception alerts: on rejection (unmapped SKU, duplicate batch, negative-qty RETURN without `tx_type = 'RETURN'`, late Metro submission after the 5th), alert Operations and the partner contact with the exact failed rows.
- Human-in-the-loop: analysts work only the exception queue; clean lines (for example a verified Apex `SKU-NT-202` chargeback at ($350.00 - $300.00) x 100 = $5,000.00) flow to a review-and-release screen.
- Weekly output replaces the 6-hour workbook work: match summary by partner, exception list with reason codes, SLA breaches, and rebate accrual update under `CIP-2026-Q1`.
- Rebate check inside the flow: Apex Q1 $120,000.00 must calculate to $7,200.00 retroactive at 6.0% (not $4,200.00 incremental) unless the programme rule evidence says otherwise; the $3,000.00 difference is a release-blocking exception.
- Communicate go-live in phases: shadow mode (pipeline beside Excel for 2-3 weekly cycles), variance review per cycle, then Excel retired as the system of work.
- Report the gain honestly: hours saved, exception ageing, auto-match rate, and any line the automation got wrong during shadow mode.

**Step 4: Preventive Control**
- Every run writes an audit log: file hash, row counts in/out, rejected rows with reason, tolerance applied, user approvals, and payout file reference.
- Version the template, Power Query logic, tolerance table, and alert rules; changes require Finance Operations approval and a changelog entry.
- Reject-at-intake feedback loop: partners receive a defect report per file (Metro formatting SLA is the canonical repeat case) so defects fall cycle by cycle.
- Monthly control test: re-perform one manual week end-to-end and compare to pipeline output to the cent.
- Access control: staging write access for the pipeline service account only; human approvers cannot edit staging rows directly — corrections go through a logged adjustment path.
- Monitor drift: new SKUs, new contracts, pack-UoM changes, and tier changes (`CIP-2026-Q1` T1/T2/T3) trigger a mapping review before the next run.
- Success metric: weekly reconciliation effort collapses from 6 hours of manual assembly to exception-only review, with zero unexplained variance and a complete audit log per run.

- Additional control detail — automation runbook for Scenario 9 (weekly, in order):
- Run 1 (intake): receive partner files against the locked template; reject-and-return defective rows the same day with line-level reasons.
- Run 2 (cleanse): Power Query normalises partner/SKU case and whitespace, parses dates and quantities, and converts pack UoM explicitly (for example "1 Box (10)" to 10 units).
- Run 3 (stage): load to PostgreSQL staging tables using the canonical DDL; raw files remain untouched in the raw zone for audit replay.
- Run 4 (match): automated 3-way and POS-to-SAP matching on partner, invoice, SKU, quantity, price, and tx_type.
- Run 5 (tolerances): apply Finance-approved tolerances; anything outside tolerance (including the $6,250.00 blocked variance pattern on `INV-2026-8805`) routes to exceptions.
- Run 6 (alerts): Power Automate/n8n sends exception alerts to Operations and the responsible partner contact with the failed rows attached.
- Run 7 (human-in-the-loop): analyst clears or escalates each exception; clean lines move to Finance review with the audit log attached.
- Run 8 (report): publish match rate, exception ageing, SLA breaches, and rebate accrual movement; archive the run pack.
- Audit log minimum fields: run ID, timestamp, input file hash, rows received/accepted/rejected, duplicates flagged, tolerance breaches, approver, payout reference.
- Shadow-mode exit criteria: two consecutive weekly cycles with $0.00 unexplained variance versus the manual workbook before Excel is retired.
- Rollback rule: if the pipeline and the manual control disagree beyond tolerance, the manual control stands and the pipeline is fixed before the next cycle.
- Partner defect feedback: Metro (`CUST-102`) formatting defects and Vertex (`CUST-103`) unmapped-SKU defects are reported per cycle until they trend to zero.
- Ownership: Operations owns intake and exceptions, Finance owns tolerances and release, IT/BI owns scheduling and alert reliability.
- Interview wording: "Standardize intake, stage in PostgreSQL, match with explicit tolerances, alert on exceptions, and keep a human approver plus an audit log on every run."

### Scenario 10: Conflicting Priorities — Sales Wants Fast Payout, Finance Wants Strict Compliance

**Interviewer Intent**
- Tests neutrality under stakeholder conflict: you are the data-backed referee, not Sales' expediter or Finance's blocker.
- Checks whether you can split a disputed population so compliant value moves fast while contested value is isolated and tracked.
- Uses canonical disputes: the Vertex overclaim ($280.00 claimed vs $300.00 approved) and the Metro tier-drop clawback logic.
- Tests whether you price both errors: overpayment risk (Finance's fear) and partner-relationship/SLA risk (Sales' fear).
- Distinguishes candidates who pick a side from candidates who design a decision rule both sides can audit.
- Grounds every claim in NovaTech master data: contract prices, wholesale prices, `CIP-2026-Q1` tiers, and the `5th of month` SLA.

**Step 1: Immediate Triage & Containment**
- Acknowledge both positions in one thread: Sales requirement (partner goodwill, fast payout) and Finance requirement (strict compliance, zero overpayments).
- Freeze only the disputed lines; explicitly release the undisputed population from the same freeze so neither side is held hostage.
- Open a tracked Salesforce Case for the disputed population with partner, SKUs, amounts claimed, amounts approved, and evidence links.
- Set a decision date and owners: Commercial Operations (evidence), Finance (approval), Sales (partner communication).
- Log the conflict as a controlled disagreement, not a personal dispute; tone in the Case is factual and dated.
- Containment goal: clean money moves on time, disputed money stops, and both Sales and Finance can see the same evidence pack.

**Step 2: Root-Cause & Data Verification**
- Split the population line by line into: proven-clean, proven-disputed, and unproven (missing POS/SAP/contract evidence).
- Proven-clean example: Apex Distributors (`CUST-101`) selling 100 units of `SKU-NT-202` to NIT University under `CON-NIT-2026`: wholesale $350.00, contract $300.00, approved chargeback ($350.00 - $300.00) x 100 = $5,000.00 by credit memo.
- Proven-disputed example: Vertex Retail Group (`CUST-103`, `CON-AM-2026` context) claiming a $280.00 contract price gives ($350.00 - $300.00) logic distorted to $70.00/unit x 100 = $7,000.00 claimed vs $5,000.00 approved at $300.00; the $2,000.00 excess is short-paid/rejected with a written reason.
- Note the canonical price discipline: `SKU-NT-202` contract price is $300.00 for NIT in `product_master`; a $280.00 claim is not honoured without a contract amendment.
- Tier-dispute verification: Apex Q1 net eligible sales $120,000.00 = Tier 3 Gold at 6.0% retroactive = $7,200.00; incremental interpretation = $4,200.00; the $3,000.00 rule variance must be settled from `CIP-2026-Q1` programme terms, not from stakeholder preference.
- Clawback-aware liquidity check: paying fast today can create tomorrow's clawback — Apex Case A return of $17,500.00 (50 x `SKU-NT-202` at $350.00) revises entitlement to $6,150.00, a $1,050.00 clawback; Metro Case B return of $10,000.00 on $55,000.00 paid at 4.0% ($2,200.00) revises to $45,000.00 at Tier 1 2.0% = $900.00, a $1,300.00 clawback (not the naive 4% x $10,000 = $400).
- Verify each disputed line against SAP sell-in, POS submission, contract validity dates, and return sign before assigning it to a Salesforce Case reason code.
- Quantify both risks in the Case: overpayment exposure if Finance's controls are waived, and SLA/goodwill exposure if clean lines are delayed past the `5th of month`.

**Step 3: Resolution & Stakeholder Communication**
- Resolution pattern: pay clean lines on the normal SLA path, isolate disputed lines into the tracked Salesforce Case, and give the Case a dated decision milestone.
- Salesforce Case contents: partner (`CUST-103` Vertex for the $2,000.00 overclaim; `CUST-102` Metro for tier-drop exposure), SKU, claimed vs approved price, quantity, contract ID, evidence links, owner, and next decision date.
- Partial-payout message to Sales: "Vertex clean lines are released; the $2,000.00 price-variance portion is in Case [reference] pending contract evidence."
- Partial-payout message to Finance: "No disputed line is in the payment file; exposure is quantified, isolated, and tracked to a decision date."
- Decision rule offered to both sides: evidence hierarchy — signed contract price > SAP invoice > POS submission > email assertion.
- If new evidence arrives (contract amendment to $280.00, corrected POS, valid return documentation), the Case line moves to clean and pays in the next run with the amendment attached.
- If the partner does not evidence the claim by the milestone, Finance closes the short-pay with the $300.00 approved-price rationale and Operations notifies the partner through Sales.
- Weekly joint review (Sales + Finance + Operations, 30 minutes) works only the Case queue: ageing, decisions due, and clean-line SLA performance.
- Never settle the conflict by splitting the disputed amount ("pay half the $2,000.00"); settlement follows evidence or a formally approved exception, not negotiation averages.

**Step 4: Preventive Control**
- Add a standing clean/disputed split rule to the payout SOP so future conflicts start from segmentation, not escalation theatre.
- Add Salesforce Case reason codes mapped to root causes: price mismatch, unmapped SKU (`SKU-NT-999`), duplicate batch (`BATCH-2026-04A`/`BATCH-2026-04B`), late SLA, return/clawback, tier-rule dispute.
- Publish a monthly neutrality dashboard: clean-line on-time payout rate, disputed value by reason, Case ageing, overpayments prevented, and clawbacks recovered ($1,050.00 Apex-pattern and $1,300.00 Metro-pattern tracked separately).
- Require contract-price changes to flow from contract management into `product_master` before any $280.00-type claim can validate.
- Add a pre-payment clawback check for partners near tier boundaries under `CIP-2026-Q1` (T2 $50,000.01-$100,000.00 at 4.0% vs T3 $100,000.01+ at 6.0%) so fast payout does not manufacture tier-drop clawbacks.
- Review the exception path quarterly with Sales and Finance together and retire reason codes that no longer occur.
- Success metric: Sales gets on-time payment on clean lines, Finance gets zero overpayments on disputed lines, and every contested dollar lives in a tracked Case with an owner and a date.
- Additional control detail — worked split for Scenario 10 (use this table shape in the Salesforce Case):
- Clean now: Apex `SKU-NT-202` 100 units, wholesale $350.00, NIT contract $300.00 under `CON-NIT-2026`, approved chargeback $5,000.00, evidence complete, release on SLA path.
- Disputed: Vertex claimed price $280.00 versus approved $300.00 on 100 units, $7,000.00 claimed versus $5,000.00 approved, $2,000.00 excess into Salesforce Case with contract-price reason code.
- Tier-rule question (not a partner dispute): Apex $120,000.00 at Tier 3 6.0% retroactive = $7,200.00 versus incremental $4,200.00; settle from `CIP-2026-Q1` terms before release, $3,000.00 at stake.
- Clawback reserve note: if fast payout precedes known returns, reserve using the canonical patterns — Apex $17,500.00 return creates a $1,050.00 clawback; Metro $10,000.00 return on a $55,000.00 Tier 2 payout creates a $1,300.00 tier-drop clawback.
- Case fields: partner_id, contract_id, sku_id, claimed amount, approved amount, disputed amount, evidence links, owner, decision date, partner-communication status.
- Sales commitment recorded in the Case: partner message sent, clean-line amount confirmed, disputed-line explanation delivered.
- Finance commitment recorded in the Case: disputed lines excluded from payment file, exposure quantified, decision milestone agreed.
- Neutrality line for the meeting: "The contract and the data decide the disputed lines; my job is to make sure clean lines are not delayed while we decide them."
- Escalation if no decision by milestone: Commercial Operations manager -> Finance close lead -> business head, with the Case ageing visible throughout.
- Closing the Case: either pay on new evidence (with contract amendment attached), short-pay with the approved-price rationale (for example $300.00, not $280.00), or carry a formally approved exception with expiry.
- Monthly governance: review clean-line SLA attainment (due day 5), disputed value ageing, and repeat reason codes with Sales and Finance together.
- Interview wording: "Split clean from disputed, pay the clean, isolate the disputed in a tracked Salesforce Case, and let contract evidence — not urgency — decide the rest."
- Final success test: zero overpayments on disputed lines, clean lines paid on time, and no contested dollar without an owner, evidence link, and decision date.
- Closing checklist for the joint Sales/Finance review:
- Confirm clean-line amount released and its SLA date against the `5th of month` due day.
- Confirm disputed amount excluded from the payment file and visible in the Salesforce Case.
- Confirm each disputed line has a reason code, evidence link, owner, and decision date.
- Confirm contract-price authority used for every price dispute (approved `product_master` price).
- Confirm tier treatment under `CIP-2026-Q1` was re-performed, not copied from a prior month.
- Confirm clawback exposure was considered before any fast payout was approved.
- Confirm the partner communication was sent once, jointly agreed, and filed in the Case.
- Confirm Finance posting reference matches the Case and the payment file.
- Confirm no verbal side-agreement exists outside the Case record.
- Confirm the next review date is booked before the meeting ends.
- Record dissent explicitly if Sales or Finance disagrees, with the evidence that would change the decision.
- Re-test the decision rule next cycle: contract > SAP > POS > email assertion.
- Report the outcome in the monthly governance pack alongside SLA and clawback metrics.
- Archive the Case, evidence pack, approvals, and posting references as one audit bundle.
- Success is defined before the dispute starts, so neither side can move the goalposts after seeing the numbers.

---

---

### Quick-Reference: Canonical Numbers & Rapid Pivots

Say these without hesitation; do not recompute differently in the room.

| Item | Canonical value |
| :--- | :--- |
| Apex (`CUST-101`) Q1 net eligible sales | $120,000.00 |
| Retroactive Gold payout (6.0%) | $7,200.00 |
| Incremental payout (bracketed) | $4,200.00 |
| Rule-misapplication risk | $3,000.00 |
| `SKU-NT-202` wholesale / NIT contract | $350.00 / $300.00 |
| Approved chargeback `CB-2026-014` (100 units) | $5,000.00 |
| Vertex claim at $280.00 (100 units) | $7,000.00 |
| Vertex excess / short-pay | $2,000.00 |
| Case A return (50 x $350.00) | $17,500.00 |
| Case A revised net / entitlement | $102,500.00 / $6,150.00 |
| Case A clawback | $1,050.00 |
| Case B paid (Metro, 4.0% x $55,000.00) | $2,200.00 |
| Case B revised net (Bronze 2.0%) | $45,000.00 / $900.00 |
| Case B Tier-Drop clawback | $1,300.00 |
| Naive (wrong) Case B clawback | $400.00 — never quote this |

| Messy POS fact | Canonical detail |
| :--- | :--- |
| `INV-2026-8802` Metro | `sku-nt-202`, 14/04/2026, QTY text |
| `INV-2026-8803` Vertex | `SKU-NT-999`, 1 Box (10), $900 |
| `INV-2026-8804` Metro return | `SKU-NT-409`, -4, 2026-04-08, $110.00 |
| `INV-2026-8809` Horizon duplicate | `SKU-NT-305`, 20 x $90.00, two batches |
| Batches | `BATCH-2026-04A` 10:00, `BATCH-2026-04B` 16:30 |
| SLA due day (all partners) | 5th of month |
| Metro chronic pattern | Late (8th), messy formatting |

Contracts to name correctly:
- `CON-NIT-2026`: NIT University (`END-901`), 2026 full year,
  `SKU-NT-202` at $300.00, `SKU-NT-101` at $850.00 (NIT).
- `CON-AM-2026`: Apex Mart (`END-902`), ends 2026-06-30,
  `SKU-NT-305` at $75.00, `SKU-NT-409` at $95.00.
- `CON-EDU-2026`: EduCore (`END-903`), 2026 full year,
  `SKU-NT-512` at $65.00.

Products to name correctly:
- `SKU-NT-101` NovaBook Pro 14: list $1,200 / wholesale $950 / COGS $700.
- `SKU-NT-202` UltraView 27" 4K: list $450 / wholesale $350 / COGS $220.
- `SKU-NT-305` ErgoDock Hub: list $120 / wholesale $90 / COGS $50.
- `SKU-NT-409` MechKey Pro: list $150 / wholesale $110 / COGS $60.
- `SKU-NT-512` SecureCam: list $100 / wholesale $75 / COGS $40.
- `SKU-NT-999`: no master row — always quarantine, never price by guess.

Partners to name correctly:
- `CUST-101` Apex Distributors, Tier-1 National, North.
- `CUST-102` Metro Wholesale, Tier-2 Regional, South.
- `CUST-103` Vertex Retail Group, Tier-1 E-Commerce, West.
- `CUST-104` Horizon Tech Solutions, Tier-2 B2B, East.

### Likely Follow-Up Questions & One-Line Pivots

Q: "Why not just pay Vertex the $7,000.00 to keep goodwill?"
A: "$2,000.00 is unapproved under `CON-NIT-2026`; goodwill paid from
unapproved claims becomes the new claimed price next quarter."

Q: "Is the Metro clawback just 4% of the $10,000.00 return?"
A: "No — $400.00 ignores re-rating. Revised net $45,000.00 falls to
Bronze 2.0%, entitlement $900.00, clawback $1,300.00."

Q: "Apex also had a return — why is its clawback only $1,050.00?"
A: "Apex stays Gold: $102,500.00 x 6.0% = $6,150.00;
$7,200.00 - $6,150.00 = $1,050.00. Tier unchanged, maths simpler."

Q: "Who is to blame for Metro's repeated failures?"
A: "No single person: outdated template + no MDM re-onboarding check
+ no pre-submission validation. Fix all three, or it recurs."

Q: "510 vs. 490 — who is right?"
A: "Neither until bridged: timing/in-transit, returns (gross vs. net),
and unmapped SKU first; only the residual is a genuine variance."

Q: "`INV-2026-8809` twice — fraud?"
A: "Evidence says same-day resend (10:00 / 16:30, identical fields).
Contain the $1,800.00 duplicate, pay once, fix the uniqueness key."

Q: "What is your first action in any scenario?"
A: "Freeze the money at risk, hold only the disputed delta, and
re-perform from line level against the system of record."

Q: "How do you close an interview answer?"
A: "Prevention: name the intake control (validation, uniqueness key,
contract-price check, or tier re-rating) and its owner/metric."

### Delivery checklist before you speak
- State the containment action in sentence one.
- Show one recomputation with canonical numbers, not rounded vagueness.
- Name the exact check (table, field, filter, or contract clause).
- Use the script framing: factual, dated, no motive attribution.
- End with the preventive control and how you will measure it.
- If challenged on a number, re-derive it from the master table above;
  conceding a wrong number to be agreeable is a scored error here.

---

## 3. Resume Deep-Dive & Cross-Questioning Guide (Tailored to Your Exact Profile)

Interviewers at Genpact do not just read project bullets—they probe whether you **actually built the logic**, whether you understand **business controls**, and how your **technical stack translates to POS & CIP operations**. Below are the exact tough follow-up questions you should expect on your 3 core projects and your Rannlab internship, paired with crisp **STAR-format** defenses anchored to Commercial Operations terminology.

> **Golden Rule for Defending Any Project:** Always tie your technical step (`PostgreSQL`, `DAX`, `n8n`, `Python`, `UI/UX`) back to **one commercial outcome**: *preventing revenue leakage, protecting gross margin, enforcing auditability, or cutting cycle time*.

---

### 3.1 Project 1: Autonomous Invoice Reconciliation & Payment Recovery Workflow
**Tech Stack:** `n8n`, `PostgreSQL`, `Excel / Google Sheets`, `Webhooks`, `REST APIs`  
**Commercial Ops Bridge:** This project is functionally identical to **CIP 3-Way Match & Automated Exception Alerting**.

#### Q1: "Walk me through the architecture—how does an invoice actually move from PDF to discrepancy alert?"
- **Situation / Task:** Manual invoice reconciliation against Purchase Orders (POs) is slow, error-prone, and risks paying duplicate or overbilled vendor/partner claims.
- **Action:** I built an event-driven `n8n` workflow triggered via webhook when an invoice PDF arrives. After extracting line-item fields (invoice ID, SKU, quantity, unit price, tax/total), the workflow queries `PostgreSQL` to pull the corresponding PO and receipt baseline—mirroring an ERP **3-Way Match**. It runs deterministic variance checks (`qty_billed <= qty_received` and `unit_price == po_price`), logs every check into an immutable audit table, routes clean matches to an approved sheet/ledger, and fires automated discrepancy alerts (with exact variance amounts) for mismatches.
- **Result / Bridge:** Eliminated repetitive line-by-line checking, created a clear audit trail for Finance, and prevented overpayments—the exact control needed when validating distributor chargebacks or vendor invoices at NovaTech.

#### Q2: "What happens if OCR or PDF parsing misreads a character—say `0` vs `O` in an SKU or a misaligned decimal?"
- **Interviewer Intent:** Testing whether you blindly trust automated extraction or design **human-in-the-loop (HITL)** guardrails.
- **Crisp Answer:** *"I never let low-confidence parsed data auto-approve payouts. First, I apply regex/schema validation and master-data lookup in PostgreSQL—if an extracted SKU doesn't exist in `product_master` (like `SKU-NT-999` or an `O`/`0` typo), it fails the foreign-key/lookup check immediately. Second, we check mathematical consistency (`qty * unit_price == line_total` within rounding tolerance). Any line failing schema or math validation is quarantined into an exception queue with the source PDF link attached for human review."*

#### Q3: "How did you handle small rounding differences vs. genuine price discrepancies?"
- **Crisp Answer:** *"In commercial billing, tax rounding can cause `$0.01–$0.50` differences, whereas a unit-price error (like NovaTech `INV-2026-8805` billing `$965` instead of `$950` across 100 units = `$1,500`) is material. In SQL/n8n, I separate tolerance bands: e.g., `ABS(invoice_total - expected_total) <= $1.00` can auto-pass with a `ROUNDING_OK` audit tag, whereas anything above tolerance—or any unit-quantity mismatch (`billed_qty > received_qty`)—hard-blocks payout and triggers an exception alert."*

#### Q4: "How did you prevent duplicate invoice payouts or duplicate alert spam?"
- **Crisp Answer:** *"Idempotency at the database layer. Every ingested invoice record is checked against a composite uniqueness key (`partner_id, invoice_id, sku_id`) in PostgreSQL—conceptually identical to deduplicating `BATCH-2026-04A` vs `BATCH-2026-04B` in POS operations. If the invoice already exists with status `APPROVED` or `OPEN_EXCEPTION`, the workflow logs a `DUPLICATE_SUBMISSION` event without re-triggering payment or spamming Finance."*

#### Q5: "Your project used `n8n` and `PostgreSQL`, while our team uses `SAP`, `Excel`, and `Power Automate`. How would you adapt?"
- **Crisp Answer:** *"The tools change, but the workflow primitives are identical. A webhook or scheduled cron in `n8n` maps 1:1 to a Power Automate trigger (e.g., 'When a partner POS Excel lands in SharePoint'). Querying `PostgreSQL` maps to validating against SAP Master Data or a SQL staging warehouse, and Slack/email exception alerts map to Microsoft Teams/Outlook approvals. Because I understand the underlying logic—schema checks, tolerance gates, and audit logging—I can build inside Power Automate, VBA, or SQL with virtually zero ramp-up."*

---

### 3.2 Project 2: Quick-Commerce Dark Store & Delivery SLA Leakage Diagnosis
**Tech Stack:** `Power BI`, `DAX`, `SQL`, `Excel`, `Python` | **Scale:** `60,000+ order logs`  
**Commercial Ops Bridge:** Directly proves **POS Data Conditioning at scale, Star Schema modeling, and SLA/Margin KPI governance**.

#### Q1: "60,000+ raw order logs are always messy. What was the worst data-quality bug you found, and how did you condition it?"
- **Situation / Task:** Raw quick-commerce logs came with inconsistent timestamps, string-formatted IDs with trailing whitespace, canceled/returned flags mixed into gross totals, and duplicate status pings per order.
- **Action:** Before building visuals, I conditioned the dataset using Python/SQL/Excel principles: trimmed whitespace and standardized casing (`TRIM`/`UPPER`), normalized mixed timestamp formats into ISO dates, deduplicated multiple event pings per `order_id` using `ROW_NUMBER()` to keep the latest terminal state, and explicitly separated `DELIVERED` vs `CANCELLED/RETURNED` rows.
- **Result / Bridge:** Clean First-Pass Yield before modeling prevented inflated order counts and false SLA breaches—exactly what a POS Analyst does when conditioning distributor sell-out files before CIP rebate runs.

#### Q2: "Walk me through your Star Schema—what were your Fact and Dimension tables, and why not one flat table?"
- **Crisp Answer:** *"I structured a clean Star Schema: a central Fact table (`fact_orders` at order-line granularity containing numeric quantities, timestamps, revenue, and SLA flags) surrounded by single-direction `1:Many` Dimension tables (`dim_date`, `dim_store`, `dim_sku`, `dim_delivery_partner`). Using one giant flat table bloats VertiPaq memory with repeated text strings and makes multi-table reconciliation brittle. With a Star Schema, slicers filter cleanly from Dimensions down to Facts without bi-directional filter ambiguity."*

#### Q3: "How did you write the DAX for `Fulfillment Rate` and `Margin Erosion %`, and why Measures instead of Calculated Columns?"
- **Crisp Answer:** *"Ratios MUST be DAX Measures, never Calculated Columns, because percentages cannot be summed across rows—they must recompute dynamically for whatever store, week, or SKU the stakeholder slices."*
  - *Fulfillment Rate:* `DIVIDE([Fulfilled Orders], [Total Valid Orders], 0)`
  - *Margin Erosion %:* `DIVIDE([Gross Margin Before Leakage] - [Net Realized Margin], [Gross Margin Before Leakage], 0)` — or when discounting/SLA penalties erode expected margin, measuring `Discount + SLA Penalty Leakage / Gross Margin`.
  *"Using `DIVIDE()` also prevents `#DIV/0!` visual breaks when a filtered dark store has zero orders on a given day."*

#### Q4: "How did you verify that your Power BI dashboard numbers matched the underlying SQL/Excel truth?"
- **Crisp Answer:** *"I never trust a dashboard until I run a control total tie-out. I ran aggregate SQL queries (total order count, net revenue, SLA breach %) on the conditioned PostgreSQL dataset and cross-checked them card-by-card against an unfiltered Power BI matrix. Whenever there was a mismatch, I checked three usual suspects: accidental `INNER` vs `LEFT` join drops, an unrefreshed/hidden report-level filter, or sign conventions on returns."*

---

### 3.3 Project 3: Competitor SKU Pricing & Commercial Margin Intelligence Study
**Tech Stack:** `Excel`, `SQL`, `Python`, `Power BI`  
**Commercial Ops Bridge:** Proves you understand **Pricing Masters, Promotional Windows, and Protecting Net Margin**—core to CIP evaluation.

#### Q1: "How do you distinguish healthy volume growth from margin-destroying promotional discounting?"
- **Crisp Answer:** *"You have to decompose Revenue into Volume × Net Realized Price, and compare that against Unit COGS. A promotional window can spike unit sales by 30%, yet still destroy total profit dollars if the effective discount (`Off-Invoice + Back-End Rebate`) compresses unit margin below the break-even threshold. In my study, I tracked discount cadences alongside baseline non-promo weeks so stakeholders could see both top-line lift and net margin impact side-by-side."*

#### Q2: "In Commercial Ops, prices and contracts change mid-quarter. How do you model time-sensitive SKU pricing cleanly?"
- **Crisp Answer:** *"With date-effective pricing windows (`valid_from` and `valid_to`, similar to Slowly Changing Dimensions Type 2). You never overwrite an old price in place, because historical POS claims or post-payout clawbacks from Q1 must still validate against Q1's contract rate. In SQL, you join transaction `tx_date BETWEEN pricing.valid_from AND pricing.valid_to`."*

#### Q3: "What metrics mattered most to Commercial/Sales vs. Finance in this pricing study?"
- **Crisp Answer:** *"Sales looks at price competitiveness index, promo lift %, and SKU velocity. Finance focuses on net realized price, discount depth %, and **Margin Erosion %** (how much list/wholesale margin was given back through promotions and rebates). A good Commercial Analyst surfaces both on the same executive view so pricing decisions balance market share with profitability."*

---

### 3.4 Internship: UI/UX Design Intern — Rannlab Technologies
**Core Work:** Designed executive KPI dashboards, mapped operational workflows, performed funnel drop-off root-cause analysis (RCA).

#### Q1: "You did a UI/UX internship—why are you pivoting into Commercial & Operations Analytics?"
- **Crisp Answer:** *"At Rannlab, my best work wasn't choosing colors—it was mapping broken operational workflows, running funnel drop-off root-cause analysis, and designing executive KPI dashboards so decision-makers could spot bottlenecks in 5 seconds. That sparked my interest in the data and financial logic *behind* those KPIs, which led me to build SQL/PostgreSQL reconciliation pipelines, Power BI Star Schemas, and margin intelligence studies. Commercial Ops at Genpact combines both: rigorous data/reconciliation logic plus clear stakeholder reporting."*

#### Q2: "Give a concrete example of funnel drop-off RCA from Rannlab and how that mindset applies to POS/CIP."
- **Crisp Answer:** *"At Rannlab, I mapped user steps to pinpoint exactly which stage caused abnormal drop-off, grouped drop-offs by segment, and redesigned the workflow to remove friction rather than blaming users. In POS Ops, if 20% of partner submissions fail validation every month, I apply that exact RCA lens: segment errors by partner and error type (`date format` vs `unmapped SKU`), isolate the root cause (e.g., outdated Excel template), and fix the intake template so First-Pass Yield jumps."*

#### Q3: "How do you prevent an executive Power BI governance dashboard from becoming cluttered?"
- **Crisp Answer:** *"Follow a 3-tier visual hierarchy: Top row = 4–5 North-Star KPI cards (`SLA %`, `First-Pass Yield %`, `Net Payout $`, `Exception TAT`); Middle row = Trend & Exception breakdown (where is the leakage?); Bottom/Drill-through = Actionable table of specific `invoice_id`s or partners needing follow-up today. Every chart must answer an immediate operational decision."*

---

## 4. HR, Behavioral & Fitment Preparation

### 4.1 "Why Genpact?"
> **Strong Answer Framework (Operational Rigor + Digital/Automation DNA):**  
> *"Two reasons. First, Genpact is a global benchmark in running mission-critical commercial, finance, and supply-chain operations at enterprise scale—where data accuracy and SLA discipline directly protect millions in partner payouts and margin. Second, Genpact actively blends operational domain rigor with modern analytics and automation. With my foundation in SQL, Excel, Power BI, and workflow automation (`n8n`/APIs), I don't just want to execute manual checklists—I want to execute POS and CIP operations with 100% accuracy while continuously spotting ways to automate repetitive reconciliations and improve First-Pass Yield."*

### 4.2 "POS Programs vs. Customer Incentive Programs (CIP) — Which Do You Prefer?"
> **Balanced, High-Maturity Answer:**  
> *"I genuinely enjoy how tightly connected they are—in fact, clean POS data is the fuel that makes CIP payouts accurate. If I'm in **POS Programs**, I love the upstream data engineering challenge: conditioning messy distributor files, enforcing partner SLAs, and improving First-Pass Yield. If I'm in **CIP**, I love the financial precision side: reconciling net eligible sales against SAP contracts, computing tiered rebates and chargebacks, and preventing overpayment leakage through 3-way validation. Because my projects cover both noisy 60k-row log conditioning and automated invoice reconciliation, I'm excited to contribute strongly in whichever track the team needs most."*

### 4.3 Global Stakeholders, Deadlines & Rotational/Overlap Shifts
- **Month-End / Quarter-End Pressure:** Acknowledge calmly that closeout windows are non-negotiable; share your habit of **front-loading validations before Day 5** rather than waiting for Day 30.
- **Global Time Zones / Rotational Shifts:** *"I'm completely comfortable with rotational shifts or US/EMEA overlap windows—in global commercial ops, resolving a partner dispute or SAP closeout blocker in real time across Sales and Finance time zones is what protects SLA compliance."*
- **Attention-to-Detail Proof Point:** Cite your PostgreSQL invoice tolerance/dedup checks and 60k-row data conditioning—concrete proof you verify numbers before reporting them.

---

---

**Navigation:** [← Module 5: Enterprise Tools & Automation](./05_Enterprise_Tools_and_Automation.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | [Next: Module 7 — Cheatsheet & Mock Test →](./07_Quick_Revision_Cheatsheet_and_Mock_Test.md)
