# Module 2: Microsoft Excel Mastery for Reconciliation & Payouts
## Data Conditioning, Lookups, Tiered Incentives, Pivots & Interview Traps

> **Navigation:** [← Module 1: Domain & Lifecycles](./01_Domain_and_Lifecycles.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | **Module 2: Excel Mastery** | [Next: Module 3 — SQL Mastery →](./03_SQL_Mastery.md)
>
> **Canonical Reference:** [00_INDEX_AND_STUDY_PLAN.md](./00_INDEX_AND_STUDY_PLAN.md#4-the-novatech-electronics-master-storyline-reference-card) | **Practice CSVs:** [`practice_assets/`](./practice_assets/)

### Learning Objectives

By the end of **Module 2**, you will be able to:

1. Explain, in business language, why raw partner POS files cannot be matched to SAP until they are conditioned — and condition them without destroying the raw evidence.
2. Use `TRIM`, `CLEAN`, `UPPER`/`LOWER`/`PROPER` to turn `"  metro   wholesale "` into `Metro Wholesale` and `"sku-nt-202"` into `SKU-NT-202`.
3. Use `LEFT`, `RIGHT`, `MID`, `FIND`/`SEARCH`, `SUBSTITUTE`, `TEXTJOIN` and `CONCAT` to strip `"QTY: 5 pcs"` to `5`, extract the suffix from `"INV-2026-8802"`, and convert `"$900"` and `"1 Box (10)"` to numbers.
4. Fix numbers stored as text with `VALUE`, `--`, Paste Special Multiply and Text to Columns; parse dates with `DATEVALUE`/`TEXT` and know the locale trap.
5. Remove duplicates safely (the Horizon `BATCH-2026-04A`/`BATCH-2026-04B` case).
6. Use `VLOOKUP` exact match, explain the left-lookup failure, column-index fragility and the `TRUE` approximate-match trap.
7. Use `XLOOKUP` with `[if_not_found]`, multi-column return and reverse lookup.
8. Build a 2-way `INDEX`-`MATCH` matrix lookup (Partner Tier x Quarter).
9. Run a full 2-way Partner POS vs SAP reconciliation producing `MATCHED`, `MISSING_IN_SAP`, `PRICE_MISMATCH` and `QTY_MISMATCH`, and extend it to the 3-way match on `PO-2026-441` / `GRN-2026-441` / `INV-2026-8805`.
10. Compute **Retroactive vs. Incremental** tiered rebates (`IFS` & `SUMPRODUCT`), net eligible sales (`SUMIFS`/`COUNTIFS`/`AVERAGEIFS`), PivotTable calculated fields, Conditional Formatting/Data Validation guardrails, and defend all 10 classic Excel interview traps.

Golden rule for every table below: **never overwrite the raw sheet.** Paste raw values into `POS_Raw`, do all conditioning in a `Clean_POS` sheet, and keep the formula in the cleaned cell so an auditor can trace it back to the raw cell.

---

## Section 1: Data Cleaning & Conditioning Toolkit (Pre-Reconciliation Hygiene)

### 1.0 Why this exists in real life

Partners do not send SAP-clean files. Metro Wholesale (`CUST-102`) submits POS late (around the 8th, against a 5th-of-month SLA) and messy: extra spaces, mixed case, quantities written as text, prices with `$` signs, dates in three different formats in one column. SAP, by contrast, stores clean keys such as `SKU-NT-202`, dates as real dates and prices as numbers. A lookup compares *exact* cell values: `"  metro   wholesale "` is not `"Metro Wholesale"`, `"sku-nt-202"` is not `SKU-NT-202`, and `"$900"` (text) is not `900` (number). Conditioning is therefore not cosmetics — it is what makes reconciliation possible at all. Every formula below is shown with (a) why it exists, (b) the grid it operates on, (c) the exact copy-paste formula, (d) the exact output, and (e) the pitfalls an interviewer will probe.

### 1.1 `TRIM`, `CLEAN`, `UPPER` / `LOWER` / `PROPER` — names and SKU codes

**Why does this exist in real life?** Partner names and SKUs are the join keys to SAP and to `customer_master` / `product_master`. Trailing spaces and invisible characters are the number-one reason a correct-looking `VLOOKUP` returns `#N/A`. `TRIM` removes leading/trailing spaces and collapses repeated internal spaces to one. `CLEAN` removes non-printable characters (char codes 0-31) that arrive from legacy POS exports. `UPPER`/`LOWER`/`PROPER` normalise case — but each has a different correct use, below.

**Sample table — sheet `POS_Raw`, range `A1:F7` (Before):**


| Row | A: Invoice_ID | B: Raw_Partner_Name | C: Raw_SKU | D: Raw_Qty_Text | E: Raw_Price_Text | F: Raw_Date_Text |
|---:|---|---|---|---|---|---|
| 1 | Invoice_ID | Raw_Partner_Name | Raw_SKU | Raw_Qty_Text | Raw_Price_Text | Raw_Date_Text |
| 2 | INV-2026-8801 | Apex Distributors | SKU-NT-101 | 10 | $950.00 | 2026-04-03 |
| 3 | INV-2026-8802 | _"␣␣metro␣␣␣wholesale␣"_ | sku-nt-202 | QTY: 5 pcs | 350 | 14/04/2026 |
| 4 | INV-2026-8803 | Vertex Retail Group | SKU-NT-999 | 1 Box (10) | $900 | Apr 04, 26 |
| 5 | INV-2026-8804 | Metro Wholesale | SKU-NT-409 | -4 | $110.00 | 2026-04-08 |
| 6 | INV-2026-8809 | Horizon Tech Solutions | SKU-NT-305 | 20 | $90.00 | 2026-04-05 |
| 7 | INV-2026-8811 | Apex Distributors | SKU-NT-512 | 50 | $75.00 | 2026-04-04 |

Row 3, column B literally begins with two spaces and has three spaces between `metro` and `wholesale` (shown as ␣). Row 5 is a return (`-4` units of `SKU-NT-409` at the $110.00 wholesale price), submitted 2026-04-08 — after the 5th-of-month SLA, which is a timeliness flag, not a cleaning problem.

**Exact copy-paste formulas — sheet `Clean_POS`, row 2 (copy down to row 7):**

```excel
A2: =TRIM(POS_Raw!A2)
B2: =PROPER(TRIM(CLEAN(POS_Raw!B2)))
C2: =UPPER(TRIM(CLEAN(POS_Raw!C2)))
D2: =IF(ISNUMBER(SEARCH("(",POS_Raw!D2)),VALUE(SUBSTITUTE(SUBSTITUTE(MID(POS_Raw!D2,FIND("(",POS_Raw!D2)+1,FIND(")",POS_Raw!D2)-FIND("(",POS_Raw!D2)-1)," ",""),",","")),VALUE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(TRIM(POS_Raw!D2),"QTY:",""),"pcs","")," ",""),",","")))
E2: =VALUE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(TRIM(POS_Raw!E2),"$",""),",","")," ",""))
```

Check `D2` by hand: for `POS_Raw!D3` = `"QTY: 5 pcs"` the `SEARCH("(",...)` test fails, so the `FALSE` branch strips `QTY:`, `pcs`, spaces and commas, leaving `"5"`, and `VALUE` converts it to the number `5`. For `POS_Raw!D4` = `"1 Box (10)"` the `TRUE` branch takes `MID(...,FIND("(")+1, length)` = `"10"` and converts it to `10` (one box of 10 — confirm the pack interpretation with the partner; see pitfalls). For `POS_Raw!D5` = `-4` the result stays `-4`.

**Exact resulting output — sheet `Clean_POS`, range `A1:F7` (date column F is completed in §1.3; shown here as the cleaned real dates):**

| Row | A: Invoice_Clean | B: Partner_Clean | C: SKU_Clean | D: Qty_Clean | E: Price_Clean | F: Date_Clean |
|---:|---|---|---|---:|---:|---|
| 1 | Invoice_Clean | Partner_Clean | SKU_Clean | Qty_Clean | Price_Clean | Date_Clean |
| 2 | INV-2026-8801 | Apex Distributors | SKU-NT-101 | 10 | 950 | 2026-04-03 |
| 3 | INV-2026-8802 | Metro Wholesale | SKU-NT-202 | 5 | 350 | 2026-04-14 |
| 4 | INV-2026-8803 | Vertex Retail Group | SKU-NT-999 | 10 | 900 | 2026-04-04 |
| 5 | INV-2026-8804 | Metro Wholesale | SKU-NT-409 | -4 | 110 | 2026-04-08 |
| 6 | INV-2026-8809 | Horizon Tech Solutions | SKU-NT-305 | 20 | 90 | 2026-04-05 |
| 7 | INV-2026-8811 | Apex Distributors | SKU-NT-512 | 50 | 75 | 2026-04-04 |

Note the deliberate asymmetry in row 4: conditioning fixes format, it does **not** fix validity. `SKU-NT-999` cleans up perfectly as text and is still an unmapped SKU — that is caught later, in reconciliation (§2.4), not here.

**Common interviewer pitfalls / edge cases**

- `PROPER` on a SKU is wrong: `=PROPER("SKU-NT-202")` returns `Sku-Nt-202`, which will never match SAP. SKUs and IDs take `UPPER`; human names take `PROPER`. `LOWER` is for building machine keys (`=LOWER(TRIM(C2))`) where both sides of the join are lowered consistently.
- `TRIM` only handles ordinary spaces (char 32). Non-breaking spaces (char 160) copied from web portals survive `TRIM`; wrap with `SUBSTITUTE(TRIM(...),CHAR(160)," ")` if a cleaned key still fails to match.
- `CLEAN` strips control characters but not spaces — that is why the formula is `PROPER(TRIM(CLEAN(...)))`, in that order.
- `TRIM` on a *number* returns text; always follow with `VALUE` (formula `D2` above) if you need arithmetic or a numeric comparison.
- `-4` cleans to `-4`: do not "fix" returns into positives during cleaning. Sign is business data (a `RETURN` transaction), removed only by a documented rule, never by a text function.

### 1.2 `LEFT`, `RIGHT`, `MID`, `FIND`/`SEARCH`, `SUBSTITUTE`, `TEXTJOIN`/`CONCAT`

**Why does this exist in real life?** Partner files pack several facts into one cell: `"QTY: 5 pcs"`, `"1 Box (10)"`, `"CUST-102 | metro wholesale"`, `"INV-2026-8802"`. SAP stores each fact in its own column. These six functions are how you unpack them: `LEFT`/`RIGHT` take a fixed number of characters from an end, `MID` takes characters by position, `FIND`/`SEARCH` locate a delimiter so `MID` can start after it, `SUBSTITUTE` deletes or replaces a substring, and `TEXTJOIN`/`CONCAT` do the reverse — building a composite key from parts.

**Micro-examples (all referencing the `POS_Raw` grid in §1.1):**

```excel
Suffix of invoice, fixed length:  =RIGHT(TRIM(POS_Raw!A3),4)                    -> 8802  (text "8802")
Suffix of invoice, robust:        =VALUE(RIGHT(TRIM(POS_Raw!A3),4))             -> 8802  (number 8802)
Suffix after 2nd dash:            =MID(TRIM(POS_Raw!A3),FIND("-",TRIM(POS_Raw!A3),FIND("-",TRIM(POS_Raw!A3))+1)+1,10)  -> 8802
First token before dash:          =LEFT(TRIM(POS_Raw!A3),FIND("-",TRIM(POS_Raw!A3))-1)  -> INV
Middle token (year):              =MID(TRIM(POS_Raw!A3),FIND("-",TRIM(POS_Raw!A3))+1,4)  -> 2026
Strip label and unit:             =VALUE(SUBSTITUTE(SUBSTITUTE(TRIM(POS_Raw!D3),"QTY:",""),"pcs",""))  -> 5
Strip currency and thousands:     =VALUE(SUBSTITUTE(SUBSTITUTE(TRIM(POS_Raw!E4),"$",""),",",""))  -> 900
Composite recon key:              =TEXTJOIN("|",TRUE,UPPER(TRIM(POS_Raw!C3)),RIGHT(TRIM(POS_Raw!A3),4))  -> SKU-NT-202|8802
Composite (pre-2019 Excel):       =CONCAT(UPPER(TRIM(POS_Raw!C3)),"|",RIGHT(TRIM(POS_Raw!A3),4))  -> SKU-NT-202|8802
Composite (oldest syntax):        =UPPER(TRIM(POS_Raw!C3))&"|"&RIGHT(TRIM(POS_Raw!A3),4)  -> SKU-NT-202|8802
```

Reading the robust suffix formula: `POS_Raw!A3` is `INV-2026-8802`; `RIGHT(...,4)` returns the text `"8802"`; the outer `VALUE` makes it the number `8802` so it can be sorted and compared numerically. The `MID` variant does not assume a 4-digit suffix — it finds the second `-` with a nested `FIND` (`FIND("-", cell, FIND("-",cell)+1)`) and takes everything after it.

**Sample table — sheet `Parse_Raw`, range `A1:F7` (Before).** This second complete conditioning lab unpacks packed cells into one fact per column:

| Row | A: Invoice_Raw | B: Qty_Raw | C: Price_Raw | D: SKU_Raw | E: Date_Raw | F: Partner_Code_Raw |
|---:|---|---|---|---|---|---|
| 1 | Invoice_Raw | Qty_Raw | Price_Raw | SKU_Raw | Date_Raw | Partner_Code_Raw |
| 2 | INV-2026-8802 | QTY: 5 pcs | 350 | sku-nt-202 | 14/04/2026 | CUST-102 \| metro wholesale |
| 3 | INV-2026-8803 | 1 Box (10) | $900 | SKU-NT-999 | Apr 04, 26 | CUST-103 \| Vertex Retail Group |
| 4 | INV-2026-8801 | 10 | $950.00 | SKU-NT-101 | 2026-04-03 | CUST-101 \| Apex Distributors |
| 5 | INV-2026-8805 | QTY: 100 pcs | $965 | SKU-NT-101 | 2026-04-06 | CUST-101 \| Apex Distributors |
| 6 | INV-2026-8809 | 20 | $90.00 | SKU-NT-305 | 2026-04-05 | CUST-104 \| Horizon Tech Solutions |
| 7 | INV-2026-8811 | 50 pcs | $75.00 | SKU-NT-512 | Apr 04, 26 | CUST-101 \| Apex Distributors |

**Exact copy-paste formulas — sheet `Parse_Clean`, row 2 (copy down; date column E has one deliberate exception, flagged below):**

```excel
A2: =TRIM(Parse_Raw!A2)
B2: =IF(ISNUMBER(SEARCH("(",Parse_Raw!B2)),VALUE(SUBSTITUTE(SUBSTITUTE(MID(Parse_Raw!B2,FIND("(",Parse_Raw!B2)+1,FIND(")",Parse_Raw!B2)-FIND("(",Parse_Raw!B2)-1)," ",""),",","")),VALUE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(TRIM(Parse_Raw!B2),"QTY:",""),"pcs","")," ",""),",","")))
C2: =VALUE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(TRIM(Parse_Raw!C2),"$",""),",","")," ",""))
D2: =UPPER(TRIM(Parse_Raw!D2))
E2 (DD/MM/YYYY row): =DATE(VALUE(RIGHT(TRIM(Parse_Raw!E2),4)),VALUE(MID(TRIM(Parse_Raw!E2),4,2)),VALUE(LEFT(TRIM(Parse_Raw!E2),2)))
F2: =PROPER(TRIM(MID(Parse_Raw!F2,FIND("|",Parse_Raw!F2)+1,100)))
```

`F2` unpacks `"CUST-102 | metro wholesale"`: `FIND("|",...)` locates the pipe, `MID(..., pipe+1, 100)` takes the rest, `TRIM` removes the space after the pipe, `PROPER` fixes case → `Metro Wholesale`. The partner *code* before the pipe is `=LEFT(TRIM(Parse_Raw!F2),FIND("|",TRIM(Parse_Raw!F2))-1)` → `CUST-102`.

**Exact resulting output — sheet `Parse_Clean`, range `A1:F7`:**

| Row | A: Invoice_Clean | B: Qty_Clean | C: Price_Clean | D: SKU_Clean | E: Date_Clean | F: Partner_Clean |
|---:|---|---:|---:|---|---|---|
| 1 | Invoice_Clean | Qty_Clean | Price_Clean | SKU_Clean | Date_Clean | Partner_Clean |
| 2 | INV-2026-8802 | 5 | 350 | SKU-NT-202 | 2026-04-14 | Metro Wholesale |
| 3 | INV-2026-8803 | 10 | 900 | SKU-NT-999 | 2026-04-04 | Vertex Retail Group |
| 4 | INV-2026-8801 | 10 | 950 | SKU-NT-101 | 2026-04-03 | Apex Distributors |
| 5 | INV-2026-8805 | 100 | 965 | SKU-NT-101 | 2026-04-06 | Apex Distributors |
| 6 | INV-2026-8809 | 20 | 90 | SKU-NT-305 | 2026-04-05 | Horizon Tech Solutions |
| 7 | INV-2026-8811 | 50 | 75 | SKU-NT-512 | 2026-04-04 | Apex Distributors |

Date exception, stated precisely: `E3` (raw `"Apr 04, 26"`) uses `=DATEVALUE(SUBSTITUTE(TRIM(Parse_Raw!E3),", 26",", 2026"))`, giving the real date 2026-04-04 in a US-locale Excel; `E4`/`E6` (raw `2026-04-03`, `2026-04-05`) use `=DATEVALUE(TRIM(Parse_Raw!E4))`. Rows 3 and 7 of the output that show `2026-04-04` come from those two distinct formulas. This is the honest lesson: **mixed date formats in one column cannot be fixed by one copy-down formula** — standardise first (see §1.3), then parse.

**Common interviewer pitfalls / edge cases**

- `FIND` is case-sensitive and errors if the delimiter is absent (`#VALUE!`); `SEARCH` is case-insensitive and accepts wildcards. For `"QTY:"` labels that sometimes arrive as `"qty:"`, use `SEARCH`. Wrap either in `IFERROR` when a delimiter may be missing: `=IFERROR(MID(...FIND(...)...),"CHECK")`.
- `MID` length must not overshoot usefully: `MID("8802",2,100)` is safe (Excel truncates at the end of the string), but `RIGHT(text,4)` silently breaks the day a 5-digit suffix appears — prefer the `FIND`-anchored `MID` for keys.
- `"1 Box (10)"` → `10` is an *interpretation* (pack quantity), not a certainty: it could mean 1 box shipped, containing 10. State the assumption, confirm with the partner's UoM definition, and never let `VALUE(LEFT(...))` = `1` slip through as the quantity.
- `TEXTJOIN("|",TRUE,...)` skips empty cells (`TRUE` = ignore_empty); `CONCAT` does not skip, it concatenates empties as nothing but also keeps errors. `TEXTJOIN` is Excel 2016+/Microsoft 365; `CONCATENATE`/`&` is the safe fallback for older files.
- `SUBSTITUTE` is case-sensitive: `SUBSTITUTE(x,"pcs","")` will not remove `"PCS"`. Normalise case first (`UPPER`/`LOWER`) or substitute both variants.
- `VALUE("$900")` and `VALUE("1,200.00")` with a `$` sign return `#VALUE!` in most locales — strip `$`, `,`, spaces (and `€`/`₹` where present) *before* `VALUE`, exactly as formula `C2` above does.

### 1.3 `DATEVALUE` / `TEXT`, numbers stored as text, and the bulk fixes

**Why does this exist in real life?** SAP dates and amounts are typed values: a date is a serial number formatted as `yyyy-mm-dd`, an amount is a number that can be summed. Partner exports routinely deliver both as *text*: `"350"`, `"$900"`, `"14/04/2026"`. Text looks identical on screen but behaves differently: `SUM` ignores it, sorting puts `"10"` before `"2"`, and lookups against real SAP dates fail. Conditioning must convert type, not just trim characters. The three date strings in `POS_Raw!F2:F7` (`2026-04-03`, `14/04/2026`, `Apr 04, 26`) are the canonical example.

**Exact formulas (referencing §1.1 `POS_Raw` columns E and F):**

```excel
ISO text to real date:      =DATEVALUE(TRIM(POS_Raw!F2))                       -> 2026-04-03 (POS_Raw!F2, en-US locale)
DD/MM/YYYY to real date:    =DATE(VALUE(RIGHT(TRIM(POS_Raw!F3),4)),VALUE(MID(TRIM(POS_Raw!F3),4,2)),VALUE(LEFT(TRIM(POS_Raw!F3),2)))  -> 2026-04-14 (POS_Raw!F3)
"Apr 04, 26" to real date:  =DATEVALUE(SUBSTITUTE(TRIM(POS_Raw!F4),", 26",", 2026"))  -> 2026-04-04 (POS_Raw!F4)
Real date back to text:     =TEXT(F2,"yyyy-mm-dd")   where F2 is the cleaned date cell  -> "2026-04-03" (text, for keys/exports)
Text "350" to number:       =VALUE(TRIM(POS_Raw!E3))                            -> 350   (POS_Raw!E3)
Text to number, shorthand:  =--TRIM(POS_Raw!E3)                                 -> 350   (double unary negates twice)
Text "$900" to number:      =VALUE(SUBSTITUTE(TRIM(POS_Raw!E4),"$",""))        -> 900   (POS_Raw!E4)
```

`TEXT(date,"yyyy-mm-dd")` produces *text* in ISO order — ideal for building a join key or an export file, useless for date arithmetic. `DATEVALUE` does the reverse. And `F2` in the `TEXT` example is a cell on `Clean_POS` (the cleaned date from the row above it in your sheet) — always point `TEXT` at a real date cell, never at a text cell.

**The four bulk fixes (no formula to type — use when cleansing a whole column):**

1. **Paste Special ▸ Multiply:** put `1` in a scratch cell, copy it, select the text-number column, Paste Special ▸ Multiply. Excel coerces every text number in the selection to a real number in one pass. Works only if the cells are *purely* numeric text (`"350"` yes; `"$900"` no — strip `$` first).
2. **Text to Columns (Data ▸ Text to Columns):** for `"CUST-102 | metro wholesale"` choose *Delimited ▸ Other ▸ `|`*, then set each column type explicitly — `DMY` for a `14/04/2026` date column, `Text` for SKU columns so leading zeros survive. This is also the correct way to split `POS_Raw` exports before formulas are needed at all.
3. **`--` coercion in a helper column:** `=--TRIM(E3)` converts `"350"` to `350`; it fails on `"$900"` exactly like `VALUE` does, so the `SUBSTITUTE`-first version above is the production-safe form.
4. **Remove Duplicates (Data ▸ Remove Duplicates):** select `A1:F7` on the cleaned sheet, tick the key columns (Invoice_ID + SKU + Qty), and remove. This is the Horizon case: `INV-2026-8809` (20 × `SKU-NT-305` at $90.00) was submitted twice — `BATCH-2026-04A` at 10:00 and `BATCH-2026-04B` at 16:30. Keep the first occurrence, log the second as `DUPLICATE_SUBMISSION`, and only then delete. Never deduplicate the raw sheet.

**Common interviewer pitfalls / edge cases**

- **Locale trap (the big one):** `DATEVALUE("14/04/2026")` returns `#VALUE!` under en-US settings and 2026-04-14 under en-GB/en-IN settings; worse, `DATEVALUE("04/05/2026")` silently swaps day and month in one locale versus the other. Production rule: parse day/month/year *positionally* with `DATE`+`MID`+`LEFT`+`RIGHT` as above, or use Text to Columns with an explicit `DMY`/`MDY` choice — never trust `DATEVALUE` on an ambiguous string.
- **Numbers stored as text symptoms:** left-aligned numbers, `SUM` returning `0` or too small, `ISNUMBER(cell)` = `FALSE`, green triangle in the corner. Diagnose with `=ISNUMBER(E2)` before you "fix" anything.
- `TEXT` formatting is locale-dependent too: `"yyyy-mm-dd"` is safe, but `"dd/mm/yyyy"` renders differently by region — use ISO format for keys.
- Paste Special Multiply *destroys the original text* in place. Work on a copy (`Clean_POS`), keep `POS_Raw` untouched, and record the step in your audit log.
- Text-to-Columns with default `General` column type re-creates the date ambiguity and strips leading zeros from SKUs — always set column types.
- `VALUE` accepts `"-4"` → `-4` (the `INV-2026-8804` return) but rejects `"QTY: 5 pcs"` — `VALUE` is a converter, not a parser; parse first (§1.2), convert second.

---

### 1.4 Conditioning audit checks — prove the cleaned file is clean

**Why does this exist in real life?** A cleaned file that *looks* clean is not evidence. Before reconciliation, run mechanical checks that count defects: leftover spaces, text still hiding in numeric columns, and duplicate keys. These checks take two minutes and are what separates "I cleaned it" from "I verified it" in an interview.

**Exact check formulas (run on sheet `Clean_POS`, cleaned range `A2:F7` from §1.1):**

```excel
Counts per row (put in G2, copy to G7):
G2: =LEN(TRIM(B2))<>LEN(B2)   -> TRUE if B2 still has leading/trailing space the formula missed
H2: =ISNUMBER(D2)             -> TRUE if Qty_Clean (D2) is a real number, not text
I2: =ISNUMBER(E2)             -> TRUE if Price_Clean (E2) is a real number, not text
J2: =COUNTIF($A$2:$A$7,A2)    -> >1 flags a duplicate Invoice_ID key in A2:A7
Column totals (row 8):
G8: =SUMPRODUCT(--(G2:G7=TRUE))    -> count of cells still carrying stray spaces
H8: =SUMPRODUCT(--(H2:H7=TRUE))    -> count of numeric Qty_Clean cells (expect 6)
I8: =SUMPRODUCT(--(I2:I7=TRUE))    -> count of numeric Price_Clean cells (expect 6)
J8: =SUMPRODUCT(--(J2:J7>1))       -> count of rows involved in a duplicate key (expect 0 after dedupe)
```

**Exact expected results on the §1.1 `Clean_POS` output (`A1:F7`):** `H8 = 6` and `I8 = 6` (all six quantities — 10, 5, 10, -4, 20, 50 — and all six prices — 950, 350, 900, 110, 90, 75 — are real numbers); `G8 = 0` (`Partner_Clean` in `B2:B7` has no leading/trailing spaces left); `J8 = 0` (invoice keys in `A2:A7` are unique *in this sample* — the Horizon duplicate in §1.3 would make that `COUNTIF` check return `2` on both copied `INV-2026-8809` rows if both batches were pasted in).

| Check | Range tested | Pass condition | If it fails, do this |
|---|---|---|---|
| Stray spaces | `Clean_POS!B2:B7` | `G8 = 0` | Re-run `TRIM`/`CLEAN` (§1.1); check for CHAR(160) |
| Qty is numeric | `Clean_POS!D2:D7` | `H8 = 6` | Re-parse with §1.2 formula `D2`; never `SUM` text |
| Price is numeric | `Clean_POS!E2:E7` | `I8 = 6` | Strip `$`/`,` with `SUBSTITUTE` first (§1.2) |
| Duplicate keys | `Clean_POS!A2:A7` | `J8 = 0` | Remove Duplicates (§1.3), keeping first, logging rest |
| SKU validity | `Clean_POS!C2:C7` vs master | every SKU found | Flag `MISSING_IN_SAP` in §2.4 — do not delete silently |

**Common interviewer pitfalls / edge cases**

- `SUM(D2:D7)` returning a plausible total does **not** prove `D2:D7` is numeric — text is ignored, so a column half text can still total. `ISNUMBER`/`SUMPRODUCT` checks are the proof.
- `COUNTIF($A$2:$A$7,A2)>1` counts *rows involved* in duplicates (both copies), so the Horizon case shows `2`, not `1` extra row. Report it that way.
- `LEN(TRIM(B2))<>LEN(B2)` detects leading/trailing spaces but not *internal* double spaces — add `SEARCH("  ",B2)` if internal spacing matters for a key.
- Run these checks on `Clean_POS`, never on a copy-paste-values version: pasting values destroys the formulas the audit trail depends on.

---

## Section 2: Lookups & 2-Way / 3-Way Reconciliation

### 2.0 Why this exists in real life

Conditioning makes the partner file *comparable*; lookups make it *compared*. Commercial Operations lives on three questions: What did SAP actually ship and bill for this partner claim? What rebate rate applies to this partner in this quarter? And where do the two systems disagree — because every disagreement is money: an overclaimed chargeback, a price billed at $965 instead of the $950 wholesale price, 100 units claimed against 95 shipped. `VLOOKUP` answers the first question the old way, `XLOOKUP` the modern way, and `INDEX`-`MATCH` answers the two-dimensional second question. The reconciliation lab (§2.4) chains them into status flags a finance reviewer can act on.

### 2.1 `VLOOKUP` — exact match, left-lookup failure, index fragility, `TRUE` trap

**Why does this exist in real life?** `VLOOKUP` is still the most common lookup in partner reconciliations and the first thing an interviewer will test — mostly by testing where it breaks. Syntax: `=VLOOKUP(lookup_value, table_array, col_index_num, [range_lookup])`.

**Exact-match example (against the lab's `SAP_Master` sheet, defined in §2.4 — read it now so the ranges make sense):** `SAP_Master!A1:E7` has headers `A=SAP_Invoice_ID, B=Partner_ID, C=SKU_ID, D=Qty_Shipped_SAP, E=Unit_Price_SAP_Wholesale`. On any sheet, with the invoice to find in `A2`:

```excel
SAP qty for invoice in A2:     =VLOOKUP($A2,SAP_Master!$A$2:$E$7,4,0)
SAP price for invoice in A2:   =VLOOKUP($A2,SAP_Master!$A$2:$E$7,5,0)
```

`col_index_num` counts from the *left edge of the table array*: column `4` of `$A$2:$E$7` is `D` (Qty), column `5` is `E` (Price). The trailing `0` means exact match (`FALSE` is identical). Result for `A2 = INV-2026-8805`: qty `100`, price `950` — which is how you first see the partner's claimed $965 is wrong.

**Common interviewer pitfalls / edge cases**

- **Why `,0` matters:** omitting it (or writing `,TRUE`) switches to approximate match, which assumes the first column is sorted ascending and returns the largest value `<=` the lookup. On unsorted invoice IDs it returns a *plausible but wrong* row with no error — the most dangerous failure in Excel. `=VLOOKUP("INV-2026-8803",SAP_Master!$A$2:$E$7,4,TRUE)` can return the qty of a neighbouring invoice instead of `#N/A`. Approximate match is only correct for deliberate band lookups (e.g. price slabs) on a sorted key column.
- **Left-lookup fails:** `VLOOKUP` can only return columns *to the right* of the lookup column. `=VLOOKUP("CUST-102",SAP_Master!$A$2:$E$7,1,0)` (find Partner_ID in `B`, return Invoice_ID from `A`) returns `#N/A` because `A` is left of `B` and outside the search logic. Fix: `INDEX`+`MATCH`, or `XLOOKUP` (§2.2/§2.3), or a helper column — never by sorting the table to hide the problem.
- **Column-index fragility:** the `4` and `5` above are *positions*, not column letters. Insert a column inside `$A$2:$E$7` (say, a new `B`=Region) and every `VLOOKUP(...,4,0)` silently shifts to return the wrong field — no error, wrong money. Mitigations: keep master tables immutable, or use `MATCH`-computed column indexes, or migrate to `XLOOKUP` on named columns (§2.2).
- **Unsized ranges:** `SAP_Master!$A:$E` works but slows recalculation on huge files and breaks if the sheet is reused; bound your ranges (`$A$2:$E$7` here, `$A$2:$E$100000` in production) and lock them with `$` so copying down is safe.
- **Duplicate keys:** `VLOOKUP` returns the *first* match only. With the Horizon duplicate (§1.3) still in the file, a lookup "succeeds" while double-counting downstream — deduplicate before you look up, not after.
- Trailing spaces in the *lookup value* (`"INV-2026-8802 "`) cause `#N/A` even with `,0` — which is why §1 conditioning (`TRIM`) always runs first.

### 2.2 `XLOOKUP` — `[if_not_found]`, multi-column return, reverse lookup

**Why does this exist in real life?** `XLOOKUP` (Microsoft 365 / Excel 2021+) fixes `VLOOKUP`'s three structural limits: it looks up in any direction, it returns whole columns without counting positions, and it takes an `if_not_found` value instead of forcing you to wrap it in `IFERROR`. Syntax:

```excel
=XLOOKUP(lookup_value, lookup_array, return_array, [if_not_found], [match_mode], [search_mode])
```

**Exact examples (same `SAP_Master!A1:E7`; invoice to find in `A2`):**

```excel
SAP qty, missing-safe:      =XLOOKUP($A2,SAP_Master!$A$2:$A$7,SAP_Master!$D$2:$D$7,"MISSING_IN_SAP")
SAP price, missing-safe:    =XLOOKUP($A2,SAP_Master!$A$2:$A$7,SAP_Master!$E$2:$E$7,"MISSING_IN_SAP")
Whole-row pull (spills):    =XLOOKUP($A2,SAP_Master!$A$2:$A$7,SAP_Master!$B$2:$E$7,"MISSING_IN_SAP")
Reverse: price -> invoice:  =XLOOKUP(350,SAP_Master!$E$2:$E$7,SAP_Master!$A$2:$A$7,"MISSING_IN_SAP")
Last match instead of 1st:  =XLOOKUP($A2,SAP_Master!$A$2:$A$7,SAP_Master!$D$2:$D$7,"MISSING_IN_SAP",0,-1)
Wildcard contains-match:    =XLOOKUP("*8805*",SAP_Master!$A$2:$A$7,SAP_Master!$D$2:$D$7,"MISSING_IN_SAP",2)
```

Results on the §2.4 data: the qty lookup for `INV-2026-8805` returns `100`; for `INV-2026-8803` (absent from SAP) it returns the text `MISSING_IN_SAP` — *not* an error — which is what lets §2.4's status formula branch on it. The reverse lookup `XLOOKUP(350, $E$2:$E$7, $A$2:$A$7, ...)` returns `INV-2026-8802`, the first SAP row priced at $350. The spill version returns Partner_ID, SKU_ID, Qty and Price (`CUST-101 | SKU-NT-101 | 100 | 950` for `INV-2026-8805`) across four adjacent cells automatically.

**Common interviewer pitfalls / edge cases**

- **`if_not_found` must be supplied** for reconciliation work: without it, `XLOOKUP` returns `#N/A`, and a downstream `=IF(E2<>G2,...)` comparison against an error returns `TRUE`, manufacturing false `PRICE_MISMATCH` flags. The literal `"MISSING_IN_SAP"` doubles as both message and branch test (§2.4).
- **Spill collisions:** the multi-column return needs empty cells to its right; write anything there and Excel returns `#SPILL!`. In a production sheet, pull columns into dedicated, empty output columns or use single-column `XLOOKUP`s per field.
- **Reverse lookup returns the first match:** several SAP rows share the price $350 (`INV-2026-8802`, `INV-2026-8807`), so price→invoice is inherently ambiguous. Reverse lookup is for *finding a key column left of the search column*, not for identifying a unique invoice by price. Add `search_mode -1` only when "last match wins" is the documented business rule.
- **Match modes:** default `0` = exact; `2` = wildcard (`*`, `~`); `-1` = next-smaller exact-or-approximate; `1` = next-larger. Claiming `XLOOKUP` "does approximate match by default" is wrong — that was `VLOOKUP`'s trap.
- **Version risk:** `XLOOKUP` #NAME? errors in Excel 2019 and older, and in some Google Sheets deployments under older names. State your target version; the `INDEX`-`MATCH` equivalent (§2.3) is the portable fallback.

### 2.3 `INDEX`-`MATCH` — the 2-way (matrix) lookup

**Why does this exist in real life?** Some rates depend on *two* keys at once. The rebate earned by a partner depends on their tier **and** the quarter: a 2-way table you read by row-key and column-key simultaneously. `MATCH` finds each key's position, `INDEX` returns the cell at the intersection. This is also the classic interview answer to "your `VLOOKUP` can't look left — now what?"

**Sample table — sheet `Rebate_Matrix`, range `A1:E4`.** Q1 rates are the canonical Bible `CIP-2026-Q1` rates (Bronze 2%, Silver 4%, Gold 6%); Q2–Q4 are shown flat at the same programme rates in this practice grid so the lookup mechanics — not invented rates — are the lesson:

| Row | A: Partner_Tier | B: 2026-Q1 | C: 2026-Q2 | D: 2026-Q3 | E: 2026-Q4 |
|---:|---|---:|---:|---:|---:|
| 1 | Partner_Tier | 2026-Q1 | 2026-Q2 | 2026-Q3 | 2026-Q4 |
| 2 | Bronze | 2% | 2% | 2% | 2% |
| 3 | Silver | 4% | 4% | 4% | 4% |
| 4 | Gold | 6% | 6% | 6% | 6% |

**Lookup block — sheet `Calc`, cells `A1:C2`.** `Calc!A2` holds the tier to test and `Calc!B2` the quarter; `Calc!C2` computes the rate:

| Cell | A | B | C |
|---|---|---|---|
| Row 1 | Lookup_Tier | Lookup_Quarter | Rebate_Pct |
| Row 2 | Silver | 2026-Q3 | (formula -> 4%) |

**Exact copy-paste formula in `Calc!C2`:**

```excel
C2: =INDEX(Rebate_Matrix!$B$2:$E$4,MATCH($A$2,Rebate_Matrix!$A$2:$A$4,0),MATCH($B$2,Rebate_Matrix!$B$1:$E$1,0))
```

Read it inside-out: `MATCH($A$2,...$A$2:$A$4,0)` finds `Silver` at position `2`; `MATCH($B$2,...$B$1:$E$1,0)` finds `2026-Q3` at position `3`; `INDEX($B$2:$E$4, 2, 3)` returns the 2nd row / 3rd column of the body = `Rebate_Matrix!D3` = `4%`. Modern equivalent, same result: `=XLOOKUP($B$2,Rebate_Matrix!$B$1:$E$1,XLOOKUP($A$2,Rebate_Matrix!$A$2:$A$4,Rebate_Matrix!$B$2:$E$4))` — note the inner `XLOOKUP` returns whole rows, the outer picks the quarter column. The `VLOOKUP`+`MATCH` hybrid is `=VLOOKUP($A$2,Rebate_Matrix!$A$2:$E$4,MATCH($B$2,Rebate_Matrix!$B$1:$E$1,0)+1,0)` where the `+1` exists because `MATCH` counts within `B1:E1` (Q3 = 3rd) while `VLOOKUP` counts within `A2:E4` (Q3 = 4th column) — see pitfalls.

**Common interviewer pitfalls / edge cases**

- **Off-by-one in the hybrid:** forgetting the `+1` above returns the previous quarter's rate (here still 4% because the practice grid is flat — in a real varying grid it would be silently wrong). `INDEX`+`MATCH` on the body `$B$2:$E$4` has no such offset; that is its main advantage.
- Both `MATCH`es need exact-match `0`. An approximate `MATCH` on tier names returns the nearest tier alphabetically — nonsense that looks like an answer.
- `INDEX` position vs cell reference: `INDEX($B$2:$E$4,2,3)` is position-based, so inserting a row *inside* the body shifts results consistently for both `MATCH`es — unlike `VLOOKUP`'s fixed `col_index_num`, the system fails loudly (`#REF!`/`#N/A`) rather than silently when a key disappears.
- Header keys must match exactly: `2026-Q3` as *text* in `Calc!B2` will not match a real date `2026-10-01` formatted as Q3. Keep quarter labels as identical text on both sides.
- Missing tier/quarter returns `#N/A` from `MATCH` — wrap for reporting: `=IFERROR(INDEX(...),"CHECK_TIER_QUARTER")`, and treat that text as a data quality flag, never as a 0% rate.

### 2.4 Full Worked Reconciliation Lab — Partner POS vs SAP (`A1:I8`)

**Why does this exist in real life?** This is the monthly Commercial Operations close in miniature. The partner claims it sold certain invoices at certain prices; SAP records what NovaTech actually shipped and billed. Comparing the two, invoice by invoice, produces the exception list finance acts on: matched lines clear automatically, missing lines are investigated as unmapped or unshipped, price mismatches are held from chargeback/rebate payout, and quantity mismatches are investigated before payment. Flags, not feelings.

**Step 1 — input sheet `Partner_POS`, range `A1:E7` (cleaned POS claims; run §1 first in production):**

| Row | A: Invoice_ID | B: Partner_ID | C: SKU_ID | D: Qty_Claimed | E: Unit_Price_Claimed |
|---:|---|---|---|---:|---:|
| 1 | Invoice_ID | Partner_ID | SKU_ID | Qty_Claimed | Unit_Price_Claimed |
| 2 | INV-2026-8801 | CUST-101 | SKU-NT-101 | 10 | 950 |
| 3 | INV-2026-8802 | CUST-102 | SKU-NT-202 | 5 | 350 |
| 4 | INV-2026-8803 | CUST-103 | SKU-NT-999 | 10 | 900 |
| 5 | INV-2026-8805 | CUST-101 | SKU-NT-101 | 100 | 965 |
| 6 | INV-2026-8809 | CUST-104 | SKU-NT-305 | 20 | 90 |
| 7 | INV-2026-8807 | CUST-101 | SKU-NT-202 | 100 | 350 |

**Step 2 — input sheet `SAP_Master`, range `A1:E7` (SAP invoices). Note row order is SAP's, not the partner's; `INV-2026-8803` is absent and `INV-2026-8811` exists here with no partner claim:**

| Row | A: SAP_Invoice_ID | B: Partner_ID | C: SKU_ID | D: Qty_Shipped_SAP | E: Unit_Price_SAP_Wholesale |
|---:|---|---|---|---:|---:|
| 1 | SAP_Invoice_ID | Partner_ID | SKU_ID | Qty_Shipped_SAP | Unit_Price_SAP_Wholesale |
| 2 | INV-2026-8801 | CUST-101 | SKU-NT-101 | 10 | 950 |
| 3 | INV-2026-8802 | CUST-102 | SKU-NT-202 | 5 | 350 |
| 4 | INV-2026-8805 | CUST-101 | SKU-NT-101 | 100 | 950 |
| 5 | INV-2026-8809 | CUST-104 | SKU-NT-305 | 20 | 90 |
| 6 | INV-2026-8807 | CUST-101 | SKU-NT-202 | 95 | 350 |
| 7 | INV-2026-8811 | CUST-101 | SKU-NT-512 | 50 | 75 |

**Step 3 — output sheet `Recon`, range `A1:I8`. Exact copy-paste formulas, row 2 (copy down to row 7; row 8 is the totals/check row):**

```excel
A2: =Partner_POS!A2
B2: =Partner_POS!B2
C2: =Partner_POS!C2
D2: =Partner_POS!D2
E2: =Partner_POS!E2
F2: =XLOOKUP($A2,SAP_Master!$A$2:$A$7,SAP_Master!$D$2:$D$7,"MISSING_IN_SAP")
G2: =XLOOKUP($A2,SAP_Master!$A$2:$A$7,SAP_Master!$E$2:$E$7,"MISSING_IN_SAP")
H2: =IF(ISNUMBER($F2),$D2-$F2,"—")
I2: =IF($F2="MISSING_IN_SAP","MISSING_IN_SAP",IF($E2<>$G2,"PRICE_MISMATCH",IF($D2<>$F2,"QTY_MISMATCH","MATCHED")))
D8: =SUM($D$2:$D$7)
F8: =SUM($F$2:$F$7)
H8: =SUM($H$2:$H$7)
I8: =COUNTIF($I$2:$I$7,"MATCHED")&" MATCHED / "&COUNTIF($I$2:$I$7,"PRICE_MISMATCH")&" PRICE / "&COUNTIF($I$2:$I$7,"QTY_MISMATCH")&" QTY / "&COUNTIF($I$2:$I$7,"MISSING_IN_SAP")&" MISSING"
```

How to read row 5 (`INV-2026-8805`): `F5` correctly returns SAP qty `100`, `G5` returns SAP price `950`; `I5` tests `E5<>G5` → `965<>950` → `PRICE_MISMATCH` before quantity is even tested. Row 7 (`INV-2026-8807`): prices agree ($350), `D7<>F7` → `100<>95` → `QTY_MISMATCH`, and `H7 = 100-95 = 5`. Row 4 (`INV-2026-8803`): both `XLOOKUP`s return the text `MISSING_IN_SAP`, `H4` is guarded by `ISNUMBER` so it shows `—` instead of an error, and `I4` branches on the text first — this invoice is flagged missing (its SKU `SKU-NT-999` is also absent from `SAP_Master!C2:C7`, so it fails both the invoice test and the unmapped-SKU test; in production add a SKU-master check column and test it in `I2` before price/qty).

**Exact resulting output — sheet `Recon`, range `A1:I8`:**

| Row | A: Invoice_ID | B: Partner_ID | C: SKU_ID | D: Qty_Claimed | E: Price_Claimed | F: SAP_Qty | G: SAP_Price | H: Qty_Variance | I: Status |
|---:|---|---|---|---:|---:|---:|---:|---:|---|
| 1 | Invoice_ID | Partner_ID | SKU_ID | Qty_Claimed | Price_Claimed | SAP_Qty | SAP_Price | Qty_Variance | Status |
| 2 | INV-2026-8801 | CUST-101 | SKU-NT-101 | 10 | 950 | 10 | 950 | 0 | MATCHED |
| 3 | INV-2026-8802 | CUST-102 | SKU-NT-202 | 5 | 350 | 5 | 350 | 0 | MATCHED |
| 4 | INV-2026-8803 | CUST-103 | SKU-NT-999 | 10 | 900 | MISSING_IN_SAP | MISSING_IN_SAP | — | MISSING_IN_SAP |
| 5 | INV-2026-8805 | CUST-101 | SKU-NT-101 | 100 | 965 | 100 | 950 | 0 | PRICE_MISMATCH |
| 6 | INV-2026-8809 | CUST-104 | SKU-NT-305 | 20 | 90 | 20 | 90 | 0 | MATCHED |
| 7 | INV-2026-8807 | CUST-101 | SKU-NT-202 | 100 | 350 | 95 | 350 | 5 | QTY_MISMATCH |
| 8 | TOTAL | — | — | 245 | — | 230 | — | 5 | 3 MATCHED / 1 PRICE / 1 QTY / 1 MISSING |

Verify row 8 by hand: `D8 = 10+5+10+100+20+100 = 245`; `F8` sums only numbers (`SUM` ignores the `MISSING_IN_SAP` text) `= 10+5+100+20+95 = 230`; the 15-unit gap is exactly the missing invoice's 10 claimed units plus the 5-unit qty variance on row 7. `I8` counts `3 / 1 / 1 / 1` as shown.

**Extending to 3-way (Bible case `PO-2026-441` / `GRN-2026-441` / `INV-2026-8805`):** the lab isolates one variance per row so each flag is teachable. The canonical 3-way case carries *both*: PO 100 × `SKU-NT-101` @ $950 = $95,000; GRN 95 units received (5 damaged); invoice 100 billed @ $965 = $96,500. Approved payable = `95 × $950 = $90,250`; blocked variance = `$96,500 − $90,250 = $6,250` (qty variance $4,750 + price variance on billed qty $1,500). In a live 3-way sheet you add GRN qty/price columns and two more `XLOOKUP`s, and the status formula gains a `QTY_MISMATCH` branch *before* `PRICE_MISMATCH` plus a combined flag — the logic pattern is identical, only the priority order and the extra source change.

**Common interviewer pitfalls / edge cases**

- **Priority order is a business decision:** `I2` tests missing → price → qty. Swap price and qty and row 5 still flags price, but a row wrong on *both* would report `QTY_MISMATCH` instead. Document the order; finance cares, because price variances block payment immediately while qty variances go to goods-receipt investigation.
- **One-directional blindness:** this lab starts from Partner POS, so SAP-only `INV-2026-8811` (row 7 of `SAP_Master`, 50 × `SKU-NT-512` @ $75) never appears in `Recon`. A complete reconciliation runs the reverse `XLOOKUP` (`SAP invoice → Partner_POS`) and flags `MISSING_IN_PARTNER_POS`. Claiming "reconciled" from one direction is the classic interview fail.
- **Text in numeric columns:** `F4`/`G4` contain `"MISSING_IN_SAP"` text inside otherwise numeric columns. `SUM` ignores it (row 8 works), but `AVERAGE`, `MAX` and chart ranges behave differently — guard every downstream formula with the `ISNUMBER` pattern used in `H2`.
- **Floating-point price tests:** `E2<>G2` on currency computed by formulas can flag $0.0000001 differences. Production pattern: `IF(ROUND($E2-$G2,2)<>0,...)` — here prices are literal values, so the exact test is correct and auditable.
- **Duplicate keys poison lookups:** if `INV-2026-8809`'s duplicate batch (§1.3) were still in `Partner_POS`, the lab would show two `MATCHED` rows and overstate claimed qty by 20. Deduplicate in §1, or add `COUNTIF($A$2:$A$7,$A2)>1` → `DUPLICATE` as the first branch of `I2`.
- **Unmapped SKU vs missing invoice are different defects** with the same flag here: `SKU-NT-999` needs master-data onboarding; a missing invoice needs chasing the shipment. Split the flag (`MISSING_SKU` / `MISSING_INVOICE`) the moment the exception volume justifies it.
- Row 8's `—` in `E8`/`G8` is deliberate: summing unit prices across SKUs is meaningless. Total *extensions* (`Qty × Price`) if finance wants an amount, and label them as such.

### 2.5 Section 2 interview checklist

1. "Why `,0` / exact match?" — approximate match on unsorted keys silently returns a wrong row; exact match fails loudly with `#N/A` (§2.1).
2. "Left lookup?" — `VLOOKUP` cannot; use `INDEX`+`MATCH` or `XLOOKUP` (§2.1–2.3).
3. "Insert a column — what breaks?" — `VLOOKUP` col-index shifts silently; `XLOOKUP`/`INDEX`-`MATCH` on named ranges do not (§2.1, §2.3).
4. "`XLOOKUP` not found handling?" — fourth argument `"MISSING_IN_SAP"`, which doubles as the branch test in the status formula (§2.2, §2.4).
5. "2-way lookup?" — nested `MATCH` positions into `INDEX` (§2.3, `Calc!C2`).
6. "Partner says matched, SAP disagrees?" — walk `Recon` row 5: claimed $965 vs SAP $950 → `PRICE_MISMATCH`; row 7: claimed 100 vs SAP 95 → `QTY_MISMATCH`; row 4: `SKU-NT-999`/`INV-2026-8803` → `MISSING_IN_SAP` (§2.4).
7. "Is the file reconciled?" — only after the reverse direction catches SAP-only `INV-2026-8811` (§2.4 pitfalls).

---

## 3. Logical & Tiered Incentive Formulas

Section 2 gave you clean keys and lookups. This section is where money is
decided: which tier a partner lands in, whether a submission breached SLA,
and whether an amount is eligible at all. In a Genpact-style commercial
operations review, the interviewer is not testing whether you can type
`IF`. They are testing whether you can prove, cell by cell, that a rebate
is calculated with the contract rule — not with a plausible-looking shortcut.

### 3.1 The logic toolkit

| Function | Syntax | What it really does | NovaTech use |
| :--- | :--- | :--- | :--- |
| `IF` | `=IF(test, value_if_true, value_if_false)` | One branch only | `=IF($F2>$E2,"Late","On Time")` on Submitted vs Due |
| Nested `IF` | `=IF(c1,v1,IF(c2,v2,v3))` | Branches evaluated top to bottom | Legacy tier logic before `IFS` existed |
| `IFS` | `=IFS(c1,v1,c2,v2,TRUE,v3)` | First true condition wins; needs a `TRUE` catch-all or it returns `#N/A` | Tier assignment (below) |
| `AND` | `=AND(test1,test2,...)` | `TRUE` only if every test is true | Eligibility: sales **and** active flag |
| `OR` | `=OR(test1,test2,...)` | `TRUE` if any test is true | Review flag: late **or** unmapped **or** variance |
| `IFERROR` | `=IFERROR(value, fallback)` | Swallows **any** error in `value` | Expected-miss handling only (see Trap 6) |

Rules that prevent 90% of interview mistakes:

- `IFS` order is logic. Put the highest tier first, or every Gold partner
  will be captured by the Silver test underneath it.
- `AND`/`OR` belong inside `IF` when you need text out:
  `=IF(AND($C2>=50000.01,$B2="Y"),"Eligible","Review")` — note `$B2`
  here is an active-flag style helper; adapt the column to your grid.
  The bare `AND(...)` returns `TRUE`/`FALSE`, not a business label.
- Never nest more than 3–4 `IF`s when `IFS` or a lookup to
  `incentive_tiers` says the same thing. Auditors read flat logic;
  they cannot audit a bracket pyramid at 60,000 rows.
- Prefer a tier table (`incentive_tiers`: T1 Bronze 2%, T2 Silver 4%,
  T3 Gold 6% for program `CIP-2026-Q1`) over hard-coded rates once you
  leave the classroom example. Hard-coded rates are shown below precisely
  so the arithmetic is visible; production workbooks should reference
  the tier table with absolute ranges.

### 3.2 Worked Example 3A — Retroactive vs. Incremental Tiered Rebate

Contract (`CIP-2026-Q1`): Bronze `2.0%` up to `$50,000`, Silver `4.0%`
on `$50,000.01–$100,000`, Gold `6.0%` above `$100,000`. The commercial
trap is that "4% tier" means two opposite things:

- **Retroactive (all-dollar):** the single rate for the tier reached is
  applied to **every** dollar of net sales.
- **Incremental (marginal bracket):** each rate applies only to the
  dollars inside its own bracket.

Partner summary grid (`A1:G6` — header in row 1, five partners in
rows 2–6; the fifth row is Apex **after** its post-payout return):

| A Partner_ID | B Partner_Name | C Net_Eligible_Sales_Q1 | D Tier_Name | E Rebate_Pct | F Retroactive_Rebate | G Incremental_Rebate |
| :--- | :--- | ---: | :--- | ---: | ---: | ---: |
| `CUST-101` | Apex Distributors | 120000 | Gold | 6% | 7200 | 4200 |
| `CUST-102` | Metro Wholesale | 55000 | Silver | 4% | 2200 | 1200 |
| `CUST-103` | Vertex Retail Group | 80000 | Silver | 4% | 3200 | 2200 |
| `CUST-104` | Horizon Tech Solutions | 40000 | Bronze | 2% | 800 | 800 |
| `CUST-101` | Apex-PostReturn | 102500 | Gold | 6% | 6150 | 3150 |

Exact formulas (row 2 shown; fill down to row 6):

```excel
D2  Tier:        =IFS($C2>=100000.01,"Gold",$C2>=50000.01,"Silver",TRUE,"Bronze")
E2  Rebate pct:  =IFS($C2>=100000.01,0.06,$C2>=50000.01,0.04,TRUE,0.02)
F2  Retroactive: =IFS($C2>=100000.01,$C2*0.06,$C2>=50000.01,$C2*0.04,TRUE,$C2*0.02)
                 ' identical result to  =$C2*$E2  once E is correct
G2  Incremental: =MAX(0,MIN($C2,50000)-0)*0.02
                 +MAX(0,MIN($C2,100000)-50000)*0.04
                 +MAX(0,$C2-100000)*0.06
```

Resulting output table (values in `A1:G6` after calculation):

| A Partner_ID | B Partner_Name | C Net_Eligible_Sales_Q1 | D Tier_Name | E Rebate_Pct | F Retroactive_Rebate | G Incremental_Rebate |
| :--- | :--- | ---: | :--- | :---: | ---: | ---: |
| `CUST-101` | Apex Distributors | $120,000.00 | Gold | 6.0% | $7,200.00 | $4,200.00 |
| `CUST-102` | Metro Wholesale | $55,000.00 | Silver | 4.0% | $2,200.00 | $1,200.00 |
| `CUST-103` | Vertex Retail Group | $80,000.00 | Silver | 4.0% | $3,200.00 | $2,200.00 |
| `CUST-104` | Horizon Tech Solutions | $40,000.00 | Bronze | 2.0% | $800.00 | $800.00 |
| `CUST-101` | Apex-PostReturn | $102,500.00 | Gold | 6.0% | $6,150.00 | $3,150.00 |

Proof for Apex, row 2, both ways — this is the number interviewers check:

```text
Retroactive:   $120,000 × 6.0%                                            = $7,200.00
Incremental:   ($50,000 × 2.0%) + ($50,000 × 4.0%) + ($20,000 × 6.0%)
             = $1,000 + $2,000 + $1,200                                   = $4,200.00
               Effective incremental rate = $4,200 / $120,000 = 3.5%
               Rule-misapplication risk   = $7,200 − $4,200 = $3,000.00
```

Compressed equivalent you may see in senior analysts' workbooks:

```excel
G2 =SUMPRODUCT(($C2>{0,50000,100000})*($C2-{0,50000,100000})*{0.02,0.02,0.02})
```

Why `{0.02,0.02,0.02}` is **not** a typo: those are cumulative rate
*steps* (+2pp at each threshold), so Apex gives
`$120,000×2% + $70,000×2% + $20,000×2% = $2,400 + $1,400 + $400 = $4,200`.
The boolean factor zeroes brackets the partner has not reached. Use the
expanded `MAX(0,MIN(...))` version in client-facing files — an auditor
can trace it; the compressed version needs this paragraph to survive.

Edge cases to state out loud in an interview:

- Exactly `$50,000.00` is Bronze (T1 max); `$50,000.01` starts Silver.
  That is why the tests use `>=50000.01`, not a casual `>=50000`.
- Horizon ($40,000) is the control row: retroactive = incremental = $800.
  If your two formulas differ on a Bronze-only partner, one is wrong.
- Apex-PostReturn ($102,500) is Case A clawback arithmetic: revised
  retroactive entitlement `$102,500 × 6% = $6,150`, so clawback due is
  `$7,200 − $6,150 = $1,050`. Metro's tier-drop case ($55,000 → $45,000,
  $2,200 → $900, clawback $1,300) is why **recalculate the tier after
  returns** instead of clawing back `rate × return amount`.
- Negative or zero net sales: every `MAX(0,...)` term is 0, and `IFS`
  falls to Bronze `2%` on a non-positive base — add an explicit
  `IF($C2<=0,0,...)` guard in production before paying anyone.

### 3.3 Worked Example 3B — SUMIFS, COUNTIFS, AVERAGEIFS

Transaction grid (`A1:F8`, 7 rows). `Line_Amount_USD` is **signed**:
`SALE` positive, `RETURN` negative — so netting is plain addition and
nobody has to remember which rows to subtract.

| A Partner_ID | B SKU_ID | C Tx_Type | D Line_Amount_USD | E Due_Date | F Submitted_Date |
| :--- | :--- | :--- | ---: | :--- | :--- |
| `CUST-101` | `SKU-NT-101` | SALE | 9500 | 2026-02-05 | 2026-02-04 |
| `CUST-101` | `SKU-NT-202` | SALE | 3500 | 2026-02-05 | 2026-02-05 |
| `CUST-101` | `SKU-NT-202` | RETURN | -1750 | 2026-02-05 | 2026-02-05 |
| `CUST-101` | `SKU-NT-999` | SALE | 9000 | 2026-02-05 | 2026-02-04 |
| `CUST-102` | `SKU-NT-202` | SALE | 7000 | 2026-03-05 | 2026-03-08 |
| `CUST-102` | `SKU-NT-409` | RETURN | -440 | 2026-03-05 | 2026-03-08 |
| `CUST-103` | `SKU-NT-202` | SALE | 10500 | 2026-03-05 | 2026-03-04 |

Note row 5: `SKU-NT-999` is the unmapped SKU (pack-UoM trap from the raw
POS batch). It looks like sales; contractually it is not eligible sales.

**1) Net Eligible Sales for CUST-101, excluding unmapped SKUs:**

```excel
=SUMIFS($D$2:$D$8,$A$2:$A$8,"CUST-101",$B$2:$B$8,"<>SKU-NT-999")
' 9500 + 3500 + (-1750) = 11250        ->  $11,250.00
```

Including the unmapped row would overstate eligibility at `$20,250`.
Production warning: `"<>SKU-NT-999"` excludes only the one bad SKU you
already found. The auditable version adds an `Eligible_Flag` from
`product_master` (Section 2 lookup) and sums `Eligible_Flag="Y"` — that
excludes `SKU-NT-888`, `SKU-NT-000`, and next quarter's new typo too,
without editing the formula.

**2) Late SLA submissions for Metro Wholesale (`Submitted > Due`):**

