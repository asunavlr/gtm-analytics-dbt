select account_id, account_name, region, segment, industry, cast(created_at as date) as created_at
from {{ ref('raw_crm_accounts') }}
