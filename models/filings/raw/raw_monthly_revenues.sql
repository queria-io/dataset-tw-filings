{# 月次売上のファイルの行。_unit は市場と、ファイルの作成日 (民国暦) #}

select * from {{ source('source', 'monthly_revenues') }}
