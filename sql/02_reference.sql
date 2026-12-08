-- Reference tables. Both come from small csv files in data/seeds that I keep by hand.

-- ATC level 1 groups (first letter of the ATC code), plus U for rows without a code
drop table if exists ref.atc_level1 cascade;
create table ref.atc_level1 (
    atc_l1_code       char(1) primary key,
    atc_l1_name       text not null,
    atc_l1_short_name text not null
);
\copy ref.atc_level1 from 'data/seeds/atc_level1.csv' with (format csv, header true, encoding 'UTF8')

-- Company names that changed between the two files.
-- source_name is the 1401 spelling, canonical_name is the 1402 spelling that I keep.
-- A product keeps its IRC when the company is renamed, so I matched names by the
-- IRCs they have in common: shared_irc_pct is the share of the old name's IRCs
-- that show up under the new name in 1402.
drop table if exists ref.company_alias cascade;
create table ref.company_alias (
    entity_type    text not null check (entity_type in ('supplier', 'distributor')),
    source_name    text not null,
    canonical_name text not null,
    shared_irc_pct numeric,
    confidence     text,
    note           text,
    primary key (entity_type, source_name)
);
\copy ref.company_alias from 'data/seeds/company_alias.csv' with (format csv, header true, encoding 'UTF8')

select entity_type, count(*) as pairs
from ref.company_alias
group by entity_type;
