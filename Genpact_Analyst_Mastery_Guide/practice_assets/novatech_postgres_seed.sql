-- ============================================================================
-- NovaTech Electronics Inc. -- PostgreSQL Seed + Progressive Queries Q1-Q16
-- Target: PostgreSQL 14+
-- Run:    psql -d <your_database> -f novatech_postgres_seed.sql
--         (or paste/run sections interactively; DROP ... CASCADE makes the
--          DDL + seed portion safely re-runnable)
-- Source of truth: 00_INDEX_AND_STUDY_PLAN.md & 03_SQL_Mastery.md
--   Covers: Q1-Q8 (April 2026 reconciliation) + Q9-Q16 (Q1 2026 canonical totals)
--
-- SEED RECONCILIATION NOTE (read before comparing outputs to module samples):
--   * April 2026 rows are reproduced verbatim from Module 3 Section 1, so Q1-Q6
--     (April-filtered, or valid-SKU only) reproduce the Module 3 sample outputs
--     exactly, and Q5/Q6 anti-joins are unaffected by the added Q1 rows.
--   * Q11/Q12/Q14/Q15/Q16 in Module 3 are filtered to Q1 2026
--     (tx_date >= 2026-01-01 AND < 2026-04-01). To make those queries return
--     the canonical NovaTech totals (Apex $120,000 / Metro $55,000 /
--     Horizon $41,200 / Vertex $38,900), matched Jan-Mar 2026 POS+SAP rows
--     are seeded below. Their monthly splits reconcile to Q15/Q16
--     (Apex Jan $28,000 / Feb $36,000 / Mar $56,000, Gold crossing
--     2026-03-24; Metro Jan $15,000 / Feb $18,000 / Mar $22,000).
--   * Consequence: Q7/Q8 have no date filter, so in this unified file they
--     list the Jan-Mar MATCHED keys in addition to the 10 April keys from
--     Module 3 Section 1. Q9/Q10/Q13 likewise cover the full unified set.
--   * INV-2026-8819 (Vertex price mismatch, $280 vs $350) and
--     INV-2026-8821 (Horizon qty mismatch, 18 vs 20) from the Q10
--     sample are seeded in March and included in the Q1 totals above, so
--     Q10 exercises all five discrepancy categories.
-- Conventions: signed amount = CASE WHEN tx_type='RETURN' THEN -qty ELSE qty
--   END (reported_qty / shipped_qty are unsigned; tx_type carries the sign).
--   Money is NUMERIC(10,2) -- never FLOAT.
-- ============================================================================

-- === SCHEMA: DROP (safe re-run) ============================================
DROP TABLE IF EXISTS partner_pos_submissions CASCADE;
DROP TABLE IF EXISTS sap_invoices CASCADE;
DROP TABLE IF EXISTS incentive_tiers CASCADE;
DROP TABLE IF EXISTS product_master CASCADE;
DROP TABLE IF EXISTS customer_master CASCADE;

-- === SCHEMA: DDL (exact tables from NOVATECH_DATA_BIBLE.md) ===================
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
    tx_type VARCHAR(15) NOT NULL -- 'SALE' or 'RETURN'
);

CREATE TABLE partner_pos_submissions (
    submission_id SERIAL PRIMARY KEY,
    batch_id VARCHAR(25) NOT NULL,
    partner_id VARCHAR(20) NOT NULL,
    raw_partner_name VARCHAR(100),
    invoice_id VARCHAR(25) NOT NULL,
    sku_id VARCHAR(20) NOT NULL, -- no FK by design: partners can submit garbage SKUs (see Q5)
    end_buyer_id VARCHAR(20),
    tx_date DATE NOT NULL,
    submitted_date DATE NOT NULL,
    submitted_at TIMESTAMP NOT NULL,
    reported_qty INT NOT NULL,
    reported_unit_price NUMERIC(10,2) NOT NULL,
    tx_type VARCHAR(15) NOT NULL -- 'SALE' or 'RETURN'
);

