-- Q4: top 10 suppliers by sales value in 1402, compared with 1401
-- A supplier that did not sell in 1401 has value_1401 = 0. Its growth is null,
-- because a percentage on top of zero means nothing.
create or replace view analytics.q04_top10_suppliers_by_value as
select
    row_number() over (order by value_1402 desc) as supplier_rank,
    supplier_key,
    supplier_name,
    value_1401,
    value_1402,
    value_1402 - value_1401 as value_change,
    round(100.0 * (value_1402 - value_1401) / nullif(value_1401, 0), 1) as value_growth_pct
from analytics.v_supplier_yoy
order by value_1402 desc
limit 10;

select * from analytics.q04_top10_suppliers_by_value order by supplier_rank;
