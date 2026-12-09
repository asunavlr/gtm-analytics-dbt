select * from {{ ref('stg_crm_opportunities') }} where amount_usd < 0
