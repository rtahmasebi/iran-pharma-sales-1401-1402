-- Raw layer: both Excel sheets loaded as they are, every column as text.
-- Cleaning is done later in staging, so this table always matches the file.
-- Run from the repo root:  psql -d pharma -f sql/01_raw_load.sql

create schema if not exists raw;
create schema if not exists ref;
create schema if not exists stg;
create schema if not exists core;
create schema if not exists analytics;

drop table if exists raw.pharma_sales cascade;

create table raw.pharma_sales (
    source_year          smallint not null,   -- sheet name, 1401 or 1402
    source_row           integer  not null,   -- row number in the sheet
    manufacturer_name    text,
    supplier_name        text,
    brand_owner_name     text,
    distributor_name     text,
    irc                  text,                -- product registration code, can start with 0
    manufacturer_country text,
    brand_name_fa        text,
    brand_name_en        text,
    generic_name         text,
    active_ingredient    text,
    sales_packs          text,
    units_per_pack       text,
    sales_units          text,
    sales_value_rial     text,
    generic_code         text,
    otc_flag             text,
    biologic_flag        text,
    registration_type    text,
    origin_type          text,
    atc_code             text,
    primary key (source_year, source_row)
);

\copy raw.pharma_sales from 'data/csv/pharma_sales_1401.csv' with (format csv, header true, encoding 'UTF8')
\copy raw.pharma_sales from 'data/csv/pharma_sales_1402.csv' with (format csv, header true, encoding 'UTF8')

-- should be 56,627 and 64,770 rows, same as the Excel sheets
select source_year, count(*) as row_count
from raw.pharma_sales
group by source_year
order by source_year;