Pairwise row-by-row date comparison is the one job `COUNTIFS` cannot do
natively — its criteria cannot compare two columns against each other.
The correct general formula is a `SUMPRODUCT` (see Trap 7 for `--`):

```excel
=SUMPRODUCT(--($A$2:$A$8="CUST-102"),--($F$2:$F$8>$E$2:$E$8))
' Rows 6 and 7: 2026-03-08 > 2026-03-05  ->  2
```

If every Metro row in scope shares one contractual due date, the
`COUNTIFS` form is legitimate and reads better:

```excel
=COUNTIFS($A$2:$A$8,"CUST-102",$F$2:$F$8,">"&DATE(2026,3,5))   ' -> 2
```

Saying which form you chose and why is worth more than the count.

**3) Average Order Value, `SKU-NT-202` SALE rows only:**

```excel
=AVERAGEIFS($D$2:$D$8,$B$2:$B$8,"SKU-NT-202",$C$2:$C$8,"SALE")
' (3500 + 7000 + 10500) / 3 = 7000        ->  $7,000.00
```

The `RETURN` row (-1750) is excluded by the `Tx_Type` criterion, not by
signed-netting tricks. If no row matched, `AVERAGEIFS` returns
`#DIV/0!` — guard with `IFERROR(...,0)` **only** where zero is a
meaningful business answer ("no SALE rows, no AOV"), and say so.

