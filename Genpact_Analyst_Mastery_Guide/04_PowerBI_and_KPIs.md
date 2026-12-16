# Module 4 — Power BI, DAX & Executive KPI Governance
## NovaTech Electronics Inc. | Commercial Operations & Business Analytics

> **Navigation:** [← Module 3: SQL Mastery](./03_SQL_Mastery.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | **Module 4: Power BI & KPIs** | [Next: Module 5 — Enterprise Tools →](./05_Enterprise_Tools_and_Automation.md)
>
> **Canonical Reference:** NovaTech Master Storyline ([00_INDEX_AND_STUDY_PLAN.md](./00_INDEX_AND_STUDY_PLAN.md)). Every partner, SKU, price, tier, invoice and calculation in this module matches the master NovaTech dataset exactly.

------------------------------------------------------------
## Module Header & Learning Objectives
------------------------------------------------------------

**Audience:** Commercial Operations analysts, Program / Marketing Operations,
Finance & Controllership partners, and Sales Leadership at NovaTech
Electronics Inc.

**Systems in scope:** SAP ERP (sell-in invoices, credit memos / chargeback
credits), Salesforce CRM (partners, contracts, end buyers), distributor POS
submissions (sell-out), and the incentive program `CIP-2026-Q1`. Power BI is
the governed reporting layer on top of those systems — it is never the
system of record for money.

**Canonical entities used throughout**

| Entity | Canonical values |
| :--- | :--- |
| Manufacturer | NovaTech Electronics Inc. (SAP + Salesforce) |
| Distributors | `CUST-101` Apex Distributors (Tier-1 National, North) · `CUST-102` Metro Wholesale (Tier-2 Regional, South) · `CUST-103` Vertex Retail Group (Tier-1 E-Commerce, West) · `CUST-104` Horizon Tech Solutions (Tier-2 B2B, East) |
| SLA due day (all 4 partners) | 5th of month (`sla_due_day = 5`) |
| End buyers | `END-901` NIT University (`CON-NIT-2026`, 2026-01-01 → 2026-12-31) · `END-902` Apex Mart Retail Chain (`CON-AM-2026`, 2026-01-01 → 2026-06-30) · `END-903` EduCore Schools (`CON-EDU-2026`, 2026-01-01 → 2026-12-31) |
| Program | `CIP-2026-Q1` — T1 Bronze 2.0% ($0–$50,000) · T2 Silver 4.0% ($50,000.01–$100,000) · T3 Gold 6.0% ($100,000.01+) |
| Messy POS batch | `BATCH-2026-04A` / `BATCH-2026-04B` — INV-2026-8801 / 8802 / 8803 / 8804 / 8809 / 8811 |

**Learning objectives — by the end of this module you can:**

1. Draw and defend NovaTech's star schema and explain, in one sentence each,
   why single-direction filter flow is non-negotiable for POS/CIP reporting.
2. Predict a measure's result under any slicer combination by reasoning
   about row context, filter context, and context transition via `CALCULATE`.
3. Write `SUMX`, `DIVIDE`, `CALCULATE` + `FILTER` + `ALL`, `TOTALYTD`,
   `SAMEPERIODLASTYEAR`, and `DATEADD`-based MoM measures that survive
   blank, duplicate, and return rows.
4. Compute and govern all five Commercial Ops KPIs (SLA %, First-Pass Yield,
   Rebate Payout %, Margin Erosion % & Promo ROI, Dispute TAT) from their
   DAX definitions to their SAP/CRM source fields.
5. Design persona-specific executive pages (Sales Leadership, Finance/
   Controllership, Program/Marketing Ops) and explain — before Finance asks —
   why a Power BI total can legitimately differ from an SAP report total.

**Prerequisites:** [Module 1](./01_Domain_and_Lifecycles.md) (POS conditioning & CIP rebate logic), [Module 2](./02_Excel_Mastery.md) (Excel reconciliation & data hygiene), and [Module 3](./03_SQL_Mastery.md) (PostgreSQL tables `customer_master`, `product_master`, `sap_invoices`, `partner_pos_submissions`, `incentive_tiers`).

------------------------------------------------------------
## Section 1: Data Modeling for Commercial Operations
------------------------------------------------------------

### 1.1 The NovaTech Star Schema

One row per transaction line lives in a fact table. Everything you slice,
filter, or label lives once, in a dimension. Facts never join to facts.

```
                                dim_date
                    ┌─────────────────────────────┐
                    │ date_key        PK  DATE    │
                    │ year · quarter · month      │
                    │ month_name · fiscal_month   │
                    │ is_month_end    (Y/N)       │
                    └──────────────┬──────────────┘
                                   │ 1
              ┌────────────────────┼────────────────────┐
              │ N                  │ N                  │ N
   ┌──────────▼──────────┐ ┌───────▼───────────┐ ┌────▼──────────────────┐
   │  fact_pos_sales     │ │ fact_sap_invoices │ │ fact_rebate_claims    │
   ├─────────────────────┤ ├───────────────────┤ ├───────────────────────┤
   │ submission_id   PK  │ │ sap_invoice_id PK │ │ claim_id          PK  │
   │ batch_id            │ │ partner_key   FK ─┼─┐                     │
   │ partner_key     FK ─┼─┐ sku_key       FK ─┼─┼─┐ program_key     FK ─┼─┐
   │ sku_key         FK ─┼─┼─┐ invoice_date_key┼─┼─┼─┐ claim_date_key      │ │
   │ end_buyer_key   FK ─┼─┼─┼─┐ tx_type         │ │ claim_type (CB/REB) │ │
   │ tx_date_key     FK ─┼─┼─┼─┤ shipped_qty     │ │ claimed_qty         │ │
   │ tx_type             │ │ unit_wholesale_   │ │ claimed_unit_price  │ │
   │ reported_qty        │ │   price           │ │ approved_unit_price │ │
   │ reported_unit_price │ │ line_amount       │ │ claim_amount        │ │
   │ submitted_date      │ │ (SALE +, RETURN −)│ │ approved_amount     │ │
   │ is_on_time (Y/N)    │ └───────────────────┘ │ status (OPEN/APPR/…)│ │
   │ is_duplicate (Y/N)  │                       │ exception_id        │ │
   └──────────┬──────────┘                       └──────────┬────────────┘
              │ N                                           │ N
   ┌──────────▼──────────┐ ┌───────────────────┐ ┌─────────▼─────────────┐
   │  dim_customer       │ │   dim_product     │ │     dim_program       │
   ├─────────────────────┤ ├───────────────────┤ ├───────────────────────┤
   │ partner_key     PK  │ │ sku_key       PK  │ │ program_key       PK  │
   │ partner_id (CUST-…) │ │ sku_id (SKU-NT-…) │ │ program_id (CIP-…)    │
   │ partner_name        │ │ sku_name          │ │ tier_id (T1/T2/T3)    │
   │ partner_tier        │ │ category          │ │ tier_name             │
   │ region              │ │ list_price        │ │ min_net_sales         │
   │ sla_due_day         │ │ wholesale_price   │ │ max_net_sales         │
   │ active_contract_id  │ │ contract_price    │ │ rebate_pct            │
   │ end_buyer_id        │ │ unit_cogs         │ │ payout_method         │
   │ end_buyer_name      │ │ active_flag       │ └───────────────────────┘
   └─────────────────────┘ └───────────────────┘
        (dim_date sits above all three facts; every FK above points
         from a fact row up to exactly one dimension row.)
```

**Why three facts, not one?** POS, SAP sell-in, and rebate claims have
different grains, different refresh cadences, and different money meanings:

| Fact table | Grain (one row =) | Source of record | Money meaning |
| :--- | :--- | :--- | :--- |
| `fact_pos_sales` | One partner POS line per invoice line (`INV-2026-8801`…`8811`) | Distributor POS file (`partner_pos_submissions`) | Sell-out qty/price as *reported* by the partner |
| `fact_sap_invoices` | One SAP invoice line (`sap_invoice_id`) | SAP ERP | Sell-in billed at wholesale; `RETURN` lines negative |
| `fact_rebate_claims` | One claim / credit (`CB-2026-014`, rebate accruals, clawback exceptions) | SAP credit memo + CIP program admin | Money NovaTech agreed (or refused) to pay back |

Collapsing these into one fact forces a single "amount" column to mean
three different things. Every downstream KPI then depends on which rows the
author remembered to filter. Keep the facts separate; join them in measures
and in a dedicated reconciliation page, never in the model.

**Surrogate keys vs. business keys:** Dimensions carry a numeric surrogate
`partner_key` / `sku_key` for the `1:Many` relationships and keep the
business codes (`CUST-101`, `SKU-NT-202`) as visible attributes. If Apex
renames a tier or a SKU is re-listed, the surrogate stays stable and history
does not rewrite itself.

**Degenerate / junk handling:** `batch_id` (`BATCH-2026-04A`,
`BATCH-2026-04B`), `tx_type` (`SALE`/`RETURN`) and `claim_type` stay on the
facts as degenerate dimensions — filterable, but not separate tables.
Unmapped values (e.g. `SKU-NT-999` on `INV-2026-8803`) land in facts with a
null/`Unknown` `sku_key` and a quarantine flag. They must remain *countable*
in data-quality KPIs and *excluded* from money KPIs — see §5.3.

### 1.2 Star Schema vs. Snowflake Schema

| Criterion | Star Schema (NovaTech standard) | Snowflake Schema | Implication for NovaTech POS/CIP |
| :--- | :--- | :--- | :--- |
| Structure | Facts → flat dimensions (`dim_customer` carries region, tier, contract in one table) | Dimensions normalised into sub-dimensions (`dim_customer` → `dim_region`, `dim_tier`, `dim_contract`) | Star loads `CUST-101…104` once, flat |
| Join path length | 1 hop: fact → dimension | 2–4 hops chained dimension → dimension → fact | Snowflake adds joins on every visual; a broken hop returns blanks, not errors |
| Query speed (VertiPaq) | Fastest: fewer joins, dictionary-encoded flat dims, single-direction propagation | Slower: more tables to scan, weaker segment elimination | POS facts are the largest tables; speed matters most exactly there |
| DAX complexity | Low: `RELATED`, filters, and `CALCULATE` over one dim level; filter context is predictable | High: `ALL(dim_region)` vs `ALL(dim_customer)` ambiguity; many `Both`-direction temptations | Star keeps the §3 DAX patterns auditable by Finance |
| Storage / duplication | Slight duplication (region repeated per partner row — trivial at 4 partners) | Minimal duplication | At NovaTech scale duplication is free; correctness is not |
| Maintenance | Add a column to the one dim; refresh once | Add a column + a table + relationship + test every hop | Star wins when partners/SKUs are added monthly |
| Failure mode | Wrong filter on the one dim — visible, testable | Silent blank totals from a missed intermediate join | For money reporting, visible beats silent |

**Verdict for POS/CIP:** Star schema, always. Snowflaking `dim_customer`
into region/contract tables buys nothing at 4 partners and 5 SKUs, and it
costs the one thing this program cannot lose — the ability for Finance to
re-perform any number in SAP with a single flat extract.

### 1.3 Cardinality & Filter Direction

Every relationship in the NovaTech model is **`1:Many`, dimension → fact**,
**single-direction**:

```
dim_product[sku_key]  1 ────<  fact_pos_sales[sku_key]      (single)
dim_customer[partner_key] 1 ────< fact_pos_sales[partner_key] (single)
dim_date[date_key]    1 ────<  fact_pos_sales[tx_date_key]  (single)
(same pattern into fact_sap_invoices and fact_rebate_claims)
```

Filtering `dim_product` to `SKU-NT-202` propagates *down* to every fact row
for that monitor. Filtering a fact never propagates *up* to rewrite the
dimension — the dimension always shows the full master list, including
zero-activity rows (e.g. `SKU-NT-512` in a month it did not sell).

**Why not Bi-Directional (`Both`)?** Setting a relationship to `Both` lets
filters flow fact → dimension → *another* fact. That creates:

1. **Ambiguity:** `dim_customer → fact_pos_sales` and
   `dim_customer → fact_sap_invoices` can now filter each other through the
   dimension. The same visual total changes depending on which other visual
   is on the page — a number Finance cannot re-perform in SAP.
2. **Wrong totals by construction:** Selecting one POS batch
   (`BATCH-2026-04B`, Horizon Tech) silently restricts SAP invoices to
   Horizon-only *and* then to whatever survived the first hop. Totals drop
   with no filter chip explaining why.
3. **Circular / multiple-path errors:** Power BI either errors
   ("a single-direction relationship… ambiguous") or, worse, picks a path
   and returns a confidently wrong number.

The governed exception is narrow and explicit: **one** `Both` relationship
may be enabled temporarily for a many-to-many bridge (e.g. a many-to-many
between `dim_program` tiers and facts). It is documented on the model page,
owned by the Commercial Ops BI lead, and never enabled on
`dim_customer`, `dim_product`, or `dim_date` keys. Everything else stays
single-direction `1:Many`.

------------------------------------------------------------
## Section 2: DAX Fundamentals Visualized
------------------------------------------------------------

### 2.1 Calculated Columns vs. Measures

| Dimension | Calculated Column | Measure |
| :--- | :--- | :--- |
| Stored where | In the table, one value per row, compressed in VertiPaq | Not stored; computed at query time in the filter context of the visual |
| Evaluation time | At refresh, row by row ("row context") | At render/slicer change, over the filtered rows ("filter context") |
| VertiPaq RAM impact | Real: every row × every column costs memory every refresh. 1M POS rows with 5 calc columns = 5M stored values | ~Zero storage; cost is CPU per interaction |
| Slicer response | Static: a slicer on `Region` does **not** change a stored `line_amount` | Dynamic: the same measure returns North-only, South-only, or grand-total values as slicers move |
| Can be filtered / grouped / used as slicer? | Yes — it is a column | No — measures cannot be used as axis/slicer fields |
| Can use `RELATED` to a dimension? | Yes, row by row | Only via aggregations / `SUMX`-style iteration |
| NovaTech example | `fact_pos_sales[line_amount_calc] = fact_pos…[reported_qty] * RELATED(dim_product[wholesale_price])` — only if you truly need it per row | `[Net Sales] = SUMX(fact_pos_sales, fact_pos_sales[reported_qty] * RELATED(dim_product[wholesale_price]))` subject to return-sign handling (see §3) |
| Use when | The per-row value must be a filter/slicer/group-by, or must be audited row-by-row in Table view (e.g. `is_on_time_line` flag derived per submission) | Almost everything money-, KPI-, or ratio-shaped. Default choice |

**Rules of thumb (post this next to the model):**

- If it ends in "%", "$ total", "days", or "count of distinct", it is a
  **measure**. KPIs are measures.
- If a business user must slice by it ("show me late lines only"), it is a
  **calculated column** — and you pay RAM for it permanently. Justify it.
- Never store `qty * price` as a calculated column *and* re-aggregate it
  with `SUM` as your only sales measure. You lose the ability to switch
  wholesale vs. contract price by context (see §3.1) and you freeze today's
  price into history.
- Flags that are pure row logic (`submitted_date > SLA due date` →
  `is_on_time`) may be columns; the *rate* built on them (`SLA %`) must be
  a measure.

### 2.2 Row Context vs. Filter Context + Context Transition

**Row context** exists *inside* a row-by-row iteration (`SUMX`, calculated
columns): "for this one row, what are its values?"
**Filter context** exists *inside a visual*: "given the slicers, axes, and
cross-filters on this page, which rows survive?"

`CALCULATE` performs **context transition**: it takes the current row
context and converts it into filter context, then applies its own filters.

**Walkthrough — 4 NovaTech POS rows** (from `BATCH-2026-04A/B`, canonical):

| Row (fact_pos_sales) | Partner | SKU | reported_qty | Wholesale (RELATED) | Row line value `qty × wholesale` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| INV-2026-8801 | Apex `CUST-101` | `SKU-NT-101` | 10 | $950.00 | $9,500.00 |
| INV-2026-8802 | Metro `CUST-102` | `SKU-NT-202` | 5 | $350.00 | $1,750.00 |
| INV-2026-8804 | Metro `CUST-102` | `SKU-NT-409` | −4 (RETURN) | $110.00 | −$440.00 |
| INV-2026-8809 | Horizon `CUST-104` | `SKU-NT-305` | 20 | $90.00 | $1,800.00 |

Step 1 — **Row context (inside `SUMX`):** the iterator visits INV-8801:
`reported_qty = 10`, `RELATED(dim_product[wholesale_price]) = 950`. It
computes 10 × 950 = 9,500 and moves on. Repeat per row. `SUMX` then adds
the row results: 9,500 + 1,750 − 440 + 1,800 = **$12,610.00** for this
4-row slice (unfiltered).

Step 2 — **Filter context (inside the visual):** user sets slicer
`Region = South`. Filter context now admits only Metro rows (INV-8802,
INV-8804). The *same* measure re-iterates over 2 rows:
1,750 − 440 = **$1,310.00**. Nothing in the measure text changed; the
filter context did.

Step 3 — **Context transition (`CALCULATE`):** the measure

```dax
Metro Wholesale $ :=
CALCULATE (
    [Net Sales],
    TREATAS ( { "CUST-102" }, dim_customer[partner_id] )
)
```

When evaluated **per row** (e.g. inside another `SUMX` over
`fact_pos_sales`), each row's row context (its `sku_key`, `tx_date_key`,
`partner_key`…) is first converted by `CALCULATE` into filter context —
"only rows matching *this* row's SKU/date/partner" — and then the explicit
`TREATAS` filter narrows partner to Metro. Result per row: the row's own
line value if the row is Metro, blank otherwise. This is precisely how
`SUMX` + `CALCULATE` patterns (tier attainment, per-partner share) work —
and why a measure that looks correct in a card gives blanks inside an
iterator until context transition is understood.

