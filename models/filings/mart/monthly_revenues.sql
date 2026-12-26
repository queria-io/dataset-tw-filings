{# 同じ月が複数のファイルにあるときは、作成日が新しいファイルの値にする #}

select
    r.company_code,
    r.company_name,
    year(r.month_start_date)::int as year,
    month(r.month_start_date)::int as month,
    last_day(r.month_start_date) as period_end,
    r.market,
    r.industry,
    r.revenue_twd,
    r.previous_month_revenue_twd,
    r.previous_year_revenue_twd,
    r.month_over_month_percent,
    r.year_over_year_percent,
    r.cumulative_revenue_twd,
    r.previous_year_cumulative_revenue_twd,
    r.cumulative_year_over_year_percent,
    r.note,
    r.report_date,
    f.page_url as source_url,
    f.sha256 as source_sha256
from {{ ref('stg_monthly_revenues') }} as r
left join {{ ref('stg_source_files') }} as f on f.source_table = 'monthly_revenues' and r.unit = f.unit
qualify row_number() over (partition by r.company_code, r.month_start_date order by r.report_date desc, r.market) = 1
order by r.company_code, r.month_start_date