Output summary for Example 3B:

| Measure | Formula family | Result |
| :--- | :--- | ---: |
| Net Eligible Sales, `CUST-101` excl. unmapped | `SUMIFS` | $11,250.00 |
| Late SLA submissions, Metro Wholesale | `SUMPRODUCT` / `COUNTIFS` | 2 |
| Avg Order Value, `SKU-NT-202` SALE | `AVERAGEIFS` | $7,000.00 |

---

## 4. Analysis, Governance & Reporting

A correct cell that nobody can refresh, filter, or trust is not a report.
This section turns the grids above into a governed monthly pack:
PivotTables for analysis, conditional formatting for exceptions, and
data validation so next month's raw batch cannot break this month's math.

### 4.1 PivotTables — grouping, calculated fields, slicers

Build the PivotTable on the cleaned transaction table (structured
Table name, e.g. `pos_clean`), not on a hand-picked range that silently
ends at row 500 when the batch grows to 60,000 rows.

Prerequisite helpers (add beside the `A1:F8` grid, columns G:H):
slicers need real fields, and `Region`/`Partner_Tier` live in
`customer_master`, not in the POS file:

```excel
G2 Region:        =XLOOKUP($A2,customer_master!$A:$A,customer_master!$D:$D)
H2 Partner_Tier:  =XLOOKUP($A2,customer_master!$A:$A,customer_master!$C:$C)
```

