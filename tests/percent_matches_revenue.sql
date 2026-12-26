-- 増減率は売上から計算し直した値と合う。列を取り違えると止まる
select * from {{ ref('monthly_revenues') }}
where abs(year_over_year_percent - (revenue_twd - previous_year_revenue_twd) * 100.0 / abs(previous_year_revenue_twd)) > 0.01
   or abs(month_over_month_percent - (revenue_twd - previous_month_revenue_twd) * 100.0 / abs(previous_month_revenue_twd)) > 0.01
