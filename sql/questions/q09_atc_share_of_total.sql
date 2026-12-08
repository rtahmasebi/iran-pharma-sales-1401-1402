-- Q9: share of each ATC level 1 group in total value and total volume
-- one row per year and group, which is what the 100% stacked chart needs
create or replace view analytics.q09_atc_share_of_total as
with g as (
    select
        sales_year,
        atc_l1_code,
        sum(sales_value_rial) as sales_value_rial,
        sum(sales_units)      as sales_volume_units
    from core.fact_sales
    group by sales_year, atc_l1_code
)
select
    g.sales_year,
    g.atc_l1_code,
    a.atc_l1_name,
    a.atc_l1_short_name,
    g.sales_value_rial,
    g.sales_volume_units,
    round(100.0 * g.sales_value_rial   / sum(g.sales_value_rial)   over (partition by g.sales_year), 2) as value_share_pct,
    round(100.0 * g.sales_volume_units / sum(g.sales_volume_units) over (partition by g.sales_year), 2) as volume_share_pct
from g
join core.dim_atc_level1 a using (atc_l1_code);

select * from analytics.q09_atc_share_of_total order by sales_year, value_share_pct desc;