**Grouping dates by Month/Quarter:** drag `Submitted_Date` to Rows,
right-click a date → **Group** → check **Months** and **Quarters**
(and uncheck Days/Years). Excel creates `Submitted_Date` plus
Month/Quarter fields; January–March collapse into Q1 2026 exactly as
the `CIP-2026-Q1` program window expects. Use `Tx_Date` for sales
period and `Submitted_Date` for SLA behaviour — mixing them is a
classic audit finding.

**Calculated Field — Effective Rebate %:** PivotTable Analyze →
Fields, Items & Sets → Calculated Field:

```text
Name:    Effective_Rebate_Pct
Formula: =IF(Net_Sales=0,0,Rebate_Paid/Net_Sales)     Format: Percentage, 2dp
```

Two facts to volunteer before the interviewer asks: (1) a Pivot
calculated field computes **after** aggregation — it is
`SUM(Rebate_Paid)/SUM(Net_Sales)` per group, never an average of row
percentages; (2) field names in the formula are Pivot field names
(no sheet references, no `$`). Apex at the summary level reads
`$7,200/$120,000 = 6.00%` retroactive, or `$4,200/$120,000 = 3.50%`
incremental — the field makes the rule-misapplication risk visible
instead of hiding it in a cell someone typed over.

**Slicers:** PivotTable Analyze → Insert Slicer → tick `Region` and
`Partner_Tier`. Now "South + Tier-2 Regional" isolates Metro Wholesale
and exposes its late submissions and tier-drop clawback in one click.
Connect each slicer to all related Pivots (Slicer tab → Report
Connections) so the pack stays internally consistent, and never filter
the source rows by hand — hand-filters are invisible in the file and
destroy reproducibility.

