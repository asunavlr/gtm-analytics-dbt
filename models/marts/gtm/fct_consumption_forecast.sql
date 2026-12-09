-- Linear trend forecast of total monthly credits, 3 months ahead (least squares in SQL).
with monthly as (
  select usage_month, sum(credits_used) as credits from {{ ref('fct_consumption_monthly') }}
  where usage_month < (select date_trunc('month', max(usage_date)) from {{ ref('stg_usage_daily') }})
  group by 1
), indexed as (
  select usage_month, credits, row_number() over (order by usage_month) as t from monthly
), fit as (
  select regr_slope(credits, t) as slope, regr_intercept(credits, t) as intercept,
         max(t) as last_t, max(usage_month) as last_month from indexed
)
select usage_month as month, credits as credits, 'actual' as kind from indexed
union all
select cast(last_month + to_months(h) as date), round(intercept + slope * (last_t + h), 2), 'forecast'
from fit, range(1, 4) r(h)
