select
    regexp_extract(table_name, '"([^"]+)"$', 1) as source_table,
    unit,
    url as source_url,
    page_url,
    sha256,
    bytes,
    media_type,
    retrieved_at
from {{ ref('raw_source_files') }}