### 4.2 Conditional Formatting — formula rules, not cell-value guesses

Use **Use a formula to determine which cells to format**, applied to
the body range with the anchor on the first data row. Relative rows
then roll down the grid correctly.

SLA breach highlight on the Example 3B grid (apply to `$A$2:$F$8`,
fill = light red, font = dark red):

```excel
=$F2>$E2
```

`F` is Submitted_Date, `E` is Due_Date. Rows 6–7 (Metro, 2026-03-08 >
2026-03-05) light up; row 3 submitted exactly on the 5th stays white —
"on the due date" is on time, an interview detail worth stating.

Variance review on a reconciliation grid where column G is
`Variance_USD` (= Claimed − Approved; apply to `$G$2:$G$8`, fill =
amber). Vertex's overclaimed chargeback is the live example: claimed
`$280` vs approved `$300` contract on `SKU-NT-202` puts a $2,000
variance in this column:

```excel
=ABS($G2)>500
```

`ABS` matters: a −$2,000 short-pay and a +$2,000 overclaim are both
review items. Governance notes: keep the threshold (`500`) in a named
input cell in production (`=ABS($G2)>$K$1`) instead of burying it in
the rule, and use formula rules only — "Cell Value greater than 500"
silently formats the wrong column when the sheet is re-sorted.

