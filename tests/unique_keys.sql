select 'monthly_revenues' as table_name, count(*) as n from {{ ref('monthly_revenues') }} group by company_code, year, month having count(*) > 1
union all
select 'companies', count(*) from {{ ref('companies') }} group by company_code having count(*) > 1
union all
select 'source_files', count(*) from {{ ref('source_files') }} group by sha256 having count(*) > 1
