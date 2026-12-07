# MEMORY.md — Permanent Build Memory & Changelog

Permanent operational memory for all agents working on **Deepsight**. Always read this file after `git pull` (Rule 0) and append an entry for every milestone, shipped bundle, bug fix, or decision change.

---

## Current Project State
- **Active Phase:** Phase 1 — Data Validation & Golden Specimen Discovery (Tooling shipped; ready for live Analyst API smoke test + specimen scan in WSL)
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
