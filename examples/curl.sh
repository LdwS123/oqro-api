#!/usr/bin/env bash
# Three calls to the free OQRO REST API.
# Make a key in a free account (oqro.io, account, API keys), then:
#   export OQRO_API_KEY=oqro_...
set -euo pipefail
base="https://oqro.io/api/v1"
auth=(-H "Authorization: Bearer ${OQRO_API_KEY:?set OQRO_API_KEY first}")

# 1. Resolve a company name to a ticker
curl -fsS "$base/companies/search?q=nvidia" "${auth[@]}"
echo

# 2. Open-market insider purchases of $100,000 or more in the last 30 days
curl -fsS "$base/insider-trades?side=buy&days=30&min_value=100000&limit=10" "${auth[@]}"
echo

# 3. What Berkshire Hathaway changed in its latest 13F
curl -fsS "$base/fund-moves?fund=Berkshire&limit=10" "${auth[@]}"
echo