**Diagnostic habit:** wrap any suspect expression in `CALCULATE` in a
table visual with SKU + Partner on rows. If the per-row result differs
from the card result, you have a context-transition story, not a data
error.

------------------------------------------------------------
## Section 3: Essential DAX Patterns for Commercial Ops
------------------------------------------------------------

All measures below are written against the §1.1 model. Table/column names
match the canonical DDL (`reported_qty`, `wholesale_price`, `tx_type`…).

### 3.1 `SUM` vs. `SUMX` — the $31,200 mistake

```dax
-- WRONG: multiplies two independent totals. Only correct if every row
-- shares one price — never true at NovaTech.
Wrong Sales :=
SUM ( fact_pos_sales[reported_qty] )
    * SUM ( fact_pos_sales[reported_unit_price] )

-- RIGHT: multiply qty × price per row, then add the row results.
Net Sales (POS, wholesale) :=
SUMX (
    fact_pos_sales,
    fact_pos_sales[reported_qty]
        * RELATED ( dim_product[wholesale_price] )
)
```

**Worked NovaTech example** (INV-8801 + INV-8809 only):

| Row | reported_qty | Reported price | Row value |
| :--- | :--- | :--- | :--- |
| INV-2026-8801 Apex `SKU-NT-101` | 10 | $950.00 | 10 × 950 = $9,500.00 |
| INV-2026-8809 Horizon `SKU-NT-305` | 20 | $90.00 | 20 × 90 = $1,800.00 |
| **Correct total (`SUMX`)** | | | **$11,300.00** |
| `SUM(qty)` = 30 × `SUM(price)` = $1,040 → **Wrong** | | | **$31,200.00** |

