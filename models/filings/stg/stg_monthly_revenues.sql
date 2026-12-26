{# 金額は千元単位で届くので、元にそろえる。備考の「-」は記載なし #}

select
    split_part(_unit, '/', 1) as market,
    _unit as unit,
    {{ roc_date('"出表日期"') }} as report_date,
    {{ roc_date('"資料年月" || \'01\'') }} as month_start_date,
    trim("公司代號") as company_code,
    trim("公司名稱") as company_name,
    trim("產業別") as industry,
    "營業收入-當月營收"::bigint * 1000 as revenue_twd,
    "營業收入-上月營收"::bigint * 1000 as previous_month_revenue_twd,
    "營業收入-去年當月營收"::bigint * 1000 as previous_year_revenue_twd,
    nullif("營業收入-上月比較增減(%)", '')::double as month_over_month_percent,
    nullif("營業收入-去年同月增減(%)", '')::double as year_over_year_percent,
    "累計營業收入-當月累計營收"::bigint * 1000 as cumulative_revenue_twd,
    "累計營業收入-去年累計營收"::bigint * 1000 as previous_year_cumulative_revenue_twd,
    nullif("累計營業收入-前期比較增減(%)", '')::double as cumulative_year_over_year_percent,
    nullif(nullif(trim("備註"), ''), '-') as note
from {{ ref('raw_monthly_revenues') }}
