-- Q6: top 10 distributors by sales volume in 1402, compared with 1401
create or replace view analytics.q06_top10_distributors_by_volume as
select
    row_number() over (order by units_1402 desc) as distributor_rank,
    distributor_key,
    distributor_name,
    units_1401,
    units_1402,
    units_1402 - units_1401 as units_change,
    round(100.0 * (units_1402 - units_1401) / nullif(units_1401, 0), 1) as units_growth_pct
from analytics.v_distributor_yoy
order by units_1402 desc
limit 10;

select * from analytics.q06_top10_distributors_by_volume order by distributor_rank;
