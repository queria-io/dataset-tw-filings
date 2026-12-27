# 台湾企業の開示データ

台湾の上場会社などが毎月公表する売上高と、会社の一覧です。

## テーブル

| テーブル | 内容 |
| --- | --- |
| `filings.monthly_revenues` | 会社の月次売上。前月比・前年同月比・累計・会社の説明つき |
| `filings.companies` | 会社の一覧。中国語の名前、英語の略称、業種、統一番号、上場日 |
| `filings.source_files` | 取得したファイルの一覧 |

## 使い方

半導体の会社の、最新の月の売上と前年同月比:

```sql
SELECT r.company_code, c.short_name_en, r.year, r.month, r.revenue_twd, r.year_over_year_percent
FROM tw_filings.filings.monthly_revenues AS r
LEFT JOIN tw_filings.filings.companies AS c USING (company_code)
WHERE r.industry = '半導體業'
  AND r.period_end = (SELECT max(period_end) FROM tw_filings.filings.monthly_revenues)
ORDER BY r.revenue_twd DESC
LIMIT 20;
```

## 注意

- 月次売上は 2026 年 11 月分からです。配布元のファイルには最新の月しか載らないので、毎日確認し、新しい月を追加しています
- `report_date` は元のファイルの作成日で、会社ごとの公表日ではありません
- 会社名・業種・備考は中国語のままです。英語の略称は `companies` の `short_name_en` にあります
- 金額は台湾ドルです

## 出典と利用条件

- 出典: 金融監督管理委員會證券期貨局。[上市](https://data.gov.tw/dataset/18420)・[上櫃](https://data.gov.tw/dataset/56510)・[興櫃](https://data.gov.tw/dataset/94025)・[公開發行](https://data.gov.tw/dataset/94026)の每月營業收入彙總表と、[上市](https://data.gov.tw/dataset/18419)・[上櫃](https://data.gov.tw/dataset/25036)・[興櫃](https://data.gov.tw/dataset/28568)・[公開發行](https://data.gov.tw/dataset/28567)の公司基本資料
- [政府資料開放授權條款－第1版](https://data.gov.tw/license)で公開されています。出典を示せば、商用でも加工・再配布できます
- 列の名前を変え、千元単位の金額を元単位に、民国暦の日付を西暦に変換しています
- 台湾の政府や取引所がこのデータセットを支援・承認しているものではありません

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