CREATE TABLE incentive_tiers (
    tier_id VARCHAR(10) PRIMARY KEY,
    program_id VARCHAR(20) NOT NULL,
    tier_name VARCHAR(30) NOT NULL,
    min_net_sales NUMERIC(12,2) NOT NULL,
    max_net_sales NUMERIC(12,2) NOT NULL,
    rebate_pct NUMERIC(5,4) NOT NULL
);

-- === SEED: customer_master ===================================================
INSERT INTO customer_master VALUES
    ('CUST-101', 'Apex Distributors', 'Tier-1 National', 'North', 5, 'CON-NIT-2026'),
    ('CUST-102', 'Metro Wholesale', 'Tier-2 Regional', 'South', 5, NULL),
    ('CUST-103', 'Vertex Retail Group', 'Tier-1 E-Commerce', 'West', 5, 'CON-AM-2026'),
    ('CUST-104', 'Horizon Tech Solutions', 'Tier-2 B2B', 'East', 5, 'CON-EDU-2026');

-- === SEED: product_master ====================================================
INSERT INTO product_master VALUES
    ('SKU-NT-101', 'NovaBook Pro 14 Laptop', 'Compute', 1200.00, 950.00, 850.00, 700.00, 'Y'),
    ('SKU-NT-202', 'UltraView 27" 4K Monitor', 'Display', 450.00, 350.00, 300.00, 220.00, 'Y'),
    ('SKU-NT-305', 'ErgoDock USB-C Hub', 'Accessories', 120.00, 90.00, 75.00, 50.00, 'Y'),
    ('SKU-NT-409', 'MechKey Pro Keyboard', 'Peripherals', 150.00, 110.00, 95.00, 60.00, 'Y'),
    ('SKU-NT-512', 'SecureCam 4K Webcam', 'Peripherals', 100.00, 75.00, 65.00, 40.00, 'Y');

-- === SEED: incentive_tiers (Program CIP-2026-Q1) ============================
INSERT INTO incentive_tiers VALUES
    ('T1', 'CIP-2026-Q1', 'Bronze', 0.00, 50000.00, 0.0200),
    ('T2', 'CIP-2026-Q1', 'Silver', 50000.01, 100000.00, 0.0400),
    ('T3', 'CIP-2026-Q1', 'Gold', 100000.01, 999999999.00, 0.0600);

