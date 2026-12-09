select account_id, cast(usage_date as date) as usage_date,
       cast(credits_used as double) as credits_used, query_count
from {{ ref('raw_usage_daily') }}