The wrong formula overstates these two lines by **$19,900.00** (176%) —
because it prices all 30 units at the *combined* price total. This is the
single most common DAX bug in commercial reporting. `SUM` is only safe on
a column that already holds per-row money (`line_amount`) — and §2.1
explains why NovaTech prefers to compute that per-row multiplication
inside `SUMX` at measure time.

> Return-sign note: `fact_pos_sales` carries `INV-2026-8804` as
> `reported_qty = -4`, `tx_type = RETURN`. The `SUMX` above handles it
> naturally (−4 × $110 = −$440). If your POS feed instead sends returns as
> positive qty with `tx_type = RETURN`, apply the sign in the iterator:
> `SUMX(..., IF(tx_type="RETURN", -qty, qty) * price)` — and document
> which convention the feed uses on the reconciliation page (§5.3). Never
> both.

### 3.2 Safe Division with `DIVIDE`

```dax
SLA Compliance % :=
DIVIDE (
    CALCULATE ( COUNTROWS ( fact_pos_sales ), fact_pos_sales[is_on_time] = "Y" ),
    COUNTROWS ( fact_pos_sales ),
    0
)
```

`DIVIDE(numerator, denominator, 0)` returns the alternate result (`0`)
when the denominator is blank or zero — instead of `#DIV/0!` or, worse,
blank totals that Finance reads as "no activity". Rule: **every ratio KPI
in this module uses `DIVIDE(num, den, 0)`** and formats as %. Bare `/`
division is banned in governed measures; it is the fastest way to put
DIV/0 errors on an executive page the first time a slicer selects
`SKU-NT-512` in a zero month.

