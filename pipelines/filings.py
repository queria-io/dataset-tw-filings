"""台湾の証券取引所と店頭市場の OpenAPI から、月次売上と会社の基本資料を取得する。

どのファイルも市場ごとに 1 つで、同じ URL が新しい内容で上書きされる。月次売上は最新の月の分しか
置かれないので、市場と作成日（出表日期）を単位にして、取得した分をすべて残す。
会社の基本資料は毎日作り直されるので、最新の分だけを持つ。個人の名前・電話番号・住所は取り込まない。

出力:
- tw_filings._source.monthly_revenues（1 行 = 1 つのファイルの 1 社。項目は元のまま）
- tw_filings._source.companies（1 行 = 1 社。項目は元のまま）
"""

import hashlib
import json
import logging
import shutil
from dataclasses import dataclass
from pathlib import Path

import pyarrow as pa

from shared.fetch import fetch_file
from shared.ingest import ingest, write_rows

logger = logging.getLogger("pipelines")

USER_AGENT = "dataset-tw-filings (+https://github.com/queria-io/dataset-tw-filings)"
FILES = Path("data/files")
ASSETS = Path("data/assets")
TWSE = "https://openapi.twse.com.tw/v1/opendata"
TPEX = "https://www.tpex.org.tw/openapi/v1"
PAGE = "https://data.gov.tw/dataset"


@dataclass(frozen=True)
class Source:
    url: str
    page_url: str


# 市場 → ファイル。page_url は、利用条件を示している政府資料開放平臺のページ
REVENUES = {
    "twse": Source(f"{TWSE}/t187ap05_L", f"{PAGE}/18420"),
    "tpex": Source(f"{TPEX}/mopsfin_t187ap05_O", f"{PAGE}/56510"),
    "emerging": Source(f"{TPEX}/t187ap05_R", f"{PAGE}/94025"),
    "unlisted": Source(f"{TWSE}/t187ap05_P", f"{PAGE}/94026"),
}
COMPANIES = {
    "twse": Source(f"{TWSE}/t187ap03_L", f"{PAGE}/18419"),
    "tpex": Source(f"{TPEX}/mopsfin_t187ap03_O", f"{PAGE}/25036"),
    "emerging": Source(f"{TPEX}/mopsfin_t187ap03_R", f"{PAGE}/28568"),
    "unlisted": Source(f"{TWSE}/t187ap03_P", f"{PAGE}/28567"),
}

REVENUE_COLUMNS = (
    "出表日期",
    "資料年月",
    "公司代號",
    "公司名稱",
    "產業別",
    "營業收入-當月營收",
    "營業收入-上月營收",
    "營業收入-去年當月營收",
    "營業收入-上月比較增減(%)",
    "營業收入-去年同月增減(%)",
    "累計營業收入-當月累計營收",
    "累計營業收入-去年累計營收",
    "累計營業收入-前期比較增減(%)",
    "備註",
)
# 取り込む項目。証券取引所は中国語、店頭市場は英語の項目名で同じ内容を出す
TWSE_COMPANY_COLUMNS = (
    "公司代號",
    "公司名稱",
    "公司簡稱",
    "英文簡稱",
    "外國企業註冊地國",
    "營利事業統一編號",
    "成立日期",
    "上市日期",
    "實收資本額",
    "網址",
)
TPEX_COMPANY_COLUMNS = (
    "SecuritiesCompanyCode",
    "CompanyName",
    "CompanyAbbreviation",
    "Symbol",
    "Registration",
    "UnifiedBusinessNo.",
    "DateOfIncorporation",
    "DateOfListing",
    "Paidin.Capital.NTDollars",
    "WebAddress",
)


def _schema(columns: tuple[str, ...]) -> pa.Schema:
    return pa.schema([(name, pa.string()) for name in columns])


def _download(source: Source, path: Path) -> tuple[list[dict], dict]:
    """ファイルの行と、取得の記録を返す。0 件や JSON でない応答は止める。"""
    path.parent.mkdir(parents=True, exist_ok=True)
    record = fetch_file(source.url, path, user_agent=USER_AGENT)
    rows = json.loads(path.read_text(encoding="utf-8"))
    if not rows:
        raise RuntimeError(f"{source.url}: 0 件")
    return rows, {**record, "page_url": source.page_url}


def _pick(rows: list[dict], columns: tuple[str, ...], url: str) -> list[dict]:
    """決めた項目だけの行。項目が無くなっていたら、空の列を公開せずに止める。"""
    if missing := [name for name in columns if any(name not in row for row in rows)]:
        raise RuntimeError(f"{url}: 項目が無い: {', '.join(missing)}")
    return [{name: row[name] for name in columns} for row in rows]


def _report_date(rows: list[dict], url: str) -> str:
    dates = {row["出表日期"] for row in rows}
    if len(dates) != 1:
        raise RuntimeError(f"{url}: 作成日が 1 つでない: {sorted(dates)}")
    return dates.pop()


def load_revenues() -> None:
    units, files = {}, {}
    for market, source in REVENUES.items():
        path = FILES / f"revenue_{market}.json"
        rows, record = _download(source, path)
        rows = _pick(rows, REVENUE_COLUMNS, source.url)
        unit = f"{market}/{_report_date(rows, source.url)}"
        units[unit] = record["sha256"]
        files[unit] = (rows, record, path)
        logger.info("  %s: %d 件", unit, len(rows))

    def write(unit: str, out: Path) -> list[dict]:
        rows, record, path = files[unit]
        write_rows(rows, out, _schema(REVENUE_COLUMNS))
        ASSETS.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, ASSETS / f"{record['sha256']}.json")
        return [record]

    ingest("tw_filings._source.monthly_revenues", units, write, max_failed=0, sample=len(units))


def load_companies() -> None:
    units, files = {}, {}
    for market, source in COMPANIES.items():
        rows, record = _download(source, FILES / f"companies_{market}.json")
        columns = TWSE_COMPANY_COLUMNS if source.url.startswith(TWSE) else TPEX_COMPANY_COLUMNS
        rows = _pick(rows, columns, source.url)
        # ファイルは作成日だけが毎日変わる。取り込む項目が同じなら入れ替えない
        units[market] = hashlib.sha256(json.dumps(rows, ensure_ascii=False).encode()).hexdigest()
        files[market] = (rows, record, columns)
        logger.info("  %s: %d 社", market, len(rows))

    def write(unit: str, out: Path) -> list[dict]:
        rows, record, columns = files[unit]
        write_rows(rows, out, _schema(columns))
        return [record]

    ingest("tw_filings._source.companies", units, write, max_failed=0, sample=len(units))


def run() -> None:
    load_revenues()
    load_companies()
