-- Fails if more than 1% of account-days are flagged: that means the detector or the data broke.
select 1
from (select count(*) as flagged from {{ ref('dq_usage_anomalies') }}) a,
     (select count(*) as total from {{ ref('stg_usage_daily') }}) t
where a.flagged > t.total * 0.01
