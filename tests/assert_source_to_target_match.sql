select * from {{ ref('dq_source_to_target') }} where not is_match or is_match is null
