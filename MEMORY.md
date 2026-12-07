# MEMORY.md — Permanent Build Memory & Changelog

Permanent operational memory for all agents working on **Deepsight**. Always read this file after `git pull` (Rule 0) and append an entry for every milestone, shipped bundle, bug fix, or decision change.

---

## Current Project State
- **Active Phase:** Phase 2 — Secure Proxy Backend & Graph-Clustering Engine (Phase 1 PASSED with GO verdict on 2026-12-07)
- **Hackathon Deadline:** December 15, 2026 (23:59 UTC)
- **Lab Repo (`deepsight-lab`):** `~/Projects/deepsight-lab` (`deyoungjohn/deepsight-lab`, default branch: `main`)
- **Code Repo (`deepsight`):** `~/Projects/deepsight-lab/deepsight` (`deyoungjohn/deepsight`, bootstrapping `main` via `deepsight-phase1.bundle.zip`)
- **Downloads Folder (WSL):** `/mnt/c/users/dell/downloads`
- **Active Agents:** 1 (Orchestrator + Builder)

---

## Chronological Log

### 2026-12-07 — Session 1: Concept Validation, Blueprint & Lab Bootstrap
- **Hackathon Intelligence Verified:**
  - Superteam × CoinGecko Long Tail Hackathon runs Dec 1–15, 2026 (winners Dec 22).
  - Registered builders receive CoinGecko's **Analyst API plan** free through Dec 31, 2026, unlocking all `Analyst+` Onchain endpoints.
  - Mandatory rules: zero leaked API keys; `"Data by CoinGecko API"` attribution on every screen.
- **API Research Completed:**
  - Verified CoinGecko's late-2026 Onchain endpoints for Solana: `top_holders` (max 40, Beta), `top_traders` (max 50, post-Sept 2023 tokens), `wallets/{addr}/balances?networks=solana`, `wallets/{addr}/transfers` (SPL-only, no native SOL), `wallets/{addr}/trades?include_anomalous=true`, `tokens/{mint}/trades?include_anomalous=true`, `pools/{pool}/liquidity_events` (Solana: PumpSwap & Meteora DAMM v2 only), and `/coins/{id}/tickers?depth=true` (`cost_to_move_down_usd`).
- **Blueprint Committed (`c30ae38`):**
  - `deepsight_blueprint.md` pushed to `deepsight-lab` `main`, defining the 4-phase build plan with a strict Phase 1 Go/Pivot/Kill gate.
- **Lab Governance & Cloud-Mode Bootstrapped (`706843a`):**
  - Merged `AGENTS.md`, `ORCHESTRATOR.md`, `MEMORY.md`, `FRICTION_LOG.md`, `CLOUD_MODE.md`, `handoffs/.gitkeep`, and customized WSL shipping scripts (`scripts/fetch-deepsight-bundles.sh`, `scripts/apply-deepsight-bundles.sh`) to `deepsight-lab` `main`.

### 2026-12-07 — Session 2: Phase 1 Discovery & Gate Tooling Shipped
- **Code Repo Bootstrap (`deepsight-phase1.bundle.zip` -> `main`):**
  - Initialized `deepsight` TypeScript project with zero runtime dependencies (native Node 18/20 `fetch`, `node:test`) and GitHub Actions CI (`.github/workflows/ci.yml`).
  - Implemented `src/coingecko.ts` (rate-limited Analyst API client with 429 backoff covering all verified Solana endpoints), `src/scoring.ts` (deterministic Lens 1/2/3 scoring + ADR-003 `GO` / `PARTIAL_PIVOT` / `KILL` gate evaluator), `src/smoke.ts` (`npm run smoke`), and `src/discover.ts` (`npm run discover -- --limit=20 --save-snapshots`).
  - Added `tests/scoring.test.ts` covering ghost/shadow-cabal clustering, anomalous wash-ring scoring, LP spike alignment + CEX Dump-to-Depth ratio, and all 3 gate verdicts.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (4/4 tests, 0 vulnerabilities, 0 type errors).
- **Next Action:**
  - Apply both bundles via `fetch-deepsight-bundles.sh && apply-deepsight-bundles.sh`.
  - Run `npm install && npm run smoke` followed by `npm run discover -- --limit=20 --save-snapshots` with your CoinGecko Analyst API key in `~/Projects/deepsight-lab/deepsight/.env`, then share `data/phase1-report.md` to make the Go/Pivot/Kill call.

