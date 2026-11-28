# ClaimSense load test

Generated 2026-11-24 19:26 UTC. Target: `http://104.211.223.49/api`. 20 concurrent signed-in users for 60s (think time 50-250 ms between requests).

**PASS**: 4660 requests, **77.3 req/s**, errors **0** (0.00%), p50 **82 ms**, p95 **224 ms**, p99 **303 ms** (targets: p95 < 1000 ms, errors < 1%).

| Request | Count | Errors | p50 ms | p95 ms | max ms |
|---|---|---|---|---|---|
| list claims | 1915 | 0 | 102 | 261 | 1243 |
| open claim | 1367 | 0 | 77 | 202 | 1651 |
| read briefing | 705 | 0 | 75 | 174 | 317 |
| monitoring metrics | 429 | 0 | 77 | 179 | 327 |
| health | 244 | 0 | 55 | 96 | 396 |

Verification (AI calls) is excluded on purpose: each run calls the paid model. AI latency is tracked per call in the observability metrics (p95, error rate, slow-call alert).