### 3.3 `CALCULATE`, `FILTER`, `ALL` — % Share of Total Net Sales

Requirement: each partner's share must use the *all-partners* total as the
denominator even when a regional slicer (e.g. `Region = North`) is active.

```dax
% Share of Total Net Sales :=
DIVIDE (
    [Net Sales (POS, wholesale)],
    CALCULATE (
        [Net Sales (POS, wholesale)],
        ALL ( dim_customer[partner_id] )   -- remove partner filter only
    ),
    0
)

-- Equivalent explicit form (preferred for audit readability):
% Share of Total Net Sales (explicit) :=
VAR PartnerSales =
    CALCULATE (
        [Net Sales (POS, wholesale)],
        FILTER ( ALL ( dim_customer ), dim_customer[partner_id] = SELECTEDVALUE ( dim_customer[partner_id] ) )
    )
VAR TotalSales =
    CALCULATE ( [Net Sales (POS, wholesale)], ALL ( dim_customer[partner_id] ) )
RETURN
    DIVIDE ( PartnerSales, TotalSales, 0 )
```

**Worked example** (Q1 2026 canonical net sales): Apex Distributors
`$120,000.00` (the CIP-2026-Q1 base in the Data Bible §4.1). If the
two-partner Q1 slice in view were Apex $120,000 + Metro $55,000 =
$175,000, then Apex share = 120,000 / `CALCULATE(..., ALL(partner))`
= 120,000 / 175,000 = **68.57%** — and it stays 68.57% even if the user
slicers `Region = North` (Apex only), because `ALL` removes exactly the
partner filter and nothing else. `ALL(dim_customer)` (whole table) vs
`ALL(dim_customer[partner_id])` (one column) is a deliberate choice:
column-level `ALL` preserves other dimension filters (e.g. Tier); table-level
`ALL` removes them all. For share-of-total, column-level is the governed
default.

