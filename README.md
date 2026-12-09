<p align="center"><img src="assets/logo.png" alt="OQRO" width="96"></p>

# OQRO REST API (free)

A free, read-only JSON API with 29 endpoints for **insider trades, Congress stock trades, hedge fund 13F moves, SEC-reported financials, short interest, filings and enforcement, mergers and acquisitions, federal contracts, lobbying, prices and rankings** on US-listed companies, plus the history of official US economic series. Every row carries the link to the official record it was read from.

- **Price:** free. All 29 endpoints, no credit card, no trial that runs out, no paid tier for the API. You need a personal API key from a free OQRO account (an email address is enough).
- **Base URL:** `https://oqro.io/api/v1`
- **Live reference:** <https://oqro.io/docs/api>
- **OpenAPI 3.1 file:** [openapi.json](openapi.json) here, and always current at <https://oqro.io/openapi.json>. Import it into Postman, Insomnia or a code generator.
- **Format:** JSON, `GET` only, paged with a cursor.
- **Limits:** 60 requests per minute and 5,000 per day for each key, at most 100 rows per request.

It is the same data as the [OQRO MCP server](https://github.com/LdwS123/oqro-mcp), for your own code. OQRO describes what was filed. It is not investment advice.

## Get a key

1. Create a free account at <https://oqro.io/signup>.
2. Open your account, go to API keys, name a key and copy it. It is shown once.
3. Send it with every request, as `Authorization: Bearer oqro_...` or in an `X-API-Key` header (if both are present, `Authorization` wins).

An account can hold 5 active keys. Keys are personal: they act for your account and stop working when you revoke them or delete the account. The API keys page shows your requests per day.

Call the API from a server, a script or a notebook. Do not put a key in a web page or an app you distribute: CORS headers are not sent, on purpose.

## Quick start

```bash
export OQRO_API_KEY=oqro_...

# Open-market insider sales at NVIDIA in the last 180 days
curl "https://oqro.io/api/v1/insider-trades?ticker=NVDA&side=sell&days=180&limit=5" \
  -H "Authorization: Bearer $OQRO_API_KEY"
```

```python
import os, requests

r = requests.get(
    "https://oqro.io/api/v1/insider-trades",
    params={"ticker": "NVDA", "side": "sell", "days": 180, "limit": 5},
    headers={"Authorization": f"Bearer {os.environ['OQRO_API_KEY']}"},
    timeout=30,
)
r.raise_for_status()
for row in r.json()["data"]:
    print(row)
```

More runnable files are in [examples/](examples/): a shell script with three calls, and a Python script that pages through every insider purchase and writes a CSV.

## Responses and paging

Every response is `{ "data": ..., "pagination": ..., "meta": ... }`. Responses are never cached.

A list endpoint returns at most `limit` rows (up to 100) and a `pagination.next_cursor`. To get the next page, send that value back as `cursor`, unchanged, with the same filters. When `next_cursor` is empty there are no more rows.

Every row has `source_url`, the official record (an SEC filing, a House or Senate report, USAspending.gov), and `oqro_url`, the matching page on OQRO.

## Errors and rate limits

| Status | Meaning |
|---|---|
| `401` | No key, or a key that is revoked or unknown. |
| `400` | A parameter is missing or has the wrong shape; the body says which. |
| `404` | The company or record is not covered. |
| `429` | Over 60 requests a minute or 5,000 a day. Wait the number of seconds in the `Retry-After` header, then retry. |

The minute and day windows are UTC. The Python example in [examples/](examples/) handles `429` by sleeping for `Retry-After`.

## Endpoints (29)

All endpoints are free with a free key. Paged endpoints accept `limit` and `cursor`. Exact parameters, limits and examples for each endpoint are in the live reference, <https://oqro.io/docs/api>.

**Companies**

| Endpoint | What it returns |
|---|---|
| `GET /companies/search?q=` | Covered companies by ticker or part of a name (up to 20). |
| `GET /companies/{ticker}` | Profile, latest close and 12-month change next to the S&P 500, annual revenue and net income from SEC filings, latest FINRA short interest, counts of recent disclosures. |
| `GET /companies/{ticker}/context` | What has been happening at one company: weekly note, recent Form 8-K reports, mergers and acquisitions, 30 and 90 day price moves. Filter: `days`. |
| `GET /compare?a=&b=` | Two companies side by side, with the OQRO comparison page when one exists. |
| `GET /prices/{ticker}` | Daily, weekly or monthly closes next to the S&P 500 (`days`, `interval`, `include_sp500`). |
| `GET /companies/{ticker}/insider-buy-context` | Recent insider open-market purchases, each with where the stock stood on the trade date. |
| `GET /companies/{ticker}/fund-holders` | Mutual funds and ETFs holding the stock, from SEC Form N-PORT. |
| `GET /companies/{ticker}/beneficial-owners` | Owners above 5%, from Schedules 13D and 13G. |
| `GET /companies/{ticker}/risk-factors` | New and removed risk factor headings against the previous annual report. |
| `GET /companies/{ticker}/sec-enforcement` | SEC litigation releases, proceedings and trading suspensions naming the company. |
| `GET /companies/{ticker}/off-exchange` | Weekly dark-pool and other off-exchange volume (FINRA). |

**Insiders, Congress and funds**

| Endpoint | What it returns |
|---|---|
| `GET /insider-trades` | SEC Form 4 trades (open-market purchases and sales by default) or Form 144 notices. Filters: `ticker`, `side`, `kind`, `days`, `min_value`. |
| `GET /congress-trades` | Trades disclosed by members of Congress, with the official amount ranges. Filters: `ticker`, `member`, `side`, `days`. |
| `GET /votes-near-trades` | Roll-call votes a member cast within 30 days of their own trade, on a bill that touches the traded company. Filters: `member`, `ticker`, `days`. |
| `GET /fund-moves` | Position changes in SEC Form 13F. Filters: `ticker`, `fund`, `change` (new, increased, reduced, exited). |
| `GET /leaderboard` | Members of Congress or insiders ranked by how their disclosed purchases did against the S&P 500. Filters: `kind`, `sort`, `chamber`. |
| `GET /baskets` | Disclosure baskets (insider, Congress and fund purchases under a written rule) against the S&P 500. Filters: `slug`, `members`. |
| `GET /stats/insider` | Insider buying statistics per year since 2006. Filters: `year`, `sector`. |
| `GET /stats/congress` | Congress stock trading statistics per year from 2021. Filter: `year`. |

**Screening, government and market**

| Endpoint | What it returns |
|---|---|
| `GET /screen` | Filter and sort covered companies on published numbers: price change, distance from the 12-month high, market value, revenue, profit, free cash flow, net debt, short interest, disclosed buying, federal contracts. |
| `GET /rankings?metric=` | Companies ranked on buybacks, revenue growth, cash, dividends or R&D share of revenue, from their SEC reports. |
| `GET /contracts` | Prime federal contract awards (USAspending.gov). Filters: `ticker`, `days`, `min_amount`. |
| `GET /lobbying?ticker=` | Federal lobbying spend from Lobbying Disclosure Act reports; quarter totals in `meta.quarter_totals`. |
| `GET /calendar` | Earnings dates, economic releases, 13F and 10-Q deadlines, dividends and splits. Filters: `days`, `kind`, `ticker`. |
| `GET /economy` | Treasury yields, the Fed rate, inflation, jobs, futures positioning and the next releases, each with its date and source. |
| `GET /economy/series` | History of official series: Treasury yields, fed funds, CPI, jobs, CFTC positioning, Treasury cash and debt, Federal Reserve H.10 exchange rates. Without `series`, the list of ids. Filters: `series`, `group`, `from`, `to`. |
| `GET /ma` | Mergers and acquisitions read from SEC 8-K filings. Coverage is partial. Filters: `acquirer`, `target`, `ticker`, `cik`, `sector`, `status`, `from`, `to`, `updated_since`. |
| `GET /ma/{id}` | One deal with every published development and the quoted passage of the filing. |
| `GET /export` | Events as CSV (UTF-8 with BOM), up to 1,000 rows a page and 10,000 per query. |

## Example questions the API answers

- Which insiders bought their own company's stock on the open market in the last 30 days, and which purchases were the largest? (`/insider-trades?side=buy&days=30`)
- What did a member of Congress trade in a given stock, and how did they vote on bills that touch it? (`/congress-trades`, `/votes-near-trades`)
- What did Berkshire Hathaway add to, trim or exit in its latest 13F? (`/fund-moves?fund=Berkshire`)
- Which federal contracts went to a company in the last year? (`/contracts?ticker=...&days=365`)
- Which S&P 500 companies have the most free cash flow and the least net debt? (`/screen`)

## Sources

SEC EDGAR (Forms 4, 5, 144, 13F, 8-K, N-PORT, Schedules 13D and 13G), House and Senate periodic transaction reports, USAspending.gov, Lobbying Disclosure Act reports, FINRA short interest and off-exchange volume. Economic series come from the US Treasury, the Federal Reserve, the New York Fed, the Bureau of Labor Statistics and the CFTC. Every record links to its source.

## What is free

Everything the API returns is also on the website, free and without an account: every company, insider, member of Congress and fund page with the full history, the screener, statistics and track records. A free account adds this API, the MCP server, alerts, watchlists and CSV exports. The one paid option on OQRO is the AI assistant on the website (OQRO Pro). The API does not need it. Details: <https://oqro.io/pricing>.

## Versions

The version is in the path (`/api/v1`). A version is announced as deprecated at least 180 days before it is switched off, and a deprecated version answers with `Deprecation` and `Sunset` headers. The policy is at <https://oqro.io/developers#versioning>.

## Limits of the data

Filings can arrive late (the trade date can be weeks before the filing date; both are shown). A contract's potential value is a ceiling, not revenue. A 13F is a quarter-end snapshot with no trade date. Senate paper filings are read by OCR and can be incomplete. Coverage and freshness per source are on <https://oqro.io/status>.

## More

- OQRO overview and social networks: <https://github.com/LdwS123/oqro-io>
- MCP server for Claude, ChatGPT and Cursor: <https://github.com/LdwS123/oqro-mcp>
- X [@oqrofinance](https://x.com/oqrofinance), [LinkedIn](https://www.linkedin.com/company/oqro/), [Instagram](https://www.instagram.com/oqrofinance/)
- Built something with it, or found a gap? Open an [issue](https://github.com/LdwS123/oqro-api/issues). If the API is useful to you, a star on this repository helps other people find it.

## Security

The API is read-only and every request needs a key. To report a vulnerability, follow [SECURITY.md](SECURITY.md) (contact@oqro.io; also at <https://oqro.io/.well-known/security.txt>).

## License

The files in this repository are MIT licensed ([LICENSE](LICENSE)). The OQRO service, its data and its logo are not covered by that license: see <https://oqro.io/terms>.
