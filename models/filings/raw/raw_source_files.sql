{# 取得したファイルの記録 (shared/ingest.py が書く) #}

select * from {{ source('source', '_source_files') }}
