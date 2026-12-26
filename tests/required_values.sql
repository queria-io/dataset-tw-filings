-- 必ず入っている項目が空のまま公開されるのを止める
select 'monthly_revenues' as table_name, count(*) as n from {{ ref('monthly_revenues') }}
where revenue_twd is null or cumulative_revenue_twd is null or industry is null or source_sha256 is null having count(*) > 0
union all
select 'companies', count(*) from {{ ref('companies') }}
where name is null or not regexp_full_match(country_of_registration, '[A-Z]{2}') or source_sha256 is null having count(*) > 0
