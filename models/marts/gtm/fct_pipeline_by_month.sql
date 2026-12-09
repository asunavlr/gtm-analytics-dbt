select date_trunc('month', o.created_at) as created_month, a.region, a.segment, o.lead_source,
       count(*) as opportunities,
       sum(o.amount_usd) as pipeline_usd,
       sum(case when o.is_won then o.amount_usd else 0 end) as won_usd,
       round(sum(case when o.is_won then 1 else 0 end) * 1.0
             / nullif(sum(case when o.is_closed then 1 else 0 end), 0), 3) as win_rate
from {{ ref('stg_crm_opportunities') }} o
join {{ ref('stg_crm_accounts') }} a using (account_id)
group by all
