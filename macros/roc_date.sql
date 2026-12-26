{# 民国暦の年月日 (1151217) を日付にする。民国 1 年は 1912 年 #}
{% macro roc_date(column) -%}
make_date(({{ column }})[:-5]::int + 1911, ({{ column }})[-4:-3]::int, ({{ column }})[-2:]::int)
{%- endmacro %}
