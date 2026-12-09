-- Source-to-target validation: compare loaded rows with what the source system reported.
{% set tables = ['stg_crm_accounts','stg_crm_opportunities','stg_usage_daily','stg_login_events'] %}
with actual as (
  {% for t in tables %}
  select '{{ t }}' as table_name, count(*) as actual_rows from {{ ref(t) }}
  {% if not loop.last %}union all{% endif %}
  {% endfor %}
)
select s.table_name, s.expected_rows, a.actual_rows,
       a.actual_rows - s.expected_rows as diff,
       a.actual_rows = s.expected_rows as is_match
from {{ ref('source_row_counts') }} s
left join actual a using (table_name)
