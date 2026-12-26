# ビルドと更新

```bash
git clone https://github.com/queria-io/dataset-shared.git shared
uv sync
scripts/build.sh   # fdl clone → python main.py → fdl commit
```

公開せずに確かめるときは、手元の DuckDB ファイルに作ります。

```bash
uv run python -c "from pipelines import filings; filings.run()"
uv run dbt build --profiles-dir ci
```

## 差分更新にしている理由

月次売上のファイルは、同じ URL が新しい月の内容で上書きされ、過去の月は取り直せません。`shared/ingest.py` で市場とファイルの作成日ごとに `_source.monthly_revenues` に残し、`filings.monthly_revenues` は毎回そこから全部を作ります。元のファイルも `data/assets` に置き、データセットと一緒に保存します。

ファイルは月の中ごろに作り直されます。会社の訂正などで作り直されることがあるので、毎日確認します。中身が同じなら入れ替えません。

`_source.monthly_revenues` を消すと、過去の月は戻せません。

## 止まったとき

- 項目の名前が変わったとき、1 つのファイルに複数の作成日があるときは、取り込まずに止まります
- 1 つの市場でも取得できないときは止まり、公開中のデータが残ります。次の日の実行で取り直します