### 3.4 Time Intelligence: `TOTALYTD`, `SAMEPERIODLASTYEAR`, MoM % via `DATEADD`

Prerequisite: `dim_date` is a marked date table, contiguous, one row per
day, `date_key` = the date itself. All three patterns fail silently
without it.

```dax
Net Sales YTD :=
TOTALYTD (
    [Net Sales (POS, wholesale)],   -- or [Net Sales (SAP)]
    dim_date[date_key]
)

Net Sales LY YTD :=
CALCULATE (
    [Net Sales YTD],
    SAMEPERIODLASTYEAR ( dim_date[date_key] )
)

Net Sales PY Month :=
CALCULATE (
    [Net Sales (POS, wholesale)],
    DATEADD ( dim_date[date_key], -1, MONTH )
)

Net Sales MoM % :=
VAR Curr = [Net Sales (POS, wholesale)]
VAR Prev = [Net Sales PY Month]
RETURN DIVIDE ( Curr - Prev, Prev, 0 )
```

**Worked NovaTech Q1 example:** Apex Distributors Q1 2026 Net Eligible
Sales = **$120,000.00** is the YTD through 2026-03-31 for
`CUST-101` under `TOTALYTD(..., dim_date[date_key])` with a March 2026
date filter context. `SAMEPERIODLASTYEAR` replays that filter context in
Q1 2025 for the YoY comparator in the `[Net Sales LY YTD]` measure.
For MoM: with April 2026 selected, `DATEADD(date_key, -1, MONTH)` shifts
the April filter context back to March 2026; `MoM %` then compares April
against the March base that includes Apex's Q1 close month. If March
sales for the selected slice are $0 (blank denominator), `DIVIDE` returns
0 — the visual shows 0.00%, not an error — and the data-quality page (§5)
must flag "no prior-month base" separately so 0% is never read as "flat".

> `DATEADD` vs `EDATE` trap: `DATEADD` shifts the *filter on the date
> table*; it does not add months to a column. Never wrap it around a
> fact-table date column in a calculated column — time intelligence only
> works in measures over `dim_date`.

------------------------------------------------------------
## Section 4: Commercial Ops KPI Dictionary
------------------------------------------------------------

Target = governed threshold. Red Flag = the value at which the KPI owner
must open an exception before the next steering meeting. All % KPIs use
`DIVIDE(...,0)` (§3.2).

### KPI 1 — On-Time POS Submission Rate (SLA Compliance %)

