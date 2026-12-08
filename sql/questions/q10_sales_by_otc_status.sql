-- Q10: sales value and volume by OTC status
-- The file has an OTC column (0 / 1, never empty), so I use it as it is.
-- What I would do if the column was not there is written in the README.
-- The three checks at the end of this file are the numbers I use there.

-- one row per year and status, with the share of the year's total
create or replace view analytics.q10_sales_by_otc_status as
with g as (
    select
        sales_year,
        case when is_otc then 'OTC' else 'Rx (prescription)' end as otc_status,
        sum(sales_value_rial) as sales_value_rial,
        sum(sales_units)      as sales_volume_units
    from core.fact_sales
    group by 1, 2
)
select
    sales_year,
    otc_status,
    sales_value_rial,
    sales_volume_units,
    round(100.0 * sales_value_rial   / sum(sales_value_rial)   over (partition by sales_year), 2) as value_share_pct,
    round(100.0 * sales_volume_units / sum(sales_volume_units) over (partition by sales_year), 2) as volume_share_pct
from g;

select * from analytics.q10_sales_by_otc_status order by sales_year, otc_status;

-- same numbers with the two years side by side, for the comparison chart
create or replace view analytics.q10_otc_status_yoy as
with g as (
    select
        case when is_otc then 'OTC' else 'Rx (prescription)' end as otc_status,
        sum(sales_value_rial) filter (where sales_year = 1401) as value_1401,
        sum(sales_value_rial) filter (where sales_year = 1402) as value_1402,
        sum(sales_units)      filter (where sales_year = 1401) as units_1401,
        sum(sales_units)      filter (where sales_year = 1402) as units_1402
    from core.fact_sales
    group by 1
)
select
    otc_status,
    value_1401,
    value_1402,
    units_1401,
    units_1402,
    round(100.0 * (value_1402 - value_1401) / value_1401, 1) as value_growth_pct,
    round(100.0 * (units_1402 - units_1401) / units_1401, 1) as units_growth_pct
from g;

select * from analytics.q10_otc_status_yoy order by otc_status;


-- Checks for the "no OTC flag" part of the question.
-- I use stg.sales here because it still has the generic code and the ingredient.

-- 1) Is OTC decided per generic code? Only 9 of 2,329 codes have both values.
select
    count(*)                                 as generic_codes,
    count(*) filter (where otc_values > 1)   as codes_with_both,
    round(100.0 * sum(sales_value_rial) filter (where otc_values > 1)
                / sum(sales_value_rial), 2)  as value_pct_of_those
from (
    select generic_code,
           count(distinct is_otc) as otc_values,
           sum(sales_value_rial)  as sales_value_rial
    from stg.sales
    group by generic_code
) g;

-- 2) Same question per active ingredient. Here it is mixed much more often,
--    for example acetaminophen tablets are OTC and the injection is not.
select
    count(*)                                 as ingredients,
    count(*) filter (where otc_values > 1)   as ingredients_with_both,
    round(100.0 * sum(sales_value_rial) filter (where otc_values > 1)
                / sum(sales_value_rial), 1)  as value_pct_of_those
from (
    select active_ingredient,
           count(distinct is_otc) as otc_values,
           sum(sales_value_rial)  as sales_value_rial
    from stg.sales
    group by active_ingredient
) i;

-- 3) Where the OTC value is by ATC level 1, and how much of each group is OTC.
select
    atc_l1_code,
    round(100.0 * sum(sales_value_rial) filter (where is_otc)
                / sum(sum(sales_value_rial) filter (where is_otc)) over (), 1) as pct_of_all_otc_value,
    round(100.0 * coalesce(sum(sales_value_rial) filter (where is_otc), 0)
                / sum(sales_value_rial), 1)                                    as otc_pct_inside_group
from stg.sales
group by atc_l1_code
order by 2 desc nulls last;
