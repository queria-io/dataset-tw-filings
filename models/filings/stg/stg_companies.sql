{# 全角の空白は値の後ろに付く詰め物。登記した国の「－」は台湾の会社 #}

with named as (
    select
        _unit as market,
        coalesce("公司代號", "SecuritiesCompanyCode") as company_code,
        coalesce("公司名稱", "CompanyName") as name,
        coalesce("公司簡稱", "CompanyAbbreviation") as short_name,
        coalesce("英文簡稱", "Symbol") as short_name_en,
        coalesce("外國企業註冊地國", "Registration") as registration,
        coalesce("營利事業統一編號", "UnifiedBusinessNo.") as unified_business_number,
        coalesce("成立日期", "DateOfIncorporation") as established,
        coalesce("上市日期", "DateOfListing") as listed,
        coalesce("實收資本額", "Paidin.Capital.NTDollars") as capital,
        coalesce("網址", "WebAddress") as website
    from {{ ref('raw_companies') }}
),

trimmed as (
    select market, columns(* exclude (market)).trim(' 　').nullif('')
    from named
)

select
    market,
    company_code,
    name,
    short_name,
    short_name_en,
    case when registration = '－' then 'TW' else registration[:2] end as country_of_registration,
    unified_business_number,
    try_strptime(established, '%Y%m%d')::date as established_date,
    try_strptime(listed, '%Y%m%d')::date as listed_date,
    capital::bigint as capital_twd,
    nullif(website, '無') as website
from trimmed
