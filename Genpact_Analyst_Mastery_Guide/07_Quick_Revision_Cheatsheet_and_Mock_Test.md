# Module 7 (Bonus): Quick Revision Cheat Sheet & 25-Question Mock Assessment
## NovaTech Electronics Inc. | Commercial Operations & Business Analytics

> **Navigation:** [← Module 6: Scenarios & Interview Prep](./06_Scenarios_RCA_and_Interview_Prep.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | **Module 7: Cheatsheet & Mock Test**
>
> **How to use this file:** Revise Section 1 in 10 minutes, then attempt Section 2
> closed-book in 60 minutes. Do not scroll down to **Section 3 (Complete Answer Key)** until the timer ends.
> All SKUs, partners, prices, tiers, and table names follow the canonical NovaTech schema in [00_INDEX_AND_STUDY_PLAN.md](./00_INDEX_AND_STUDY_PLAN.md).

---

## 1. 1-Page Rapid-Fire Revision Cheat Sheet

### 1.1 — 15 Essential Domain Terms (1 crisp line each)

1. **Sell-In vs Sell-Out:** Sell-In is NovaTech selling to the distributor
   (SAP invoice, e.g. CUST-101 Apex at $950 wholesale for SKU-NT-101);
   Sell-Out is the distributor reselling onward, proven by POS to an
   end buyer (e.g. END-901 NIT University) — incentives pay on Sell-Out.
2. **Data Conditioning:** Cleaning raw partner POS before any math —
   trim/case-normalise names and SKUs, parse text quantities and mixed
   dates, map UoM, drop duplicates, flag unmapped SKUs for MDM review.
3. **First-Pass Yield (FPY):** % of POS lines accepted with zero manual
   rework on first submission; FPY = Clean Lines / Total Lines Received.
4. **Net Eligible Sales:** Gross eligible Sell-Out sales minus returns,
   cancellations, and ineligible/out-of-contract lines for the program
   period — the only base on which a tier or rebate % may be applied.
5. **Retroactive vs Incremental Tier:** Retroactive applies the achieved
   tier % to every dollar; Incremental applies each tier % only to the
   dollars inside that bracket — mixing them up is the $3,000 Apex trap.
6. **Chargeback:** A distributor claim crediting the gap between what it
   paid NovaTech (wholesale) and the approved contract price it charged
   the end buyer, e.g. ($350 − $300) on SKU-NT-202 under CON-NIT-2026.
7. **Clawback:** Recovery of a rebate already paid when post-payout
   returns shrink Net Eligible Sales — recompute full entitlement at the
   revised tier, never just claw back return × old %.
8. **3-Way Match:** PO price/qty must agree with GRN received qty and
   supplier invoice before payment; pay only the matched qty × PO price
   and block the variance for investigation.
9. **Credit Memo vs Debit Memo:** Credit Memo reduces what the partner/
   vendor owes you or refunds them (chargeback credit); Debit Memo
   increases what they owe you (clawback recovery, blocked-variance debit).
10. **MDM (Master Data Management):** Governed single source for partner,
    SKU, buyer, and contract masters; unmapped values like SKU-NT-999 are
    quarantined to MDM, never invented or silently dropped in a report.
11. **O2C vs P2P:** Order-to-Cash is NovaTech selling (quote→invoice→cash,
    SAP/CRM); Procure-to-Pay is NovaTech buying (PO→GRN→invoice→pay,
    the 3-Way Match world) — same match discipline, opposite direction.
12. **Accrual True-Up:** Monthly provision at estimated entitlement vs
    actual payout at period-end; True-Up = Actual Paid − Accrued, booked
    as P&L adjustment so margin is never overstated mid-quarter.
13. **SLA Compliance %:** POS lines submitted by the due date (5th of
    month for all four NovaTech partners) / total lines due × 100;
    Metro's 8th-of-month habit is a compliance breach, not a rounding error.
14. **Margin Erosion %:** (Gross Margin % at wholesale − Realized Margin %
    after chargebacks/rebates); erosion in bps (100 bps = 1 pp) tells
    Finance what the channel program truly cost per point of margin.
15. **CIP (Channel Incentive Program):** The NovaTech rebate scheme
    (e.g. CIP-2026-Q1: Bronze 2% / Silver 4% / Gold 6% on Net Eligible
    Sales) under which POS proof, tiers, accruals, and clawbacks operate.

### 1.2 — Top 12 Excel Formulas (Name + Exact Syntax Pattern + When Used)

| # | Formula | Exact syntax pattern | When used / trap avoided |
|---|---|---|---|
| 1 | XLOOKUP | `=XLOOKUP(lookup_value, lookup_array, return_array, "Not Found", 0)` | Map raw partner/SKU to master; exact-match 0 avoids fuzzy wrong hits |
| 2 | INDEX+MATCH | `=INDEX(return_range, MATCH(lookup_value, lookup_range, 0))` | Classic lookup; MATCH 0 = exact, never approximate on IDs |
| 3 | TEXTSPLIT | `=TEXTSPLIT(TRIM(A2), " ")` or `=TEXTSPLIT(C2,":",,)` | Split "QTY: 5 pcs"; follow with VALUE() — text qty breaks SUM |
| 4 | VALUE + SUBSTITUTE | `=VALUE(SUBSTITUTE(SUBSTITUTE(B2,"QTY:","")," pcs",""))` | Convert text quantities/prices ("$950", "350") to numbers |
| 5 | DATEVALUE / DATE parsing | `=DATEVALUE(SUBSTITUTE(SUBSTITUTE(A2,"/","-")," ","-"))` then fix with DATE(RIGHT...) | Mixed dates ("14/04/2026", "Apr 04, 26"); DATEVALUE alone swaps DD/MM silently |
| 6 | IF + ISNA guard | `=IF(ISNA(XLOOKUP(...)),"UNMAPPED",XLOOKUP(...))` | Quarantine SKU-NT-999 to MDM queue instead of #N/A or a guessed price |
| 7 | SUMIFS | `=SUMIFS(sales_range, partner_range, "CUST-101", type_range, "SALE", date_range, ">=2026-01-01")` | Net Eligible Sales by partner/type/period in one auditable formula |
| 8 | COUNTIFS | `=COUNTIFS(partner_range, A2, status_range, "Late")` | SLA Compliance numerator/denominator without helper pivots |
| 9 | Nested IF tier rate | `=IF(net>=100000.01,0.06,IF(net>=50000.01,0.04,0.02))` | Retroactive rate lookup on CIP-2026-Q1 brackets; test boundaries |
| 10 | Incremental bracket maths | `=MIN(net,50000)*0.02+MAX(MIN(net,100000)-50000,0)*0.04+MAX(net-100000,0)*0.06` | Marginal-bracket payout; MAX(...,0) stops negative bracket credit |
| 11 | IFERROR gross-up / division guard | `=IFERROR((wholesale-contract)/wholesale,0)` | Margin % per unit without #DIV/0! when wholesale is blank/messy |
| 12 | EOMONTH + DATEDIF SLA check | `=IF(submitted<=EOMONTH(period_start,0)+4,"On-Time","Late")` | 5th-of-month SLA flag; DATEDIF(submit, due, "d") quantifies days late |

Excel discipline: lock lookup ranges with `$`, keep raw data untouched in
its own tab, clean in a staging tab, calculate in a third — an interviewer
will ask where the "$950" text became a number and who approved it.

### 1.3 — Top 10 PostgreSQL Patterns (Name + Exact Pattern + Trap Avoided)

1. **Exact ID lookup (never LIKE on keys):**
   `SELECT * FROM product_master WHERE sku_id = 'SKU-NT-101';`
   Trap: `LIKE '%101%'` pulls SKU-NT-101 plus lookalikes into a claim.
2. **Case/space normalised join key:**
   `ON UPPER(TRIM(p.sku_id)) = UPPER(TRIM(m.sku_id))`
   Trap: raw POS `"sku-nt-202"` silently failing to join product_master.
3. **Net eligible sales (sign-aware aggregation):**
   `SUM(CASE WHEN tx_type='SALE' THEN reported_qty*reported_unit_price
       WHEN tx_type='RETURN' THEN -reported_qty*reported_unit_price END)`
   Trap: SUM of qty ignoring RETURN lines inflates the tier base.
4. **Duplicate batch detection:**
   `SELECT invoice_id, COUNT(*) c FROM partner_pos_submissions
    GROUP BY invoice_id HAVING COUNT(*) > 1;`
   Trap: Horizon INV-2026-8809 double-counted from BATCH-2026-04A/B.
5. **Anti-join for unmapped SKUs:**
   `SELECT p.* FROM partner_pos_submissions p
    LEFT JOIN product_master m ON UPPER(TRIM(p.sku_id))=UPPER(TRIM(m.sku_id))
    WHERE m.sku_id IS NULL;`
   Trap: INNER JOIN silently deleting SKU-NT-999 from revenue/FPY maths.
6. **Tier assignment by range join:**
   `JOIN incentive_tiers t ON net_sales BETWEEN t.min_net_sales AND t.max_net_sales
    AND t.program_id='CIP-2026-Q1'`
   Trap: off-by-one at $50,000.00/$50,000.01 boundary paying wrong %.
7. **Chargeback claim join (contract price, not claimed price):**
   `SELECT (s.unit_wholesale_price - m.contract_price) * s.shipped_qty
    FROM sap_invoices s JOIN product_master m USING(sku_id)
    WHERE s.partner_id='CUST-101';`
   Trap: trusting the partner's claimed $280 instead of approved $300.
8. **Late-SLA flag:**
   `CASE WHEN DATE_TRUNC('month', submitted_date) + INTERVAL '4 days'
        >= submitted_date THEN 'On-Time' ELSE 'Late' END`
   Trap: comparing submitted_at timestamps and missing the 5th due rule.
9. **Dedupe keeping deterministic submission (Latest `DESC` or Earliest `ASC` per SOP):**
   `SELECT DISTINCT ON (invoice_id) * FROM partner_pos_submissions
    ORDER BY invoice_id, submitted_at DESC;`
   Trap: keeping arbitrary duplicate batches instead of a deterministic tie-break (keep latest `DESC` for corrected resubmissions as in Module 3 Q13, or earliest `ASC` if first-valid wins).
10. **Contract validity filter:**
    `WHERE tx_date BETWEEN '2026-01-01' AND '2026-12-31'`
    Trap: paying CON-AM-2026 claims after its 2026-06-30 expiry.

### 1.4 — Top 8 Power BI / DAX Patterns (Measure Name + Exact DAX + Context)

1. **Net Eligible Sales:**
   `Net Eligible Sales = CALCULATE(SUM(POS[NetAmount]), POS[Eligible]="Y")`
   Context: filter context by partner/month; Eligible flag set upstream
   in conditioning, never re-decided inside the visual.
2. **Sell-In (SAP):**
   `Sell-In Sales = CALCULATE(SUM(SAP[Amount]), SAP[TxType]="SALE") - CALCULATE(SUM(SAP[Amount]), SAP[TxType]="RETURN")`
   Context: compare against Sell-Out to expose channel stuffing.
3. **SLA Compliance %:**
   `SLA Compliance % = DIVIDE(CALCULATE(COUNTROWS(POS), POS[SLAStatus]="On-Time"), COUNTROWS(POS))`
   Context: DIVIDE returns blank on zero rows — no DIV/0! on empty months.
4. **First-Pass Yield %:**
   `FPY % = DIVIDE(CALCULATE(COUNTROWS(POS), POS[Rework]="N"), COUNTROWS(POS))`
   Context: slice by partner (Metro/CUST-102 will visibly lag).
5. **Retroactive Rebate Accrual:**
   `Rebate Accrual = [Net Eligible Sales] * VAR r = SWITCH(TRUE(), [Net Eligible Sales]>=100000.01, 0.06, [Net Eligible Sales]>=50000.01, 0.04, 0.02) RETURN r`
   Context: variable VAR defined before RETURN; boundaries match CIP-2026-Q1.
6. **Chargeback Credit (approved):**
   `Approved Chargeback = SUMX(POS, (POS[WholesalePrice]-POS[ContractPrice])*POS[Qty])`
   Context: row-context SUMX beats SUM of a precomputed column that
   drifts when prices are corrected in SAP.
7. **Margin Erosion (pp):**
   `Margin Erosion pp = DIVIDE([Gross Margin $]-[Realized Margin $], [Sell-In Sales])`
   Context: format as %; convert to bps in the label (×10,000), don't
   mix pp and bps in one KPI card.
8. **Same-period comparison (YoY/MoM):**
   `Net Sales PY = CALCULATE([Net Eligible Sales], SAMEPERIODLASTYEAR(POS[TxDate]))`
   Context: needs a marked Date table; SAMEPERIODLASTYEAR on raw tx_date
   without a calendar silently misaligns leap months.

### 1.5 — 5-Step RCA & Stakeholder Escalation Checklist

1. **Contain & freeze:** Stop the payout/report run, snapshot the exact
   batch/model version (e.g. BATCH-2026-04A/B), and quantify exposure in
   $ and lines before touching any data.
2. **Reproduce & isolate:** Re-run raw→clean→calc on the smallest failing
   slice (one partner, one SKU, one invoice); separate data-conditioning
   faults from formula/logic faults from master-data faults.
3. **Root-cause with evidence:** State cause, proof query/formula, and
   blast radius ("Metro text-qty parse dropped 12 lines, $X understated")
   — no "system issue" without a reproducible example row.
4. **Correct & control:** Fix at source (MDM mapping, partner template,
   validation rule), re-run, and add a preventive check (FPY/SLA gate,
   duplicate-batch block) so the same failure cannot pass first-pass.
5. **Escalate & communicate:** One-page note to stakeholders — impact $,
   what was paid/blocked, clawback/credit-memo decision, owner, and date;
   escalate to Finance/Commercial Ops lead the same day if payout or
   partner trust is at stake, never bury a variance in a footnote.

Remember the interviewer's favourite traps: TEXT numbers that SUM to 0,
DD/MM dates swapped by DATEVALUE, LIKE on IDs, claimed vs approved
contract price, clawback at old rate × returns, and retroactive math
applied to an incremental contract (or vice versa).

---
---

## 2. 25-Question Full Mock Assessment (60-Minute Timed Simulation)

Instructions: Closed-book. Answers are located at the bottom in Section 3.

### Part A (Q1–Q10): Multiple-Choice Questions

Q1. [Domain/POS] NovaTech ships 100 × SKU-NT-202 to Apex (CUST-101) at
$350 wholesale. Apex resells 80 to NIT University under CON-NIT-2026.
Which pair correctly labels the two events?
A. Sell-In = 100 units; Sell-Out = 80 units (POS-proven)
B. Sell-In = 80 units; Sell-Out = 100 units (SAP-proven)
C. Both are Sell-Out because both leave NovaTech's warehouse
D. Sell-In = 100 units; Sell-Out = 100 units until POS arrives

Q2. [Domain/POS] POS line INV-2026-8802 arrives as partner
`"  metro   wholesale "`, SKU `"sku-nt-202"`, qty `"QTY: 5 pcs"`, price
`"350"`. What is the correct first-pass conditioning sequence?
A. SUM the qty, then fix the partner name for display only
B. TRIM/UPPER the SKU and partner, strip text to numeric qty/price,
   then match to masters; quarantine if unmapped
C. Reject the whole Metro batch because any messy line fails FPY for all
D. Leave text as-is; Power BI will coerce it during visualisation

Q3. [Domain/CIP] A partner's Net Eligible Sales fall after a post-payout
return, and the partner drops from Silver (4%) to Bronze (2%). The
clawback must be calculated as:
A. Return value × 4%
B. Amount originally paid − (revised net sales × 2%)
C. Return value × 2%
D. No clawback, because the rebate was already paid in good faith

Q4. [Excel] In Excel, `=SUM(B2:B10)` returns 0 even though B2:B10 visibly
shows 10, 5, 20. The most likely cause and fix are:
A. Range too large; shorten the range
B. Cells are text ("QTY: 5 pcs", "$950"); convert with VALUE/SUBSTITUTE
   or Text-to-Columns, then SUM
C. Calculation is manual; press F9 permanently and move on
D. Column B needs currency formatting; formatting fixes stored text

Q5. [Excel] Which formula returns the approved contract price for the
SKU in A2, or the text "UNMAPPED" if the SKU is not in the master?
A. `=VLOOKUP(A2, Master!$A:$B, 2, TRUE)`
B. `=XLOOKUP(A2, Master!$A:$A, Master!$F:$F, "UNMAPPED", 0)`
C. `=INDEX(A2, MATCH("UNMAPPED", Master!$A:$A, 0))`
D. `=IF(A2="SKU-NT-999", 0, VLOOKUP(A2, Master!$A:$F, 6, FALSE))`

Q6. [Excel] Net eligible sales are in cell H2. Which formula gives the
RETROACTIVE rebate under CIP-2026-Q1 (2% to $50,000; 4% to $100,000;
6% above $100,000.01), applied to the full amount?
A. `=H2*IF(H2>=100000.01,0.06,IF(H2>=50000.01,0.04,0.02))`
B. `=H2*0.02 + H2*0.04 + H2*0.06`
C. `=IF(H2>=100000.01,H2*0.06,0)`
D. `=MIN(H2,50000)*0.02+MAX(MIN(H2,100000)-50000,0)*0.04+MAX(H2-100000,0)*0.06`

Q7. [SQL] Which PostgreSQL query correctly totals Net Eligible Sales
(SALE positive, RETURN negative) from partner_pos_submissions?
A. `SELECT SUM(reported_qty) FROM partner_pos_submissions;`
B. `SELECT SUM(CASE WHEN tx_type='SALE' THEN reported_qty*reported_unit_price WHEN tx_type='RETURN' THEN -reported_qty*reported_unit_price END) FROM partner_pos_submissions;`
C. `SELECT SUM(reported_qty*reported_unit_price) FROM partner_pos_submissions WHERE tx_type IN ('SALE','RETURN');`
D. `SELECT SUM(reported_qty*reported_unit_price) FROM partner_pos_submissions WHERE tx_type='SALE';`

Q8. [SQL] Horizon uploaded INV-2026-8809 in BATCH-2026-04A (10:00) and
again in BATCH-2026-04B (16:30). Which query finds such duplicates
across partner_pos_submissions?
A. `SELECT invoice_id FROM partner_pos_submissions WHERE batch_id='BATCH-2026-04B';`
B. `SELECT invoice_id, COUNT(*) FROM partner_pos_submissions GROUP BY invoice_id HAVING COUNT(*)>1;`
C. `SELECT DISTINCT invoice_id FROM partner_pos_submissions;`
D. `SELECT * FROM partner_pos_submissions ORDER BY submitted_at DESC LIMIT 1;`

Q9. [Power BI/DAX] Which DAX measure safely computes SLA Compliance %
(= On-Time lines / Total lines) with no DIV/0! error?
A. `SLA % = CALCULATE(COUNTROWS(POS), POS[SLAStatus]="On-Time") / COUNTROWS(POS)`
B. `SLA % = DIVIDE(CALCULATE(COUNTROWS(POS), POS[SLAStatus]="On-Time"), COUNTROWS(POS))`
C. `SLA % = SUM(POS[OnTimeFlag])`
D. `SLA % = AVERAGE(POS[SubmittedDate])`

Q10. [Power BI/DAX] A card must show Apex's Net Eligible Sales only for
eligible SALE lines in the selected month. The correct measure pattern is:
A. `= SUM(POS[Amount])` with a visual-level filter typed by hand
B. `Net Eligible Sales = CALCULATE(SUM(POS[NetAmount]), POS[PartnerID]="CUST-101", POS[Eligible]="Y", POS[TxType]="SALE")`
C. `Net Eligible Sales = SUMX(POS, POS[PartnerID])`
D. `Net Eligible Sales = TOTALYTD(SUM(POS[Amount]), POS[TxDate])` with no filters

## Part B (Q11–Q15): Hands-On Excel & PostgreSQL Writing Challenges

### Q11 — Excel: Chargeback credit per line (write the exact formula)

Grid `Chargeback_Calc` (headers in row 1):
- A: `SKU_ID` | B: `Qty_Sold` | C: `Wholesale_Unit` | D: `Contract_Unit`
- E: `Claimed_Contract` | F: `Tx_Type` | G: `Approved_Chargeback` | H: `Overclaim_Rejected`

Rows 2–5:
- Row 2: SKU-NT-202 | 100 | 350 | 300 | 280 | SALE
- Row 3: SKU-NT-101 | 80 | 950 | 850 | 820 | SALE
- Row 4: SKU-NT-202 | 5 | 350 | 300 | 300 | RETURN
- Row 5: SKU-NT-999 | 10 | 900 | (blank) | 800 | SALE

Write the exact Excel formula for G2 (copyable down) that credits
(Wholesale − Approved Contract) × Qty for SALE lines only, returns 0
for RETURN lines, and returns "CHECK" if Contract_Unit is blank.
Then write H2: claimed overclaim per unit × qty, floored at 0, SALE only.

### Q12 — Excel: Condition one messy POS row + SLA flag

Grid `POS_Raw`: A=`Partner_Raw`, B=`SKU_Raw`, C=`TxDate_Raw`,
D=`Qty_Raw`, E=`Price_Raw`, F=`Submitted_Date`. Data in row 2:
`"  metro   wholesale "` | `"sku-nt-202"` | `"14/04/2026"` |
`"QTY: 5 pcs"` | `"350"` | 2026-04-08.

In G2:J2 write formulas (copyable down) for: G2 clean partner
(UPPER+TRIM, collapse internal spaces), H2 clean numeric qty from D2,
I2 a true Excel date in row 2's C2 that cannot swap day/month, and
J2 `"Late"` if F2 is after the 5th of the submission month else
`"On-Time"` (SLA due day = 5). State one reason DATEVALUE alone is
unsafe for the C2 format shown.

### Q13 — PostgreSQL: Net Eligible Sales & tier by partner (CIP-2026-Q1)

Using the NovaTech PostgreSQL tables `partner_pos_submissions` and
incentive_tiers, write one PostgreSQL query returning, per partner_id:
`partner_id`, `net_eligible_sales` (SALE positive, RETURN negative,
amount = reported_qty × reported_unit_price), matched `tier_name`,
and `retroactive_rebate` = net × rebate_pct. Restrict to
program_id = 'CIP-2026-Q1' and tx_date in Q1 2026
(2026-01-01 to 2026-03-31). Order by net_eligible_sales DESC.

### Q14 — PostgreSQL: Approved vs claimed chargebacks (Apex/CUST-101)

Using sap_invoices joined to product_master, write one PostgreSQL
query for partner CUST-101, tx_type='SALE', returning per sku_id:
`sku_id`, `units_sold` (SUM shipped_qty), `approved_chargeback`
= SUM((wholesale_price − contract_price) × shipped_qty) using
product_master prices, and `avg_wholesale`. Exclude SKUs where
contract_price >= wholesale_price. Group by sku_id.

### Q15 — PostgreSQL: Duplicate & unmapped POS audit

Write PostgreSQL (one or two statements) that outputs:
(a) every invoice_id appearing more than once in
partner_pos_submissions, with its row count and the batch_ids involved;
(b) every submitted row whose UPPER(TRIM(sku_id)) has no match in
product_master, returning submission_id, invoice_id, sku_id, partner_id.
Use an anti-join for (b) — do not use NOT IN with a nullable subquery
without explaining why.

## Part C (Q16–Q20): Commercial Math & Rebate Calculation Problems

Show every step. Use the EXACT locked inputs below. Money to cents,
percentages to 2 decimals unless bps are asked.

Q16. Retroactive vs Incremental Rebate.
Partner Net Eligible Sales = $140,000. CIP-2026-Q1 tiers:
0–50k: 2%; 50k–100k: 4%; 100k+: 6%.
(a) Compute the Retroactive (all-dollar) rebate and the rate applied.
(b) Compute the Incremental (marginal-bracket) rebate, bracket by bracket.
(c) State the variance between the two methods and what contract
wording failure it represents.

Q17. Chargeback Credit Memo.
80 units of SKU-NT-101. Wholesale = $950/unit. NIT Contract
(CON-NIT-2026) = $850/unit. Partner claims a contract price of
$820/unit.
(a) Compute the approved Chargeback Credit Memo NovaTech should issue.
(b) Compute the rejected overclaim amount and the per-unit overclaim.
(c) State which document is issued to the partner and in whose favour.

Q18. Tier-Drop Clawback.
Partner was paid $3,600 (4% on $90,000, Silver Tier). Later returns of
$45,000 reduce Net Eligible Sales to $45,000 (2% Bronze Tier).
(a) Compute the revised entitlement.
(b) Compute the Clawback Due (Debit Memo amount).
(c) Show why "4% × $45,000" is the wrong clawback and by how much it
would under-recover.

Q19. 3-Way Match Payable & Blocked Variance.
PO = 200 units @ $110. GRN = 180 units received intact.
Invoice = 200 units @ $115.
(a) Compute the Approved Payable Amount (matched qty × PO price).
(b) Compute the total Blocked Variance (invoice total − approved payable).
(c) Decompose the blocked variance into quantity and price components.

Q20. Margin Erosion % after Chargeback.
SKU-NT-202: Wholesale $350, COGS $220, Contract $300. Volume 100 units.
(a) Compute Gross Margin % at wholesale (per unit and total).
(b) Compute Realized Margin % after the approved chargeback to $300.
(c) Compute Margin Erosion in percentage points and in basis points.

## Part D (Q21–Q25): Live Technical Interview Scenario Prompts

Answer aloud, 90 seconds each. Structure: situation → action → result
→ control you would add. Use NovaTech names/numbers where relevant.

Q21. "Your dashboard shows Apex at Gold tier, but Finance says the
rebate accrual is overstated by $3,000. Walk me through how you find
the error in 10 minutes."
State exactly which two rebate methods you would recompute, on which
sales base, and what you would show Finance.

Q22. "Metro Wholesale's POS file arrives with text quantities, mixed
dates, and padded names every month, and their FPY is the worst in the
channel. What do you fix in Excel/SQL this week, and what do you
escalate to the partner commercially?"

Q23. "A partner claims a $820 contract price on SKU-NT-101 where the
approved NIT price is $850. They threaten to withhold payment on the
full invoice. How do you respond, what do you pay, what do you block,
and what document evidences each?"

Q24. "Horizon's duplicates doubled one invoice in April POS. The
month-end pack is already circulated. Tell me your correction,
restatement, and stakeholder communication — in order."

Q25. "Tell me about the hardest data-quality or stakeholder conflict
you have handled. What was the business impact in $ or %, how did you
prove the root cause, and what control prevents recurrence?"
(Tie your answer to a real example; quantify wherever possible.)

---

## 3. Complete Answer Key & Step-by-Step Explanations

> **Scoring Guide (100 pts total):** Q1-Q10 = 1 pt each (10 pts); Q11-Q15 = 4 pts each (20 pts: correct logic 2, exact syntax/coordinates 1, expected output/boundary handling 1); Q16-Q20 = 6 pts each (30 pts: workings 3, correct tier/method 2, interpretation 1); Q21-Q25 = 8 pts each (40 pts: structure 2, correct NovaTech numbers/method 3, control/next step 2, clarity under time 1).
> Pass standard for interview readiness: 75+ with NO fatal error on Q16-Q19 (wrong rebate method, paying claimed price, or clawback at old %).

---
### Part A — Q1-Q10 (MCQs): Correct Option, Why Right, Why the Trap Fails

**Q1. [Domain/POS] Correct: A.**
Why right: Sell-In = NovaTech -> distributor (SAP-proven, 100 units at $350);
Sell-Out = distributor -> end buyer (POS-proven, 80 units to NIT University).
Why trap: B swaps Sell-In and Sell-Out; C blurs both; D assumes unsold 20 units are Sell-Out before POS arrives. Incentives pay only on the 80 POS-proven, eligible Sell-Out units.

**Q2. [Domain/POS] Correct: B.**
Why right: Line-by-line conditioning first — TRIM/UPPER names and SKU, strip
"QTY:"/"pcs" and text price to numbers, map to masters, quarantine unmapped.
Why trap: A SUMs text (returns 0); C punishes clean lines for one bad line;
D delegates coercion to Power BI, where text silently drops out of SUMs.

**Q3. [Domain/CIP] Correct: B.**
Why right: Tier-drop clawback = amount originally paid minus revised
entitlement at the NEW tier: paid - (revised net sales x 2%). Recompute the
whole entitlement, then recover the difference.
Why trap: A (return x 4%) and C (return x 2%) both price only the returned
dollars and miss repricing every surviving dollar from 4% to 2%. D ignores
the contract recovery right Quantified in Q18 below ($900 under-recovery).

**Q4. [Excel] Correct: B.**
Why right: SUM ignores text. "QTY: 5 pcs", "$950", "350" are stored as text,
so =SUM(B2:B10) = 0. Convert with VALUE(SUBSTITUTE(...)) or Text-to-Columns,
then SUM. Verify with =ISTEXT() / a check total against source.
Why trap: D formatting never converts stored text; C F9 recalculates the
same text faster; A range size is irrelevant. Classic interviewer trap #1.

**Q5. [Excel] Correct: B.**
Why right: =XLOOKUP(A2, Master!$A:$A, Master!$F:$F, "UNMAPPED", 0) — exact
match (0), returns "UNMAPPED" instead of #N/A, locked ranges ($), no column-
index brittleness if Master columns move.
Why trap: A uses TRUE (approximate) — returns nearest lower match, silently
wrong on SKU-NT-999. D hard-codes one bad SKU and returns 0, which looks
like a real $0 price. C looks up the wrong value entirely.

**Q6. [Excel] Correct: A.**
Why right: =H2*IF(H2>=100000.01,0.06,IF(H2>=50000.01,0.04,0.02)) picks ONE
rate from the achieved tier and applies it to ALL of H2 — retroactive.
Boundaries (>=100000.01 / >=50000.01) match CIP-2026-Q1 exactly.
Why trap: D is the INCREMENTAL formula — correct maths, wrong question.
B sums three full-amount rates (12% effectively). C pays nothing below Gold.

**Q7. [SQL] Correct: B.**
Why right: Sign-aware CASE — SALE adds qty x price, RETURN subtracts it —
the only option that nets returns against sales in the tier base.
Why trap: C sums RETURN lines as positive (inflates base). D ignores returns
entirely (same inflation, different route). A sums units, not dollars.

**Q8. [SQL] Correct: B.**
Why right: GROUP BY invoice_id HAVING COUNT(*) > 1 finds every invoice_id
submitted more than once, regardless of batch — catches INV-2026-8809 in
BATCH-2026-04A (10:00) and BATCH-2026-04B (16:30).
Why trap: A lists one batch (no duplication test). C DISTINCT hides dupes.
D shows latest row only. Always add batch_ids via STRING_AGG (see Q15).

**Q9. [Power BI/DAX] Correct: B.**
Why right: DIVIDE(numerator, denominator) returns BLANK on zero denominator
instead of erroring the whole visual — demo-safe on empty months/partners.
Why trap: A plain "/" throws #DIV/0! when COUNTROWS(POS) = 0. C returns a
count, not a %. D averages dates — meaningless. SLA % = On-Time / Total.

**Q10. [Power BI/DAX] Correct: B.**
Why right: CALCULATE(SUM(POS[NetAmount]), PartnerID="CUST-101",
Eligible="Y", TxType="SALE") resets filter context in the measure itself:
Apex only, eligible only, SALE only, within the selected month.
Why trap: A hand-typed visual filter breaks reuse/slicing. D TOTALYTD
changes the time grain instead of filtering. Eligibility is decided upstream
in conditioning — the measure must respect it, not re-decide it.

---

### Part B — Q11-Q15 (Excel & SQL): Exact Copy-Paste-Ready Solutions

#### Q11 — Excel: Chargeback credit per line (Chargeback_Calc!G2:H5)

Grid recap (07a): A SKU_ID, B Qty_Sold, C Wholesale_Unit, D Contract_Unit,
E Claimed_Contract, F Tx_Type, G Approved_Chargeback, H Overclaim_Rejected.

G2 (copy down G2:G5):
`=IF(D2="","CHECK",IF(F2<>"SALE",0,(C2-D2)*B2))`
H2 (copy down H2:H5):
`=IF(F2<>"SALE",0,MAX((D2-E2),0)*B2)`

Logic, in evaluation order:
1. G2 checks CONTRACT first: blank D2 -> "CHECK" (unmapped/master missing,
   e.g. SKU-NT-999 row 5). Never credit (wholesale - blank) as wholesale.
2. Non-SALE (RETURN row 4) -> 0 in both columns; returns reduce eligible
   sales via the SUMIFS/CASE sign logic, they do not earn chargeback credit.
3. SALE: G credits the APPROVED gap (C-D) x qty; H rejects only the excess
   of approved contract over claimed price, MAX(...,0) floored so a claimed
   price ABOVE approved never produces a negative "overclaim".

Expected results (paste and check before moving on):
- Row 2 (NT-202, 100, 350/300/280, SALE): G2 = (350-300)x100 = **$5,000.00**;
  H2 = (300-280)x100 = **$2,000.00** (the Vertex-style overclaim).
- Row 3 (NT-101, 80, 950/850/820, SALE): G3 = (950-850)x80 = **$8,000.00**;
  H3 = (850-820)x80 = **$2,400.00** (ties exactly to Q17).
- Row 4 (NT-202, 5, 350/300/300, RETURN): G4 = **0**; H4 = **0**.
- Row 5 (NT-999, 10, 900/blank/800, SALE): G5 = **"CHECK"** -> MDM queue;
  H5 = **0** (no approved contract to overclaim against; do not invent one).
Trap avoided: using E (claimed) in G would pay $7,000 on row 2 and $10,400
on row 3 — paying the partner's assertion instead of the contract.

#### Q12 — Excel: Condition one messy POS row + SLA flag (POS_Raw!G2:J2)

Row 2 raw: A2 `"  metro   wholesale "`, B2 `"sku-nt-202"`, C2 `"14/04/2026"`,
D2 `"QTY: 5 pcs"`, E2 `"350"`, F2 = 2026-04-08. Copy every formula down.

G2 clean partner (UPPER + TRIM; TRIM also collapses internal runs of spaces):
`=TRIM(UPPER(A2))`  ->  **METRO WHOLESALE**
H2 clean numeric qty (strip label/units, then VALUE — text breaks SUM):
`=VALUE(TRIM(SUBSTITUTE(SUBSTITUTE(D2,"QTY:",""),"pcs","")))`  ->  **5**
I2 true Excel date, day/month forced (DD/MM/YYYY positions, no locale guess):
`=DATE(VALUE(INDEX(TEXTSPLIT(C2,"/"),3)),VALUE(INDEX(TEXTSPLIT(C2,"/"),2)),VALUE(INDEX(TEXTSPLIT(C2,"/"),1)))`
->  **2026-04-14** as a real date serial (number-format it dd-mmm-yyyy).
J2 SLA flag (due = 5th of the submission month; F2 = submitted date 2026-04-08):
`=IF(F2>DATE(YEAR(F2),MONTH(F2),5),"Late","On-Time")`  ->  **"Late"**
Days late if asked: `=F2-DATE(YEAR(F2),MONTH(F2),5)` -> **3 days late**.

Why DATEVALUE alone is unsafe here: DATEVALUE interprets the string using
the workbook/system locale, not the partner's DD/MM/YYYY convention. For
unambiguous "14/04/2026" a US-locale machine errors or coerces unpredictably;
for ambiguous strings like "04/05/2026" it silently swaps month/day — the
worst failure mode, because the row still "works" with the wrong month and
lands in the wrong incentive period. The INDEX(TEXTSPLIT(...)) + DATE(...)
form states the intended field order explicitly, so it cannot swap.
Also normalise B2 when matching: clean SKU = `=UPPER(TRIM(B2))` -> SKU-NT-202,
then XLOOKUP to product_master with "UNMAPPED" fallback (Q5 pattern).
E2 price: `=VALUE(SUBSTITUTE(E2,"$",""))` -> 350 (numeric) before any SUM.

#### Q13 — PostgreSQL: Net Eligible Sales & tier by partner (CIP-2026-Q1)

One query; aggregate first (CTE), then range-join the tier. Copy-paste-ready:

```sql
WITH net AS (
    SELECT partner_id,
           SUM(CASE WHEN tx_type = 'SALE'
                    THEN reported_qty * reported_unit_price
                    WHEN tx_type = 'RETURN'
                    THEN -reported_qty * reported_unit_price
                    END) AS net_eligible_sales
    FROM partner_pos_submissions
    WHERE tx_date BETWEEN '2026-01-01' AND '2026-03-31'
    GROUP BY partner_id
)
SELECT n.partner_id,
       n.net_eligible_sales,
       t.tier_name,
       n.net_eligible_sales * t.rebate_pct AS retroactive_rebate
FROM net n
JOIN incentive_tiers t
  ON n.net_eligible_sales BETWEEN t.min_net_sales AND t.max_net_sales
 AND t.program_id = 'CIP-2026-Q1'
ORDER BY n.net_eligible_sales DESC;
```

Expected output logic: one row per partner active in Q1 2026, highest net
sales first; tier_name/rebate_pct come from the bracket containing that
partner's net (Bronze 2% / Silver 4% / Gold 6% retroactive on the full net).
Assumption stated aloud: reported_qty is positive and tx_type carries the
sign — validate this on raw POS (a pre-signed negative RETURN qty would be
double-negated by the CASE and must be ABS()-normalised in conditioning).
Trap avoided: joining tiers before aggregating (row-grain joins fan out and
double-count), and SUM without CASE (Q7 trap — returns inflate the base).

#### Q14 — PostgreSQL: Approved vs claimed chargebacks (Apex / CUST-101)

Uses product_master approved contract_price — never a partner-claimed price:

```sql
SELECT s.sku_id,
       SUM(s.shipped_qty) AS units_sold,
       SUM((m.wholesale_price - m.contract_price) * s.shipped_qty)
           AS approved_chargeback,
       AVG(m.wholesale_price) AS avg_wholesale
FROM sap_invoices s
JOIN product_master m
  ON m.sku_id = s.sku_id
WHERE s.partner_id = 'CUST-101'
  AND s.tx_type = 'SALE'
  AND m.contract_price < m.wholesale_price
GROUP BY s.sku_id
ORDER BY s.sku_id;
```

Expected output logic: one row per SKU Apex sold under an approved contract.
SKU-NT-101: approved_chargeback = SUM((950-850) x shipped_qty) = $100/unit.
SKU-NT-202: SUM((350-300) x shipped_qty) = $50/unit. avg_wholesale should
reconcile to the SAP invoice unit price (AVG(s.unit_wholesale_price) is an
acceptable cross-check; investigate any gap before issuing credit memos).
`contract_price < wholesale_price` excludes no-gap SKUs that would produce
zero/negative "credit". Pattern to say aloud: approved gap x eligible units,
SALE only, partner-scoped, grouped by SKU — claimed price never enters.

#### Q15 — PostgreSQL: Duplicate & unmapped POS audit (two statements)

(a) Duplicates with row count and batches involved:

```sql
SELECT invoice_id,
       COUNT(*) AS row_count,
       STRING_AGG(DISTINCT batch_id, ', ' ORDER BY batch_id) AS batch_ids
FROM partner_pos_submissions
GROUP BY invoice_id
HAVING COUNT(*) > 1
ORDER BY invoice_id;
```

Expected: INV-2026-8809, row_count 2, batch_ids "BATCH-2026-04A, BATCH-2026-04B"
(Horizon, 20 x SKU-NT-305 @ $90 submitted 10:00 and again 16:30 — count once).

(b) Unmapped SKUs via anti-join (LEFT JOIN ... IS NULL):

```sql
SELECT p.submission_id, p.invoice_id, p.sku_id, p.partner_id
FROM partner_pos_submissions p
LEFT JOIN product_master m
  ON UPPER(TRIM(p.sku_id)) = UPPER(TRIM(m.sku_id))
WHERE m.sku_id IS NULL
ORDER BY p.submission_id;
```

Expected: the SKU-NT-999 row (INV-2026-8803, Vertex) — quarantined to MDM,
excluded from eligible sales/FPY numerator, never silently priced or dropped.
Why not NOT IN: if the subquery ever returns a NULL sku_id, `x NOT IN (...,NULL)`
evaluates to UNKNOWN for every row and returns NOTHING — a silent empty audit.
LEFT JOIN anti-join is immune to NULLs and preserves the offending POS rows
for MDM follow-up. (product_master.sku_id is PK/NOT NULL here, but the habit
must survive schema changes.) UPPER(TRIM(...)) both sides also catches
"sku-nt-202"-style cleaned-but-unmatched rows only when truly absent.

---

### Part C — Q16-Q20 (Commercial Math): Fully Worked, Locked Numbers

#### Q16. Retroactive vs Incremental Rebate — Net Eligible Sales $140,000
(a) Retroactive (all-dollar): $140,000 is in Gold (> $100,000.01), so 6%
applies to EVERY dollar: **$140,000 x 6% = $8,400.00**.
(b) Incremental (marginal brackets), bracket by bracket:
- $0-$50,000 at 2%: $50,000 x 2% = $1,000.00
- $50,000-$100,000 at 4%: $50,000 x 4% = $2,000.00
- Above $100,000 at 6%: $40,000 x 6% = $2,400.00
- **Incremental total = $1,000 + $2,000 + $2,400 = $5,400.00** (eff. 3.86%).
(c) **Variance = $8,400 - $5,400 = $3,000.00.** This is a contract-wording
failure: the accrual/payout used retroactive maths on an incremental
contract (or vice versa), so Finance accrued $3,000 too much. Prevention:
name the method in the program T&Cs ("6% on all Net Eligible Sales once
Gold is achieved" vs "6% on sales above $100,000 only"), hard-code the
matching Excel formula (Q6 option A vs D), and true-up the accrual (cheat-
sheet term 12) before payout. Note the Bible's $120,000 Apex case has the
identical $3,000 gap ($7,200 vs $4,200) — interviewers reuse it in Q21.

#### Q17. Chargeback Credit Memo — 80 x SKU-NT-101 @ wholesale $950
Approved NIT contract (CON-NIT-2026) = $850; partner claims $820.
(a) Approved Credit Memo = (wholesale - approved contract) x qty
= **($950 - $850) x 80 = $100 x 80 = $8,000.00**.
(b) Claimed = ($950 - $820) x 80 = $130 x 80 = $10,400.00.
**Rejected overclaim = $10,400 - $8,000 = $2,400.00**, i.e. **$30/unit**
($850 - $820) x 80. Per-unit gap is the number to quote the partner.
(c) Document: a **Credit Memo in the partner's favour for $8,000** (reduces
what the distributor owes NovaTech / refunds the price gap on POS-proven
Sell-Out to NIT under CON-NIT-2026). The $2,400 excess is NOT paid and NOT
netted — it is rejected in writing citing contract price $850, with the
$820 claim evidenced by the partner's own POS/claim line. Never issue the
credit at the claimed price "to keep the relationship" without approval.

#### Q18. Tier-Drop Clawback — paid $3,600, returns $45,000
Paid: $90,000 x 4% (Silver) = **$3,600.00**. Returns $45,000 -> revised net
$90,000 - $45,000 = **$45,000**, now Bronze (2%).
(a) Revised entitlement = $45,000 x 2% = **$900.00**.
(b) **Clawback Due (Debit Memo) = $3,600 - $900 = $2,700.00** — a Debit Memo
in NovaTech's favour (partner now owes $2,700 back / offset vs next payout).
(c) Wrong method "4% x $45,000 = $1,800" prices only the returned dollars at
the OLD rate. It misses repricing the surviving $45,000 from 4% down to 2%
($45,000 x 2% = $900 of lost rebate on sales that remain). **Under-recovery
= $2,700 - $1,800 = $900.00.** Rule to recite: clawback = paid - recomputed
entitlement at the REVISED tier, always. (Same-tier case for contrast: if
net stayed in Gold, clawback really is return x 6% — Bible Case A, $1,050.)

#### Q19. 3-Way Match — PO 200 @ $110, GRN 180, Invoice 200 @ $115
PO total = 200 x $110 = $22,000. Invoice total = 200 x $115 = $23,000.
(a) **Approved Payable = matched qty x PO price = 180 x $110 = $19,800.00**
(GRN qty governs quantity; PO price governs price — invoice governs neither).
(b) **Blocked Variance = $23,000 - $19,800 = $3,200.00** (held, not paid,
pending supplier correction/investigation and a credit for the excess).
(c) Decomposition (sums exactly to the blocked $3,200):
- Quantity variance: 20 units billed but not received (200-180) x $110
  PO price = **$2,200.00**.
- Price variance: $115 invoiced vs $110 PO = $5/unit x 200 invoiced units
  = **$1,000.00**.
- Check: $2,200 + $1,000 = **$3,200** = invoice - approved payable. ✓
Say it in one line to Finance: "Pay $19,800 now; block $3,200 — $2,200 qty
(short-shipment/damage), $1,000 price ($5 x 200) — and get a corrected
invoice/credit note." Paying the invoice as-is overpays $3,200 (16.2%).

#### Q20. Margin Erosion % — SKU-NT-202, 100 units
Wholesale $350, COGS $220, approved contract $300 (CON-NIT-2026).
(a) At wholesale, per unit: ($350-$220)/$350 = $130/$350 = **37.14% GM**.
Total: revenue $35,000, COGS $22,000, gross margin $13,000 (37.14%). ✓
(b) After approved chargeback to $300. Realized price = $300/unit.
Per-unit realized GM = ($300-$220)/$300 = $80/$300 = **26.67%**.
Equivalently on original wholesale revenue: realized margin $80 x 100 =
$8,000; $8,000 / $35,000 = **22.86%** of original wholesale sales.
Show BOTH and label denominators — 26.67% (margin on realized $300 price)
vs 22.86% (margin dollars retained vs original $350 wholesale billings).
Confusing the two denominators is itself a classic follow-up trap.
(c) Erosion = 37.14% - 26.67% = **10.48 percentage points = 1,048 bps**
(1 pp = 100 bps) on the realized-price basis; margin dollars fall
$13,000 -> $8,000 (-$5,000 = the approved chargeback, ($350-$300) x 100).
Interpretation: the channel program costs NovaTech $50/unit here — still
profitable ($80/unit over COGS), but Finance must accrue that $5,000 at
Sell-Out, not discover it at payout. If erosion approached the 37.14%
wholesale GM, the contract price would breach COGS — escalation trigger.

---

### Part D — Q21-Q25 (Live Scenarios): 90-Second Model Answers + Rubric

#### Q21. "Dashboard shows Apex at Gold, Finance says accrual overstated by $3,000 — find it in 10 minutes."
Model (90s): "First, freeze the payout run and take the exact Net Eligible
Sales base the dashboard used — for Apex Q1 that is $120,000 of clean,
eligible Sell-Out. Second, recompute BOTH methods on that identical base:
retroactive $120,000 x 6% (Gold) = $7,200; incremental ($50k x 2%) +
($50k x 4%) + ($20k x 6%) = $4,200. The $3,000.00 difference is exactly
Finance's number, so the dashboard accrual applied retroactive maths to an
incremental contract. Third, I show Finance a one-row bridge: base, tier,
method assumed vs method contracted, $7,200 accrued vs $4,200 due, and the
journal to true-up the $3,000 accrual. Control: lock the method in the
measure/formula (Q6), add a check-total comparing accrual rate to contract
type, and require Commercial Ops sign-off before any Gold-tier payout."
Rubric listens for: both methods recomputed (2), same $120k base (2),
$7,200 vs $4,200 = $3,000 bridge (2), accrual true-up shown to Finance (1),
named preventive control (1).

#### Q22. "Metro's POS arrives messy every month, worst FPY — fix this week, escalate what?"
Model (90s): "This week, in conditioning: TRIM/UPPER partner and SKU, strip
'QTY:'/'pcs' and '$' to numeric qty/price with VALUE/SUBSTITUTE, force
DD/MM/YYYY dates with DATE(TEXTSPLIT(...)) instead of DATEVALUE, map via
XLOOKUP to masters with UNMAPPED quarantine, dedupe on invoice_id, and flag
SLA with the 5th-of-month rule — Metro's 8th submissions are Late. In SQL I
add the anti-join unmapped audit and sign-aware SUM(CASE...) so returns net
correctly, and I publish Metro's FPY and SLA % by week so improvement is
visible. Commercially I escalate: a locked partner template/validation
(SKU list, numeric qty, ISO dates), submission by the 5th per SLA, and a
consequence path — chronically failing FPY holds incentive payout until POS
is clean, because we cannot pay tiers on unproven Sell-Out. Root cause is
partner-side file generation, so the fix at source is template + validation,
not monthly heroics in Excel."
Rubric: concrete Excel/SQL fixes matching 07a rows (3), FPY/SLA quantified
and tracked (2), partner template + SLA escalation commercially (2),
source fix over manual cleanup (1).

#### Q23. "Partner claims $820 vs approved $850 on SKU-NT-101, threatens to withhold full payment — respond?"
Model (90s): "I stay factual and split the invoice. On 80 units: approved
chargeback = ($950-$850) x 80 = $8,000 Credit Memo in the partner's favour
under CON-NIT-2026; claimed = ($950-$820) x 80 = $10,400, so I approve $8,000
and reject the $2,400 overclaim ($30/unit) in writing, citing the signed
contract price of $850 — the claimed $820 has no contract behind it. The
undisputed invoice balance is payable on normal terms; withholding the FULL
invoice over a $2,400 disputed slice breaches payment terms on the
undisputed amount, and I say so calmly with the two document references:
Credit Memo $C-xxx for $8,000 (approved) and rejection note for $2,400
(overclaim), each tied to POS lines. I offer a same-day joint review of the
POS evidence, and I escalate to my Commercial Ops lead and Finance before
any goodwill exception — no one pays a claimed price without a contract
amendment. Control afterwards: monthly claimed-vs-approved variance report
so the next $820 claim is caught before it becomes a payment threat."
Rubric: pays approved $8,000 only (3), blocks/rejects $2,400 explicitly (2),
names Credit Memo + written rejection as evidence (2), de-escalation +
escalation path, no unauthorised concession (1).

#### Q24. "Horizon duplicates doubled one April invoice; month-end pack already circulated — correction order?"
Model (90s): "In order. One, contain: freeze further April POS processing,
snapshot BATCH-2026-04A/B, and quantify — INV-2026-8809, 20 x SKU-NT-305 @
$90 = $1,800 of Sell-Out counted twice, submitted 10:00 and 16:30. Two,
correct: dedupe keeping earliest submission (DISTINCT ON invoice_id ORDER
BY submitted_at), restate April Net Eligible Sales, FPY and any tier/accrual
the double-count touched, and reverse any incentive accrual on the phantom
$1,800. Three, restate: reissue the corrected pack pages with a clear
'restated' label and bridge old -> new ($1,800 removed, tier unchanged or
changed as recomputed — state which). Four, communicate same day to pack
recipients and Horizon: what doubled, $ impact, what was paid vs blocked,
and that no payout was made on the duplicate. Five, control: unique
constraint/validation on invoice_id at ingestion and an automatic duplicate
audit (Q15 query in the monthly close checklist) so a re-upload cannot pass
first-pass again."
Rubric: exact order contain->correct->restate->communicate (3), $1,800 /
INV-2026-8809 quantified with earliest-submission dedupe (3), no payout on
duplicate stated (1), preventive ingestion control (1).

#### Q25. "Hardest data-quality/stakeholder conflict — $/% impact, proof of root cause, recurrence control?"
Model structure (adapt with your real example; quantified NovaTech-shaped
answer): "Situation: month-end rebate accrual for a Tier-1 partner was
overstated by $3,000 and Finance and Sales were quoting different Gold-tier
numbers (S=conflict). Action: I froze payout, recomputed both retroactive
($7,200) and incremental ($4,200) on the identical $120,000 eligible base,
and traced the gap to method mismatch in the dashboard measure — proved
with the bridge table, not opinion (A=evidence). Result: $3,000 accrual
true-up booked before payout, partner paid the contracted $4,200, zero
clawback needed because we caught it pre-payment (R=impact, $3,000 / 2.5%
of eligible sales). Control: method field mandatory on every CIP,
formula locked to contract type, and a pre-payout check-total signed by
Commercial Ops + Finance (C=prevention). What I learned: never argue tiers
without agreeing the base, method, and rounding first — put all three on
page one of the pack."
Rubric: real quantified example in $ or % (3), reproducible proof (formula/
query/bridge, not "found a bug") (2), stakeholder handling shown (2),
specific preventive control (1). Reject vague "teamwork" answers with no
number — interviewers for this role score quantification first.

---

### Scoring, Self-Review & What to Drill Next

- 90-100: interview-ready. Rehearse Q21-Q25 aloud once more at 90s each.
- 75-89: drill the weakest Part — usually Q13/Q14 SQL syntax or Q20
  denominators. Re-derive Q16-Q20 without notes until workings are automatic.
- 60-74: revisit cheat-sheet 1.2/1.3, then redo Q11-Q15 copy-paste-perfect.
- Below 60 or any fatal Q16-Q19 method error: restart from Sections 1.1-1.5
  terms (retroactive vs incremental, clawback recompute, claimed vs approved,
  3-Way Match pay rule) — methods before speed.
- Five traps to hear yourself avoiding in the room: text SUMs to 0; DATEVALUE day/month swap; LIKE/approximate on IDs; paying claimed contract price; clawback at old rate × returns. Name the trap, show the guard, quote the `$`.

---

**Navigation:** [← Module 6: Scenarios & Interview Prep](./06_Scenarios_RCA_and_Interview_Prep.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | **Module 7: Cheatsheet & Mock Test**
