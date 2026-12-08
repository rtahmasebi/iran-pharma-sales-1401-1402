-- Q5: sales volume of the same 10 suppliers, in the Q4 order
-- reads the list from the Q4 view so both always show the same companies
create or replace view analytics.q05_top10_suppliers_volume as
select
    t.supplier_rank,
    t.supplier_name,
    y.units_1401,
    y.units_1402,
    y.units_1402 - y.units_1401 as units_change,
    round(100.0 * (y.units_1402 - y.units_1401) / nullif(y.units_1401, 0), 1) as units_growth_pct
from analytics.q04_top10_suppliers_by_value t
join analytics.v_supplier_yoy y using (supplier_key);

select * from analytics.q05_top10_suppliers_volume order by supplier_rank;
