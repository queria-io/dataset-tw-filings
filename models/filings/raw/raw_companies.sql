{# 会社の基本資料の行。_unit は市場。証券取引所は中国語、店頭市場は英語の項目名に値が入る #}

select * from {{ source('source', 'companies') }}
