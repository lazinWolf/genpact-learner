# Module 3: SQL Mastery for Commercial & Data Analysts (PostgreSQL)

> **Navigation:** [← Module 2: Excel Mastery](./02_Excel_Mastery.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | **Module 3: SQL Mastery** | [Next: Module 4 — Power BI & KPIs →](./04_PowerBI_and_KPIs.md)
>
> **Database:** PostgreSQL 14+ | **Scenario:** NovaTech Electronics Inc. channel incentives | **Runnable SQL:** [`practice_assets/novatech_postgres_seed.sql`](./practice_assets/novatech_postgres_seed.sql)

## Learning Objectives
By the end of **Module 3**, you will be able to:

1. Create the 5-table NovaTech schema with exact DDL and load a consistent seed dataset.
2. Distinguish primary keys, foreign keys, and composite keys — and 1:1, 1:Many, Many-to-Many relationships.
3. Prove, with numbers, how an un-aggregated join fans out and doubles revenue — and fix it with pre-aggregation CTEs.
4. Run progressive reconciliation queries Q1–Q8: filtering, `GROUP BY`, `WHERE` vs `HAVING`, `INNER` / `LEFT` / `FULL OUTER` joins, and tolerance-based variance flagging with `COALESCE` + `ABS()`.
5. Write advanced analytical queries Q9–Q16: `CASE WHEN` SLA/discrepancy/rebate logic, multi-step CTE pipelines, `ROW_NUMBER()` batch deduplication, `RANK()` vs `DENSE_RANK()`, running `SUM() OVER` tier-crossing totals, and `LAG()`/`LEAD()` MoM variance while avoiding PostgreSQL `NULL` and `LEFT JOIN` traps.

**Conventions used in every query:** signed quantity/amount = `CASE WHEN tx_type = 'RETURN' THEN -qty ELSE qty END`. Money is `NUMERIC(10,2)` — never `FLOAT`. All sample outputs below are computed from the Section 1 seed data only.

---

## Section 1: The NovaTech PostgreSQL Database Schema & Sample Seed Data
### 1.1 Exact DDL — all 5 tables
```sql
CREATE TABLE customer_master (
    partner_id VARCHAR(20) PRIMARY KEY,
    partner_name VARCHAR(100) NOT NULL,
    partner_tier VARCHAR(30) NOT NULL,
    region VARCHAR(20) NOT NULL,
    sla_due_day INT NOT NULL,
    active_contract_id VARCHAR(30)
);

CREATE TABLE product_master (
    sku_id VARCHAR(20) PRIMARY KEY,
    sku_name VARCHAR(100) NOT NULL,
    category VARCHAR(40) NOT NULL,
    list_price NUMERIC(10,2) NOT NULL,
    wholesale_price NUMERIC(10,2) NOT NULL,
    contract_price NUMERIC(10,2) NOT NULL,
    unit_cogs NUMERIC(10,2) NOT NULL,
    active_flag CHAR(1) NOT NULL
);

CREATE TABLE sap_invoices (
    sap_invoice_id VARCHAR(25) PRIMARY KEY,
    partner_id VARCHAR(20) REFERENCES customer_master(partner_id),
    sku_id VARCHAR(20) REFERENCES product_master(sku_id),
    invoice_date DATE NOT NULL,
    shipped_qty INT NOT NULL,
    unit_wholesale_price NUMERIC(10,2) NOT NULL,
    tx_type VARCHAR(15) NOT NULL  -- 'SALE' or 'RETURN'
);

CREATE TABLE partner_pos_submissions (
    submission_id SERIAL PRIMARY KEY,
    batch_id VARCHAR(25) NOT NULL,
    partner_id VARCHAR(20) NOT NULL,
    raw_partner_name VARCHAR(100),
    invoice_id VARCHAR(25) NOT NULL,
    sku_id VARCHAR(20) NOT NULL,  -- no FK by design: partners can submit garbage SKUs (see Q5)
    end_buyer_id VARCHAR(20),
    tx_date DATE NOT NULL,
    submitted_date DATE NOT NULL,
    submitted_at TIMESTAMP NOT NULL,
    reported_qty INT NOT NULL,
    reported_unit_price NUMERIC(10,2) NOT NULL,
    tx_type VARCHAR(15) NOT NULL  -- 'SALE' or 'RETURN'
);

CREATE TABLE incentive_tiers (
    tier_id VARCHAR(10) PRIMARY KEY,
    program_id VARCHAR(20) NOT NULL,
    tier_name VARCHAR(30) NOT NULL,
    min_net_sales NUMERIC(12,2) NOT NULL,
    max_net_sales NUMERIC(12,2) NOT NULL,
    rebate_pct NUMERIC(5,4) NOT NULL
);
```
Note the deliberate design asymmetry: `sap_invoices.sku_id` has a foreign key to `product_master`, so SAP can never bill `SKU-NT-999`. `partner_pos_submissions.sku_id` has **no** FK — partner-submitted data is untrusted, and Q5 exists precisely to catch what slipped in.
### 1.2 Master data — customers, products, tiers
```sql
INSERT INTO customer_master VALUES
 ('CUST-101','Apex Distributors','Tier-1 National','North',5,'CON-NIT-2026'),
 ('CUST-102','Metro Wholesale','Tier-2 Regional','South',5,NULL),
 ('CUST-103','Vertex Retail Group','Tier-1 E-Commerce','West',5,'CON-AM-2026'),
 ('CUST-104','Horizon Tech Solutions','Tier-2 B2B','East',5,'CON-EDU-2026');

INSERT INTO product_master VALUES
 ('SKU-NT-101','NovaBook Pro 14 Laptop','Compute',1200.00,950.00,850.00,700.00,'Y'),
 ('SKU-NT-202','UltraView 27" 4K Monitor','Display',450.00,350.00,300.00,220.00,'Y'),
 ('SKU-NT-305','ErgoDock USB-C Hub','Accessories',120.00,90.00,75.00,50.00,'Y'),
 ('SKU-NT-409','MechKey Pro Keyboard','Peripherals',150.00,110.00,95.00,60.00,'Y'),
 ('SKU-NT-512','SecureCam 4K Webcam','Peripherals',100.00,75.00,65.00,40.00,'Y');

INSERT INTO incentive_tiers VALUES
 ('T1','CIP-2026-Q1','Bronze',0.00,50000.00,0.0200),
 ('T2','CIP-2026-Q1','Silver',50000.01,100000.00,0.0400),
 ('T3','CIP-2026-Q1','Gold',100000.01,999999999.00,0.0600);
```
### 1.3 SAP invoices (8 rows) — NovaTech's system of record for sell-in
```sql
INSERT INTO sap_invoices VALUES
 ('INV-2026-8801','CUST-101','SKU-NT-101','2026-04-03',10,950.00,'SALE'),
 ('INV-2026-8802','CUST-102','SKU-NT-202','2026-04-14',5,350.00,'SALE'),
 ('INV-2026-8804','CUST-102','SKU-NT-409','2026-04-08',4,110.00,'RETURN'),
 ('INV-2026-8805','CUST-101','SKU-NT-101','2026-04-10',100,965.00,'SALE'),
 ('INV-2026-8807','CUST-103','SKU-NT-512','2026-04-07',5,75.00,'SALE'),
 ('INV-2026-8809','CUST-104','SKU-NT-305','2026-04-05',20,90.00,'SALE'),
 ('INV-2026-8810','CUST-103','SKU-NT-202','2026-04-06',10,350.00,'SALE'),
 ('INV-2026-8811','CUST-101','SKU-NT-512','2026-04-04',50,75.00,'SALE');
```
Story beats encoded here: `8805` is the 3-way-match invoice (100 @ $965.00 = $96,500 vs POS 95 @ $950.00); `8810` will be SAP-only (no POS ever arrives); `8804` is a RETURN (positive qty, `tx_type='RETURN'`).
### 1.4 Partner POS submissions (10 rows) — including every dirty-data trap
```sql
-- submission_id is SERIAL: 1..10 in insert order. submitted_at matters for the 8809 duplicate.
INSERT INTO partner_pos_submissions
 (batch_id, partner_id, raw_partner_name, invoice_id, sku_id, end_buyer_id,
  tx_date, submitted_date, submitted_at, reported_qty, reported_unit_price, tx_type) VALUES
 ('BATCH-2026-04A','CUST-101','Apex Distributors','INV-2026-8801','SKU-NT-101','END-901','2026-04-03','2026-04-04','2026-04-04 09:15:00',10,950.00,'SALE'),
 ('BATCH-2026-04A','CUST-102','  metro   wholesale ','INV-2026-8802','SKU-NT-202','END-902','2026-04-14','2026-04-08','2026-04-08 11:00:00',5,350.00,'SALE'),
 ('BATCH-2026-04A','CUST-103','Vertex Retail Group','INV-2026-8803','SKU-NT-999','END-902','2026-04-04','2026-04-04','2026-04-04 14:20:00',10,900.00,'SALE'),
 ('BATCH-2026-04A','CUST-102','Metro Wholesale','INV-2026-8804','SKU-NT-409','END-902','2026-04-08','2026-04-09','2026-04-09 08:40:00',4,110.00,'RETURN'),
 ('BATCH-2026-04A','CUST-101','Apex Distributors','INV-2026-8805','SKU-NT-101','END-901','2026-04-10','2026-04-10','2026-04-10 17:05:00',95,950.00,'SALE'),
 ('BATCH-2026-04A','CUST-103','Vertex Retail Group','INV-2026-8807','SKU-NT-512','END-903','2026-04-07','2026-04-07','2026-04-07 10:30:00',5,75.01,'SALE'),
 ('BATCH-2026-04A','CUST-104','Horizon Tech Solutions','INV-2026-8809','SKU-NT-305','END-903','2026-04-05','2026-04-05','2026-04-05 10:00:00',20,90.00,'SALE'),
 ('BATCH-2026-04B','CUST-104','Horizon Tech Solutions','INV-2026-8809','SKU-NT-305','END-903','2026-04-05','2026-04-05','2026-04-05 16:30:00',20,90.00,'SALE'),
 ('BATCH-2026-04A','CUST-101','Apex Distributors','INV-2026-8811','SKU-NT-512','END-901','2026-04-04','2026-04-04','2026-04-04 12:00:00',50,75.00,'SALE'),
 ('BATCH-2026-04A','CUST-104','Horizon Tech Solutions','INV-2026-8806','SKU-NT-409','END-903','2026-04-12','2026-04-12','2026-04-12 09:45:00',3,110.00,'SALE');
```
Trap inventory, all deliberately seeded: **(a)** `8803`/`SKU-NT-999` unmapped SKU (Q5); **(b)** `8804` RETURN + late submission (Q2, signed math); **(c)** `8805` qty **and** price mismatch vs SAP (Q7/Q8, $6,250); **(d)** `8807` $0.01/unit rounding = $0.05 total (Q8 must pass it); **(e)** `8809` submitted twice — `BATCH-2026-04A` 10:00 and `BATCH-2026-04B` 16:30, identical business key (fan-out/dedup lesson); **(f)** `8806` POS with no SAP invoice (Q6 ghost); **(g)** `8810` in SAP with no POS (Q7 SAP-only).

---

## Section 2: Database Fundamentals & The Join Fan-Out Trap
### 2.1 Keys: primary, foreign, composite
| Key type | Definition | NovaTech example |
|---|---|---|
| **Primary Key (PK)** | Unique, non-null row identifier per table | `customer_master.partner_id`, `sap_invoices.sap_invoice_id` |
| **Foreign Key (FK)** | Column(s) in a child table referencing a PK in a parent; enforces integrity | `sap_invoices.partner_id → customer_master.partner_id`; `sap_invoices.sku_id → product_master.sku_id` |
| **Composite Key** | PK/unique key made of several columns together — no single column is unique alone | Business key of a POS line: `(partner_id, invoice_id, sku_id)` |
Why composite matters commercially: in `partner_pos_submissions`, `invoice_id` alone is **not** unique — `INV-2026-8809` appears twice (the 04A/04B duplicate). Even `(partner_id, invoice_id)` repeats. The grain of one genuine POS line is `(partner_id, invoice_id, sku_id)`, and reconciliation joins must ultimately match at exactly that grain. Note `partner_pos_submissions` has a surrogate `submission_id SERIAL PRIMARY KEY` (row identity) but **no declared unique constraint on the business key** — which is why duplicates can exist and must be handled in logic, not assumed away.
### 2.2 Relationship cardinalities
- **1:1** — one row in A matches at most one row in B at the agreed grain. After pre-aggregation (Section 2.3 fix), aggregated POS ↔ aggregated SAP on `(partner_id, invoice_id, sku_id)` is 1:1 — this is the only safe shape for a reconciliation join.
- **1:Many** — one parent, many children. One `customer_master` row (`CUST-101`) → many `sap_invoices` and many POS lines. One `product_master` SKU → many invoice lines across partners. This is the normal operational shape.
- **Many-to-Many** — partners sell many SKUs; each SKU is sold by many partners. Resolved in SQL not by a junction table here, but by defining the meeting grain: the `(partner_id, sku_id)` pair. Joining *at a coarser grain than the facts* is exactly what creates the fan-out trap next.

Rule of thumb: **join at the grain of the fact you are measuring, or aggregate to that grain first.**
### 2.3 The Join Fan-Out / Duplicate-Inflation Trap — proof with our seed data
**The mistake:** joining raw POS lines to raw SAP lines on only `(partner_id, sku_id)` — forgetting `invoice_id`:

```sql
-- ANTI-PATTERN (do not run in production): correct syntax, catastrophic semantics
SELECT s.sap_invoice_id, p.invoice_id,
       s.shipped_qty * s.unit_wholesale_price AS sap_amt,
       p.reported_qty * p.reported_unit_price AS pos_amt
FROM sap_invoices s
JOIN partner_pos_submissions p
  ON p.partner_id = s.partner_id
 AND p.sku_id     = s.sku_id;
```
**Worked proof — `CUST-101` + `SKU-NT-101`:** SAP has 2 rows (`8801`: 10 @ $950; `8805`: 100 @ $965). POS has 2 rows (`8801`: 10 @ $950; `8805`: 95 @ $950). The join predicate matches *every* SAP row with *every* POS row sharing partner+SKU:

```
        SAP (2 rows)                     POS (2 rows)
  8801: 10 @ 950 =   9,500        8801: 10 @ 950 =   9,500
  8805: 100 @ 965 = 96,500        8805: 95 @ 950 =  90,250
              \        /  \        /
               \      /    \      /
                v    v      v    v
        JOIN RESULT: 2 x 2 = 4 rows  (every SAP row x every POS row)

   SAP \ POS     8801 (POS)          8805 (POS)
   ----+----------------------------------------
   8801 (SAP)    9,500 | 9,500       9,500 | 90,250      <- fake pairings!
   8805 (SAP)   96,500 | 9,500      96,500 | 90,250

   SUM(pos_amt) over the 4-row join = (9,500 + 90,250) x 2 = 199,500
   True POS total for this partner+SKU  =  9,500 + 90,250 =  99,750   -> DOUBLED
   SUM(sap_amt) over the 4-row join = (9,500 + 96,500) x 2 = 212,000
   True SAP total for this partner+SKU  =  9,500 + 96,500 = 106,000   -> DOUBLED
```
Each real row is counted once **per matching row on the other side**. Revenue, quantities, and margins silently inflate; the query returns no error, no warning — just wrong money. With *N* rows per side the result has *N × N* rows (quadratic blow-up).

**The fix — aggregate to 1:1 grain first, then join:**

```sql
WITH pos_agg AS (  -- one row per (partner_id, invoice_id, sku_id)
    SELECT partner_id, invoice_id, sku_id,
           SUM(CASE WHEN tx_type='RETURN' THEN -reported_qty ELSE reported_qty END) AS pos_qty,
           SUM(CASE WHEN tx_type='RETURN' THEN -reported_qty*reported_unit_price
                    ELSE reported_qty*reported_unit_price END) AS pos_amt
    FROM partner_pos_submissions
    GROUP BY partner_id, invoice_id, sku_id
),
sap_agg AS (       -- one row per (partner_id, invoice_id, sku_id)
    SELECT partner_id, sap_invoice_id AS invoice_id, sku_id,
           SUM(CASE WHEN tx_type='RETURN' THEN -shipped_qty ELSE shipped_qty END) AS sap_qty,
           SUM(CASE WHEN tx_type='RETURN' THEN -shipped_qty*unit_wholesale_price
                    ELSE shipped_qty*unit_wholesale_price END) AS sap_amt
    FROM sap_invoices
    GROUP BY partner_id, sap_invoice_id, sku_id
)
SELECT pos_agg.*, sap_agg.sap_qty, sap_agg.sap_amt
FROM pos_agg
JOIN sap_agg
  ON sap_agg.partner_id = pos_agg.partner_id
 AND sap_agg.invoice_id = pos_agg.invoice_id
 AND sap_agg.sku_id     = pos_agg.sku_id;   -- 1:1 at business-key grain: no fan-out
```
Count check for `CUST-101`/`SKU-NT-101`: join now returns **2 rows**, `SUM(pos_amt)=99,750`, `SUM(sap_amt)=106,000` — the truth. Q7/Q8 below use exactly this pattern. (Aggregation does not dedupe `8809`: its two POS rows collapse to qty 40 / $3,600 vs SAP 20 / $1,800, surfacing as `QTY_MISMATCH` — duplicate *detection* is a separate step from duplicate *inflation prevention*.)

---

## Section 3: Progressive Queries Q1–Q8
### Q1 — Core filtering & sorting: Top 3 largest SALE submissions, April 2026
**Problem:** Show the 3 largest `SALE` POS lines submitted in April 2026 by line amount.

**Thought process:** Filter rows first (`tx_type`, month), compute the derived amount in `SELECT`, sort descending, cap with `LIMIT`. No joins, no grouping — the "grain" is one submitted line.

```sql
SELECT invoice_id, partner_id, sku_id, tx_date,
       reported_qty, reported_unit_price,
       reported_qty * reported_unit_price AS line_amount
FROM partner_pos_submissions
WHERE tx_type = 'SALE'
  AND tx_date >= DATE '2026-04-01' AND tx_date < DATE '2026-05-01'
ORDER BY line_amount DESC
LIMIT 3;
```
**Exact sample output:**

| invoice_id | partner_id | sku_id | tx_date | reported_qty | reported_unit_price | line_amount |
|---|---|---|---|---:|---:|---:|
| INV-2026-8805 | CUST-101 | SKU-NT-101 | 2026-04-10 | 95 | 950.00 | 90250.00 |
| INV-2026-8801 | CUST-101 | SKU-NT-101 | 2026-04-03 | 10 | 950.00 | 9500.00 |
| INV-2026-8803 | CUST-103 | SKU-NT-999 | 2026-04-04 | 10 | 900.00 | 9000.00 |
**Edge case / trap:** `8803` ranks #3 despite its SKU being unmapped garbage — Q1 is a raw-submissions view with no validation. Never let a "top lines" report double as an eligibility report. Also note the half-open date range (`>= Apr 1 AND < May 1`) instead of `EXTRACT(MONTH …)` — sargable and index-friendly.
### Q2 — `GROUP BY` net eligible sales per partner
**Problem:** Net eligible sales per partner for April 2026, with RETURNs subtracting.

**Thought process:** One output row per partner → `GROUP BY partner_id`. The sign logic must live *inside* the aggregate: a RETURN contributes negative amount. A plain `SUM(qty*price)` with `WHERE tx_type='SALE'` would silently ignore returns and overstate eligibility.

```sql
SELECT partner_id,
       SUM(CASE WHEN tx_type = 'RETURN'
                THEN -reported_qty * reported_unit_price
                ELSE  reported_qty * reported_unit_price END) AS net_eligible_sales,
       COUNT(*) AS line_count
FROM partner_pos_submissions
WHERE tx_date >= DATE '2026-04-01' AND tx_date < DATE '2026-05-01'
GROUP BY partner_id
ORDER BY net_eligible_sales DESC;
```
**Exact sample output:**

| partner_id | net_eligible_sales | line_count |
|---|---:|---:|
| CUST-101 | 103500.00 | 3 |
| CUST-103 | 9375.05 | 2 |
| CUST-104 | 3930.00 | 3 |
| CUST-102 | 1310.00 | 2 |
Arithmetic: CUST-101 = 9,500 + 90,250 + 3,750. CUST-102 = 1,750 − 440 (the `8804` RETURN). CUST-103 = 9,000 + 375.05. CUST-104 = 1,800 + 1,800 (duplicate `8809`!) + 330.

**Edge case / trap:** CUST-104's $3,930 is inflated by the duplicate `8809` submission — `GROUP BY` faithfully sums dirty data. Eligibility pipelines must dedupe on `(partner_id, invoice_id, sku_id, tx_type)` *before* this step in production; Q2 as written is the honest raw-input baseline.
### Q3 — `WHERE` vs `HAVING`: row filter vs group filter
**Problem:** (a) Keep only valid `SALE` rows, then aggregate. (b) From net sales per partner, keep only partners above $50,000.

**Thought process:** `WHERE` filters rows *before* grouping (it cannot see aggregates). `HAVING` filters groups *after* grouping (it can use `SUM(...)`, but runs later and costs more). Using `HAVING tx_type='SALE'` is impossible — `tx_type` is not grouped. Using `WHERE SUM(...) > 50000` is equally impossible — aggregates don't exist yet at row-filter time.

```sql
-- (a) WHERE: row-level, pre-aggregation. Gross SALE sales only.
SELECT partner_id,
       SUM(reported_qty * reported_unit_price) AS gross_sale_sales
FROM partner_pos_submissions
WHERE tx_date >= DATE '2026-04-01' AND tx_date < DATE '2026-05-01'
  AND tx_type = 'SALE'                 -- WHERE: filters input rows
GROUP BY partner_id
ORDER BY gross_sale_sales DESC;

-- (b) HAVING: group-level, post-aggregation. Net sales (returns included) > $50,000.
SELECT partner_id,
       SUM(CASE WHEN tx_type='RETURN'
                THEN -reported_qty*reported_unit_price
                ELSE  reported_qty*reported_unit_price END) AS net_eligible_sales
FROM partner_pos_submissions
WHERE tx_date >= DATE '2026-04-01' AND tx_date < DATE '2026-05-01'
GROUP BY partner_id
HAVING SUM(CASE WHEN tx_type='RETURN'
                THEN -reported_qty*reported_unit_price
                ELSE  reported_qty*reported_unit_price END) > 50000.00  -- HAVING: filters groups
ORDER BY net_eligible_sales DESC;
```
**Exact sample output:** (a) `CUST-101 103500.00 (3 lines)`, `CUST-103 9375.05`, `CUST-104 3930.00`, `CUST-102 1750.00` — note CUST-102 shows $1,750 gross here vs $1,310 net in Q2: the $440 return only appears when it is *signed inside* the aggregate, not filtered out. (b) returns exactly **one row**: `CUST-101 | 103500.00` (the only partner over $50,000; next best is $9,375.05).

**Edge case / trap:** If in (a) you mistakenly write `HAVING tx_type='SALE'` PostgreSQL errors (column must appear in `GROUP BY` or be aggregated). If in (b) you put the $50,000 test in `WHERE`, Postgres errors too ("aggregates not allowed in WHERE"). The clause order is fixed: `WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT`.
### Q4 — `INNER JOIN`: enrich valid POS lines with product economics & gross margin
**Problem:** For each POS line whose SKU exists in `product_master`, show wholesale price, unit COGS, and gross margin.

**Thought process:** `INNER JOIN` keeps only matched pairs — perfect for *valid* lines. Margin per unit = `wholesale_price − unit_cogs` (standard economics from master data, not the partner-reported price). Line margin applies the same RETURN sign convention.

```sql
SELECT p.invoice_id, p.partner_id, p.sku_id, p.tx_type,
       p.reported_qty, pm.wholesale_price, pm.unit_cogs,
       (pm.wholesale_price - pm.unit_cogs) AS margin_per_unit,
       (CASE WHEN p.tx_type='RETURN' THEN -p.reported_qty ELSE p.reported_qty END)
           * (pm.wholesale_price - pm.unit_cogs) AS line_gross_margin
FROM partner_pos_submissions p
INNER JOIN product_master pm
  ON pm.sku_id = p.sku_id
WHERE p.tx_date >= DATE '2026-04-01' AND p.tx_date < DATE '2026-05-01'
ORDER BY p.partner_id, p.invoice_id, p.submitted_at;
```
**Exact sample output (9 rows — `8803` dropped by the INNER JOIN):**

| invoice_id | partner_id | sku_id | tx_type | reported_qty | wholesale_price | unit_cogs | margin_per_unit | line_gross_margin |
|---|---|---|---|---:|---:|---:|---:|---:|
| INV-2026-8801 | CUST-101 | SKU-NT-101 | SALE | 10 | 950.00 | 700.00 | 250.00 | 2500.00 |
| INV-2026-8805 | CUST-101 | SKU-NT-101 | SALE | 95 | 950.00 | 700.00 | 250.00 | 23750.00 |
| INV-2026-8811 | CUST-101 | SKU-NT-512 | SALE | 50 | 75.00 | 40.00 | 35.00 | 1750.00 |
| INV-2026-8802 | CUST-102 | SKU-NT-202 | SALE | 5 | 350.00 | 220.00 | 130.00 | 650.00 |
| INV-2026-8804 | CUST-102 | SKU-NT-409 | RETURN | 4 | 110.00 | 60.00 | 50.00 | -200.00 |
| INV-2026-8807 | CUST-103 | SKU-NT-512 | SALE | 5 | 75.00 | 40.00 | 35.00 | 175.00 |
| INV-2026-8809 | CUST-104 | SKU-NT-305 | SALE | 20 | 90.00 | 50.00 | 40.00 | 800.00 |
| INV-2026-8809 | CUST-104 | SKU-NT-305 | SALE | 20 | 90.00 | 50.00 | 40.00 | 800.00 |
| INV-2026-8806 | CUST-104 | SKU-NT-409 | SALE | 3 | 110.00 | 60.00 | 50.00 | 150.00 |
Total margin shown = $30,125.00 — but it double-counts the duplicated `8809` ($800 twice).

**Edge case / trap:** `INNER JOIN` silently *deletes* unmatched rows from your universe. That is correct for margin-on-valid-lines, dangerous for audits (Q5/Q6 exist to recover the dropped rows). Also: margin uses master-data `wholesale_price`; if you instead margin against `reported_unit_price`, `8807` ($75.01) and `8805` ($950 vs SAP $965) produce partner-flattering numbers — always state which price basis you used.
### Q5 — `LEFT JOIN … WHERE pm.sku_id IS NULL`: flag unmapped SKUs
**Problem:** List every POS line whose SKU does not exist in `product_master`.

**Thought process:** `LEFT JOIN` keeps every POS row, padding missing product columns with NULL. The anti-join filter `WHERE pm.sku_id IS NULL` then isolates exactly the unmatched rows — the classic "find orphans" pattern.

```sql
SELECT p.invoice_id, p.partner_id, p.raw_partner_name, p.sku_id,
       p.reported_qty, p.reported_unit_price, p.batch_id,
       'UNMAPPED SKU' AS exception_type
FROM partner_pos_submissions p
LEFT JOIN product_master pm
  ON pm.sku_id = p.sku_id
WHERE pm.sku_id IS NULL
ORDER BY p.invoice_id;
```
**Exact sample output (1 row):**

| invoice_id | partner_id | raw_partner_name | sku_id | reported_qty | reported_unit_price | batch_id | exception_type |
|---|---|---|---|---:|---:|---|---|
| INV-2026-8803 | CUST-103 | Vertex Retail Group | SKU-NT-999 | 10 | 900.00 | BATCH-2026-04A | UNMAPPED SKU |
**Edge case / trap:** The filter must be on a `NOT NULL` column of the right table (`pm.sku_id`), tested in `WHERE` — putting `pm.sku_id IS NULL` in the `ON` clause changes semantics entirely. The $9,000 on this line is ineligible for incentives until Vertex proves what product actually shipped; quarantine, don't pay.
### Q6 — `LEFT JOIN … WHERE sap.sap_invoice_id IS NULL`: POS invoices missing in SAP
**Problem:** Find POS lines with no corresponding SAP invoice (ghost billing or timing lag).

**Thought process:** Same anti-join pattern, now against SAP — but join on the **full business key** `(partner_id, invoice_id, sku_id)`, or a same-invoice/different-SKU accident will falsely "match". Anti-join at raw grain is fine here: we only need existence.

```sql
SELECT DISTINCT p.invoice_id, p.partner_id, p.sku_id, p.tx_type,
       p.reported_qty, p.reported_unit_price, p.tx_date,
       'POS NOT IN SAP' AS exception_type
FROM partner_pos_submissions p
LEFT JOIN sap_invoices s
  ON s.sap_invoice_id = p.invoice_id
 AND s.partner_id     = p.partner_id
 AND s.sku_id         = p.sku_id
WHERE s.sap_invoice_id IS NULL
ORDER BY p.invoice_id;
```
**Exact sample output (2 rows):**

| invoice_id | partner_id | sku_id | tx_type | reported_qty | reported_unit_price | tx_date | exception_type |
|---|---|---|---|---:|---:|---|---|
| INV-2026-8803 | CUST-103 | SKU-NT-999 | SALE | 10 | 900.00 | 2026-04-04 | POS NOT IN SAP |
| INV-2026-8806 | CUST-104 | SKU-NT-409 | SALE | 3 | 110.00 | 2026-04-12 | POS NOT IN SAP |
**Edge case / trap:** Two different diseases share this symptom: `8803` can *never* match (its SKU cannot exist in SAP due to the FK), while `8806` may be a genuine timing lag — invoice not yet interfaced — or a ghost. Disposition differs: reject-and-educate vs hold-and-recheck next cycle. Never net these against SAP-only rows (Q7's `8810`) — missing-on-one-side is an exception, not an offset.
### Q7 — `FULL OUTER JOIN`: complete two-way audit (POS aggregated ↔ SAP aggregated)
**Problem:** Reconcile *every* aggregated business key from both sides and classify each as `MATCHED`, `PARTNER_ONLY`, `SAP_ONLY`, or `QTY_MISMATCH`.

**Thought process:** `LEFT JOIN`/`RIGHT JOIN` each hide one side's orphans. `FULL OUTER JOIN` on pre-aggregated CTEs (Section 2.3 fix) keeps all keys; NULLs then tell you which side is missing. Classify with `CASE`: check missing-side first, then quantity equality.

```sql
WITH pos_agg AS (
    SELECT partner_id, invoice_id, sku_id,
           SUM(CASE WHEN tx_type='RETURN' THEN -reported_qty ELSE reported_qty END) AS pos_qty,
           SUM(CASE WHEN tx_type='RETURN' THEN -reported_qty*reported_unit_price
                    ELSE  reported_qty*reported_unit_price END) AS pos_amt
    FROM partner_pos_submissions
    GROUP BY partner_id, invoice_id, sku_id
),
sap_agg AS (
    SELECT partner_id, sap_invoice_id AS invoice_id, sku_id,
           SUM(CASE WHEN tx_type='RETURN' THEN -shipped_qty ELSE shipped_qty END) AS sap_qty,
           SUM(CASE WHEN tx_type='RETURN' THEN -shipped_qty*unit_wholesale_price
                    ELSE  shipped_qty*unit_wholesale_price END) AS sap_amt
    FROM sap_invoices
    GROUP BY partner_id, sap_invoice_id, sku_id
)
SELECT COALESCE(p.partner_id, s.partner_id) AS partner_id,
       COALESCE(p.invoice_id, s.invoice_id) AS invoice_id,
       COALESCE(p.sku_id, s.sku_id)         AS sku_id,
       p.pos_qty, s.sap_qty, p.pos_amt, s.sap_amt,
       CASE
         WHEN s.invoice_id IS NULL THEN 'PARTNER_ONLY'
         WHEN p.invoice_id IS NULL THEN 'SAP_ONLY'
         WHEN p.pos_qty <> s.sap_qty THEN 'QTY_MISMATCH'
         ELSE 'MATCHED'
       END AS recon_status
FROM pos_agg p
FULL OUTER JOIN sap_agg s
  ON s.partner_id = p.partner_id
 AND s.invoice_id = p.invoice_id
 AND s.sku_id     = p.sku_id
ORDER BY invoice_id;
```
**Exact sample output (10 rows — 9 POS keys + 1 SAP-only key):**

| partner_id | invoice_id | sku_id | pos_qty | sap_qty | pos_amt | sap_amt | recon_status |
|---|---|---|---:|---:|---:|---:|---|
| CUST-101 | INV-2026-8801 | SKU-NT-101 | 10 | 10 | 9500.00 | 9500.00 | MATCHED |
| CUST-102 | INV-2026-8802 | SKU-NT-202 | 5 | 5 | 1750.00 | 1750.00 | MATCHED |
| CUST-103 | INV-2026-8803 | SKU-NT-999 | 10 | NULL | 9000.00 | NULL | PARTNER_ONLY |
| CUST-102 | INV-2026-8804 | SKU-NT-409 | -4 | -4 | -440.00 | -440.00 | MATCHED |
| CUST-101 | INV-2026-8805 | SKU-NT-101 | 95 | 100 | 90250.00 | 96500.00 | QTY_MISMATCH |
| CUST-104 | INV-2026-8806 | SKU-NT-409 | 3 | NULL | 330.00 | NULL | PARTNER_ONLY |
| CUST-103 | INV-2026-8807 | SKU-NT-512 | 5 | 5 | 375.05 | 375.00 | MATCHED |
| CUST-104 | INV-2026-8809 | SKU-NT-305 | 40 | 20 | 3600.00 | 1800.00 | QTY_MISMATCH |
| CUST-103 | INV-2026-8810 | SKU-NT-202 | NULL | 10 | NULL | 3500.00 | SAP_ONLY |
| CUST-101 | INV-2026-8811 | SKU-NT-512 | 50 | 50 | 3750.00 | 3750.00 | MATCHED |
**Edge case / trap:** `8809` shows `QTY_MISMATCH` (40 vs 20) caused purely by the duplicate batch — aggregation prevents fan-out but does not dedupe; a dedup step (keep earliest `submitted_at` per business key) must precede eligibility math. `8807` is `MATCHED` at qty grain despite the $0.05 amount difference — quantity status and dollar tolerance (Q8) are separate controls; don't conflate them.
### Q8 — Tolerance-based discrepancy audit with `COALESCE` + `ABS()`
**Problem:** Flag every key whose dollar variance between POS and SAP exceeds $100.00, while letting rounding noise pass.

**Thought process:** With `FULL OUTER JOIN`, one side's amount is NULL for one-sided keys. `COALESCE(x, 0)` turns NULL into $0 so `ABS(pos − sap)` is computable for every row. `ABS()` because over- and under-claims are both exceptions. Tolerance is strict `> 100.00`: exactly $100.00 passes for review, $100.01 flags.

```sql
WITH pos_agg AS (
    SELECT partner_id, invoice_id, sku_id,
           SUM(CASE WHEN tx_type='RETURN' THEN -reported_qty*reported_unit_price
                    ELSE  reported_qty*reported_unit_price END) AS pos_amt
    FROM partner_pos_submissions
    GROUP BY partner_id, invoice_id, sku_id
),
sap_agg AS (
    SELECT partner_id, sap_invoice_id AS invoice_id, sku_id,
           SUM(CASE WHEN tx_type='RETURN' THEN -shipped_qty*unit_wholesale_price
                    ELSE  shipped_qty*unit_wholesale_price END) AS sap_amt
    FROM sap_invoices
    GROUP BY partner_id, sap_invoice_id, sku_id
)
SELECT COALESCE(p.partner_id, s.partner_id) AS partner_id,
       COALESCE(p.invoice_id, s.invoice_id) AS invoice_id,
       COALESCE(p.sku_id, s.sku_id)         AS sku_id,
       COALESCE(p.pos_amt, 0) AS pos_amt,
       COALESCE(s.sap_amt, 0) AS sap_amt,
       ABS(COALESCE(p.pos_amt,0) - COALESCE(s.sap_amt,0)) AS abs_variance,
       CASE WHEN ABS(COALESCE(p.pos_amt,0) - COALESCE(s.sap_amt,0)) > 100.00
            THEN 'FLAG' ELSE 'PASS' END AS tolerance_status
FROM pos_agg p
FULL OUTER JOIN sap_agg s
  ON s.partner_id = p.partner_id
 AND s.invoice_id = p.invoice_id
 AND s.sku_id     = p.sku_id
ORDER BY abs_variance DESC;
```
**Exact sample output (10 rows):**

| partner_id | invoice_id | sku_id | pos_amt | sap_amt | abs_variance | tolerance_status |
|---|---|---|---:|---:|---:|---|
| CUST-103 | INV-2026-8803 | SKU-NT-999 | 9000.00 | 0.00 | 9000.00 | FLAG |
| CUST-101 | INV-2026-8805 | SKU-NT-101 | 90250.00 | 96500.00 | 6250.00 | FLAG |
| CUST-103 | INV-2026-8810 | SKU-NT-202 | 0.00 | 3500.00 | 3500.00 | FLAG |
| CUST-104 | INV-2026-8809 | SKU-NT-305 | 3600.00 | 1800.00 | 1800.00 | FLAG |
| CUST-104 | INV-2026-8806 | SKU-NT-409 | 330.00 | 0.00 | 330.00 | FLAG |
| CUST-101 | INV-2026-8801 | SKU-NT-101 | 9500.00 | 9500.00 | 0.00 | PASS |
| CUST-102 | INV-2026-8802 | SKU-NT-202 | 1750.00 | 1750.00 | 0.00 | PASS |
| CUST-102 | INV-2026-8804 | SKU-NT-409 | -440.00 | -440.00 | 0.00 | PASS |
| CUST-103 | INV-2026-8807 | SKU-NT-512 | 375.05 | 375.00 | 0.05 | PASS |
| CUST-101 | INV-2026-8811 | SKU-NT-512 | 3750.00 | 3750.00 | 0.00 | PASS |
Ordered by variance descending, `8803` ($9,000, one-sided) tops the list; `8805`'s $6,250.00 (= $96,500.00 SAP billed − $90,250.00 POS/approved 95 × $950) is the largest *two-sided* matched-key variance. `8807`'s $0.05 (5 × $0.01 rounding) correctly PASSes.

**Edge case / trap:** One-sided keys (`PARTNER_ONLY`/`SAP_ONLY` from Q7) always "flag" here because `COALESCE` fabricates a $0 counterparty — read Q8 **together with** Q7 status: `8803`/`8806`/`8810` flags mean "missing document", only `8805` and `8809` flags mean "both documents exist but dollars disagree". Tolerance choice is a business policy, not math: $100 catches real leakage while ignoring FX/rounding pennies — review it quarterly against flag volume.

---

## 4. Conditional Business Logic (CASE WHEN) — Queries Q9–Q11
`CASE WHEN` turns transactions into business decisions inside SQL, instead of labelling rows by hand in Excel. PostgreSQL evaluates `WHEN` clauses top-to-bottom and returns the first true branch, so order is logic: check disqualifying conditions first. Always end with an explicit `ELSE` (a `CASE` with no match returns `NULL`), and read thresholds from master tables (`customer_master.sla_due_day`, `incentive_tiers`) rather than typing constants that Finance may change. NovaTech anchors: every partner's `sla_due_day = 5`, Gold tier starts above $100,000, `tx_type` is only `'SALE'` or `'RETURN'`.

### Q9 (SLA Status Tagging)
**Problem Statement:** Tag every POS submission `'On-Time'` (on/before the SLA due day), `'Grace Period'` (days 6–7), or `'SLA Breach'` (after day 7) — catching Metro Wholesale (`CUST-102`), which habitually submits on the 8th.
**Thought Process:**
- `EXTRACT(DAY FROM submitted_date)` gives day-of-month (5, 6, 7, 8...); compare it with `customer_master.sla_due_day` read via join, never a typed `5`.
- On-Time: `EXTRACT(...) <= sla_due_day` (≤ 5). Grace Period: `<= sla_due_day + 2` (6–7). Everything else: `ELSE 'SLA Breach'`.
- Grain: one row per submission in `partner_pos_submissions`; the join to `customer_master` only adds the SLA and partner name.

**Exact PostgreSQL Query:**
```sql
-- Q9: SLA status tagging (PostgreSQL 14+)
SELECT p.partner_id, c.partner_name, p.invoice_id, p.batch_id, p.submitted_date,
       EXTRACT(DAY FROM p.submitted_date)::INT AS submitted_day, c.sla_due_day,
       CASE
           WHEN EXTRACT(DAY FROM p.submitted_date) <= c.sla_due_day THEN 'On-Time'      -- <= 5
           WHEN EXTRACT(DAY FROM p.submitted_date) <= c.sla_due_day + 2 THEN 'Grace Period' -- 6-7
           ELSE 'SLA Breach'                                                            -- > 7
       END AS sla_status
FROM partner_pos_submissions AS p
INNER JOIN customer_master AS c ON c.partner_id = p.partner_id
ORDER BY p.submitted_date, p.partner_id, p.invoice_id;
```
**Realistic Sample Output Table:**

| partner_id | partner_name | invoice_id | batch_id | submitted_date | submitted_day | sla_due_day | sla_status |
|---|---|---|---|---|---|---|---|
| CUST-101 | Apex Distributors | INV-2026-8801 | BATCH-2026-04A | 2026-04-03 | 3 | 5 | On-Time |
| CUST-104 | Horizon Tech Solutions | INV-2026-8809 | BATCH-2026-04B | 2026-04-05 | 5 | 5 | On-Time |
| CUST-103 | Vertex Retail Group | INV-2026-8803 | BATCH-2026-04A | 2026-04-06 | 6 | 5 | Grace Period |
| CUST-102 | Metro Wholesale | INV-2026-8804 | BATCH-2026-04A | 2026-04-08 | 8 | 5 | SLA Breach |

**Interviewer Trap:** (1) Comparing a `DATE` to an integer (`submitted_date <= 5` — type error) or to text `'5th'`; the number comes from `EXTRACT(DAY FROM ...)`. (2) Hard-coding `5` instead of `c.sla_due_day` — breaks the day one partner's SLA changes. (3) Boundaries: day 5 is On-Time (`<=`), day 7 still Grace, day 8 (Metro) is Breach. Test 5/6/7/8 aloud.

### Q10 (Multi-Rule Discrepancy Categorization)
**Problem Statement:** Label each reconciled POS line exactly once: `'Unmapped_SKU'`, `'Missing_In_SAP'`, `'Price_Mismatch'`, `'Qty_Mismatch'`, or `'Clean_Match'`. Vertex's `SKU-NT-999` line is unmapped and must never be called a price mismatch.
**Thought Process:**
- Order is the whole answer. First `Unmapped_SKU`: `LEFT JOIN product_master` finds no row (`pm.sku_id IS NULL`) — the SKU cannot be trusted at all.
- Next `Missing_In_SAP`: SKU is real but no `sap_invoices` row matches (`sap_invoice_id = invoice_id` + partner + SKU), so POS reported a sale SAP never shipped.
- Next `Price_Mismatch` (`reported_unit_price <> unit_wholesale_price`), then `Qty_Mismatch` (`reported_qty <> shipped_qty`), then `ELSE 'Clean_Match'`.
- Test join misses with `IS NULL`, never `= NULL` (three-valued logic: `NULL <> 350` is `NULL`, never true).

**Exact PostgreSQL Query:**
```sql
-- Q10: Multi-rule discrepancy categorization (PostgreSQL 14+)
SELECT p.partner_id, c.partner_name, p.invoice_id, p.sku_id,
       p.reported_qty, s.shipped_qty, p.reported_unit_price, s.unit_wholesale_price,
       CASE
           WHEN pm.sku_id IS NULL THEN 'Unmapped_SKU'
           WHEN s.sap_invoice_id IS NULL THEN 'Missing_In_SAP'
           WHEN p.reported_unit_price <> s.unit_wholesale_price THEN 'Price_Mismatch'
           WHEN p.reported_qty <> s.shipped_qty THEN 'Qty_Mismatch'
           ELSE 'Clean_Match'
       END AS discrepancy_category
FROM partner_pos_submissions AS p
INNER JOIN customer_master AS c ON c.partner_id = p.partner_id
LEFT JOIN product_master AS pm ON pm.sku_id = p.sku_id
LEFT JOIN sap_invoices AS s
       ON s.sap_invoice_id = p.invoice_id AND s.partner_id = p.partner_id AND s.sku_id = p.sku_id
ORDER BY p.partner_id, p.invoice_id;
```
**Realistic Sample Output Table:**

| partner_id | partner_name | invoice_id | sku_id | reported_qty | shipped_qty | reported_unit_price | unit_wholesale_price | discrepancy_category |
|---|---|---|---|---|---|---|---|---|
| CUST-101 | Apex Distributors | INV-2026-8801 | SKU-NT-101 | 10 | 10 | 950.00 | 950.00 | Clean_Match |
| CUST-102 | Metro Wholesale | INV-2026-8804 | SKU-NT-409 | 4 | NULL | 110.00 | NULL | Missing_In_SAP |
| CUST-103 | Vertex Retail Group | INV-2026-8803 | SKU-NT-999 | 10 | NULL | 900.00 | NULL | Unmapped_SKU |
| CUST-103 | Vertex Retail Group | INV-2026-8819 | SKU-NT-202 | 20 | 20 | 280.00 | 350.00 | Price_Mismatch |
| CUST-104 | Horizon Tech Solutions | INV-2026-8821 | SKU-NT-305 | 18 | 20 | 90.00 | 90.00 | Qty_Mismatch |

**Interviewer Trap:** Branch order. Test Price/Qty before Unmapped and the `SKU-NT-999` line — all SAP columns `NULL` — falls through every comparison into `ELSE 'Clean_Match'`, silently approving garbage. Business echo: Vertex claiming $280 vs the approved $300 contract price on 100 units is $7,000 claimed vs $5,000 approved chargeback — $2,000 rejected (Data Bible §4.2).

### Q11 (Retroactive Tiered Rebate Calculation)
**Problem Statement:** Q1 2026 Net Eligible Sales per partner (SALE minus RETURN, excluding unmapped SKUs), then retroactive tiers: `<= $50,000` → 2%, `<= $100,000` → 4%, `> $100,000` → 6% on the entire net. Apex: $120,000 → $7,200.00. Metro: $55,000 → $2,200.00.
**Thought Process:**
- Sign once, in one place: `CASE WHEN tx_type='RETURN' THEN -1 ELSE 1 END * reported_qty * reported_unit_price`. State the convention: `reported_qty` is unsigned, `tx_type` carries the sign (some feeds pre-sign returns — never subtract twice).
- Exclude unmapped SKUs before aggregating with `EXISTS` against `product_master`, so `SKU-NT-999` can never inflate a rebate base.
- Aggregate first, tier second: the tier `CASE` runs on the summed net per partner (CTE), not on raw rows. Retroactive = winning % applies to every dollar.
- Production variant: join `incentive_tiers` (`program_id='CIP-2026-Q1'`, net `BETWEEN min_net_sales AND max_net_sales`) and read `rebate_pct` instead of typing tiers.

**Exact PostgreSQL Query:**
```sql
-- Q11: Retroactive tiered rebate per partner, Q1 2026 (PostgreSQL 14+)
WITH net_eligible AS (
    SELECT p.partner_id,
           SUM(CASE WHEN p.tx_type = 'RETURN' THEN -1 ELSE 1 END
               * p.reported_qty * p.reported_unit_price) AS net_eligible_sales
    FROM partner_pos_submissions AS p
    WHERE p.tx_date >= DATE '2026-01-01' AND p.tx_date < DATE '2026-04-01'
      AND EXISTS (SELECT 1 FROM product_master AS pm WHERE pm.sku_id = p.sku_id)
    GROUP BY p.partner_id
)
SELECT n.partner_id, c.partner_name, n.net_eligible_sales,
       CASE WHEN n.net_eligible_sales > 100000 THEN 'Gold'
            WHEN n.net_eligible_sales > 50000 THEN 'Silver' ELSE 'Bronze' END AS rebate_tier,
       CASE WHEN n.net_eligible_sales > 100000 THEN 0.06
            WHEN n.net_eligible_sales > 50000 THEN 0.04 ELSE 0.02 END AS rebate_pct,
       ROUND(n.net_eligible_sales * CASE WHEN n.net_eligible_sales > 100000 THEN 0.06
            WHEN n.net_eligible_sales > 50000 THEN 0.04 ELSE 0.02 END, 2) AS rebate_payout_retroactive
FROM net_eligible AS n
INNER JOIN customer_master AS c ON c.partner_id = n.partner_id
ORDER BY n.net_eligible_sales DESC;
```
**Realistic Sample Output Table:**

| partner_id | partner_name | net_eligible_sales | rebate_tier | rebate_pct | rebate_payout_retroactive |
|---|---|---|---|---|---|
| CUST-101 | Apex Distributors | 120000.00 | Gold | 0.06 | 7200.00 |
| CUST-102 | Metro Wholesale | 55000.00 | Silver | 0.04 | 2200.00 |
| CUST-104 | Horizon Tech Solutions | 41200.00 | Bronze | 0.02 | 824.00 |
| CUST-103 | Vertex Retail Group | 38900.00 | Bronze | 0.02 | 778.00 |

Production variant — tiers read from `incentive_tiers` instead of typed thresholds (same result, survives a Finance tier change without a code edit):
```sql
-- Q11 variant: tier join (reuse the net_eligible CTE defined above, in one statement)
SELECT n.partner_id, c.partner_name, n.net_eligible_sales, t.tier_name, t.rebate_pct,
       ROUND(n.net_eligible_sales * t.rebate_pct, 2) AS rebate_payout_retroactive
FROM net_eligible AS n
INNER JOIN customer_master AS c ON c.partner_id = n.partner_id
INNER JOIN incentive_tiers AS t
        ON t.program_id = 'CIP-2026-Q1'
       AND n.net_eligible_sales BETWEEN t.min_net_sales AND t.max_net_sales
ORDER BY n.net_eligible_sales DESC;
```
**Interviewer Trap:** Retroactive vs incremental — Apex's $120,000 pays $7,200 retroactive (6% on all dollars) but only $4,200 incremental ($50k×2% + $50k×4% + $20k×6%): a $3,000 rule-misapplication risk (Bible §4.1). Boundaries: exactly $100,000.00 is Silver (4%), matching `incentive_tiers` T2 max $100,000.00 / T3 min $100,000.01 — a misplaced `>=` double-pays the boundary dollar. Say which rule you are applying, out loud.

## 5. Intermediate & Analytical SQL (Subqueries, CTEs & Window Functions) — Queries Q12–Q16

### Subqueries vs. CTEs (`WITH`): why Commercial Ops uses CTE pipelines
A subquery nests logic inside-out; a CTE names each intermediate result so the query reads top-to-bottom like the business process: clean → deduplicate → filter eligible → pay. In Commercial Ops that readability is auditability — Finance and the rebate auditor must re-perform a payout months later, isolating whether a $1,300 clawback came from cleaning, dedup, or tiering. A CTE can be referenced by later CTEs in the same statement; a nested subquery must repeat its text. PostgreSQL 12+ inlines single-use CTEs by default (`AS MATERIALIZED` forces a fence), so modern CTEs cost no performance — optimize only on `EXPLAIN` evidence. Rule of thumb: subquery for a one-line need (`EXISTS`, scalar aggregate); CTE pipeline the moment a payout depends on two or more sequential transformations.

### Window functions at a glance
| Function | Answers | NovaTech use |
|---|---|---|
| `ROW_NUMBER()` | Arbitrary-but-ordered sequence 1,2,3 | Q13 latest-upload dedup (Q12 pipeline) |
| `RANK()` | Ties share rank, next rank skips (1,1,3) | Q14 leaderboard with gaps |
| `DENSE_RANK()` | Ties share rank, no skipping (1,1,2) | Q14 "top N distinct sales levels" |
| `SUM() OVER (...)` | Running or framed total, no row collapse | Q15 Gold-crossing date |
| `LAG()` | Previous row in partition order | Q16 prior-month sales |
| `LEAD()` | Next row in partition order | Q16 forward pipeline check |

### Q12 (Full Multi-Step CIP Pipeline CTE)
**Problem Statement:** One statement, four owned transformations: `clean_pos` → `deduped_pos` → `eligible_sales` → `final_rebate_payout`. One payout row per partner; Apex $7,200.00, Metro $2,200.00.
**Thought Process:**
- `clean_pos`: normalize keys (`UPPER(BTRIM(...))`) so `"sku-nt-202"` matches master data. No filtering yet — counts must reconcile to the raw batch.
- `deduped_pos`: `ROW_NUMBER()` per `(partner_id, invoice_id, sku_id)`, latest `submitted_at` kept (mechanics in Q13).
- `eligible_sales`: inner-join `product_master` (drop unmapped `SKU-NT-999`), restrict to Q1 2026, sign RETURNs negative.
- `final_rebate_payout`: `GROUP BY partner`, sum signed amounts, apply Q11's retroactive tier `CASE` (or join `incentive_tiers`).

**Exact PostgreSQL Query:**
```sql
-- Q12: Full multi-step CIP pipeline (PostgreSQL 14+)
WITH clean_pos AS (
    SELECT p.submission_id, p.batch_id, UPPER(BTRIM(p.partner_id)) AS partner_id,
           UPPER(BTRIM(p.sku_id)) AS sku_id, p.invoice_id, p.tx_date,
           p.submitted_date, p.submitted_at, p.reported_qty, p.reported_unit_price,
           UPPER(BTRIM(p.tx_type)) AS tx_type
    FROM partner_pos_submissions AS p
),
deduped_pos AS (
    SELECT submission_id, batch_id, partner_id, invoice_id, sku_id, tx_date,
           submitted_date, submitted_at, reported_qty, reported_unit_price, tx_type
    FROM (SELECT c.*, ROW_NUMBER() OVER (PARTITION BY c.partner_id, c.invoice_id, c.sku_id
                    ORDER BY c.submitted_at DESC, c.submission_id DESC) AS rn
          FROM clean_pos AS c) AS ranked
    WHERE rn = 1
),
eligible_sales AS (
    SELECT d.partner_id, d.invoice_id, d.sku_id, d.tx_date,
           CASE WHEN d.tx_type = 'RETURN' THEN -1 ELSE 1 END
               * d.reported_qty * d.reported_unit_price AS signed_amount
    FROM deduped_pos AS d
    INNER JOIN product_master AS pm ON pm.sku_id = d.sku_id
    WHERE d.tx_date >= DATE '2026-01-01' AND d.tx_date < DATE '2026-04-01'
),
net_by_partner AS (
    SELECT partner_id, SUM(signed_amount) AS net_eligible_sales
    FROM eligible_sales GROUP BY partner_id
),
final_rebate_payout AS (
    SELECT n.partner_id, cm.partner_name, n.net_eligible_sales,
           CASE WHEN n.net_eligible_sales > 100000 THEN 0.06
                WHEN n.net_eligible_sales > 50000 THEN 0.04 ELSE 0.02 END AS rebate_pct,
           ROUND(n.net_eligible_sales * CASE WHEN n.net_eligible_sales > 100000 THEN 0.06
                WHEN n.net_eligible_sales > 50000 THEN 0.04 ELSE 0.02 END, 2) AS rebate_payout_retroactive
    FROM net_by_partner AS n
    INNER JOIN customer_master AS cm ON cm.partner_id = n.partner_id
)
SELECT * FROM final_rebate_payout ORDER BY net_eligible_sales DESC;
```
**Realistic Sample Output Table:**

| partner_id | partner_name | net_eligible_sales | rebate_pct | rebate_payout_retroactive |
|---|---|---|---|---|
| CUST-101 | Apex Distributors | 120000.00 | 0.06 | 7200.00 |
| CUST-102 | Metro Wholesale | 55000.00 | 0.04 | 2200.00 |
| CUST-104 | Horizon Tech Solutions | 41200.00 | 0.02 | 824.00 |
| CUST-103 | Vertex Retail Group | 38900.00 | 0.02 | 778.00 |

Reconciliation to state aloud: raw rows → `clean_pos` (same count) → `deduped_pos` (−1, the `INV-2026-8809` double upload) → `eligible_sales` (−1, unmapped `SKU-NT-999`) → 4 payout rows.
**Interviewer Trap:** Filtering too early — if one step cleans, dedups, and tiers together, a missing row has four explanations and nobody can re-perform the payout. Each CTE owns exactly one transformation at a stated grain. ("CTEs are slow" is also wrong on PostgreSQL 12+: single-use CTEs inline unless marked `MATERIALIZED`.)

### Q13 (`ROW_NUMBER()` Deduplication)
**Problem Statement:** Horizon (`CUST-104`) uploaded `INV-2026-8809` twice — `BATCH-2026-04A` at 10:00 and `BATCH-2026-04B` at 16:30 (same partner/invoice/`SKU-NT-305`, 20 × $90.00). Keep exactly one copy: the latest submission.
**Thought Process:**
- Duplicates are defined by the business key `(partner_id, invoice_id, sku_id)`, not the row — `submission_id` differs, so plain `DISTINCT` cannot catch this.
- `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY submitted_at DESC)` numbers each partition newest-first; keep `rn = 1`.
- The `rn = 1` filter must sit in an outer query/CTE: window functions compute after `WHERE`, so `WHERE ROW_NUMBER() ... = 1` is illegal.
- Add a deterministic tiebreak (`submission_id DESC`) so equal timestamps resolve identically on every run.

**Exact PostgreSQL Query:**
```sql
-- Q13: Deduplicate POS uploads, keep latest submission (PostgreSQL 14+)
WITH ranked_pos AS (
    SELECT p.submission_id, p.batch_id, p.partner_id, p.invoice_id, p.sku_id,
           p.tx_date, p.submitted_at, p.reported_qty, p.reported_unit_price, p.tx_type,
           ROW_NUMBER() OVER (PARTITION BY p.partner_id, p.invoice_id, p.sku_id
                              ORDER BY p.submitted_at DESC, p.submission_id DESC) AS rn
    FROM partner_pos_submissions AS p
)
SELECT submission_id, batch_id, partner_id, invoice_id, sku_id, tx_date,
       submitted_at, reported_qty, reported_unit_price, tx_type
FROM ranked_pos WHERE rn = 1
ORDER BY partner_id, invoice_id;
```
**Realistic Sample Output Table:** Dedup inspection for the Horizon duplicate (before the `rn = 1` filter); the final query returns only the `rn = 1` row, so `INV-2026-8809` counts its $1,800.00 (20 × $90.00) once.

| submission_id | batch_id | partner_id | invoice_id | sku_id | submitted_at | qty | unit_price | rn | kept? |
|---|---|---|---|---|---|---|---|---|---|
| 10452 | BATCH-2026-04B | CUST-104 | INV-2026-8809 | SKU-NT-305 | 2026-04-05 16:30:00 | 20 | 90.00 | 1 | YES |
| 10387 | BATCH-2026-04A | CUST-104 | INV-2026-8809 | SKU-NT-305 | 2026-04-05 10:00:00 | 20 | 90.00 | 2 | no |

**Interviewer Trap:** (1) `WHERE ROW_NUMBER() OVER (...) = 1` cannot be written — window functions run after `WHERE`; wrap in a CTE/subquery. (2) Partitioning by `submission_id` (or including `submitted_at`) makes every row its own partition and dedups nothing. (3) `DISTINCT` fails: the uploads differ in `batch_id`/`submitted_at`/`submission_id` — dedup here is a ranking decision ("keep latest"), not a set operation. (4) No tiebreak in `ORDER BY` = arbitrary winner between runs.

### Q14 (`RANK()` vs. `DENSE_RANK()`)
**Problem Statement:** Rank distributors by net eligible sales within each `region`, and show with a tie how `ROW_NUMBER()` (1,2,3), `RANK()` (1,1,3), and `DENSE_RANK()` (1,1,2) differ.
**Thought Process:**
- Aggregate per partner first (Q11 logic), then rank the aggregated rows — window ranking runs after `GROUP BY`, which is exactly the grain needed.
- `PARTITION BY c.region` restarts numbering per region; ranks never compete across regions.
- NovaTech has one distributor per region (Apex/North, Metro/South, Vertex/West, Horizon/East), so live output is rank 1 everywhere; tie mechanics are shown on the labelled illustrative rows below.

**Exact PostgreSQL Query:**
```sql
-- Q14: Rank partners by net eligible sales within region (PostgreSQL 14+)
WITH net_by_partner AS (
    SELECT p.partner_id,
           SUM(CASE WHEN p.tx_type = 'RETURN' THEN -1 ELSE 1 END
               * p.reported_qty * p.reported_unit_price) AS net_eligible_sales
    FROM partner_pos_submissions AS p
    WHERE p.tx_date >= DATE '2026-01-01' AND p.tx_date < DATE '2026-04-01'
      AND EXISTS (SELECT 1 FROM product_master AS pm WHERE pm.sku_id = p.sku_id)
    GROUP BY p.partner_id
)
SELECT c.region, n.partner_id, c.partner_name, n.net_eligible_sales,
       ROW_NUMBER() OVER w AS row_number_rank,
       RANK() OVER w AS rank_with_skips,
       DENSE_RANK() OVER w AS dense_rank_no_skips
FROM net_by_partner AS n
INNER JOIN customer_master AS c ON c.partner_id = n.partner_id
WINDOW w AS (PARTITION BY c.region ORDER BY n.net_eligible_sales DESC)
ORDER BY c.region, n.net_eligible_sales DESC;
```
**Realistic Sample Output Table:** Live NovaTech rows (one distributor per region). The right-hand tie block is an illustrative same-region example at identical ordering, included to expose the three functions' semantics.

| region | partner_id | partner_name | net_eligible_sales | ROW_NUMBER | RANK | DENSE_RANK |
|---|---|---|---|---|---|---|
| North | CUST-101 | Apex Distributors | 120000.00 | 1 | 1 | 1 |
| South | CUST-102 | Metro Wholesale | 55000.00 | 1 | 1 | 1 |
| East | CUST-104 | Horizon Tech Solutions | 41200.00 | 1 | 1 | 1 |
| West | CUST-103 | Vertex Retail Group | 38900.00 | 1 | 1 | 1 |
| North* | Distributor A* | tie example* | 120000.00 | 1 | 1 | 1 |
| North* | Distributor B* | tie example* | 120000.00 | 2 | 1 | 1 |
| North* | Distributor C* | tie example* | 98000.00 | 3 | 3 | 2 |

Reproduce the tie semantics yourself (illustrative values, identical ordering):
```sql
WITH demo AS (SELECT * FROM (VALUES ('A',120000),('B',120000),('C',98000)) AS v(name, sales))
SELECT name, sales,
       ROW_NUMBER() OVER (ORDER BY sales DESC) AS rn,      -- 1, 2, 3
       RANK() OVER (ORDER BY sales DESC) AS rnk,            -- 1, 1, 3 (skips)
       DENSE_RANK() OVER (ORDER BY sales DESC) AS drnk      -- 1, 1, 2 (no skips)
FROM demo;
```
**Interviewer Trap:** "Top 2 per region" with ties. `ROW_NUMBER() <= 2` returns exactly 2 rows but picks an arbitrary tied winner. `RANK() <= 2` has no rank 2 after a 1,1 tie (next is 3), so `RANK() = 2` finds nobody. `DENSE_RANK() <= 2` returns tied seconds as rank 2. The question tests which business meaning you encode — "top 2 distributors" vs "top 2 distinct sales levels" — and whether you know `ROW_NUMBER()` needs a tiebreak to be deterministic.

### Q15 (`SUM() OVER (...)` Running Total)
**Problem Statement:** Cumulative Q1 net sales per partner ordered by `tx_date`, detecting the exact transaction date Apex crosses the $100,000 Gold Tier threshold.
**Thought Process:**
- Running total is a window aggregate with explicit frame `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` — physical rows, one cumulative value per transaction. No `GROUP BY`: aggregation first would collapse the dates you need.
- Sign RETURNs negative (Q11 convention) so returns visibly pull the total down.
- Crossing date = first row where `cumulative_net_sales > 100000`: compute it in a `gold_crossing` CTE (`MIN(tx_date)`) inside the same statement and join it back as a flag.

**Exact PostgreSQL Query:**
```sql
-- Q15: Running Q1 total per partner; find Apex Gold-crossing date (PostgreSQL 14+)
WITH signed_sales AS (
    SELECT p.partner_id, p.invoice_id, p.tx_date, p.sku_id,
           CASE WHEN p.tx_type = 'RETURN' THEN -1 ELSE 1 END
               * p.reported_qty * p.reported_unit_price AS signed_amount
    FROM partner_pos_submissions AS p
    WHERE p.tx_date >= DATE '2026-01-01' AND p.tx_date < DATE '2026-04-01'
      AND EXISTS (SELECT 1 FROM product_master AS pm WHERE pm.sku_id = p.sku_id)
),
running AS (
    SELECT s.partner_id, s.invoice_id, s.tx_date, s.signed_amount,
           SUM(s.signed_amount) OVER (PARTITION BY s.partner_id
               ORDER BY s.tx_date, s.invoice_id
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_net_sales
    FROM signed_sales AS s
),
gold_crossing AS (
    SELECT partner_id, MIN(tx_date) AS gold_crossing_date
    FROM running WHERE cumulative_net_sales > 100000 GROUP BY partner_id
)
SELECT r.partner_id, r.invoice_id, r.tx_date, r.signed_amount, r.cumulative_net_sales,
       g.gold_crossing_date
FROM running AS r
LEFT JOIN gold_crossing AS g ON g.partner_id = r.partner_id
ORDER BY r.partner_id, r.tx_date, r.invoice_id;
```
**Realistic Sample Output Table:** Apex (`CUST-101`) extract; cumulative series ends at the canonical $120,000.00 and monthly sums reconcile to Q16 (Jan $28,000 / Feb $36,000 / Mar $56,000).

| partner_id | invoice_id | tx_date | signed_amount | cumulative_net_sales | gold_crossing_date |
|---|---|---|---|---|---|
| CUST-101 | INV-2026-8701 | 2026-01-18 | 28000.00 | 28000.00 | 2026-03-24 |
| CUST-101 | INV-2026-8730 | 2026-02-09 | 36000.00 | 64000.00 | 2026-03-24 |
| CUST-101 | INV-2026-8755 | 2026-03-10 | 25000.00 | 89000.00 | 2026-03-24 |
| CUST-101 | INV-2026-8771 | 2026-03-24 | 15000.00 | 104000.00 | 2026-03-24 |
| CUST-101 | INV-2026-8790 | 2026-03-31 | 16000.00 | 120000.00 | 2026-03-24 |

Apex crossed $100,000 on **2026-03-24** (`INV-2026-8771`, cumulative $104,000.00) — a week before quarter-end, so the 6% retroactive tier was locked before Q1 closed.
**Interviewer Trap:** Frame specification. With `ORDER BY` and no frame, PostgreSQL defaults to `RANGE ... CURRENT ROW`, which groups peer rows (same `tx_date`) together — two invoices on 2026-03-24 would share one cumulative value and the exact crossing transaction disappears. `ROWS BETWEEN ...` plus deterministic `ORDER BY tx_date, invoice_id` gives one value per transaction. Also: window aggregates cannot live in `WHERE` (windows run after `WHERE`), and `GROUP BY partner_id` would collapse the series to one row.

### Q16 (`LAG()` and `LEAD()`)
**Problem Statement:** Month-over-Month (MoM) sales variance % per partner for Q1 2026, using `LAG(monthly_sales) OVER (PARTITION BY partner_id ORDER BY sales_month)` with `NULLIF` preventing division-by-zero.
**Thought Process:**
- Aggregate to monthly grain first (`partner_id, DATE_TRUNC('month', tx_date)`), then window over that result. `LAG` over raw transactions compares adjacent invoices, not months — the most common error here.
- First month per partner: `LAG` returns `NULL` = "no prior month", a fact to display, not a zero to invent.
- Variance: `(current − prior) * 100.0 / NULLIF(prior, 0)` — `NULLIF` turns a zero denominator into `NULL` instead of an error; `100.0` forces numeric division (integer `/` truncates to 0).
- `LEAD()` (next month) is shown for forward pipeline checks; MoM needs only `LAG`. Monthly nets reconcile to Q11: Apex 28,000+36,000+56,000=120,000; Metro 15,000+18,000+22,000=55,000.

**Exact PostgreSQL Query:**
```sql
-- Q16: Month-over-Month sales variance % per partner (PostgreSQL 14+)
WITH monthly_sales AS (
    SELECT p.partner_id, DATE_TRUNC('month', p.tx_date)::DATE AS sales_month,
           SUM(CASE WHEN p.tx_type = 'RETURN' THEN -1 ELSE 1 END
               * p.reported_qty * p.reported_unit_price) AS monthly_net_sales
    FROM partner_pos_submissions AS p
    WHERE p.tx_date >= DATE '2026-01-01' AND p.tx_date < DATE '2026-04-01'
      AND EXISTS (SELECT 1 FROM product_master AS pm WHERE pm.sku_id = p.sku_id)
    GROUP BY p.partner_id, DATE_TRUNC('month', p.tx_date)
),
with_prior AS (
    SELECT m.partner_id, c.partner_name, m.sales_month, m.monthly_net_sales,
           LAG(m.monthly_net_sales) OVER (PARTITION BY m.partner_id ORDER BY m.sales_month) AS prior_month_sales,
           LEAD(m.monthly_net_sales) OVER (PARTITION BY m.partner_id ORDER BY m.sales_month) AS next_month_sales
    FROM monthly_sales AS m
    INNER JOIN customer_master AS c ON c.partner_id = m.partner_id
)
SELECT partner_id, partner_name, sales_month, monthly_net_sales, prior_month_sales, next_month_sales,
       CASE WHEN prior_month_sales IS NULL THEN NULL
            ELSE ROUND((monthly_net_sales - prior_month_sales) * 100.0 / NULLIF(prior_month_sales, 0), 2)
       END AS mom_variance_pct
FROM with_prior
ORDER BY partner_id, sales_month;
```
**Realistic Sample Output Table:**

| partner_id | partner_name | sales_month | monthly_net_sales | prior_month_sales | next_month_sales | mom_variance_pct |
|---|---|---|---|---|---|---|
| CUST-101 | Apex Distributors | 2026-01-01 | 28000.00 | NULL | 36000.00 | NULL (no prior month) |
| CUST-101 | Apex Distributors | 2026-02-01 | 36000.00 | 28000.00 | 56000.00 | +28.57 |
| CUST-101 | Apex Distributors | 2026-03-01 | 56000.00 | 36000.00 | NULL | +55.56 |
| CUST-102 | Metro Wholesale | 2026-01-01 | 15000.00 | NULL | 18000.00 | NULL (no prior month) |
| CUST-102 | Metro Wholesale | 2026-02-01 | 18000.00 | 15000.00 | 22000.00 | +20.00 |
| CUST-102 | Metro Wholesale | 2026-03-01 | 22000.00 | 18000.00 | NULL | +22.22 |

Worked check (Apex, March): (56,000 − 36,000) × 100.0 / 36,000 = +55.56%.
**Interviewer Trap:** (1) Integer division truncates — multiply by `100.0` or cast first. (2) Prior month netting to exactly 0 (all returns) aborts the query without `NULLIF(prior, 0)`. (3) Forgetting `PARTITION BY partner_id` compares Apex's January with another partner's December. (4) First-month `NULL` means "no prior month" — do not `COALESCE` it into 0%.

## 6. 6 Classic PostgreSQL Interview Edge Cases
**6.1 `NULL` arithmetic (`100 + NULL = NULL`) → `COALESCE`.** Any arithmetic with `NULL` returns `NULL`; aggregates (`SUM`/`AVG`) skip `NULL`s, and `SUM` over zero non-null rows returns `NULL`. Fix at the exact point missing means zero: `SUM(COALESCE(signed_amount, 0))`. NovaTech consequence: a `LEFT JOIN` to `sap_invoices` (Q10) yields `NULL` price on Missing_In_SAP lines; `price*qty` becomes `NULL` and silently vanishes from `SUM` unless `COALESCE` makes the choice explicit and auditable.
```sql
SELECT 100 + NULL AS null_arith;           -- returns NULL
SELECT COALESCE(100 + NULL, 0) AS guarded; -- returns 0
SELECT SUM(COALESCE(amount, 0)) AS total   -- NULL amount adds $0; SUM is not poisoned
FROM (VALUES (100.00), (NULL), (50.00)) AS v(amount);  -- total = 150.00
```
**6.2 `COUNT(*)` vs `COUNT(col)` vs `COUNT(DISTINCT col)`.** `COUNT(*)` counts rows including all-`NULL` ones; `COUNT(col)` counts non-`NULL` values; `COUNT(DISTINCT col)` counts distinct non-`NULL` values. After a `LEFT JOIN`, `COUNT(*) − COUNT(s.sap_invoice_id)` IS the Missing_In_SAP count, and `COUNT(DISTINCT p.invoice_id)` counts the `INV-2026-8809` double upload once — interviewers probe exactly these gaps.
```sql
SELECT COUNT(*) AS all_rows, COUNT(s.invoice_id) AS matched_rows
FROM (VALUES ('INV-1'), ('INV-2')) AS p(invoice_id)
LEFT JOIN (VALUES ('INV-1')) AS s(invoice_id) ON s.invoice_id = p.invoice_id;
-- all_rows = 2, matched_rows = 1; the gap (1) is the Missing_In_SAP count
```
**6.3 `UNION` vs `UNION ALL`.** `UNION ALL` concatenates (duplicates kept, no sort/hash — fast). `UNION` additionally deduplicates (sort/hash pass — slower) and silently collapses legitimate duplicate ledger rows. Ledger work (SALE + RETURN feeds) defaults to `UNION ALL`, then dedups explicitly via the Q13 pattern; `UNION` only when duplicates are by definition the same fact.
```sql
-- UNION ALL keeps all 3 rows (including duplicate 100.00)
SELECT amount FROM (VALUES (100.00), (100.00)) AS a(amount)
UNION ALL
SELECT amount FROM (VALUES (50.00)) AS b(amount);

-- UNION deduplicates and collapses duplicate 100.00 -> 2 rows
SELECT amount FROM (VALUES (100.00), (100.00)) AS a(amount)
UNION
SELECT amount FROM (VALUES (50.00)) AS b(amount);
```
**6.4 `WHERE` filter killing a `LEFT JOIN`.** A `WHERE` predicate on a right-table column (`WHERE s.shipped_qty > 0`) is false/`NULL` for unmatched rows, deleting the rows `LEFT JOIN` promised to preserve — the query silently becomes an `INNER JOIN`. Fix: move the condition into the `ON` clause (`LEFT JOIN sap_invoices s ON ... AND s.unit_wholesale_price > 0`). Q10's `Missing_In_SAP` category exists only while the join survives.
```sql
-- WRONG (excerpt): WHERE on the right table deletes unmatched rows -> acts as INNER JOIN
SELECT p.invoice_id, s.shipped_qty FROM partner_pos_submissions AS p
LEFT JOIN sap_invoices AS s ON s.sap_invoice_id = p.invoice_id
WHERE s.shipped_qty > 0;
-- CORRECT: same condition in ON preserves unmatched rows, shipped_qty = NULL
SELECT p.invoice_id, s.shipped_qty FROM partner_pos_submissions AS p
LEFT JOIN sap_invoices AS s ON s.sap_invoice_id = p.invoice_id AND s.shipped_qty > 0;
```
**6.5 Division by zero → `NULLIF`.** PostgreSQL raises `ERROR: division by zero`; it never returns `NULL`/infinity. Guard denominators: `return_amount * 100.0 / NULLIF(net_sales, 0)` returns `NULL` (displayed "—") for a zero-net month instead of aborting the whole report. There is no `ZEROIF` function — interviewers check whether you invent one.
```sql
SELECT 100.0 / NULLIF(0, 0) AS safe_division;  -- NULL, query survives
-- SELECT 100.0 / 0;  -- ERROR: division by zero (aborts the whole report query)
```
**6.6 `GROUP BY` missing non-aggregated columns.** PostgreSQL rejects selected columns neither in `GROUP BY` nor aggregated (`ERROR: column must appear in the GROUP BY clause`), except PK-functional dependencies (grouping by `partner_id` legally exposes `partner_name`). Preferred NovaTech pattern (Q11/Q12/Q14): aggregate by `partner_id` in a CTE, then join `customer_master` for names/region — legal, and the readable pipeline shape from §5.
```sql
-- ERROR: partner_name must appear in GROUP BY or be aggregated
SELECT partner_id, partner_name, SUM(reported_qty * reported_unit_price)
FROM partner_pos_submissions GROUP BY partner_id;
-- FIX (Q11 pattern): aggregate by partner_id in a CTE, join names afterwards
```

## Module 3 Summary
- `CASE WHEN` encodes rules in evaluation order: SLA status vs `cm.sla_due_day` (Q9), discrepancies ordered Unmapped → Missing → Price → Qty → Clean (Q10), retroactive tiers applied to the aggregated net (Q11 — Apex $120,000 → $7,200.00 at 6%, Metro $55,000 → $2,200.00 at 4%).
- CTE pipelines (Q12: `clean_pos → deduped_pos → eligible_sales → final_rebate_payout`) are the auditable standard: one transformation, one stated grain, counts reconcilable at each hand-off.
- Window functions answer what `GROUP BY` cannot: latest-row dedup (Q13, `INV-2026-8809` kept once), tie-aware ranking (Q14), running totals with an explicit `ROWS` frame finding Apex's 2026-03-24 Gold crossing (Q15), and `LAG`/`LEAD` MoM variance with `NULLIF` guards (Q16).
- The six traps in §6 — `NULL` arithmetic, the three `COUNT`s, `UNION` vs `UNION ALL`, `WHERE` killing a `LEFT JOIN`, division by zero, `GROUP BY` discipline — are where correct-looking queries quietly pay the wrong rebate. Name the trap before the interviewer does.

Pre-payout reconciliation checklist (run before trusting any rebate number):
- Row counts at every CTE hand-off: raw = clean ≥ deduped ≥ eligible (Q12).
- Unmapped SKUs excluded by join/`EXISTS`, never by eyeballing output (Q10–Q12).
- Returns signed exactly once; state the feed convention in the query header (Q11).
- Tier rule named (retroactive vs incremental) and boundary dollars tested at $50,000/$100,000 (Q11).
- Dedup winner deterministic: `submitted_at DESC` plus tiebreak (Q13).
- Zero/NULL denominators guarded with `NULLIF`; first-period `LAG` NULLs displayed, not zeroed (Q16).

---

**Navigation:** [← Module 2: Excel Mastery](./02_Excel_Mastery.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | [Next: Module 4 — Power BI & KPIs →](./04_PowerBI_and_KPIs.md)
