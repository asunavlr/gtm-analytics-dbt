select date_trunc('month', u.usage_date) as usage_month, a.region, a.segment, a.industry,
       count(distinct u.account_id) as active_accounts,
       sum(u.credits_used) as credits_used,
       sum(u.query_count) as queries
from {{ ref('stg_usage_daily') }} u
join {{ ref('stg_crm_accounts') }} a using (account_id)
group by all
