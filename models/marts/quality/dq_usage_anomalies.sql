-- Anomaly detection: daily credits more than 4 rolling standard deviations
-- above the account's trailing 28-day mean.
with stats as (
  select account_id, usage_date, credits_used,
         avg(credits_used) over w as mean_28d,
         stddev_samp(credits_used) over w as std_28d
  from {{ ref('stg_usage_daily') }}
  window w as (partition by account_id order by usage_date rows between 28 preceding and 1 preceding)
)
select account_id, usage_date, round(credits_used, 2) as credits_used,
       round(mean_28d, 2) as mean_28d,
       round((credits_used - mean_28d) / nullif(std_28d, 0), 2) as z_score
from stats
where std_28d > 0 and (credits_used - mean_28d) / std_28d > 4
