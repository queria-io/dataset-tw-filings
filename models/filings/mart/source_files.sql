select
    source_url,
    page_url,
    sha256,
    case when source_table = 'monthly_revenues' then sha256 end as asset_sha256,
    bytes,
    media_type,
    retrieved_at
from {{ ref('stg_source_files') }}
order by retrieved_at, source_url
