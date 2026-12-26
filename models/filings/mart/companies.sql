{# 市場を移った会社は、ファイルの作り直しの時刻の差で前の市場と新しい市場の両方に載ることがある。上場日が新しい方にする #}

with latest_industry as (
    select company_code, arg_max(industry, (month_start_date, report_date)) as industry
    from {{ ref('stg_monthly_revenues') }}
    group by company_code
)

select
    c.company_code,
    c.name,
    c.short_name,
    c.short_name_en,
    c.market,
    i.industry,
    c.unified_business_number,
    c.country_of_registration,
    c.established_date,
    c.listed_date,
    c.capital_twd,
    c.website,
    f.page_url as source_url,
    f.sha256 as source_sha256
from {{ ref('stg_companies') }} as c
left join latest_industry as i using (company_code)
left join {{ ref('stg_source_files') }} as f on f.source_table = 'companies' and c.market = f.unit
qualify row_number() over (partition by c.company_code order by c.listed_date desc nulls last, c.market) = 1
order by c.company_code