| Field | Definition |
| :--- | :--- |
| Business meaning | Share of a partner's POS submissions received by the contractual due date (5th of month, `sla_due_day = 5` for all four partners). Late POS = late sell-out visibility = late rebate accrual. |
| Formula (DAX) | `DIVIDE(CALCULATE(COUNTROWS(fact_pos_sales), is_on_time="Y"), COUNTROWS(fact_pos_sales), 0)` where `is_on_time` derives from `submitted_date <= due_date(partner, tx month)` |
| Worked NovaTech example | Canonical April slice: `INV-2026-8801` Apex tx 2026-04-03 submitted on time = on-time ✓ · `INV-2026-8809` Horizon `SKU-NT-305` submitted 2026-04-05 (first submission 10:00 in `BATCH-2026-04A`) = on-time ✓ (duplicate 16:30 in `BATCH-2026-04B` is a data-quality defect, counted under KPI 2, not double-counted here after de-dup) · `INV-2026-8804` Metro Wholesale `SKU-NT-409` tx 2026-04-08, submitted after the 5th = **late ✗** (Metro's chronic pattern: submits on the 8th). Slice rate = 2 / 3 = **66.67%**. This is an illustrative 3-invoice slice, not the full April month. |
| Target | ≥ 95% per partner per month; ≥ 98% Tier-1 (`CUST-101`, `CUST-103`) |
| Red Flag | < 90% in any month, or any Tier-1 partner late two months running → partner escalation + accrual hold review (§5, Program Ops page) |

Known chronic offender: Metro Wholesale `CUST-102` (Tier-2, South) —
late *and* messy formatting (see KPI 2). Apex `CUST-101` is the clean
reference: `INV-2026-8801` arrives clean and on time.

### KPI 2 — Data Accuracy / First-Pass Yield %

| Field | Definition |
| :--- | :--- |
| Business meaning | Share of POS lines that pass cleansing → mapping → 3-way match with **zero manual touch**. Every non-first-pass line costs analyst time and delays rebate accrual. |
| Formula (DAX) | `DIVIDE(COUNTROWS(FILTER(fact_pos_sales, is_first_pass="Y")), COUNTROWS(fact_pos_sales), 0)` — `is_first_pass` = clean format ∧ mapped SKU ∧ mapped partner ∧ no duplicate ∧ qty/price parseable |
| Worked NovaTech example | `BATCH-2026-04A/B` excerpt (5 lines): `INV-2026-8801` clean ✓ · `INV-2026-8802` Metro `"  metro   wholesale "`, `"sku-nt-202"`, `"14/04/2026"`, `"QTY: 5 pcs"`, `"350"` — text/whitespace/case/date/qty defects, cleansable but **not** first-pass ✗ · `INV-2026-8803` Vertex `SKU-NT-999` unmapped + `"1 Box (10)"` pack-UoM trap + `"$900"` ✗ (quarantine) · `INV-2026-8804` Metro return `qty -4` at `$110.00` — format-clean legit return ✓ · `INV-2026-8809` Horizon duplicate (`BATCH-2026-04A` 10:00 + `BATCH-2026-04B` 16:30) ✗. First-pass = 2 / 5 = **40.00%** for this excerpt. |
| Target | ≥ 98% clean-format rate; ≥ 95% end-to-end first-pass (after mapping) |
| Red Flag | < 90% first-pass in a batch month, or any unmapped SKU (`SKU-NT-999` pattern) reaching the sales fact → quarantine + master-data ticket before accrual runs |

Partner patterns to name on the dashboard: Metro — formatting + lateness;
Vertex — unmapped/pack-UoM; Horizon — duplicate batch upload
(`BATCH-2026-04A`/`BATCH-2026-04B`, `INV-2026-8809`).

### KPI 3 — Rebate / Incentive Payout % of Net Sales

| Field | Definition |
| :--- | :--- |
| Business meaning | Effective rebate cost NovaTech actually pays, as a share of the net sales that earned it. The Finance accrual rate must track this — the tier headline rate alone is not the cost (retroactive vs. incremental, §4.1 of the Bible). |
| Formula (DAX) | `DIVIDE(SUM(fact_rebate_claims[approved_amount]), [Net Sales (SAP, net of returns)], 0)` with `claim_type` filtered to CIP rebates; accrual-vs-paid split per §5 |
| Worked NovaTech examples | Apex Q1 2026: retroactive Gold 6.0% → $120,000 × 6.0% = **$7,200.00**, payout % = 7,200 / 120,000 = **6.00%**. Incremental (marginal bracket): ($50,000×2%)+($50,000×4%)+($20,000×6%) = $1,000+$2,000+$1,200 = **$4,200.00**, effective = **3.50%**. Rule-misapplication risk = **$3,000.00**. Post-return revised (Case A): $102,500 × 6% = $6,150 → 6.00% on the revised base, clawback $1,050. Metro Case B: initial $2,200/$55,000 = 4.00% (Silver); revised $900/$45,000 = 2.00% (Bronze after tier drop), clawback $1,300 — **not** 4% × $10,000 = $400. |
| Target | Accrued rate within ±0.25 pt of realised effective rate per partner-quarter; governing rule (retroactive vs. incremental) documented on `dim_program[payout_method]` before quarter close |
| Red Flag | Payout % ≠ tier `rebate_pct` with no documented rule variance (>$500/partner-quarter), or any post-payout return creating clawback exposure > $1,000 (both canonical cases exceed this: $1,050 Apex, $1,300 Metro) |

### KPI 4 — Margin Erosion % & Promotional ROI

| Field | Definition |
| :--- | :--- |
| Business meaning | Margin given away to win contract business / promotions, measured against the wholesale margin that was surrendered. ROI asks the inverse question: did the given-away margin buy back more gross margin than it cost? |
| Formula (DAX) | `Erosion % = DIVIDE(WholesaleMargin$ − ContractMargin$, WholesaleMargin$, 0)` per unit: `((wholesale_price − unit_cogs) − (contract_price − unit_cogs)) / (wholesale_price − unit_cogs)`. `Promo ROI = DIVIDE(IncrementalGrossMargin$ − PromoCost$, PromoCost$, 0)` where PromoCost$ = chargebacks + rebates attributed to the promo |
| Worked NovaTech example | **`SKU-NT-202` UltraView 27" 4K Monitor:** List $450.00 · Wholesale **$350.00** · Contract (NIT University, `CON-NIT-2026`) **$300.00** · COGS **$220.00**. Wholesale margin = 350−220 = $130.00/unit (37.14% of wholesale). Contract margin = 300−220 = $80.00/unit (26.67% of contract price). Price erosion = $50.00/unit = 14.29% of wholesale. **Margin erosion = (130−80)/130 = 38.46%.** Chargeback `CB-2026-014`: Apex buys 100 × $350 = $35,000, sells to NIT at $300 = $30,000, approved claim (350−300)×100 = **$5,000.00** credit memo. NovaTech nets $300/unit revenue on those units; the $5,000 is *funded margin transfer*, not double-counted cost. Vertex overclaim variant: claimed $280 (70×100=$7,000) vs approved $300 (50×100=$5,000) → **$2,000.00 rejected**. Cross-check `SKU-NT-101`: wholesale $950, contract $850 (NIT), COGS $700 → wholesale margin $250 (26.32%), contract margin $150 (17.65%), margin erosion (250−150)/250 = 40.00%. |
| Target | Margin erosion ≤ 40% on contracted SKUs (both canonical SKUs sit at 38–40%); promo ROI > 0 with Finance-agreed attribution window |
| Red Flag | Erosion > 40%, any contract price below COGS + agreed floor, or chargeback claims priced below approved contract (Vertex pattern: $280 claimed vs $300 approved) → short-pay + dispute (KPI 5) |

ROI honesty rule: incremental margin requires a baseline (same partner/SKU,
pre-promo period). "Revenue during promo" is not incremental margin.
Without a baseline, report erosion and cost — do not report ROI.

### KPI 5 — Exception / Dispute Resolution Turnaround Time (TAT)

| Field | Definition |
| :--- | :--- |
| Business meaning | Calendar/business days from exception detection (duplicate, mismatch, overclaim, clawback trigger) to governed resolution (approved, short-paid, quarantined, or clawback booked). Slow TAT = blocked accruals and partner-trust erosion. |
| Formula (DAX) | `MedianTATDays := MEDIANX(exception_facts, DATEDIFF([DetectedDate], [ResolvedDate], DAY))` — report median + p90; DAX: `DIVIDE(SUM(resolved_days), COUNT(resolved), 0)` for mean as a secondary view. Business-day variant uses `NETWORKDAYS` logic in the cleansing layer, not `DATEDIFF` |
| Worked NovaTech examples | Horizon duplicate `INV-2026-8809`: first seen `BATCH-2026-04A` 10:00, duplicate `BATCH-2026-04B` 16:30 same day → detected and quarantined same business day → **TAT = 0 business days / 6.5 hours elapsed**, inside target. Vertex chargeback overclaim (`CB-2026-014` variant): $2,000.00 disputed (claimed $7,000 at $280 vs approved $5,000 at $300) — TAT clock starts at claim receipt, stops at short-pay decision + partner notification; every day open is $2,000 of contested accrual. Clawback Cases A ($1,050 Apex, revised $102,500) and B ($1,300 Metro, revised $45,000 Tier-1) enter this KPI at post-payout return detection (Case A return 2026-05-02, 50 × `SKU-NT-202` @ $350 = $17,500) and close when the clawback is booked in SAP. |
| Target | Median ≤ 5 business days; p90 ≤ 10 business days; duplicates ≤ 1 business day |
| Red Flag | Any exception open > 10 business days, any clawback > $1,000 unbooked at month-end close, or TAT improving only because exceptions were reclassified — Finance owns the ageing list |

------------------------------------------------------------
## Section 5: Executive Dashboard Design & Governance
------------------------------------------------------------

### 5.1 One model, three persona pages

Same star schema, same governed measures — three pages, three jobs. No
persona gets a private copy of the numbers.

```
┌──────────────────────────────────────────────────────────────────────┐
│ NovaTech Commercial Ops — Executive Dashboard        [Refresh: ...]  │
│ Slicers: Quarter ▾ · Region ▾ · Partner ▾ · SKU Category ▾ · Program │
├──────────────────┬──────────────────┬────────────────────────────────┤
│ PAGE 1: SALES    │ PAGE 2: FINANCE  │ PAGE 3: PROGRAM / MKTG OPS     │
│ LEADERSHIP       │ CONTROLLERSHIP   │                                │
│ • Tier proximity │ • Accrual vs paid│ • Promo ROI by SKU/partner     │
│   bar (net sales │   variance table │ • Margin erosion (KPI 4)       │
│   vs $50k/$100k  │ • Clawback       │ • Partner SLA leaderboard      │
│   tier bounds)   │   exposure list  │   (KPI 1, all 4 partners)      │
│ • Attainment %   │   ($1,050 / $1,300│ • First-pass yield (KPI 2)     │
│ • % Share (§3.3) │   canonical refs)│ • Exception TAT ageing (KPI 5) │
│ • YTD / MoM (§3.4│ • Rebate % (KPI 3)│ • Quarantine queue (SKU-999)   │
├──────────────────┴──────────────────┴────────────────────────────────┤
│ PAGE 4 (all personas, drill-through): Reconciliation & Data Quality  │
│ POS vs SAP variance · return-sign check · unmapped SKUs · duplicates│
└──────────────────────────────────────────────────────────────────────┘
```

### 5.2 Persona KPI selection

**Sales Leadership** — "Where does each partner land, and what closes the gap?"
Tier proximity: current-quarter net sales plotted against the
`CIP-2026-Q1` bounds ($50,000 Silver threshold, $100,000 Gold threshold)
from `dim_program`/`incentive_tiers`. Apex at $120,000 Q1 net sales is
$20,000 *past* Gold entry — the visual must show the $20,000 buffer,
because Case A's $17,500 return (revised $102,500) nearly consumed it.
Attainment % = net sales / next-tier threshold. Include `% Share of Total`
(§3.3) and MoM (§3.4). Exclude margin detail — Sales sees erosion *flags*
(KPI 4 red flags), Finance owns the dollars.

**Finance / Controllership** — "What did we accrue, what did we pay, what
do we claw back?" Accrual-vs-payout variance per partner-quarter: accrued
at the documented `payout_method` rate vs approved claims in
`fact_rebate_claims`. The canonical variances must be visible: Apex
$7,200 retroactive vs $4,200 incremental = **$3,000 rule risk**; clawback
exposure list with Case A **$1,050** (Apex, $120,000 → $102,500, still
Tier-3 @6% → $6,150) and Case B **$1,300** (Metro, $55,000 → $45,000,
Tier-2→Tier-1, $2,200 → $900 — explicitly *not* $400). Rebate Payout %
(KPI 3) and margin erosion dollars (KPI 4) live here. Finance signs the
measure definitions; nobody else edits them.

**Program / Marketing Operations** — "Is the program behaving, and are
promos paying?" Promo ROI + margin erosion by SKU (`SKU-NT-202` erosion
38.46% as the reference card), partner SLA leaderboard (KPI 1: Apex clean/
on-time vs Metro late-on-8th pattern), First-Pass Yield (KPI 2: Metro
formatting, Vertex pack-UoM/unmapped, Horizon duplicates), and the
exception ageing queue (KPI 5). This page owns the *fix list* — partners
and master data — not the money.

