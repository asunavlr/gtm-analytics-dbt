select opportunity_id, account_id, stage, cast(amount_usd as decimal(14,2)) as amount_usd,
       cast(created_at as date) as created_at, cast(close_date as date) as close_date, lead_source,
       stage in ('Closed Won','Closed Lost') as is_closed,
       stage = 'Closed Won' as is_won
from {{ ref('raw_crm_opportunities') }}