-- === SEED: sap_invoices -- Jan-Mar 2026 (matched; drives Q11-Q16) ===========
-- Amounts: Apex Jan 28000 / Feb 36000 / Mar 56000 = 120000
--          Metro Jan 15000 / Feb 18000 / Mar 22000 = 55000
--          Horizon POS Jan 12000 / Feb 14200 / Mar 15000 = 41200
--            (SAP Mar = 15180: INV-2026-8821 shipped 20 vs POS 18)
--          Vertex POS Jan 11000 / Feb 12900 / Mar 15000 = 38900
--            (SAP Mar = 16400: INV-2026-8819 billed $350 vs POS $280)
INSERT INTO sap_invoices VALUES
    ('INV-2026-8701', 'CUST-101', 'SKU-NT-202', '2026-01-18', 80, 350.00, 'SALE'),
    ('INV-2026-8702', 'CUST-102', 'SKU-NT-202', '2026-01-20', 30, 350.00, 'SALE'),
    ('INV-2026-8703', 'CUST-102', 'SKU-NT-305', '2026-01-22', 50, 90.00, 'SALE'),
    ('INV-2026-8704', 'CUST-104', 'SKU-NT-512', '2026-01-25', 160, 75.00, 'SALE'),
    ('INV-2026-8705', 'CUST-103', 'SKU-NT-409', '2026-01-28', 100, 110.00, 'SALE'),
    ('INV-2026-8730', 'CUST-101', 'SKU-NT-305', '2026-02-09', 400, 90.00, 'SALE'),
    ('INV-2026-8732', 'CUST-102', 'SKU-NT-305', '2026-02-16', 200, 90.00, 'SALE'),
    ('INV-2026-8733', 'CUST-104', 'SKU-NT-202', '2026-02-11', 20, 350.00, 'SALE'),
    ('INV-2026-8734', 'CUST-104', 'SKU-NT-305', '2026-02-18', 80, 90.00, 'SALE'),
    ('INV-2026-8735', 'CUST-103', 'SKU-NT-512', '2026-02-23', 172, 75.00, 'SALE'),
    ('INV-2026-8755', 'CUST-101', 'SKU-NT-101', '2026-03-10', 20, 950.00, 'SALE'),
    ('INV-2026-8756', 'CUST-101', 'SKU-NT-512', '2026-03-10', 80, 75.00, 'SALE'),
    ('INV-2026-8760', 'CUST-102', 'SKU-NT-409', '2026-03-18', 200, 110.00, 'SALE'),
    ('INV-2026-8761', 'CUST-103', 'SKU-NT-101', '2026-03-12', 8, 950.00, 'SALE'),
    ('INV-2026-8762', 'CUST-103', 'SKU-NT-512', '2026-03-12', 24, 75.00, 'SALE'),
    ('INV-2026-8771', 'CUST-101', 'SKU-NT-512', '2026-03-24', 200, 75.00, 'SALE'),
    ('INV-2026-8774', 'CUST-104', 'SKU-NT-101', '2026-03-19', 12, 950.00, 'SALE'),
    ('INV-2026-8775', 'CUST-104', 'SKU-NT-305', '2026-03-21', 22, 90.00, 'SALE'),
    ('INV-2026-8790', 'CUST-101', 'SKU-NT-101', '2026-03-31', 8, 950.00, 'SALE'),
    ('INV-2026-8791', 'CUST-101', 'SKU-NT-202', '2026-03-31', 24, 350.00, 'SALE'),
    ('INV-2026-8819', 'CUST-103', 'SKU-NT-202', '2026-03-27', 20, 350.00, 'SALE'),
    ('INV-2026-8821', 'CUST-104', 'SKU-NT-305', '2026-03-26', 20, 90.00, 'SALE');

-- === SEED: sap_invoices -- April 2026 (verbatim from 03a Section 1.3) ======
INSERT INTO sap_invoices VALUES
    ('INV-2026-8801', 'CUST-101', 'SKU-NT-101', '2026-04-03', 10, 950.00, 'SALE'),
    ('INV-2026-8802', 'CUST-102', 'SKU-NT-202', '2026-04-14', 5, 350.00, 'SALE'),
    ('INV-2026-8804', 'CUST-102', 'SKU-NT-409', '2026-04-08', 4, 110.00, 'RETURN'),
    ('INV-2026-8805', 'CUST-101', 'SKU-NT-101', '2026-04-10', 100, 965.00, 'SALE'),
    ('INV-2026-8807', 'CUST-103', 'SKU-NT-512', '2026-04-07', 5, 75.00, 'SALE'),
    ('INV-2026-8809', 'CUST-104', 'SKU-NT-305', '2026-04-05', 20, 90.00, 'SALE'),
    ('INV-2026-8810', 'CUST-103', 'SKU-NT-202', '2026-04-06', 10, 350.00, 'SALE'),
    ('INV-2026-8811', 'CUST-101', 'SKU-NT-512', '2026-04-04', 50, 75.00, 'SALE');
-- April story beats (03a): 8805 = 3-way-match invoice (100 @ $965 = $96,500
-- vs POS 95 @ $950); 8810 = SAP-only (no POS); 8804 = RETURN (positive qty,
-- tx_type='RETURN'). INV-2026-8803 / SKU-NT-999 can never exist here (FK).

