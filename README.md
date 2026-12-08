# Iran pharma sales, 1401 vs 1402

Data analytics assignment. The public pharma statistics (Darou-nameh) of 1401 and 1402 are loaded into PostgreSQL, the 10 questions are answered with SQL, and every answer has a chart in a Power BI report.

![overview page](visuals/report-pages/page1_overview.png)

## Main result

Sales value grew 53.8% (from 106.3 to 163.5 hemmat) but the number of units sold went down 6.4% (from 57.61 to 53.94 billion). So the market got bigger in money, not in volume.

I show money in hemmat because that is how these amounts are normally said in Iran. 1 hemmat = 1,000 billion toman = 10,000 billion rial. The database and the query results stay in rial as in the source file.

## Answers

| Q | Question | Answer | SQL | Chart |
|---|----------|--------|-----|-------|
| 1 | Sales volume and value per year | 1401: 106.3 hemmat, 57.61 billion units. 1402: 163.5 hemmat, 53.94 billion units | [q01](sql/questions/q01_sales_per_year.sql) | [chart](visuals/q01_sales_per_year.png) |
| 2 | Growth of sales value | +53.8% (+57.2 hemmat) | [q02](sql/questions/q02_value_growth_rate.sql) | [chart](visuals/q02_value_growth.png) |
| 3 | Growth of sales volume | -6.4% (-3.67 billion units) | [q03](sql/questions/q03_volume_growth_rate.sql) | [chart](visuals/q03_volume_growth.png) |
| 4 | Top 10 suppliers by value in 1402, change vs 1401 | 9 of the 10 grew. #3 has the biggest jump (+194%), only #8 is down (-1.6%) | [q04](sql/questions/q04_top10_suppliers_by_value.sql) | [chart](visuals/q04_top10_suppliers_by_value.png) |
| 5 | Volume of the same suppliers, same order | #3 and #4 sell very few units for their value. 4 of the 10 sold fewer units than in 1401 | [q05](sql/questions/q05_top10_suppliers_volume.sql) | [chart](visuals/q05_top10_suppliers_volume.png) |
| 6 | Top 10 distributors by volume in 1402, change vs 1401 | 6 of the 10 sold fewer units. The top 3 lost 14% to 20% | [q06](sql/questions/q06_top10_distributors_by_volume.sql) | [chart](visuals/q06_top10_distributors_by_volume.png) |
| 7 | Value of the same distributors, same order | All 10 grew in value, between +21% and +64% | [q07](sql/questions/q07_top10_distributors_value.sql) | [chart](visuals/q07_top10_distributors_value.png) |
| 8 | Value and volume per ATC level 1 group | Value is up in all 14 groups, volume is down in 11 of them | [q08](sql/questions/q08_sales_by_atc_level1.sql) | [chart](visuals/q08_sales_by_atc_level1.png) |
| 9 | Share of each ATC level 1 group (100% stacked) | Group L (oncology and immunology) went from 9.9% to 12.2% of value with only 0.7% of units | [q09](sql/questions/q09_atc_share_of_total.sql) | [chart](visuals/q09_atc_share_of_total.png) |
| 10 | Value and volume by OTC status | The file has an OTC flag, so I used it. OTC is 21% of units and 11% of value. OTC value grew 30%, prescription value 57%. What I would do without the flag is [here](#q10-if-there-was-no-otc-flag) | [q10](sql/questions/q10_sales_by_otc_status.sql) | [values](visuals/q10_otc_status_yoy.png), [share](visuals/q10_otc_share.png) |

The full output of each query is in [results](results) as csv.

The report pages: [overview](visuals/report-pages/page1_overview.png), [suppliers](visuals/report-pages/page2_suppliers.png), [distributors](visuals/report-pages/page3_distributors.png), [ATC groups](visuals/report-pages/page4_atc_groups.png), [ATC share](visuals/report-pages/page5_atc_share.png), [OTC](visuals/report-pages/page6_otc_status.png). All pages in one file: [PharmaSales_report.pdf](visuals/PharmaSales_report.pdf).

About the numbering: the assignment text counts the questions from 1 to 11 and one number is empty. I numbered them 1 to 10. This also fits the references inside the questions ("the order from Q4", "from Q6").

## What is in the repo

```
data/raw        the Excel file as I downloaded it
data/seeds      two small csv files I made: company name pairs and ATC group names
etl             excel to csv, and run_all.ps1 which builds everything
sql             01 to 06 build the database
sql/questions   one file per question
results         output of each question (csv)
db              pharma_dump.sql, full dump of the database
powerbi         the Power BI project
visuals         one image per question, the report pages, and the report as pdf
```

## Data model

The data is the official pharma statistics (آمارنامه دارویی) for 1401 and 1402, downloaded as Excel from the [public dashboard](https://newpublicbi.fda.gov.ir/radar/#/dashboard/reports/%D8%B9%D9%85%D9%88%D9%85%DB%8C/1388526f-9d9d-4af2-b94a-b6bd79adee3e) of the Iran Food and Drug Organization (Ministry of Health). The file is in [data/raw](data/raw) and has one sheet per year (56,627 rows for 1401 and 64,770 for 1402). One row is one product (IRC) sold by one distributor in that year, with packs, units and sales value at consumer price.

I split the database into schemas:

| Schema | What is in it |
|--------|---------------|
| raw | `pharma_sales`: the two sheets as text, plus the year and the Excel row number |
| ref | `company_alias` and `atc_level1`, loaded from data/seeds |
| stg | `sales`: types fixed, names cleaned and unified, the word شرکت removed from company names, missing ATC codes filled, flags for odd rows |
| core | star schema: `fact_sales` with `dim_product`, `dim_supplier`, `dim_distributor`, `dim_atc_level1` |
| analytics | one view per question. Power BI reads only these views |

```
              dim_supplier     dim_distributor
                     \             /
 dim_atc_level1 ---- fact_sales ---- dim_product
```

The grain of the fact table is year + product + distributor, and that is also its primary key. If a source row was duplicated the load would fail.

Two checks run inside the scripts. Staging must have the same number of rows as raw, and the fact table must give the same total value and units as raw for each year (1,062,507,886,955,704 rial for 1401 and 1,634,538,034,537,490 rial for 1402). Both pass.

All the logic is in SQL. The Power BI file only imports the finished views and draws them, there are no measures in it.

## Problems in the data and what I did

| Problem | How big | What I did |
|---------|---------|------------|
| Same company written differently in the two years | suppliers: 4.9% of 1401 value, distributors: 31.6% of 1401 value | mapped with `ref.company_alias`, see below |
| ATC code empty | 832 rows of 1401 (1.9% of value) | filled from other rows with the same generic code (803 rows), then the same active ingredient (23 rows). 6 rows are left and go to group "U - Unclassified" |
| ATC code in lower case (l03aa13) | 716 rows | upper case |
| Negative, zero or empty amounts | 25 rows, less than 0.001% of value | kept and flagged, I assume they are returns or corrections |
| Units not equal to packs x units per pack | 380 rows | kept the units of the source |
| Arabic and Persian yeh / kaf mixed, half-spaces, double spaces in names | everywhere | cleaned with `stg.clean_name()` before comparing names |
| Some company names have the word شرکت in them and some do not | 10 distributor names and 1 manufacturer name | removed with `stg.drop_company_word()`. Every name in these columns is a company, so the word adds nothing. No two companies became the same name because of this |
| OTC flag of a product differs between the years | 18 products | used the flag of each year as it is |

The exact numbers per year are in the view `analytics.data_quality_report` ([csv](results/data_quality_report.csv)).

### The company names

This was the part that took the most time. Questions 4 to 7 compare companies between the two years, but the two sheets do not always use the same name for a company. If I use the names as they are, the 4th biggest supplier of 1402 (7.15 hemmat) has zero sales in 1401, and the same happens for the 8th and 9th distributors. The assignment says a company that is not in 1401 counts as zero, so this wrong result even looks normal. But these are old companies with a slightly different name, for example "رازی" in 1401 and "پخش رازی" in 1402.

To find out which names are really the same company I did not trust the name itself. I looked at the products: an IRC stays the same when the company is renamed. For every pair I accepted, the old name exists only in 1401 and the new name only in 1402. In 19 of the 21 pairs the two names share 62% to 87% of their IRCs. The other 2 pairs are weaker (one is based on the name only, one shares 50%) and I marked them as medium.

All 21 pairs (17 distributors, 4 suppliers) are in [company_alias.csv](data/seeds/company_alias.csv). I keep the 1402 spelling (without the word شرکت). The last two queries in [06_data_quality_report.sql](sql/06_data_quality_report.sql) show the top 10 without this fix.

Where I was not sure I left the names separate, and small distributors that exist in only one year are treated as real new or closed companies.

## Q10 if there was no OTC flag

The file has an OTC column and I used it as it is. The question also asks how I would identify OTC products if the column was not there, so this is my answer.

OTC is a legal status of a medicine. It can not be calculated from the sales numbers, it has to come from a list outside the file. So the real question is at which level I attach that list to the data. Because this file does have the flag, I could check each idea against it. The queries are at the end of [q10](sql/questions/q10_sales_by_otc_status.sql).

1. First choice: take the list of non-prescription medicines of the Food and Drug Organization and join it to the products by generic code. The generic code is the right level because it already includes the form and the strength. In this file only 9 of the 2,329 generic codes have both OTC and prescription rows, and they are 0.1% of sales value. So a list at generic code level would reproduce the flag almost exactly.
2. If the list has only names and no codes: match by active ingredient together with the dosage form. The ingredient alone is not enough. 37 of the 1,092 ingredients are OTC in one form and prescription in another, and they are 10.3% of sales value. For example acetaminophen tablets, syrups and suppositories are OTC but the acetaminophen injection is not.
3. If there is no list at all: build one by hand from the usual self-medication products, which are also the biggest OTC products in this file (acetaminophen, ibuprofen, cold preparations, ASA, antihistamines, antacids, vitamins, skin antiseptics), and treat everything else as prescription.
4. I would not use ATC level 1 as the rule. 84% of OTC value is in four groups (R, N, A, M), but even in R, the group with the most OTC, only 49% of the value is OTC. ATC is still useful to narrow the search: groups H, J, L and V have no OTC product at all.

With any of these I would say clearly in the results that the OTC status is an estimate, and check the biggest products by hand, because a small number of products decide most of the total.

## Assumptions

- Sales value is the column "فروش ریالی مصرف کننده" (consumer price, rial). Charts show hemmat (1 hemmat = 10,000 billion rial), the tables and csv files are in rial.
- Sales volume is the column "فروش عددی" (number of units like tablets or vials), not the number of packs.
- Supplier is "نام شرکت تامین کننده" and distributor is "توزیع کننده".
- ATC level 1 is the first letter of the ATC code (B05XA03 is group B).
- OTC status comes from the OTC column of the file (1 = OTC, 0 = prescription). The column is filled in every row of both years.
- A company with no sales in 1401 has 0 for 1401. Its growth is shown as "new" and not as a percent.
- Values are nominal, I did not adjust for inflation.

## How to run

You need PostgreSQL (14 or newer), Python 3 with openpyxl, and Power BI Desktop with the Deneb visual.

Restore the dump:

```
createdb pharma
psql -d pharma -f db/pharma_dump.sql
```

Or build it again from the Excel file (PowerShell, from the repo folder):

```
createdb pharma
powershell -ExecutionPolicy Bypass -File etl\run_all.ps1
```

Then open `powerbi/PharmaSales.pbip` and press Refresh. The server and database names are two parameters in the file (`localhost` and `pharma` by default).

## Tools

PostgreSQL 17, Python (openpyxl), Power BI Desktop, Deneb (Vega).
