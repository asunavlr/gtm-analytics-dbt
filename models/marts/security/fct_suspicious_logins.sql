-- Users with bursts of failed logins or sign-ins from several countries on the same day.
with daily as (
  select user_name, cast(event_ts as date) as event_date,
         sum(case when outcome = 'failure' then 1 else 0 end) as failed_logins,
         count(distinct country) as countries,
         count(*) as attempts
  from {{ ref('stg_login_events') }} group by 1, 2
)
select *, case when failed_logins >= 2 then 'failed_login_burst'
               else 'multi_country_same_day' end as reason
from daily
where failed_logins >= 2 or countries >= 3