### 5.3 Why Power BI totals sometimes disagree with SAP reports

Expect these five, in this order, every close:

1. **Hidden filters.** A slicer, visual filter, or "edit interactions"
   cross-filter restricts the measure context (§2.2). The grand-total row
   is *not* unfiltered. Fix: Performance-analyser / "show filter context"
   drill page; every governed page carries a filter-context caption.
2. **Refresh timing.** Power BI reflects the last successful refresh of
   `partner_pos_submissions` / `sap_invoices`; SAP reflects postings up to
   the minute. A credit memo posted after refresh (e.g. the $5,000
   `CB-2026-014` credit) exists in SAP and not yet in `fact_rebate_claims`.
   Fix: publish refresh timestamp on every page; reconcile only same-cutoff
   extracts.
3. **Unmapped SKUs / partners.** `INV-2026-8803` (`SKU-NT-999`) and any
   `"  metro   wholesale "` raw-name rows fail `RELATED` to dimensions and
   drop out of dimension-sliced money views while remaining in raw counts.
   Fix: quarantine counts on the reconciliation page; money KPIs exclude,
   quality KPIs include — both by governed flag, never by accident.
4. **Return sign convention.** POS sends `INV-2026-8804` as qty −4 with
   `tx_type = RETURN`; SAP may post returns as positive qty on a `RETURN`
   invoice line. Mixing conventions double-negatives or drops returns.
   Fix: one documented convention (§3.1 note), validated by a
   `SUM(tx_type="RETURN")` check measure on the reconciliation page.
