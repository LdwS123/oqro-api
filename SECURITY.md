# Security policy

This repository holds the documentation and the OpenAPI file of the OQRO REST API. The API runs at <https://oqro.io/api/v1>. There is no server code here to run or install, so the repository has no dependencies.

## Report a vulnerability

Write to **contact@oqro.io** with "Security" in the subject. Include what you found, the endpoint involved, and the steps to reproduce it. Do not open a public issue for a vulnerability.

We read every report, answer within 5 working days, and tell you when it is fixed. We do not take legal action against good-faith research that stays within these limits: no access to other people's data, no denial of service, no social engineering, and no testing against accounts you do not own.

The same contact is published at <https://oqro.io/.well-known/security.txt>.

## What the API does for security

- **A key is required.** Every request needs a personal API key from a free OQRO account, sent as `Authorization: Bearer oqro_...` or in an `X-API-Key` header. A request without a valid key gets HTTP 401.
- **Read-only.** Every endpoint is a `GET` that reads public disclosures. Nothing writes, sends or changes anything.
- **Keys are personal.** A key acts for one account, is shown once when created, and stops working when revoked or when the account is deleted. An account holds 5 active keys.
- **No browser use.** CORS headers are not sent, on purpose. Call the API from a server or a notebook, never from a web page or an app you distribute, where the key would be visible.
- **Limits.** Each key may make 60 requests per minute and 5,000 per day, with at most 100 rows per request. Over a limit the API answers `429` with a `Retry-After` header.

If you leak a key, revoke it on the API keys page of your account and make a new one.

## Supported versions

Only the live API at <https://oqro.io/api/v1> is supported. A version is announced as deprecated at least 180 days before it is switched off (<https://oqro.io/developers#versioning>).