### 2026-12-07 — Session 3: Phase 1 Run 1 Analysis & Smart Search v2 Shipped
- **Run 1 Live Findings (`data/specimens.json`, 20 pools, 521 API calls):**
  - **All 6 CoinGecko `Analyst+` Solana endpoints confirmed healthy** (`10/10` wallet transfers & balances succeeded).
  - **Specimen B (Lens 2 — Wash Ring) LOCKED:** `ՍЅᎠТ` (`8dusxw3ypZFFQ8Cv5eSY7QqrcyN3JtyEeeQKS5y3DzFv`, Meteora DAMM v2 `EDJdCNijPJwEL28mHWQteNDoRC1RfZG1iqB5XezW9bp7`) — `345` anomalous trades (`55.59%` of `$1.71B` sampled volume), `8` repeat offending wallets (`5` overlapping top wallets), plus `$82.3M` in aligned LP removes.
  - **Shadow Cabal detector validated:** Exposed a 6-wallet serial PumpSwap rug syndicate sharing 45+ identical rug tokens across `MONA`, `MOTES`, `FEPE`, `QRL`, `BITCOINER`, `UBF`, `ACR`, `LAURA`.
  - **Why Lens 1 & Lens 3 missed in Run 1:** Wrong `megafilter` param names (`F-008`) let 19 `<15h`-old `$0.000002`-reserve rug clones crowd out mature pools, and `top_holders` defaulted to 10 (`F-009`).
- **Upgrades Shipped (`deepsight-phase1-smart-search.bundle.zip` -> PR `feat/phase1-smart-search`):**
  - Fixed verified `megafilter` params (`reserve_in_usd_min`, `h24_volume_usd_min`, `pool_created_hour_min`), 3-bucket candidate harvest, `holders=max`, dust-aware ghost detection, 2-page LP event pagination, `408`/5xx retries, and a 2-stage funnel (36 pools screened cheaply in Stage 1 → top 10 finalists deep-probed in Stage 2).
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (4/4 tests).

### 2026-12-07 — Session 4: Phase 1 Run 2 Results & Lens 3 Range Correlation Fix
- **Run 2 Live Findings (36 pools screened, 10 deep-probed, 427 API calls):**
  - **Lens 1 (`Specimen A`) PASSED:**
    - `PUMP` (`pumpCmXqMfrsAkQ5r49WcJnRayYRqmXz6ae8H7H9Dfn`): `25` ghosts `>$25K`, `3` shadow-cabal pairs (21 shared tokens), `84` LP events (`$1.08M` max remove), `dumpToDepthRatio: 107.34`.
    - `CLAUDIA` (`2j5SaS7xy776qCBpyPQbZjyQSAtKiFgrwjfErthnW2ZM`): `21` ghosts `>$25K`, `1` transfer cluster (6 wallets), `57` anomalous txs, `dumpToDepthRatio: 79.18`.
    - `1WIN` (`FjPKUGnF5zBpdEv18gT8FJCtxh3MKrFkoeYekgYr1win`): `23` ghosts `>$25K`, `1` transfer cluster, `100` LP events, `dumpToDepthRatio: 1365.29`.
  - **Lens 2 (`Specimen B`) PASSED:** `ՍЅᎠТ` (`8dusxw3ypZFFQ8Cv5eSY7QqrcyN3JtyEeeQKS5y3DzFv`) — `345` anomalous txs (`55.59%` vol), `8` repeat wallets.
  - **Lens 3 (`Specimen C`) Root Cause:** Disjoint time windows between latest `/trades` and historical `/liquidity_events` (`F-010`).
- **Fix Shipped (`deepsight-phase1-lp-range.bundle.zip` -> PR `feat/phase1-lp-range-correlation`):**
  - Stage 2 now calls `/pools/{pool}/trades/range` around the largest LP `remove` event for pools with `>= 20` LP events.

### 2026-12-07 — Session 5: Phase 1 GO Verdict Locked (`c69d96e`)
- **Gate Result:** `GO` (36 pools screened, 10 deep-probed, 432 API calls, `walletEndpointHealthy: true`).
- **Frozen Specimens Committed to `deepsight` `main` (`c69d96e`, 4.4 MB total):**
  - `data/snapshots/specimen-a-ghost-cabal.json` — **PUMP** (`25` ghosts >$25K, `3` shadow pairs, `84` LP events, `108.88x` CEX overhang)
  - `data/snapshots/specimen-b-wash-ring.json` — **ՍЅᎠТ** (`345` anomalous txs / `55.59%` vol, `8` repeat wallets, `2` transfer clusters + `1` shadow pair)
  - `data/snapshots/specimen-c-lp-choreography.json` — **1WIN** (`100` LP events, `3` aligned spikes, `23` ghosts >$25K, `1,372x` CEX overhang)
- **Next Action:** Build Phase 2 (`src/graphBuilder.ts` + TTL-cached API proxy + snapshot replay + integration tests against all 3 frozen snapshots).