-- === SEED: partner_pos_submissions -- Jan-Mar 2026 ==========================
-- submission_id is SERIAL (assigned in insert order). All Jan-Mar lines use
-- mapped SKUs and, except 8819/8821 below, match SAP qty and price exactly.
INSERT INTO partner_pos_submissions
    (batch_id, partner_id, raw_partner_name, invoice_id, sku_id, end_buyer_id,
     tx_date, submitted_date, submitted_at, reported_qty, reported_unit_price, tx_type) VALUES
    ('BATCH-2026-01A', 'CUST-101', 'Apex Distributors', 'INV-2026-8701', 'SKU-NT-202', 'END-901', '2026-01-18', '2026-01-19', '2026-01-19 09:00:00', 80, 350.00, 'SALE'),
    ('BATCH-2026-01A', 'CUST-102', 'Metro Wholesale', 'INV-2026-8702', 'SKU-NT-202', 'END-902', '2026-01-20', '2026-01-21', '2026-01-21 09:30:00', 30, 350.00, 'SALE'),
    ('BATCH-2026-01A', 'CUST-102', 'Metro Wholesale', 'INV-2026-8703', 'SKU-NT-305', 'END-902', '2026-01-22', '2026-01-23', '2026-01-23 10:00:00', 50, 90.00, 'SALE'),
    ('BATCH-2026-01A', 'CUST-104', 'Horizon Tech Solutions', 'INV-2026-8704', 'SKU-NT-512', 'END-903', '2026-01-25', '2026-01-26', '2026-01-26 11:00:00', 160, 75.00, 'SALE'),
    ('BATCH-2026-01A', 'CUST-103', 'Vertex Retail Group', 'INV-2026-8705', 'SKU-NT-409', 'END-902', '2026-01-28', '2026-01-29', '2026-01-29 09:15:00', 100, 110.00, 'SALE'),
    ('BATCH-2026-02A', 'CUST-101', 'Apex Distributors', 'INV-2026-8730', 'SKU-NT-305', 'END-901', '2026-02-09', '2026-02-10', '2026-02-10 09:00:00', 400, 90.00, 'SALE'),
    ('BATCH-2026-02A', 'CUST-104', 'Horizon Tech Solutions', 'INV-2026-8733', 'SKU-NT-202', 'END-903', '2026-02-11', '2026-02-12', '2026-02-12 10:30:00', 20, 350.00, 'SALE'),
    ('BATCH-2026-02A', 'CUST-102', 'Metro Wholesale', 'INV-2026-8732', 'SKU-NT-305', 'END-902', '2026-02-16', '2026-02-17', '2026-02-17 09:45:00', 200, 90.00, 'SALE'),
    ('BATCH-2026-02A', 'CUST-104', 'Horizon Tech Solutions', 'INV-2026-8734', 'SKU-NT-305', 'END-903', '2026-02-18', '2026-02-19', '2026-02-19 13:00:00', 80, 90.00, 'SALE'),
    ('BATCH-2026-02A', 'CUST-103', 'Vertex Retail Group', 'INV-2026-8735', 'SKU-NT-512', 'END-903', '2026-02-23', '2026-02-24', '2026-02-24 10:00:00', 172, 75.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-101', 'Apex Distributors', 'INV-2026-8755', 'SKU-NT-101', 'END-901', '2026-03-10', '2026-03-11', '2026-03-11 09:00:00', 20, 950.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-101', 'Apex Distributors', 'INV-2026-8756', 'SKU-NT-512', 'END-901', '2026-03-10', '2026-03-11', '2026-03-11 09:05:00', 80, 75.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-103', 'Vertex Retail Group', 'INV-2026-8761', 'SKU-NT-101', 'END-902', '2026-03-12', '2026-03-13', '2026-03-13 10:00:00', 8, 950.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-103', 'Vertex Retail Group', 'INV-2026-8762', 'SKU-NT-512', 'END-903', '2026-03-12', '2026-03-13', '2026-03-13 10:05:00', 24, 75.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-102', 'Metro Wholesale', 'INV-2026-8760', 'SKU-NT-409', 'END-902', '2026-03-18', '2026-03-19', '2026-03-19 09:30:00', 200, 110.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-104', 'Horizon Tech Solutions', 'INV-2026-8774', 'SKU-NT-101', 'END-903', '2026-03-19', '2026-03-20', '2026-03-20 09:00:00', 12, 950.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-104', 'Horizon Tech Solutions', 'INV-2026-8775', 'SKU-NT-305', 'END-903', '2026-03-21', '2026-03-22', '2026-03-22 11:30:00', 22, 90.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-101', 'Apex Distributors', 'INV-2026-8771', 'SKU-NT-512', 'END-901', '2026-03-24', '2026-03-25', '2026-03-25 09:00:00', 200, 75.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-104', 'Horizon Tech Solutions', 'INV-2026-8821', 'SKU-NT-305', 'END-903', '2026-03-26', '2026-03-27', '2026-03-27 10:00:00', 18, 90.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-103', 'Vertex Retail Group', 'INV-2026-8819', 'SKU-NT-202', 'END-902', '2026-03-27', '2026-03-28', '2026-03-28 10:00:00', 20, 280.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-101', 'Apex Distributors', 'INV-2026-8790', 'SKU-NT-101', 'END-901', '2026-03-31', '2026-03-31', '2026-03-31 15:00:00', 8, 950.00, 'SALE'),
    ('BATCH-2026-03A', 'CUST-101', 'Apex Distributors', 'INV-2026-8791', 'SKU-NT-202', 'END-901', '2026-03-31', '2026-03-31', '2026-03-31 15:05:00', 24, 350.00, 'SALE');

-- Horizon March POS = 8774 (11400) + 8775 (1980) + 8821 POS (1620) = 15000,
-- so Horizon Q1 POS = Jan 12000 + Feb 14200 + Mar 15000 = 41200 (canonical).
-- SAP side for 8821 is 20 units (1800), hence SAP Mar = 15180.

-- === SEED: partner_pos_submissions -- April 2026 (verbatim 03a Section 1.4) =
-- submission_id is SERIAL. submitted_at matters for the 8809 duplicate.
INSERT INTO partner_pos_submissions
    (batch_id, partner_id, raw_partner_name, invoice_id, sku_id, end_buyer_id,
     tx_date, submitted_date, submitted_at, reported_qty, reported_unit_price, tx_type) VALUES
    ('BATCH-2026-04A', 'CUST-101', 'Apex Distributors', 'INV-2026-8801', 'SKU-NT-101', 'END-901', '2026-04-03', '2026-04-04', '2026-04-04 09:15:00', 10, 950.00, 'SALE'),
    ('BATCH-2026-04A', 'CUST-102', '  metro   wholesale ', 'INV-2026-8802', 'SKU-NT-202', 'END-902', '2026-04-14', '2026-04-08', '2026-04-08 11:00:00', 5, 350.00, 'SALE'),
    ('BATCH-2026-04A', 'CUST-103', 'Vertex Retail Group', 'INV-2026-8803', 'SKU-NT-999', 'END-902', '2026-04-04', '2026-04-04', '2026-04-04 14:20:00', 10, 900.00, 'SALE'),
    ('BATCH-2026-04A', 'CUST-102', 'Metro Wholesale', 'INV-2026-8804', 'SKU-NT-409', 'END-902', '2026-04-08', '2026-04-09', '2026-04-09 08:40:00', 4, 110.00, 'RETURN'),
    ('BATCH-2026-04A', 'CUST-101', 'Apex Distributors', 'INV-2026-8805', 'SKU-NT-101', 'END-901', '2026-04-10', '2026-04-10', '2026-04-10 17:05:00', 95, 950.00, 'SALE'),
    ('BATCH-2026-04A', 'CUST-103', 'Vertex Retail Group', 'INV-2026-8807', 'SKU-NT-512', 'END-903', '2026-04-07', '2026-04-07', '2026-04-07 10:30:00', 5, 75.01, 'SALE'),
    ('BATCH-2026-04A', 'CUST-104', 'Horizon Tech Solutions', 'INV-2026-8809', 'SKU-NT-305', 'END-903', '2026-04-05', '2026-04-05', '2026-04-05 10:00:00', 20, 90.00, 'SALE'),
    ('BATCH-2026-04B', 'CUST-104', 'Horizon Tech Solutions', 'INV-2026-8809', 'SKU-NT-305', 'END-903', '2026-04-05', '2026-04-05', '2026-04-05 16:30:00', 20, 90.00, 'SALE'),
    ('BATCH-2026-04A', 'CUST-101', 'Apex Distributors', 'INV-2026-8811', 'SKU-NT-512', 'END-901', '2026-04-04', '2026-04-04', '2026-04-04 12:00:00', 50, 75.00, 'SALE'),
    ('BATCH-2026-04A', 'CUST-104', 'Horizon Tech Solutions', 'INV-2026-8806', 'SKU-NT-409', 'END-903', '2026-04-12', '2026-04-12', '2026-04-12 09:45:00', 3, 110.00, 'SALE');
-- April trap inventory (03a): (a) 8803/SKU-NT-999 unmapped (Q5);
-- (b) 8804 RETURN + late submission (Q2 signed math); (c) 8805 qty and price
-- mismatch vs SAP (Q7/Q8, $6,250); (d) 8807 $0.01/unit rounding = $0.05
-- total (Q8 must PASS it); (e) 8809 submitted twice -- BATCH-2026-04A 10:00
-- and BATCH-2026-04B 16:30, identical business key (fan-out/dedup lesson);
-- (f) 8806 POS with no SAP invoice (Q6 ghost); (g) 8810 in SAP, no POS
-- (Q7 SAP_ONLY). Seed counts:
-- customer_master 4, product_master 5, incentive_tiers 3,
-- sap_invoices 30 (22 Jan-Mar + 8 April), partner_pos_submissions 32
-- (22 Jan-Mar + 10 April).

-- ============================================================================
-- PROGRESSIVE QUERIES Q1-Q16
-- Run the whole file, or copy any single query block into psql interactively.
-- ============================================================================

-- === QUERY Q1: Core filtering & sorting - Top 3 largest SALE submissions, April 2026 ===
SELECT invoice_id, partner_id, sku_id, tx_date,
       reported_qty, reported_unit_price,
       reported_qty * reported_unit_price AS line_amount
FROM partner_pos_submissions
WHERE tx_type = 'SALE'
  AND tx_date >= DATE '2026-04-01' AND tx_date < DATE '2026-05-01'
ORDER BY line_amount DESC
LIMIT 3;

-- === QUERY Q2: GROUP BY net eligible sales per partner, April 2026 ===
SELECT partner_id,
       SUM(CASE WHEN tx_type = 'RETURN'
                THEN -reported_qty * reported_unit_price
                ELSE  reported_qty * reported_unit_price END) AS net_eligible_sales,
       COUNT(*) AS line_count
FROM partner_pos_submissions
WHERE tx_date >= DATE '2026-04-01' AND tx_date < DATE '2026-05-01'
GROUP BY partner_id
ORDER BY net_eligible_sales DESC;

-- === QUERY Q3: WHERE vs HAVING - row filter vs group filter, April 2026 ===
-- (a) WHERE: row-level, pre-aggregation. Gross SALE sales only.
SELECT partner_id,
       SUM(reported_qty * reported_unit_price) AS gross_sale_sales
FROM partner_pos_submissions
WHERE tx_date >= DATE '2026-04-01' AND tx_date < DATE '2026-05-01'
  AND tx_type = 'SALE'
GROUP BY partner_id
ORDER BY gross_sale_sales DESC;

-- (b) HAVING: group-level, post-aggregation. Net sales (returns included) > $50,000.
SELECT partner_id,
       SUM(CASE WHEN tx_type = 'RETURN'
                THEN -reported_qty * reported_unit_price
                ELSE  reported_qty * reported_unit_price END) AS net_eligible_sales
FROM partner_pos_submissions
WHERE tx_date >= DATE '2026-04-01' AND tx_date < DATE '2026-05-01'
GROUP BY partner_id
HAVING SUM(CASE WHEN tx_type = 'RETURN'
                THEN -reported_qty * reported_unit_price
                ELSE  reported_qty * reported_unit_price END) > 50000.00
ORDER BY net_eligible_sales DESC;

-- === QUERY Q4: INNER JOIN - product economics & gross margin on valid POS lines ===
SELECT p.invoice_id, p.partner_id, p.sku_id, p.tx_type,
       p.reported_qty, pm.wholesale_price, pm.unit_cogs,
       (pm.wholesale_price - pm.unit_cogs) AS margin_per_unit,
       (CASE WHEN p.tx_type = 'RETURN' THEN -p.reported_qty ELSE p.reported_qty END)
           * (pm.wholesale_price - pm.unit_cogs) AS line_gross_margin
FROM partner_pos_submissions p
INNER JOIN product_master pm
  ON pm.sku_id = p.sku_id
WHERE p.tx_date >= DATE '2026-04-01' AND p.tx_date < DATE '2026-05-01'
ORDER BY p.partner_id, p.invoice_id, p.submitted_at;

-- === QUERY Q5: LEFT JOIN anti-join - flag unmapped SKUs ===
SELECT p.invoice_id, p.partner_id, p.raw_partner_name, p.sku_id,
       p.reported_qty, p.reported_unit_price, p.batch_id,
       'UNMAPPED SKU' AS exception_type
FROM partner_pos_submissions p
LEFT JOIN product_master pm
  ON pm.sku_id = p.sku_id
WHERE pm.sku_id IS NULL
ORDER BY p.invoice_id;

-- === QUERY Q6: LEFT JOIN anti-join - POS invoices missing in SAP ===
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

-- === QUERY Q7: FULL OUTER JOIN - complete two-way audit (POS agg <-> SAP agg) ===
WITH pos_agg AS (
    SELECT partner_id, invoice_id, sku_id,
           SUM(CASE WHEN tx_type = 'RETURN' THEN -reported_qty ELSE reported_qty END) AS pos_qty,
           SUM(CASE WHEN tx_type = 'RETURN' THEN -reported_qty * reported_unit_price
                    ELSE  reported_qty * reported_unit_price END) AS pos_amt
    FROM partner_pos_submissions
    GROUP BY partner_id, invoice_id, sku_id
),
sap_agg AS (
    SELECT partner_id, sap_invoice_id AS invoice_id, sku_id,
           SUM(CASE WHEN tx_type = 'RETURN' THEN -shipped_qty ELSE shipped_qty END) AS sap_qty,
           SUM(CASE WHEN tx_type = 'RETURN' THEN -shipped_qty * unit_wholesale_price
                    ELSE  shipped_qty * unit_wholesale_price END) AS sap_amt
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

-- === QUERY Q8: Tolerance-based discrepancy audit with COALESCE + ABS ===
WITH pos_agg AS (
    SELECT partner_id, invoice_id, sku_id,
           SUM(CASE WHEN tx_type = 'RETURN' THEN -reported_qty * reported_unit_price
                    ELSE  reported_qty * reported_unit_price END) AS pos_amt
    FROM partner_pos_submissions
    GROUP BY partner_id, invoice_id, sku_id
),
sap_agg AS (
    SELECT partner_id, sap_invoice_id AS invoice_id, sku_id,
           SUM(CASE WHEN tx_type = 'RETURN' THEN -shipped_qty * unit_wholesale_price
                    ELSE  shipped_qty * unit_wholesale_price END) AS sap_amt
    FROM sap_invoices
    GROUP BY partner_id, sap_invoice_id, sku_id
)
SELECT COALESCE(p.partner_id, s.partner_id) AS partner_id,
       COALESCE(p.invoice_id, s.invoice_id) AS invoice_id,
       COALESCE(p.sku_id, s.sku_id)         AS sku_id,
       COALESCE(p.pos_amt, 0) AS pos_amt,
       COALESCE(s.sap_amt, 0) AS sap_amt,
       ABS(COALESCE(p.pos_amt, 0) - COALESCE(s.sap_amt, 0)) AS abs_variance,
       CASE WHEN ABS(COALESCE(p.pos_amt, 0) - COALESCE(s.sap_amt, 0)) > 100.00
            THEN 'FLAG' ELSE 'PASS' END AS tolerance_status
FROM pos_agg p
FULL OUTER JOIN sap_agg s
  ON s.partner_id = p.partner_id
 AND s.invoice_id = p.invoice_id
 AND s.sku_id     = p.sku_id
ORDER BY abs_variance DESC;

-- === QUERY Q9: SLA Status Tagging with CASE WHEN ===
SELECT p.partner_id, c.partner_name, p.invoice_id, p.batch_id, p.submitted_date,
       EXTRACT(DAY FROM p.submitted_date)::INT AS submitted_day, c.sla_due_day,
       CASE
           WHEN EXTRACT(DAY FROM p.submitted_date) <= c.sla_due_day THEN 'On-Time'      -- <= 5
           WHEN EXTRACT(DAY FROM p.submitted_date) <= c.sla_due_day + 2 THEN 'Grace Period' -- 6-7
           ELSE 'SLA Breach'
       END AS sla_status
FROM partner_pos_submissions AS p
INNER JOIN customer_master AS c ON c.partner_id = p.partner_id
ORDER BY p.submitted_date, p.partner_id, p.invoice_id;

-- === QUERY Q10: Multi-rule discrepancy categorization with CASE WHEN ===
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

-- === QUERY Q11: Retroactive tiered rebate calculation, Q1 2026 ===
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

-- Q11 variant: tiers read from incentive_tiers (self-contained; same result)
WITH net_eligible AS (
    SELECT p.partner_id,
           SUM(CASE WHEN p.tx_type = 'RETURN' THEN -1 ELSE 1 END
               * p.reported_qty * p.reported_unit_price) AS net_eligible_sales
    FROM partner_pos_submissions AS p
    WHERE p.tx_date >= DATE '2026-01-01' AND p.tx_date < DATE '2026-04-01'
      AND EXISTS (SELECT 1 FROM product_master AS pm WHERE pm.sku_id = p.sku_id)
    GROUP BY p.partner_id
)
SELECT n.partner_id, c.partner_name, n.net_eligible_sales, t.tier_name, t.rebate_pct,
       ROUND(n.net_eligible_sales * t.rebate_pct, 2) AS rebate_payout_retroactive
FROM net_eligible AS n
INNER JOIN customer_master AS c ON c.partner_id = n.partner_id
INNER JOIN incentive_tiers AS t
        ON t.program_id = 'CIP-2026-Q1'
       AND n.net_eligible_sales BETWEEN t.min_net_sales AND t.max_net_sales
ORDER BY n.net_eligible_sales DESC;

-- === QUERY Q12: Full multi-step CIP pipeline CTE (clean -> dedup -> eligible -> payout) ===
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

-- === QUERY Q13: ROW_NUMBER deduplication - keep latest submission per business key ===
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

-- === QUERY Q14: RANK vs DENSE_RANK by net eligible sales within region ===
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

-- Q14 tie-semantics demo (illustrative values, identical ordering)
WITH demo AS (SELECT * FROM (VALUES ('A', 120000), ('B', 120000), ('C', 98000)) AS v(name, sales))
SELECT name, sales,
       ROW_NUMBER() OVER (ORDER BY sales DESC) AS rn,
       RANK() OVER (ORDER BY sales DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY sales DESC) AS drnk
FROM demo;

-- === QUERY Q15: SUM OVER running total - find Gold-tier crossing date ===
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

-- === QUERY Q16: LAG and LEAD - month-over-month sales variance % ===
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
