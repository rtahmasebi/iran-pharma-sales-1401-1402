# Step 1: read the Excel file and write one csv per year into data/csv.
# Values are copied as they are, all cleaning is done later in SQL.
#
#   python etl/01_excel_to_csv.py

import csv
from pathlib import Path

from openpyxl import load_workbook

root = Path(__file__).resolve().parent.parent
xlsx_file = root / "data" / "raw" / "Darouname1401-1402.xlsx"
out_dir = root / "data" / "csv"

# header in the sheet -> column name in raw.pharma_sales (same order as the sheet)
columns = {
    "نام شرکت تولید کننده": "manufacturer_name",
    "نام شرکت تامین کننده": "supplier_name",
    "نام صاحب برند": "brand_owner_name",
    "توزیع کننده": "distributor_name",
    "IRC": "irc",
    "کشور تولید کننده": "manufacturer_country",
    "نام برند": "brand_name_fa",
    "نام لاتین برند": "brand_name_en",
    "نام ژنریک": "generic_name",
    "نام ماده موثره": "active_ingredient",
    "تعداد فروش (بسته)": "sales_packs",
    "تعداد در بسته": "units_per_pack",
    "فروش عددی": "sales_units",
    "فروش ریالی مصرف کننده": "sales_value_rial",
    "کد ژنریک": "generic_code",
    "OTC": "otc_flag",
    "بیولوژیک": "biologic_flag",
    "ثبتی/فوریتی": "registration_type",
    "تولیدی/وارداتی": "origin_type",
    "ATC Code": "atc_code",
}


def as_text(value):
    if value is None:
        return ""
    # openpyxl gives 12.0 for a cell that shows 12
    if isinstance(value, float) and value.is_integer():
        return str(int(value))
    return str(value)


def export_sheet(wb, year):
    headers = [" ".join(h.split()) for h in columns]
    n = len(columns)
    out_file = out_dir / f"pharma_sales_{year}.csv"
    found_header = False
    count = 0

    with open(out_file, "w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["source_year", "source_row"] + list(columns.values()))

        for row_no, row in enumerate(wb[year].iter_rows(values_only=True), start=1):
            cells = [as_text(v) for v in row[:n]]
            cells += [""] * (n - len(cells))

            # there is a title line above the real header, skip until the header shows up
            if not found_header:
                if [" ".join(c.split()) for c in cells] == headers:
                    found_header = True
                continue

            if not any(c.strip() for c in cells):
                continue
            writer.writerow([year, row_no] + cells)
            count += 1

    if not found_header:
        raise SystemExit(f"header row not found in sheet {year}")
    return count


out_dir.mkdir(parents=True, exist_ok=True)
wb = load_workbook(xlsx_file, read_only=True, data_only=True)
for year in ("1401", "1402"):
    print(year, export_sheet(wb, year), "rows")