5. **Duplicates.** Horizon `INV-2026-8809` exists twice
   (`BATCH-2026-04A` 10:00 + `BATCH-2026-04B` 16:30, 20 × `SKU-NT-305`
   @ $90 = $1,800 per copy). Naive POS sums count $3,600; SAP billed once.
   Fix: `is_duplicate` flag + distinct-invoice grain in facts; the
   de-duplicated total is the governed one.

Reference reconciliation (3-way match, Data Bible §4.4): PO 100 ×
`SKU-NT-101` @ $950 = $95,000 · GRN 95 received · Invoice `INV-2026-8805`
100 @ $965 = $96,500 · Approved payable 95 × $950 = **$90,250** · Blocked
variance **$6,250** ($4,750 qty + $1,500 price on billed qty). Any POS/SAP
variance page that cannot reproduce this decomposition is not ready for
close.

**Governance minimums:** one certified dataset; measures prefixed by owner
(`FIN_`, `OPS_`, `SALES_`); no `Both`-direction relationships except the
§1.3 documented exception; every KPI in §4 traceable to a field-level
lineage note (source table → cleansing rule → measure); quarter-close
numbers frozen to a named snapshot before clawback exceptions re-open
them.

------------------------------------------------------------
## End-of-Module 4 Summary & Bridge to Module 5
------------------------------------------------------------

**You can now:** model NovaTech POS/SAP/claims as three facts over four
flat dimensions with single-direction `1:Many` filters; explain star vs.
snowflake in join hops, speed, and DAX risk; choose measures over
calculated columns by default; trace any number through row context →
filter context → `CALCULATE` transition; write `SUMX` (never
`SUM(qty)*SUM(price)` — the $31,200 vs $11,300 lesson), `DIVIDE`,
`CALCULATE`/`FILTER`/`ALL` share-of-total, and `TOTALYTD` /
`SAMEPERIODLASTYEAR` / `DATEADD` MoM patterns; and govern the five KPIs —
SLA % (target ≥95%), First-Pass Yield (≥98% format / ≥95% end-to-end),
Rebate Payout % (accrual within ±0.25 pt), Margin Erosion % & Promo ROI
(`SKU-NT-202`: $350 → $300 vs COGS $220 = 38.46% erosion, `CB-2026-014`
$5,000 approved, Vertex $2,000 overclaim rejected), and Dispute TAT
(median ≤5 business days) — each with its canonical NovaTech worked
example and red flag.

**The one-line governance rule:** Power BI explains the money; SAP and the
POS facts *are* the money. When they disagree, §5.3's five causes are the
checklist — in order — before anyone touches a measure.

---

**Navigation:** [← Module 3: SQL Mastery](./03_SQL_Mastery.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | [Next: Module 5 — Enterprise Tools & Automation →](./05_Enterprise_Tools_and_Automation.md)