### 4.3 Data Validation guardrails

Validation is your cheapest control against next month's messy batch.
Set it on the **input** sheet, then lock formula sheets.

| Field | Setting | Exact configuration |
| :--- | :--- | :--- |
| `SKU_ID` (dropdown) | List | Source: `=product_master!$A$2:$A$6` — the five master SKUs `SKU-NT-101` … `SKU-NT-512`; `SKU-NT-999` cannot be typed in |
| `Tx_Date` / `Submitted_Date` | Date, between | `2026-01-01` and `2026-03-31` (Q1 window; enter as dates, not text `"01/03/2026"`) |
| `Reported_Qty` | Whole number, greater than | `0` (i.e. integer `>= 1`); returns go in `Tx_Type=RETURN` with signed amount logic, never negative qty typed freehand |

For each rule, on the Error Alert tab choose **Stop** style with a
business message ("Enter a master SKU from product_master — unmapped
SKUs are excluded from eligibility"), and on Input Message explain the
format once. Then Data → Data Tools → **Circle Invalid Data** after
each paste — pasting a raw vendor file bypasses validation by design,
and circling invalids is how you prove you checked anyway. Validation
plus the eligibility flag (3.3) is defence in depth: validation stops
typos at entry, the flag excludes anything that still slips through.

Reporting governance checklist for the monthly pack: source is a
structured Table (range grows itself), Pivot cache refreshed with
Refresh All before distribution, slicer selections screenshotted or
reset to "All" on the issued copy, thresholds and tier rates on a
named Assumptions block, and every formula cell locked while inputs
stay unlocked. If a reviewer cannot re-perform your Apex $7,200 /
$4,200 split from the workbook alone, it is not finished.

---

## 5. 10 Rapid-Fire Excel Interview Questions & Trap Scenarios

**Q1. `#N/A` vs `#VALUE!` vs `#REF!` vs `#NAME?` vs `#DIV/0!` — tell them apart.**
`#N/A` = lookup found nothing (missing key, no `IFS` branch matched).
`#VALUE!` = wrong type/shape (text in arithmetic, mismatched `SUMIFS`
range sizes — Q4). `#REF!` = a reference points at a deleted row,
sheet, or column; the formula is structurally broken, not a data issue.
`#NAME?` = unrecognised name — misspelled function (`SUMIFSS`) or a
deleted named range. `#DIV/0!` = division by zero or empty average
(`AVERAGEIFS` with no matches). Interview line: *"Error type tells me
whether to fix the data, the types, or the formula structure."*

**Q2. `VLOOKUP` returns `#N/A` but the IDs look identical. Why?**
They are not identical. Trailing spaces (`"CUST-101 "`), case variants
from `"  metro   wholesale "`, text `"101"` vs number `101`, and hidden
non-breaking characters all fail an exact match while looking fine on
screen. Fix at source: `TRIM`, `UPPER`/`CLEAN` during conditioning,
and match types consistently (`--A2` or `VALUE` to coerce numbers).
State the check: `=EXACT(A2,B2)` and `=LEN(A2)` expose the invisible.

**Q3. What goes wrong with `VLOOKUP(...,TRUE)` on an unsorted table?**
Approximate match assumes the first column is sorted ascending and
binary-searches it. On an unsorted partner list it returns the wrong
row's price or `#N/A` — **silently**, with no error to warn you. Use
`FALSE` (exact) for ID lookups. `TRUE` is legitimate only for genuine
band lookups (tier thresholds) on a deliberately sorted threshold
table — and then you must say "sorted ascending" out loud.

**Q4. `SUMIFS` throws `#VALUE!`. First suspect?**
Range-size mismatch: sum range and every criteria range must be
identical dimensions. `=SUMIFS(D2:D8,A2:A6,"CUST-101")` is `#VALUE!`
because `D2:D8` is 7 rows and `A2:A6` is 5. In structured Tables this
class of error mostly disappears, which is exactly why governance
Section 4 insists on Tables over fixed ranges on growing batches.

**Q5. `COUNT` vs `COUNTA` vs `COUNTBLANK` on this data?**
`COUNT` counts numbers only; `COUNTA` counts non-empty cells of any
type; `COUNTBLANK` counts empties (including `""` formula results).
On the `SKU_ID` text column of Example 3B: `COUNT = 0`,
`COUNTA = 7`, `COUNTBLANK = 0`. On a numeric qty column with one blank:
`COUNT` excludes the text/blank, `COUNTA` includes it. Answering with
the SKU column is the trap — the interviewer wants to hear the
numeric/text distinction, not three definitions.

**Q6. Is wrapping everything in `IFERROR` good practice?**
No — blanket `IFERROR(VLOOKUP(...),0)` converts every bug (text qty
`#VALUE!`, deleted sheet `#REF!`, wrong column `#N/A`) into a confident
looking zero, and zeroes then flow into rebate totals. Reserve it for
the one expected failure: a genuinely absent SAP invoice correctly
labelled `"MISSING_IN_SAP"`. Paired control: a separate
`=SUMPRODUCT(--ISNA(...))` count of misses on the control sheet, so
the fallback population is always quantified and reviewable.

**Q7. `SUMPRODUCT` vs array formulas, and what does `--` do?**
Comparisons return `TRUE`/`FALSE`; arithmetic needs `1`/`0`. The
double unary `--` coerces booleans to numbers
(`--(A2:A8="CUST-102")` → 1/0 array), so `SUMPRODUCT` can multiply
and sum conditions pairwise — the late-SLA formula in 3.3.
`SUMPRODUCT` evaluates arrays natively: no Ctrl+Shift+Enter legacy
array entry, no accidental non-array result. Single `--` (−1 × −1)
is the idiom; `*1` and `N()` also coerce but read worse.

**Q8. Absolute, mixed, and relative references when dragging a reconciliation?**
`A2` relative moves both ways; `$A$2` absolute never moves; `$A2`
locks the column (drag across columns, row follows); `A$2` locks the
row (drag down rows, column follows). Reconciliation pattern:
lookup table locked absolute (`product_master!$A$2:$A$6`), threshold
locked mixed/absolute (`$K$1`), row's own keys relative (`$A2`).
Dragging `$A2` across a 12-column month layout without the `$` on the
row number is how February quietly starts reading March's due dates.

**Q9. Why does a 60,000-row workbook crawl with `OFFSET`/`INDIRECT`/`TODAY`?**
They are **volatile**: Excel recalculates them on every change,
anywhere, regardless of whether their inputs moved. `TODAY()` in a
per-row SLA flag forces 60k date recalcs per keystroke; `INDIRECT`
additionally defeats precedents tracing and the calculation chain.
Replacements: `INDEX` instead of `OFFSET`, direct references instead
of `INDIRECT`, and a single Assumptions `Extract_Date =DATE(2026,3,31)`
referenced everywhere instead of per-row `TODAY()`. Mentioning
Calculation Options → Automatic except for data tables is a plus.

**Q10. PivotTable shows last month's values / deleted items still in the dropdown. Fix?**
Two separate faults. Stale values: the Pivot cache was never refreshed
— right-click → Refresh (or Refresh All) after the source Table grows;
check the source is a structured Table or the range includes new rows.
Ghost items: Excel retains deleted source items in the cache by
default — PivotTable Options → Data → "Number of items to retain when
refreshing the PivotTable" → **None**, then Refresh; clearing the
cache (or rebuilding the Pivot) removes them. Interview line:
*"Refresh fixes values; retention settings fix ghost items — they are
not the same setting."*

---

## Module 2 Summary

You can now: drive tiered incentives with `IFS` and prove the
retroactive `$7,200` vs incremental `$4,200` split on Apex's $120,000;
aggregate eligibility with `SUMIFS`/`COUNTIFS`/`AVERAGEIFS` while
correctly handling signed returns and unmapped SKUs; build grouped,
slicer-driven PivotTables with an auditable calculated field; highlight
SLA breaches (`=$F2>$E2`) and material variances (`=ABS($G2)>500`)
with formula rules; guard inputs with master-data dropdowns, date
windows, and whole-number validation; and diagnose all five Excel
errors plus the ten traps above without masking real bugs in `IFERROR`.

Next module moves the same questions into SQL, where the tier logic,
eligibility flags, and 3-way match checks become set-based queries
over `sap_invoices` and `partner_pos_submissions` — and where the
Excel answers in this module become your cross-check totals.

---

**Navigation:** [← Module 1: Domain & Lifecycles](./01_Domain_and_Lifecycles.md) | [🏠 Index & Study Plan](./00_INDEX_AND_STUDY_PLAN.md) | [Next: Module 3 — SQL Mastery →](./03_SQL_Mastery.md)
