with opps as (
  select account_id,
         count(*) as opportunities,
         sum(case when is_won then amount_usd else 0 end) as won_amount_usd,
         sum(case when not is_closed then amount_usd else 0 end) as open_pipeline_usd
  from {{ ref('stg_crm_opportunities') }} group by 1
), usage as (
  select account_id, sum(credits_used) as lifetime_credits,
         max(usage_date) as last_active_date
  from {{ ref('stg_usage_daily') }} group by 1
)
select a.*, coalesce(o.opportunities,0) as opportunities,
       coalesce(o.won_amount_usd,0) as won_amount_usd,
       coalesce(o.open_pipeline_usd,0) as open_pipeline_usd,
       coalesce(u.lifetime_credits,0) as lifetime_credits, u.last_active_date
from {{ ref('stg_crm_accounts') }} a
left join opps o using (account_id)
left join usage u using (account_id)
