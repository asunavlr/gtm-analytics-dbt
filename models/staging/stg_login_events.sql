select event_id, lower(user_name) as user_name, cast(event_ts as timestamp) as event_ts,
       country, outcome, auth_method
from {{ ref('raw_login_events') }}
