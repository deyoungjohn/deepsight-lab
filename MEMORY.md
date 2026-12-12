# MEMORY.md — Permanent Build Memory & Changelog

Permanent operational memory for all agents working on **Deepsight**. Always read this file after `git pull` (Rule 0) and append an entry for every milestone, shipped bundle, bug fix, or decision change.

---

## Current Project State
- **Active Phase:** Phase 4 — Hardening, Deployment, Demo Recording & Dec 14 README Unmasking (Phase 3 UI COMPLETE on 2026-12-07)
- **Hackathon Deadline:** December 15, 2026 (23:59 UTC)
- **Lab Repo (`deepsight-lab`):** `~/Projects/deepsight-lab` (`deyoungjohn/deepsight-lab`, default branch: `main`)
- **Code Repo (`deepsight`):** `~/Projects/deepsight-lab/deepsight` (`deyoungjohn/deepsight`, `main` at `e89063f` + `ab70d7e` bundled)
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

### 2026-12-07 — Session 6: Stealth OpSec Guard & Phase 2 Complete
- **Stealth OpSec Shipped:**
  - Scrubbed `deepsight/README.md` and `package.json` description.
  - Added `tests/stealth-guard.test.ts` to fail CI if forbidden hackathon/strategy keywords appear in `README.md`.
  - Scheduled Google Tasks reminder for **2026-12-14 09:00 AM** to remove the stealth guard and publish the full hackathon README.
- **Phase 2 Backend & Graph Engine Shipped (`deepsight-phase2.bundle.zip` -> PR `feat/phase2-graph-engine-and-proxy`):**
  - `src/graphTypes.ts` + `src/graphBuilder.ts`: Normalized `DeepsightGraph` (`nodes`, `transfer`/`shadow_cabal`/`wash_loop` edges, connected-component `clusters`, 1-hour `timeline` buckets, CEX `overhang`).
  - `src/cache.ts` (60s TTL + in-flight deduplication), `src/liveAnalyzer.ts` (`<= 32` call live budget + instant snapshot replay), `src/server.ts` (`/api/health`, `/api/specimens`, `/api/graph/specimen/:slug`, `/api/graph/live/:mint`).
  - Verified against all 3 real 4.4 MB frozen snapshots (`PUMP`, `ՍЅᎠТ`, `1WIN`) in `71.5ms` total (`7/7` tests passing, 0 errors).
- **Next Action:** Start **Phase 3** — build the interactive 3-lens Bubblemaps-style D3-force canvas UI connected to `src/server.ts`.

### 2026-12-07 — Session 7: Phase 3 Interactive 3-Lens Bubble Map UI Shipped
- **Code Shipped (`deepsight-phase3.bundle.zip` -> PR `feat/phase3-interactive-bubble-map-ui`):**
  - Built zero-build-bloat 60fps HiDPI HTML5 Canvas force-directed graph (`public/app.js`, `public/styles.css`, `public/index.html`) served directly by `src/server.ts` (`npm start` at `http://localhost:8787`).
  - Features 3 toggleable lenses (Ghost & Shadow Cabal, Anomalous X-Ray with Organic/Anomalous split bar, LP Choreography with synchronized hourly timeline scrubber), CEX Dump-to-Depth Overhang panel, cluster filter cards, wallet deep-dive inspector with Solscan links, 3 one-click Golden Specimen buttons (`PUMP`, `ՍЅᎠТ`, `1WIN`), live SPL mint search, and persistent `Data by CoinGecko API` attribution.
  - Added full-stack HTTP server + UI test suite (`tests/server.test.ts`).
- **Verification:** `node --check public/app.js` + `npm run clean && npm run build && npm run typecheck && npm test` passed (`8/8` tests across 4 suites, including stealth README guard).
- **Next Action:** Start **Phase 4** — visually inspect the live app at `http://localhost:8787`, deploy publicly (Render/Railway/Fly.io), record the 2-minute demo video, and on **2026-12-14** remove `tests/stealth-guard.test.ts` and publish the full hackathon `README.md`.

### 2026-12-07 — Session 8: Dual-Theme Solverr AppShell, Landing Pages & Rectangle Theme Toggle Shipped
- **Code Shipped (`deepsight-appshell-ui.bundle.zip` -> PR `feat/phase3-appshell-and-landing`):**
  - Implemented dual-theme design tokens from `UI/app-dark.webp` & `UI/app-light.webp` with `beui.dev` rectangle View Transition theme toggle (`public/theme.js`).
  - Built Solverr-inspired floating-card AppShell (`22px` cards, collapsible `244px`/`74px` sidebar with cookie persistence, mobile drawer, live page/SPL-mint search, `animate-page-in` transitions).
  - Shipped public routes (`/`, `/how-it-works`, `/docs`) and 5 in-app pages (`/app/overview`, `/app/explorer`, `/app/wash-xray`, `/app/lp-monitor`, `/app/specimens`) with theme-aware 60fps Canvas graph (`public/graph-engine.js`).
- **Verification:** `node --check` on all 3 JS modules + `npm run clean && npm run build && npm run typecheck && npm test` passed (`8/8` tests across 4 suites).

### 2026-12-07 — Session 9: UI Polish — Smooth Sidebar, BouncyAccordion FAQ & Brand SVG (`4502f85`, PR #8)
- **Code Shipped (`deepsight-ui-polish.bundle.zip` -> merged `4502f85`):**
  - Fixed sidebar collapse/expand jitter by mutating `.sidebar-card.collapsed` in-place via `toggleSidebarInPlace()` instead of wiping `rootEl.innerHTML` (`F-012`).
  - Wired `public/deepsight.svg` into the orange rounded-corner `.brand-mark` logo box.
  - Ported `beui.dev` `BouncyAccordion` for the `/` FAQ section.
  - Moved the lens callout banner above the canvas viewport, added `fitToView()` and radius-aware non-clipping bubble labels, and eliminated horizontal scrollbars.

### 2026-12-07 — Session 10: Solana Mini Meme Explorer, BeUI Switch, Orange Favicon & FDV/Copy Fixes (`e89063f`, PR #9)
- **Code Shipped (`deepsight-meme-explorer.bundle.zip` -> merged `e89063f`):**
  - Built `src/memeExplorer.ts` + `/app/tokens` + `/api/explorer/tokens` + `/api/explorer/traders` and a 1-click **Quick-Scan Solana Memes** strip on `/app/overview` (BONK, WIF, PENGU, TRUMP, FARTCOIN, POPCAT, PNUT, MEW, etc.) across `24H`, `7D`, `30D`, `90D`, `MTD`, `YTD` windows with Min MCap / Liquidity / Activity / Age filters and live CoinGecko API enrichment. Golden Specimens remain untouched.
  - Fixed the `$73.97B` Shadow Cabal holding distortion on `ՍЅᎠТ` (`F-013`) via `isPaperFdvInflated` + `effectiveHoldingUsd` on `ClusterSummary`.
  - Replaced solid sidebar/navbar theme buttons with a BeUI spring-driven Light/Dark sliding pill switch (`role="switch"`).
  - Generated lightweight `12 KB` `public/favicon.svg` wrapping `deepsight.svg` inside the orange rounded-corner box.
  - Scrubbed all raw API booleans (`is_anomalous=true`, `include_anomalous=true`, `depth=true`) and internal cache/budget/latency metrics (`60s TTL`, `<=32 calls`, `<50ms`) from user-facing screens.

### 2026-12-07 — Session 11: Liquid Glass Tabs/Select/Search, BeUI Pagination & CTA Tooltip Fix (`ab70d7e`)
- **Code Shipped (`deepsight-liquidglass-pagination.bundle.zip` -> branch `feat/liquidglass-beui-pagination`):**
  - Ported `GlassTabs`, `GlassSelect`, and `GlassSearch` (`public/liquid-glass.js`) from `liquidglass.onemorethink.dev` across all tab bars, select menus, and search bars site-wide (zero native `<select>` elements remaining).
  - Ported `beui.dev/components/motion/pagination` (`public/beui-pagination.js`) and capped every table across the app at **10 rows per page** (`TABLE_PAGE_SIZE = 10`).
  - Removed redundant `OG Meme` / `Latest` category badges from Meme Explorer token rows.
  - Fixed the `ss 1` tooltip-over-CTA z-index bug (`F-014`) by moving `.empty-lens-cta` to a compact top-center frosted banner at `z-index: 25` (above `.tooltip` at `z-index: 20`).
- **Next Action:** Align on Bubble Explorer rebuild architecture (per-token dedicated explorer view + 3 distinct behavioral lens tabs), then enter Phase 4 deployment & demo recording.

### 2026-12-07 — Session 12: Dynamic Per-Token `/app/bubble/<mint>` Rebuild & Expanded Token Explorer
- **Code Shipped (`deepsight-token-bubble-explorer.bundle.zip` -> `refs/heads/feat/token-bubble-explorer-rebuild`):**
  - Bundles both the unmerged Session 11 Liquid Glass + BeUI Pagination work and the new per-token Bubble Explorer rebuild on a properly named branch ref (`F-016`).
  - Added dynamic `/app/bubble/<token-contract>` SPA routing in `src/server.ts` and rebuilt `renderTokenBubblePage(mint)` with breadcrumb back to Token Explorer, copyable contract pill, Solscan link, 4-stat telemetry bar, 3-lens `GlassTabs`, and `540px` canvas.
  - Removed standalone `Bubble Explorer` from sidebar `MAIN_NAV`; discovery now starts in `Token Explorer` (`/app/tokens`).
  - Expanded `src/memeExplorer.ts` beyond memes (Solana DeFi, DePIN, Gaming, Infra) with `isExcludedExplorerToken()` strictly blocking SOL/wSOL/LSTs and tokenized stock tokens (`xStocks`, `TSLAx`, `NVDAx`, etc.).
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`8/8` tests across 4 suites).

### 2026-12-07 — Session 13: Docked Sidebar, Orange Active Tabs, 4 Centered Explorer Tabs & Full GlassSearch
- **Code Shipped (`deepsight-glass-search-sidebar-fix.bundle.zip` -> `refs/heads/fix/sidebar-dock-orange-tabs-glass-search`):**
  - Fixed sticky sidebar docking by changing `overflow-x: hidden` to `overflow-x: clip` on `html, body` (`F-017`).
  - Fixed `.lg-search-wrap` vertical stretch inside `.sidebar-card` (`flex: 0 0 auto` instead of `flex: 1 1 220px`).
  - Styled active Liquid Glass tab lenses with Deepsight's `#f59233` orange gradient (`var(--accent-grad)`).
  - Updated Token Explorer to 4 center-aligned tabs (`Top Tokens`, `OG Memes`, `Latest Memes`, `Top Traders`).
  - Ported the full unified expanding `GlassSearch` (budding layer droplets, inline ghost completion, layer filter chips, ranked keyboard-navigable results) across every search bar site-wide.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`8/8` tests across 4 suites).

### 2026-12-07 — Session 14: Exact BeUI ThemeToggle, <=30d Latest Memes Recency Guard & Invertible Sort
- **Code Shipped (`deepsight-theme-latest-sort-fix.bundle.zip` -> `refs/heads/fix/beui-theme-toggle-latest-memes-invert-sort`):**
  - Replaced the buggy sliding theme switch with the exact `beui.dev/components/motion/theme-toggle` circular `ActionSwapIcon` (`animation="blur"`) button site-wide while keeping the rectangle View Transition intact.
  - Enforced a strict `<= 720h` (30 days) recency ceiling on `Latest Memes` (`F-018`), reclassified all `>30d` curated memes to `og_meme`, and added `/onchain/networks/solana/new_pools` to live catalog enrichment.
  - Made every option in the `Sort` `GlassSelect` menu invertible (`sortDir=desc|asc`) on re-click with live `↓`/`↑` direction indicators.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`8/8` tests across 4 suites).

### 2026-12-07 — Session 15: Bubble Explorer Empty-Telemetry & Zero-Flag Polish
- **Code Shipped (`deepsight-bubble-empty-state.bundle.zip` -> `refs/heads/fix/bubble-empty-states-and-lp-space`):**
  - Eliminated the awkward empty `.timeline-bars` rectangle in LP Choreography when `timeline.length === 0`.
  - Stopped drawing a lonely `$0.00` Pool Core circle when `nodes.length === 0` (`public/graph-engine.js`).
  - Added a compact `320px` centered Empty Telemetry Card (with Token Explorer & PUMP Specimen actions) and clean-flow notes so zero-flag / unindexed tokens never render dead `540px` blank voids.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`8/8` tests across 4 suites).

### 2026-12-07 — Session 16: Graph Zero-Flag Rendering & Empty Pool Core Fix
- **Code Shipped (`deepsight-graph-zero-flag-fix.bundle.zip` -> `refs/heads/fix/graph-zero-flag-rendering`):**
  - Guarded `draw()` in `public/graph-engine.js` with `this.nodes.length > 0` so no stray `$0.00` Pool Core renders behind the Empty Telemetry Card.
  - Stopped dimming clean organic tokens to `12%` in Lens 2 and `18%` in Lens 3 when `washActorCount === 0` or `lpEventCount === 0`.
  - Checked `graph.metrics.lpEventCount === 0` in `public/app.js` so tokens with swap-only hourly buckets never render 48 empty black LP timeline slots.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`8/8` tests across 4 suites).

### 2026-12-08 — Session 18: Custom Page-Matched Loading Skeletons Across All Routes
- **Code Shipped (`deepsight-page-skeletons.bundle.zip` -> `refs/heads/feat/custom-page-skeletons`):**
  - Created `public/skeletons.js` + dual-theme shimmer & animated bubble-constellation CSS in `public/styles.css` (respecting `prefers-reduced-motion`).
  - Replaced all bare loading placeholders across `/app/overview`, `/app/tokens` (10-row Token & Top Traders tables on initial load & tab/filter switches), dynamic `/app/bubble/<token-contract>` (animated pulsing bubble constellation + 4-stat strip + right forensics rail), `/app/wash-xray`, `/app/lp-monitor`, `/app/specimens`, and cold-boot `public/index.html`.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`8/8` tests across 4 suites).

### 2026-12-08 — Session 19: Strategic Pivot to DeepSight Equities (EquiTape)
- **Code Shipped (`deepsight-equities-pivot.bundle.zip` -> `refs/heads/feat/equities-pivot`):**
  - Implemented `src/stockTypes.ts`, `src/coingeckoStocks.ts`, `src/smoke-stocks.ts` (`npm run smoke:stocks`), `src/stockScoring.ts`, `src/stockService.ts`, and `tests/stockScoring.test.ts`.
  - Removed `src/memeExplorer.ts` and replaced meme routes with `/api/stocks/*`, `/actions.json`, `/api/actions/stock/:ticker`, `/app/stocks`, `/app/stocks/:ticker`, `/app/session-xray`, `/app/parity-radar`, `/app/wallet-audit`, and `/embed/stock/:ticker`.
  - Rebuilt `public/app.js`, `public/skeletons.js`, `public/index.html`, and `public/styles.css` with Basis Heatmap, Ticker Consolidated Tape + Smart-Money Graph (with Copy Blink / Copy Embed), 24/7 Session X-Ray, Parity & Stock-Quoted DeFi Radar, and Phantom/Solflare Wallet Equity Audit.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`12/12` tests, 0 errors, stealth-guard passing).
- **Next Action:** Run `npm run smoke:stocks` locally with your CoinGecko Analyst API key to verify live `/rwas/*`, `quote_token_preset=rwa_stock`, and `/wallets/{addr}/pnl?networks=solana` responses.

### 2026-12-08 — Session 20: Fix `/rwas/{id}` `tokens=true` Parameter & Smoke Test (`F-019`)
- **Code Shipped (`deepsight-rwa-tokens-fix.bundle.zip` -> `refs/heads/fix/rwas-tokens-true-param`):**
  - Updated `CoinGeckoStocksClient.getRwaSolanaWrappers()` to pass `tokens=true&tokenized_market_data=true` and parse `issuer_details.name` and `tokenized_market_data`.
  - Updated `src/smoke-stocks.ts` to filter out commodities/gold/treasuries first when locating multi-wrapper Solana equities.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`12/12` tests).

### 2026-12-08 — Session 22: Zero-Copy-Paste `lightsail-ops.sh` CLI Wired to `ssh lightsail2`
- **Lab Tooling Shipped (`deepsight-lab-lightsail-ops.bundle.zip` -> `refs/heads/feat/lightsail-ops-cli`):**
  - Added `scripts/lightsail-ops.sh` targeting `ssh lightsail2` with flags: `--deploy --domain <domain>`, `--update`, `--status`, `--logs [N] [-f]`, `--backup`, `--restart`, `--smoke`, `--ssh`, and `--help`.
  - Automatically syncs local `.env` securely (`chmod 600`), provisions Node 20 + Caddy HTTPS + `systemd`, persists config in `~/.deepsight-lightsail.conf`, and pulls remote backups into `~/Projects/deepsight-lab/backups/`.

### 2026-12-08 — Session 23: Live Lightsail Deployment (`deepsight.incepture.dev`), Multi-Site Caddy Restore & Zero-Fake-Wallet Fix (`F-020`, `F-021`)
- **Ops Recovery (`lightsail2`):** Restored `voucha.incepture.dev` (`next-server` on `127.0.0.1:41780`) in `/etc/caddy/Caddyfile` and isolated `deepsight.incepture.dev` (`node` on `127.0.0.1:8787`) into `/etc/caddy/sites-enabled/deepsight.caddy` via `import /etc/caddy/sites-enabled/*.caddy`.
- **Code Shipped (`deepsight-no-fake-wallets.bundle.zip` -> PR #19 `20b0138`):**
  - Removed all synthetic wallets (`Retail888111...`, `7xKq...`) and placeholder mints from `src/stockService.ts`.
  - Replaced silent preview fallback with real verified Solana SPL mint fallback + live CoinGecko Onchain pipeline.
  - Added regression assertions in `tests/server.test.ts` blocking synthetic addresses from API outputs (`12/12` tests passing).
- **Live Endpoint Verification (`https://deepsight.incepture.dev` & `https://voucha.incepture.dev`):**
  - All 13 SPA/static routes, `/api/health`, `/api/stocks/markets` (100 RWAs), `/api/stocks/heatmap` (10/10 live), `/api/stocks/NVDA` (4 wrappers, `$5.07M` reserves, 611 trades), `/api/stocks/MSTR` (3 wrappers, `$1.68M` reserves, 0 fake wallets), `/api/stocks/TSLA` (4 wrappers, `$3.68M` reserves), `/api/stocks/rwa-quoted-pools` (20 pools), `/actions.json`, `/api/actions/stock/NVDA` (`https://` icon), and `/api/stocks/wallet/{addr}/audit` returned **HTTP 200**.

### 2026-12-08 — Session 24: Live Telemetry Tuning — Smart-Money Whales, True DEX Spreads & Off-Hours Drift (`F-022`)
- **Code Shipped (`deepsight-live-telemetry-tuning.bundle.zip` -> `refs/heads/fix/live-smart-money-spread-and-drift` `5f136f3`):**
  - Fixed reversed DEX pool pricing (`SOL / NVDAON`) in `src/coingeckoStocks.ts` via `base_token` vs. `quote_token` mint matching.
  - Anchored each wrapper's price to its deepest live Solana DEX pool (`>=$10K` reserve, outlier-guarded) in `src/stockService.ts` to expose real onchain cross-issuer spreads in bps.
  - Lowered swap PnL threshold to `$250`, expanded wallet PnL lookups to 10 (swaps + cross-wrapper shared wallets + top traders), and tuned conviction bias threshold to `$1,000` in `src/stockScoring.ts`.
  - Added nested `market_chart` parsing + canonical RWA reference price fallback so `offHoursDriftBps` computes reliably.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`12/12` tests).

### 2026-12-08 — Session 25: Stabilize Force-Graph Physics, Wrapper Labels & Dust-Pool Parity Guard (`F-023`)
- **Code Shipped (`deepsight-graph-physics-fix.bundle.zip` -> `refs/heads/fix/graph-physics-labels-and-dust-pool-spread`):**
  - Added alpha cooling, radius-aware edge spring lengths, velocity clamping, and radial hub/whale initial placement in `public/graph-engine.js` so dense smart-money graphs settle smoothly with zero jitter.
  - Updated bubble inner labels and hover tooltips to display wrapper symbols (`MSTRX`, `MSTRON`, `MSTR`), smart-money PnL figures, and Equities roles (`Wrapper Pool`, `Smart Money`, `Profitable Trader`) instead of `"C1"` / `(ghost)`.
  - Raised DEX parity pool reserve floor to `>= $25,000` with `0.85x–1.15x` outlier guard in `src/stockService.ts` so illiquid dust pools cannot trigger bogus spreads (like `3508 bps` on MSTR).
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`12/12` tests).

### 2026-12-08 — Session 26: Retail UX Polish — Invertible Inspector, Zero-Shake Tabs, Full Skeletons & Clean Wallet Audit (`F-024`)
- **Code Shipped (`deepsight-ux-polish-s26.bundle.zip` -> `refs/heads/fix/ux-polish-inspector-scrollbar-skeletons-wallet`):**
  - Made bubble selection invertible (click selects, second click or canvas background deselects; drag does not toggle off).
  - Eliminated horizontal tab-switch shake via `scrollbar-gutter: stable` on `html`.
  - Bounded `DEX Liquidity Breakdown` inside a `310px` scrollable container grouping `<$1K` dust venues so the right rail stays flush with the bubble canvas.
  - Simplified bubble readability for retail traders: removed noisy `"1 shared"` edge boxes, set `24px` minimum radius on wrapper hubs so every symbol renders cleanly, and added plain-English Node Inspector takeaways.
  - Removed `↗` from all `Inspect` buttons, stretched all page skeletons to full viewport height (`min-height: calc(100vh - 140px)` + 8–9 rows), and removed the leftover `7xKqNVDA...1111` default wallet and auto-audit from `/app/wallet-audit`.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`12/12` tests).

### 2026-12-08 — Session 27: Zero-Dep Onchain SNS `.sol` Resolver, DEX Pagination (7/Page), 10 X-Ray Stocks & META `800 bps` Fix (`F-025`)
- **Code Shipped (`deepsight-sns-dex-pagination-meta-fix.bundle.zip` -> `refs/heads/feat/sns-sol-resolver-dex-pagination-and-meta-fix`):**
  - Added `src/snsResolver.ts` — pure Node.js zero-dependency onchain SNS (`.sol` / `.sns`) resolver using BigInt Ed25519 PDA derivation + Solana Mainnet JSON-RPC `getAccountInfo` (live-verified on `toly.sol` and `bonfida.sol`), wired into `GET /api/sns/resolve/:domain`, `GET /api/stocks/wallet/:addressOrDomain/audit`, Wallet Equity Audit, and global sidebar search.
  - Replaced internal scrolling on `DEX Liquidity Breakdown` with `BeUI Pagination` capped at **7 venues per page**.
  - Fixed `.canvas-header-bar` (`flex-wrap: nowrap`) and shortened the Lens 1 subtitle so `Fit View` and `Pause` stay pinned top-right.
  - Expanded `24/7 Session X-Ray` ticker tabs from 7 to all 10 curated Solana equities (`NVDA`, `TSLA`, `AAPL`, `SPY`, `QQQ`, `COIN`, `MSTR`, `MSFT`, `META`, `GOOGL`).
  - Fixed META's bogus `800 bps` spread in `src/stockService.ts` by requiring `volume24hUsd >= $1,000` and sorting by 24h volume so dead `$0`-volume pools cannot skew cross-issuer parity.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed (`12/12` tests).

### 2026-12-08 — Session 28: Property-Based Invariant Suite, MEV Router Filter, Scoped Canvas Deselect & X-Ray Search Bar (`F-026`)
- **Live 10-Stock Audit (`deepsight.incepture.dev/api/stocks/heatmap`):** Verified all 10 live spreads are clean (`12–101 bps`; META fixed from `800 bps` to `17 bps`), and caught `MfDuWeqS...` (`$3.07B` MEV/arb router) + `GCvHhEUY...` (`$344M` bot) polluting Lens 1 smart-money bubbles.
- **Code Shipped (`deepsight-pbt-canvas-xray-router-fix.bundle.zip` -> `refs/heads/fix/invariants-pbt-canvas-click-xray-search-and-router-filter`):**
  - Added deterministic 400-trial property-based test suite (`tests/stockInvariants.test.ts`) verifying `selectBestLivePool()`, multi-wrapper parity bounds, MEV/router & synthetic wallet exclusion, and DST session/Lens 2 percentage invariants.
  - Filtered out MEV/router/vault accounts (`MfDuWeqS...` and `>$250M` realized PnL distortions) in `src/stockService.ts`.
  - Fixed Node Inspector Solscan link clickability in `public/graph-engine.js` by scoping deselect strictly to clicks starting inside the canvas (`_pointerDownInCanvas`).
  - Added a `GlassSearch` bar on `24/7 Equity Session X-Ray` for any Solana tokenized stock and refactored tab switching to update `#session-xray-body` in-place (plus `html { overflow-y: scroll; scrollbar-gutter: stable; }`) eliminating tab-switch shake.
  - Dimmed all search input placeholders (`opacity: 0.45`) across dark and light modes.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed **`16/16` tests across 5 suites**.
### 2026-12-08 — Session 29: Full 100-Stock Live CoinGecko Audit & Bug Fixes (`F-027`)
- **Live 100-RWA Audit (`https://deepsight.incepture.dev/api/stocks/markets`, `151.2s`):**
  - Audited all **100 RWAs** returned by CoinGecko's RWA catalog.
  - **69** had live Solana wrappers with clean parity spreads, **0** MEV router leaks, **0** synthetic wallet leaks, and **0** real `NaN`s (`MSFT` `"NaN"` substring was a false positive inside base58 txHash `3BbG93RMCpXYq6piNaNSVKa5...`).
  - **3** RWAs had `0` Solana wrappers.
  - **2 real bugs caught across the 100-stock universe:**
    1. **28 `HTTP 404`s on long CoinGecko `rwaId`s (>24 chars):** `AGG`, `BAI`, `BLCR`, `BMNR`, `CORO`, `DYNF`, `EEM`, `EWY`, `FXI`, `IB01.L`, `IEFA`, `IEMG`, `IJH`, `INRO`, `INTW`, `ITOT`, `IWF`, `IWN`, `KORU`, `SGOV`, `SNXX`, `SOXL`, `SOXS`, `SQQQ`, `TLT`, `TSM` (`taiwan-semiconductor-manufacturing`), `TTWO` (`take-two-interactive-software`), `USFR`.
    2. **`STRC` (`strategy-pp-variable`) `1100 bps` bogus spread:** caused by untradable `$0`-reserve wrappers (`STRCON`/`STRC` at `$90.51`) being compared against live `STRCX` (`$100.52`, `$214.8K` reserve / `$64.1K` 24h vol).
- **Code Shipped (`deepsight-100-stock-audit-fixes.bundle.zip` -> `refs/heads/fix/long-rwa-ids-and-tradable-parity-spread`):**
  - Raised stock route regex cap from `{1,24}` to `{1,80}` in `src/server.ts`.
  - Updated `computeCrossIssuerParity()` in `src/stockScoring.ts` to compute `maxSpreadBps` across tradable Solana wrappers (`>= $5,000` DEX reserve) when present.
  - Added Property 5 (`STRC` regression) in `tests/stockInvariants.test.ts` and 34-char `rwaId` route test in `tests/server.test.ts`.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed **`17/17` tests across 5 suites**.
### 2026-12-08 — Session 30: Live 29/29 Re-Audit + Friday Pre-Close LP-Drain Alerts, `getRwaTickers()` Wiring, 60s Embed Auto-Refresh & Embed Studio SPA
- **Production Re-Audit (`https://deepsight.incepture.dev`):** Re-verified all 28 previously-404 long `rwaId`s + `STRC` live — **29/29 CLEAN, 0 FLAGGED** (`TTWO` `$673.6K`, `BMNR` `$84.3K`, `TSM` `$65.7K` all `HTTP 200`; `STRC` spread fixed from `1100 bps` to `0 bps`), bringing the full **100/100** CoinGecko RWA catalog to 100% clean.
- **Code Shipped (`deepsight-lp-drain-rwa-tickers-embed-studio.bundle.zip` -> `refs/heads/feat/lp-drain-alerts-rwa-tickers-embed-studio`):**
  - **Friday 16:00 ET Pre-Close LP-Drain Alerts (`src/stockTypes.ts`, `src/stockScoring.ts`, `public/app.js`):** Added `isFridayPreCloseWindow()` (Fri 13:00–16:00 ET) and `computeLpDrainAlert()` (`NONE`, `PRE_CLOSE_WATCH`, `LP_DRAIN_WARNING`, `CRITICAL_PRE_CLOSE_DRAIN`) flagging `>=15%` reserve drops or `>=70%` LP removal flow (`>=$25K`), rendered as badges on Stock Detail, Parity Radar, and Embed cards.
  - **`getRwaTickers()` Wiring (`src/stockService.ts`, `public/app.js`):** Fetched CoinGecko `/rwas/{id}/tickers` in parallel with `/market_chart` inside `evaluateStock()` and rendered a paginated **"Global RWA Venues — CEX & DEX"** table (7 rows/page) on Stock Detail.
  - **60s Embed Auto-Refresh & Long-ID Client Routing (`public/app.js`):** Upgraded `/embed/stock/:ticker` with 60-second silent background refresh, pulsing live dot + timestamp, `?theme=light|dark` override, and raised client-side SPA regexes from `{1,24}` to `{1,80}`.
  - **Embed Studio & Live Blog Demo SPA (`/app/embed-demo` & `/embed-demo`):** Built an interactive publisher showcase directly inside DeepSight featuring a simulated Substack/research dispatch with a real live `<iframe>` widget, ticker tabs + 100-RWA search bar, theme switcher, and one-click `<iframe>` snippet copy.
- **Verification:** `npm run clean && npm run build && npm run typecheck && npm test` passed **`18/18` tests across 5 suites**.
### 2026-12-08 — Session 31: True 100-RWA Squarified Treemap Heatmap, Structured Input Validation, Big Parity Tabs & External `/embed-widget` (`F-028`)
- **Code Shipped (`deepsight-treemap-validation-embed-widget.bundle.zip` -> `refs/heads/feat/true-treemap-heatmap-validation-and-ux`):**
  - **True 100-RWA Squarified Treemap (`public/treemap.js`, `src/coingeckoStocks.ts`, `public/app.js`):** Fixed `/rwas/markets` to parse nested `tokenized_market_data` + `sparkline=true` + `24h,7d,30d` changes, and replaced the 10-card grid with a Kaito-style squarified treemap covering all 100 RWAs (`Top 20 > Top 21–50 > Top 51–100`), sized by Market Cap or 24h Volume, colored by `24H/7D/30D` performance, with `#1/#2/#3` rank badges, 7d SVG sparklines, and live Solana spread/reserve tooltips.
  - **Structured Client-Side Input Validation (`public/app.js`, `public/styles.css`):** Wallet Equity Audit disables `"Audit Wallet"` until a valid Solana Base58 address (32–44 chars) or `.sol`/`.sns` domain is entered; 24/7 Session X-Ray and `/embed-widget` disable submit until the input matches a verified ticker/ID from CoinGecko's 100-RWA catalog, with a live autocomplete dropdown.
  - **Parity & DeFi Radar Big Centered Tab Switcher (`public/app.js`):** Added a large centered horizontal tab switcher at the top of `/app/parity-radar` toggling cleanly between `Cross-Issuer Parity Monitor` and `Stock-Quoted Solana DeFi Pools`.
  - **External `/embed-widget` Page + Embed Skeleton (`src/server.ts`, `public/app.js`, `public/styles.css`):** Removed `Embed Studio` from the in-app sidebar, moved it to the standalone public `/embed-widget` page, added an animated shimmer skeleton to `/embed/stock/:ticker`, and eliminated iframe scrollbars.
- **Verification:** `node --check` on `public/treemap.js` & `public/app.js` + `npm run clean && npm run build && npm run typecheck && npm test` passed **`18/18` tests across 5 suites**.
### 2026-12-08 — Session 32: Unified Predictive Search Template Across All 100 RWAs & Clean Wallet Address Input
- **Code Shipped (`deepsight-unified-predictive-search.bundle.zip` -> `refs/heads/feat/unified-predictive-search-and-wallet-input`):**
  - **Unified Liquid Glass Predictive Search (`public/liquid-glass.js`, `public/app.js`, `public/styles.css`):** Upgraded `buildEquitySearchLayers()` to index all **100 CoinGecko RWAs** (with live Solana spread/reserve enrichment when available) and made `bindGlassSearch()` idempotently re-bindable. Wired the exact sidebar predictive template (inline ghost completion, `Tab`/`ArrowRight` accept, keyboard navigation, ranked rows) into **every** equity search bar across the site: Sidebar, Heatmap Treemap filter (widened via `.treemap-search-slot`), 24/7 Session X-Ray, and `/embed-widget` (while preserving strict structured validation so submit stays disabled until a verified equity is matched).
  - **Wallet Audit Input Polish (`public/liquid-glass.js`, `public/app.js`):** Added `showIcon: false` to `renderGlassSearchHtml()` and removed the left magnifying-glass search icon from the Wallet Equity Audit address/SNS input.
- **Verification:** `node --check` on `public/liquid-glass.js`, `public/treemap.js`, `public/app.js` + `npm run clean && npm run build && npm run typecheck && npm test` passed **`18/18` tests across 5 suites**.
### 2026-12-09 — Session 33: Clean `Pair` Labels in Global RWA Venues — CEX & DEX
- **Code Shipped (`deepsight-rwa-venues-clean-pairs.bundle.zip` -> `refs/heads/fix/rwa-tickers-clean-pair-labels`):**
  - **`src/stockService.ts`:** Added `KNOWN_QUOTE_SYMBOLS` and `formatTickerSymbol()` to resolve known tokenized equity wrapper mints (e.g., `XSC9QVGR… -> NVDAX`), Solana/EVM stablecoins & gas tokens (`USDC`, `USDT`, `SOL`, `WETH`, `WBNB`, `USD1`, `USDS`), and cleanly truncate any unmapped 42-char EVM hex or 32–44-char Solana Base58 contract addresses (`0xD060…9EEC`) in `rwaTickers`.
  - **`public/app.js`:** Added defensive client-side address truncation when rendering `Global RWA Venues — CEX & DEX` `Pair` cells.
- **Verification:** `node --check public/app.js` + `npm run clean && npm run build && npm run typecheck && npm test` passed **`18/18` tests across 5 suites**.
### 2026-12-09 — Session 34: Sharp Borderless Treemap Tiles, Working Input Clear Button & Paginated Stock-Quoted Pools
- **Code Shipped (`deepsight-treemap-clear-pools.bundle.zip` -> `refs/heads/fix/treemap-sharp-tiles-clear-btn-and-more-pools`):**
  - **Sharp, Borderless, Tightly-Packed Heatmap Cards (`public/styles.css`):** Removed `border` and `border-radius` from `.tm-tile-inner` (including `.tm-top3`) and reduced `.tm-tile` padding from `3px` to `1px` (2px hairline gap between tiles).
  - **Working `×` Clear Button Everywhere (`public/liquid-glass.js`, `public/app.js`):** Fixed `clearBtn` click handler to call `updateResults(false)` and dispatch a native `input` event so external validation listeners re-run immediately, and wired `bindGlassSearch()` on `wallet-audit-input` (plus `input` event dispatch on Phantom/Solflare wallet connect) so the `×` clear button works on Wallet Equity Audit.
  - **Paginated Stock-Quoted Solana DeFi Pools (`src/coingeckoStocks.ts`, `src/stockService.ts`):** Updated `getRwaStockQuotedPools()` to paginate `page: 1..5` (up to `100` pools, stopping early if a page returns `<20` rows) instead of stopping at `page: 1` (CoinGecko megafilter's 20-item page size).
- **Verification:** `node --check` on `public/liquid-glass.js` & `public/app.js` + `npm run clean && npm run build && npm run typecheck && npm test` passed **`18/18` tests across 5 suites**.
### 2026-12-09 — Session 35: Docked AppShell Sidebar (Single Scrollbar) & Solana Wallet Standard Adapter
- **Code Shipped (`deepsight-sidebar-dock-wallet-adapter.bundle.zip` -> `refs/heads/fix/sidebar-docking-and-solana-wallet-adapter`):**
  - **Docked Sidebar & Single Scrollbar (`public/styles.css`):** Moved `overflow-x: clip; overflow-y: auto; scrollbar-gutter: stable;` exclusively onto `html` and removed `overflow-y: scroll` from `body`, eliminating the double right-hand scrollbar and restoring `position: sticky` viewport docking on `.sidebar-aside`.
  - **Full Solana Wallet Standard Adapter (`public/solana-wallet-adapter.js`, `public/app.js`, `public/styles.css`):** Built a zero-dependency implementation of the official Solana Wallet Standard (`wallet-standard:app-ready` / `wallet-standard:register-wallet`) plus legacy injected provider fallback (Phantom, Solflare, Backpack, Jupiter, OKX, Coinbase, Trust, Brave, Glow, Magic Eden, Bitget, Exodus, Coin98) with a themed wallet picker modal showing real wallet icons, `Detected` badges, disconnect support, and install links.
- **Verification:** `node --check` on `public/solana-wallet-adapter.js` & `public/app.js` + `npm run clean && npm run build && npm run typecheck && npm test` passed **`18/18` tests across 5 suites**.
### 2026-12-09 — Session 36: X-Ready PNG Share Cards & FOMO-Style 2026 Solana Stock Trading Wrapped Video
- **Code Shipped (`deepsight-share-cards-and-wrapped.bundle.zip` -> `refs/heads/feat/share-cards-and-2026-wrapped-video`, includes Session 35):**
  - **One-Click 1200×630 PNG Share Cards (`public/share-card.js`, `public/app.js`):** Added zero-dependency Canvas PNG share card downloads on Stock Detail (`Share Card (PNG)`) and the 100-RWA Basis Heatmap (`Share PNG`), rendering live spreads, off-hours drift, smart-money flow, reserves, treemap sparklines, and CoinGecko attribution.
  - **2026 Solana Stock Trading Wrapped Video (`/app/wrapped`, `GET /api/stocks/wallet/:address/wrapped`, `public/wrapped-video.js`, `src/coingeckoStocks.ts`, `src/stockService.ts`, `src/server.ts`):**
    - Wired CoinGecko Analyst+ `/onchain/wallets/{address}/pnl` (`token_stats[]`), `/onchain/networks/solana/wallets/{address}/trades`, and `/onchain/wallets/{address}/balances` into a 2026 weekly equity PnL curve + notable big-buy callouts (plus a clearly labeled `Watch Sample Demo` mode for wallets without 2026 stock trades).
    - Built a zero-dependency 720×900 60fps FOMO-style Canvas video engine with glowing weekly PnL line, floating right-axis value badge, smooth pop-up stock buy callouts that rise from the line and fade to opacity 0, live ticking PnL readout, final 3-column summary reveal (`Current Stock Worth`, `Started Buying`, `Trades · Win Rate`), and native browser `MediaRecorder` video export (`.mp4`/`.webm`) + final-frame PNG export.
- **Verification:** `node --check` on `public/share-card.js`, `public/wrapped-video.js`, `public/solana-wallet-adapter.js`, `public/app.js` + `npm run clean && npm run build && npm run typecheck && npm test` passed **`18/18` tests across 5 suites**.

### Session 37 (2026-12-09) — 9:16 Wrapped Video v2, Looping FOMO Audio, 5-Step Pipeline Loader & Zero-Refetch Tab Cache
- **Zero-Refetch SPA Tab Caching (`public/app.js`):** Added in-memory page caches (`quotedPoolsCache`, `walletAuditCache`, `wrappedCache`, `lastWrappedKey`) alongside existing heatmap/session/parity caches and bypassed loading skeletons when cached data is present, so switching between sidebar tabs makes zero redundant CoinGecko API calls until a full page reload.
- **9:16 Wrapped Video Upgrades (`public/wrapped-video.js`, `public/styles.css`):**
  - Switched video canvas to true **9:16** (`720×1280`).
  - Rendered **alternating green (`#22c58b`) / red (`#f0565c`)** line segments dynamically per up/down move.
  - Embedded the **DeepSight owl logo (`/deepsight.svg`)** inside a crisp `#111318` rounded badge in the amber footer bar.
  - Displayed **video generation date** (`Dec 9, 2026`) at top right.
  - Removed the `deepsight.incepture.dev` web URL from the video footer, leaving only **`Data by CoinGecko API`**.
  - Auto-recorded video + audio via `MediaRecorder` on **first playback**, making **Download Video** instant with zero re-render.
  - Added **Share to X** button (native Web Share API file sharing where supported; instant video download + pre-filled X composer intent fallback on desktop) and **Sound / Muted** toggle.
- **Extracted Looping FOMO Audio (`public/wrapped-audio.mp3`, `src/server.ts`):** Extracted 48kHz stereo 128kbps MP3 audio track (`169 KB`, `10.75s`) from the user's FOMO reference MP4 via `ffmpeg`, registered `.mp3` (`audio/mpeg`) in `src/server.ts`, and routed looping Web Audio playback (`source.loop = true`) to both speakers and `MediaStreamDestination` for muxed video recording.
- **5-Step Connected Pipeline Loader (`public/app.js`, `public/styles.css`):** Built connected step nodes (`1..5`: Fetching Wallet → Scanning Trades → Triangulating → Parsing Curve → Piecing Video) with animated connecting lines — horizontal left-to-right on desktop and vertical top-to-bottom on mobile (`@media (max-width: 768px)`).
- **Visual & Test Verification:** Visually inspected rendered desktop horizontal loader (`1440px`), mobile vertical loader (`390px`), and 9:16 video canvas (`720×1280`) in headless Chrome; `npm run clean && npm run build && npm run typecheck && npm test` passed 18/18 tests.
- **Bundle:** `deepsight` branch `feat/wrapped-v2-9x16-audio-pipeline-and-page-cache` (`e5f32a5`).

### Session 38 (2026-12-09) — Full Mobile Responsive Layout Overhaul & Portrait Squarified Treemap
- **Deploy Command Locked:** `fetch-deepsight-bundles.sh && apply-deepsight-bundles.sh && lightsail-ops.sh --update && npm start`.
- **Zero Horizontal Overflow Across All Mobile Pages (`public/styles.css`):** Added `overflow-x: clip; max-width: 100%;` on `body`/`.app-shell`, `min-width: 0; max-width: 100%;` on `.page-header-card`, `.section-card`, `.data-table-wrap`, and contained horizontal scroll inside `.page-header-actions > .lg-tabs` (e.g. 24/7 Session X-Ray 10-ticker preset bar) and `.data-table-wrap` tables so the mobile viewport never pans sideways (`scrollWidth === innerWidth === 390` verified on all 4 pages).
- **Centered Full-Width Actions & Stacked Form Search Bars (`public/styles.css`):** Centered and stretched `.page-header-actions` and `.section-head` buttons on `<= 768px`, turned `.radar-big-tabs-wrap .lg-tabs` into a 2-column equal-width grid with wrapping centered labels (zero right-edge clipping), aligned the Heatmap `24H` selector and `Share PNG` button to equal width/height, and stacked full-width form inputs (`Wallet Equity Audit`, `2026 Wrapped`, `Session X-Ray`) cleanly over a full-width centered submit button on `<= 640px`.
- **Portrait-Aware Mobile Squarified Treemap (`public/app.js`):** Updated `renderTreemap()` to compute portrait virtual geometry (`360×960` / `360×1260` / `360×1620`) on `<= 720px` viewports so tiles render in wide, readable 2–3 column strips with crisp tickers, ranks, `%` changes, market caps, and 7d sparklines instead of crushed 6-column slivers.
- **Verification:** Visually verified all 4 mobile views (`390×844`) in headless Chrome with `0px` horizontal overflow; `npm run clean && npm run build && npm run typecheck && npm test` passed `18/18` tests.
- **Bundle:** `deepsight` branch `fix/mobile-responsive-layout-audit`.

### Session 39 (2026-12-09) — BeUI Overflow Tabs, Openrail Expandable Chevron Tables (All 7 Tables), Mobile Stock Canvas & Wallet State Isolation
- **GlassSelect Scroll-Close & Z-Index Fix (`public/liquid-glass.js`, `public/styles.css`):** Closed open `GlassSelect` popups (`24H / 7D / 30D`) automatically on page scroll and raised `.mobile-nav` `z-index` to `70` (above `.lg-select-popup` `50` and `.treemap-topbar` `25`) so the time select dropdown never snaps/floats over the sticky mobile navbar.
- **BeUI Overflow Tabs (`public/liquid-glass.js`, `public/app.js`, `public/styles.css`):** Fixed `positionGlassLens()` to use `active.offsetLeft` / `active.offsetWidth` (accurate inside horizontally scrollable rails) and implemented the BeUI `OVERFLOW` tabs pattern (`.lg-tabs-overflow-shell` with `<` / `>` scroll buttons, edge gradient fade masks, `ResizeObserver`, and auto-centering scroll) across 24/7 Equity Session X-Ray (`session-ticker-tabs`), Stock Detail (`stock-lens-tabs`), Cross-Issuer Parity & DeFi Radar (`parity-radar-view-tabs` — single-line pills, zero 2-line wrapping), and Embed Studio (`embed-demo-ticker-tabs`).
- **50/50 Size Rail (`public/app.js`, `public/styles.css`):** Added `.lg-tabs-equal-2` on `treemap-size-tabs` so `Size: Market Cap` and `Size: 24h Volume` fill exact 50/50 of their rail.
- **Openrail Smooth Expandable Chevron Tables Across All 7 Tables (`public/app.js`, `public/styles.css`):** Implemented `renderExpandableTableHtml()` + global click delegation using the exact Openrail formula (`--ease: cubic-bezier(0.2, 0, 0, 1)`, 3-layer CSS Grid `0fr -> 1fr` + opacity + double `requestAnimationFrame` + `180deg` chevron rotation, `padding: 0` on `.expand-td`, border only while open) and applied it to every multi-column table in the app: Enriched Equity Tape, Cross-Issuer Wrapper Comparison, Global RWA Venues, Stock-Quoted Solana DeFi Pools, Cross-Issuer Parity Monitor, Audited Equity Holdings, and Equities API Docs.
- **Mobile Per-Stock Canvas & Wallet Isolation (`public/app.js`, `public/styles.css`):** Contained `.explorer-toolbar`, `.explorer-grid`, `.canvas-card`, and `.bubble-canvas-viewport` cleanly within `100%` width on mobile with 50/50 `Fit View` / `Pause` buttons; separated `appState.wrappedWallet` from `appState.auditWallet` so entering a wallet in 2026 Wrapped never carries over or triggers a fetch on Wallet Equity Audit.
- **Verification:** Visually verified all mobile views (`390×844`) in headless Chrome with `0px` horizontal overflow; `npm run clean && npm run build && npm run typecheck && npm test` passed `18/18` tests.
- **Bundle:** `deepsight` branch `fix/mobile-beui-overflow-tabs-chevron-tables-and-fixes`.

### 2026-12-09 — Session 40: Full Security Audit Remediation (All 9 Findings Fixed)
- **Code Shipped (`deepsight-security-audit-remediation.bundle.zip` -> branch `fix/security-audit-remediation`, commit `2da3de6`):**
  - **HIGH-1 (URL Crash DoS):** Wrapped `new URL(req.url ?? "/", "http://deepsight.internal")` inside `try/catch` in `src/server.ts` returning HTTP `400` so untrusted `Host` headers or malformed paths cannot trigger unhandled rejections.
  - **HIGH-2 (Paid-API Fan-Out, Rate Limiting, Bounded Caches & Fetch Timeouts):**
    - Added `parseTickersParam()` capping/deduplicating `tickers` to `15` valid entries (`^[A-Za-z0-9._-]{1,32}$`) on `/api/stocks/heatmap` and `/api/stocks/wallet/:addr/audit`.
    - Added zero-dependency `SlidingWindowRateLimiter` (`60 req/min` on `/api/*`, `15 req/min` on `/api/graph/live/*`, `/wrapped`, and `/audit`, returning HTTP `429` with `Retry-After`).
    - Bounded `TtlCache` (`src/cache.ts`) and `reserveBaseline` (`src/stockService.ts`) to `500` max entries with LRU + expired-entry eviction.
    - Added `AbortSignal.timeout(10_000)` to all outbound `fetch()` calls in `src/coingecko.ts`, `src/coingeckoStocks.ts`, and `src/snsResolver.ts`.
  - **HIGH-3 (Client XSS Elimination):** Exported `escapeHtml` from `public/liquid-glass.js`, added `safeHttpUrl()` in `public/app.js`, escaped all dynamic `innerHTML` sinks across `public/app.js` and `public/graph-engine.js`, and externalized the inline theme script in `public/index.html` to `public/theme-init.js`.
  - **MEDIUM-1 (Solana Blink Cache/Host Poisoning):** Pinned `PUBLIC_ORIGIN` (`https://deepsight.incepture.dev`, configurable via env) on `/api/actions/stock/:ticker`.
  - **MEDIUM-2 (Same-Origin Path Traversal):** Added `safePathSegment()` across all 10 path-parameter interpolations in `src/coingecko.ts`.
  - **MEDIUM-3 (Wildcard CORS Restriction):** Restricted CORS to `ALLOWED_ORIGINS` allowlist on internal APIs while preserving `Access-Control-Allow-Origin: *` strictly on Solana Blink routes (`/actions.json`, `/api/actions/stock/*`).
  - **LOW-1 (Security Headers & Embed Compatibility):** Added `Strict-Transport-Security`, `Permissions-Policy`, and route-aware `Content-Security-Policy` (`media-src 'self' blob:`, `connect-src 'self' blob:`, `frame-ancestors 'self'` globally, `frame-ancestors https:` on `/embed/stock/*`) in `deploy/lightsail/Caddyfile` (removing conflicting `X-Frame-Options: SAMEORIGIN`).
  - **LOW-2 (Static Symlink Hardening & Error Sanitization):** Hardened `tryServeStatic` with `fs.realpathSync` + trailing `path.sep` and sanitized top-level API catch responses (logging full error server-side only).
  - **INFO-1 (Loopback Default & Deploy Prune):** Defaulted `HOST` to `127.0.0.1` in `src/server.ts` and added `npm prune --omit=dev` after `npm test` in `deploy/lightsail/deploy.sh`.
- **Verification:** Added `tests/security.test.ts` (9 new tests); `npm run clean && npm run build && npm run typecheck && npm test` passed (`27/27` tests across 6 suites, 0 errors); `node --check` passed on all modified `public/*.js`.
- **Production Note:** After running `lightsail-ops.sh --update`, mirror the updated `deploy/lightsail/Caddyfile` security headers into `/etc/caddy/sites-enabled/deepsight.caddy` on `lightsail2` (without touching `/etc/caddy/Caddyfile` so `voucha.incepture.dev` remains untouched).

### 2026-12-10 — Session 41: Wallet Audit v2 & Progressive 3-Stage Loading
- **Code Shipped (`deepsight-wallet-audit-v2.bundle.zip` -> branch `feat/wallet-audit-v2-progressive`):**
  - **Progressive 3-Stage API Pipeline (`src/server.ts`, `src/stockService.ts`, `src/stockTypes.ts`):**
    - `GET /api/stocks/wallet/:addr/audit/core` (Stage 1): Resolves `.sol`/`.sns`, fetches balances + `getWalletPnlDetailed()` + all ~100 CoinGecko RWAs (`listRwaStocks()`), returning per-position cost basis (`Avg Entry → Live`), Equity-Only PnL (realized + unrealized), Issuer Concentration, and `detectedTickers`.
    - `GET /api/stocks/wallet/:addr/audit/risk?tickers=...` (Stage 2): Evaluates only the wallet's held tickers (capped at 15) to compute Exit Liquidity Stress-Test (`poolDepthSharePct` + constant-product `estimatedExitImpactBps`), Cross-Issuer Rotation & Duplicate-Exposure Advisor, and the 4-pillar **Portfolio Risk Scorecard (Grade A–F, HHI, custodial/slippage/LP flags)**.
    - `GET /api/stocks/wallet/:addr/audit/activity` (Stage 3): Fetches `getWalletTrades()`, filters tokenized equity swaps, classifies them through `classifyTradingSession()` for **24/7 Trading Session DNA** (U.S. RTH, After-Hours, Asia Overnight, Europe Pre-Market, Weekend), Preferred Solana DEXs, and paginated **Recent Stock Swaps** with Solscan links.
  - **Gradual Streaming UI & Share Card (`public/app.js`, `public/share-card.js`, `public/styles.css`):**
    - Page populates incrementally as each stage lands (Stage 1 → Stage 2 → Stage 3) with a live 3-pill progress strip, inline section shimmers, `activeAuditRunId` race cancellation, full `escapeHtml()` XSS protection, Openrail expandable chevron tables on mobile, and zero-refetch `appState.walletAuditCache` restore on tab switch.
    - Added `downloadWalletAuditShareCardPng()` (`1200×630` X/Twitter-ready PNG Share Card with Grade badge, Equity PnL, HHI, and top holdings).
  - **Caddyfile Alignment (`deploy/lightsail/Caddyfile`):** Synced mutually exclusive `@not_embed` / `@embed` CSP matchers matching live `lightsail2` production config.
- **Verification:** Added `tests/wallet-audit-v2.test.ts`; `npm run clean && npm run build && npm run typecheck && npm test` passed (`28/28` tests across 7 suites, 0 errors); `node --check` passed on `public/app.js` and `public/share-card.js`.

### 2026-12-10 — Session 42: Engineer Review Data Integrity, UI Bug Fixes & Asset Optimization
- **Code Shipped (`deepsight-review-fixes.bundle.zip` -> branch `fix/review-data-integrity-and-ui-bugs`, commit `c244567`):**
  - **Backend Data Integrity (`src/stockScoring.ts`, `src/stockService.ts`, `src/server.ts`):**
    - Aggregated live Solana DEX pool `volume24hUsd` into `wrapper.volume24hUsd` inside `evaluateStock()` (fixes `$0` 24h volume on NVDA/TSLA wrappers).
    - Fixed `findLastRegularClosePrice(priceSeries, nowMs)` using `getEtDateKey()` so active `US_RTH` skips same-day ET ticks and anchors against the previous 16:00 ET regular-session close, and replaced the self-comparing `canonicalRwaPriceUsd` fallback with a 24h-derived reference or `null` (fixes fake `0 bps` off-hours drift).
    - Tightened `isExcludedInfraWallet()`: lowered `MAX_PLAUSIBLE_TRADER_PNL_USD` from `$250M` -> `$25M`, added `MAX_PLAUSIBLE_TRADER_TOKENS = 500`, `MAX_PLAUSIBLE_TRADER_TRADES = 5_000`, and `BOT_LABEL_RE` regex to filter bot/MEV market makers (e.g., `AgmL…zN51` with `$150M` PnL / `1.29M` trades).
    - Removed silent `CURATED_QUOTED_POOLS` (`…1111`) fake fallback in `getRwaStockQuotedPools()` when live client is configured; Parity Radar now renders an honest empty/retry state when live pools return empty.
    - Bumped `evalCache` TTL to `5m` and added background `warmTopTickersCache(["NVDA", "TSLA", "SPY", "QQQ", "AAPL", "MSTR", "COIN", "SPCX"])` on boot (1.5s) and every `4.5m` (`.unref()` timers) to eliminate 7–10s cold first loads.
  - **UI Bugs, Honest Copy & 1.8MB SVG Logo (`public/app.js`, `public/styles.css`, `public/deepsight.svg`):**
    - Fixed **Heatmap Share PNG crash** by hoisting `getWeight` and `getTierSlice` into `renderHeatmapPage()` scope.
    - Fixed **Light/Dark toggle label** not updating on click by passing `toggleThemeRectangle()`'s next theme to `syncThemeButtonsInPlace(nextTheme)` and subscribing to `deepsight:theme-change`.
    - Fixed **Wallet Audit -> 2026 Wrapped link** to always target `core.resolvedDomain || core.walletAddress || wallet` and prioritized explicit `?wallet=` in `renderWrapped2026Page()`.
    - Fixed **`/embed-widget` navbar overlap at 1280px** (`.public-shell` wrapper + `flex-shrink: 0; white-space: nowrap` on brand/actions + fluid `.public-links` gap) and **Session X-Ray / Parity Radar card overflows** (`overflow-x: clip` on `.page-header-card`/`.section-card`, `min-width: 0; max-width: 100%` on header flex children, `display: block; overflow-x: auto` on `.data-table-wrap`).
    - Renamed `"Basis Heatmap"` -> `"Equities Heatmap"`, used dynamic `allEquities.length` everywhere (no 98 vs 100 mismatch), hydrated landing page (`/`) preview card with live `/api/stocks/heatmap` telemetry instead of hardcoded `100 bps` / `+195 bps`, and sharpened pitch for arb traders, wallet holders, and market writers.
    - Optimized `public/deepsight.svg` from `1.8MB` down to `12KB` (`11,771` bytes, 99.3% reduction) using the transparent owl-eyes artwork from `public/favicon.svg`.
    - Note: Kept `tests/stealth-guard.test.ts` active until Dec 14 pre-submission unmask per schedule.
- **Verification:** Added `tests/review-fixes.test.ts` (4 new regression tests); `npm run clean && npm run build && npm run typecheck && npm test` passed (`32/32` tests across 7 suites, 0 errors); `node --check` passed on `public/app.js` and `public/theme.js`.

### 2026-12-10 — Session 43: 2026 Wrapped Bento PNG Studio, Button Grid, Share-to-X Fix & Heatmap Sparklines
- **Code Shipped (`deepsight-wrapped-bento-and-sparklines.bundle.zip` -> branch `feat/wrapped-bento-png-and-heatmap-sparkline-fix`):**
  - **2026 Wrapped Bento PNG Studio (`public/wrapped-poster.js`, `public/app.js`, `public/styles.css`):**
    - Replaced the cramped 9:16 video screenshot PNG with a git-wrapped-inspired **Save Image modal** offering live preview and 3 high-res presets: **Story (`9:16 · 1080×1920`)**, **Square (`1:1 · 1080×1080`, default)**, and **Wide (`4:3 · 1440×1080`)**, plus Download and Copy-to-Clipboard actions.
    - Renders a floating obsidian bento card with vibrant offset accent shadow over giant outlined `"2026"` numerals: DeepSight owl badge + `"My 2026"` + wallet/tier pill, 2 large color-blocked tiles (`2026 Stock PnL` + ROI + mini bars, `Equity Trades` + win-rate dots), 3 compact tiles (`Top Ticker`, `First Buy`, `Holdings`), stacked multi-color `Equity Mix` bar + legend, `Trader Level` archetype strip, activity dot matrix + glowing PnL curve, and `Data by CoinGecko API` attribution.
  - **Wrapped Controls Grid & Share-to-X Fix (`public/app.js`, `public/styles.css`):**
    - Replaced flex wrap with a universal 2-row CSS Grid (`.wrapped-controls-top` 3 equal columns `1/3` each for `Replay`, `Sound`, `PNG` with a real inline SVG download icon; `.wrapped-controls-bottom` 2 equal columns `1/2` each for `Download Video` and `Share to X`) across all screen sizes.
    - Fixed `Share to X` throwing `Permission denied` from `navigator.share({ files })` on desktop by opening the X composer (`https://x.com/intent/tweet?text=...`) synchronously on click and saving the recorded video cleanly to Downloads.
  - **Heatmap Sparklines & Cache Poisoning Fix (`src/stockService.ts`, `public/app.js`):**
    - Stopped `listRwaStocks()` from caching the 10-stock curated fallback inside `rwaListCache` on transient CoinGecko errors.
    - Added deterministic 14-point `sparkline7d` series to `getCuratedMarkets()` so local preview mode also renders sparkline graphs inside every heatmap tile, and hid `Top 21–50` / `Top 51+` tier buttons when fewer than 21/51 stocks are loaded (fixing `"Top 51–51"`).
- **Verification:** Extended `tests/review-fixes.test.ts`; `npm run clean && npm run build && npm run typecheck && npm test` passed (`33/33` tests across 7 suites, 0 errors); `node --check` passed on `public/app.js` and `public/wrapped-poster.js`.

### 2026-12-10 — Session 44: 2026 Wrapped v3 — Kinetic 7-Slide Color Story & 4×5 Template Studio
- **Code Shipped (`deepsight-wrapped-v3-kinetic-templates.bundle.zip` -> branch `feat/wrapped-v3-kinetic-story-and-templates`):**
  - **Enriched Wrapped Backend Analytics (`src/stockTypes.ts`, `src/stockService.ts`):**
    - Added `longestStreakDays`, `longestStreakRange`, `avgTradesPerDay`, `monthlyTradeCounts` (12 buckets), `peakMonthLabel`, `peakMonthTrades`, `peakDayOfWeek`, `peakDayTrades`, and `topFiveStocks` (`symbol`, `sharePct`, `valueUsd`) to `WalletWrapped2026` (both live and demo payloads).
  - **7-Slide Kinetic Color-Blocked Video Story (`public/wrapped-video.js`, `public/app.js`, `public/styles.css`):**
    - Upgraded the 9:16 (`720×1280`) Canvas Video Engine to a 7-slide color-blocked story (`18.5s`, top Instagram-style story progress bars, prev/next `←` / `→` slide steppers, looping `/wrapped-audio.mp3` soundtrack, auto first-play recording):
      1. **Intro** (Emerald `#22C55E` + Cobalt corner): `"Hey, [wallet]. You traded a lot of stocks this year. Let's rewind it."`
      2. **Longest Streak** (Cobalt `#2563EB` + Lime counter + Hot Pink corner): `"Consistency is key. You didn't miss a beat for [N] days straight."`
      3. **Total Equity Trades** (Hot Pink `#FF3B9A` + diagonal watermark + Orange corner): `"Swapping, sizing, printing. That's [X] trades a day."`
      4. **Most Active Month** (Orange `#F97316` + rising 12-month block towers `J..D`): `"Every trader has a moment. Yours was [Month]."`
      5. **Peak Performance Day** (Lavender `#C4B5FD` + 7-day stacked outline list locking onto the peak day in solid black): `"We analyzed your patterns. One day stood out."`
      6. **2026 Stock PnL** (Jet Black `#09090B` + sparkling 4-point stars + giant Lime PnL + glowing equity curve): `"They say reach for the stars... You didn't just reach. You printed."`
      7. **Top 5 Tokenized Equities** (Warm Cream `#F5F3EE` + tilted black `#1` hero card + `#2–#5` shares): `"These five spoke back."`
  - **4 Templates × 5 Color Themes × 3 Aspect Ratios (`public/wrapped-poster.js`):**
    - Upgraded the Save Image modal with 4 selectable templates (**Bento**, **Ticket**, **Headline**, **Profile**), 5 live color swatches (**Obsidian**, **Cream**, **Emerald**, **Cobalt**, **Hot Pink**), and 3 aspect-ratio presets (**Story 9:16**, **Square 1:1**, **Wide 4:3**) with instant preview, PNG download, and Copy-to-Clipboard.
- **Verification:** Extended `tests/review-fixes.test.ts`; `npm run clean && npm run build && npm run typecheck && npm test` passed (`34/34` tests across 7 suites, 0 errors); `node --check` passed on `public/app.js`, `public/wrapped-video.js`, and `public/wrapped-poster.js`.

### 2026-12-10 — Session 45: 2026 Wrapped v3 Polish — Restored 10.5s Investing Journey (Frame 6), Dark Mode Finale, Unobstructed Controls & PNG Clipboard Share to X
- **Code Shipped (`deepsight-wrapped-v3-polish.bundle.zip` -> branch `feat/wrapped-v3-polish-journey-and-dark-finale`):**
  - **Restored Full Investing Journey as Frame 6 (`public/wrapped-video.js`):**
    - Restored the complete original 10.5s investing journey (`drawSlide5InvestingJourney`, `CURVE_END_MS = 8200ms`) as **Slide 6 of 8** (`29.3s` total unhurried runtime) — alternating green/red PnL curve, floating live tip pill, rising pop-up stock buy callouts fading out, wallet header + `Holdings`, bottom live ticking PnL + 3-column metrics reveal, and signature DeepSight orange footer bar.
  - **Dark Mode Top-5 Finale & Sharp Headline (`public/wrapped-video.js`):**
    - Switched Slide 8 (Top Tokenized Equities) from Warm Cream to sleek **Obsidian Dark Mode (`#09090B`)** with an elevated `#151820` `#1` hero card accented in Electric Lime (`#C8F53B`) and crisp white `#2–#5` rows.
    - Replaced `"These five spoke back."` with **`"Your top 5 convictions."`**
  - **Unobstructed Slide Controls & Centered Modal Icons (`public/app.js`, `public/styles.css`, `public/wrapped-poster.js`):**
    - Moved `Prev` / `Next` slide navigation out of the 9:16 video canvas into a dedicated pill stepper bar (`← Prev · Slide X / 8 · Next →`) below the progress track so nothing covers canvas typography.
    - Replaced the off-center unicode `×` close glyph in the Save Image modal with a geometrically centered inline SVG `×`, and fixed mid-word clipping on `TOP ISSUER` / `LEVEL` in the Ticket template via `fitTextFont()`.
  - **Clean X Share Copy & Auto-Copied PNG (`public/app.js`):**
    - Removed `#Solana #DeepSight` hashtags and updated attribution to `Data by CoinGecko API, curated by DeepSight.`
    - Upgraded `Share to X` to render and auto-copy the Square Bento PNG to the clipboard (`navigator.clipboard.write([new ClipboardItem({ "image/png": blob })])`) as the X composer opens so pasting the card into X is a single `Ctrl+V` / `Cmd+V`.
- **Verification:** Updated `tests/review-fixes.test.ts`; `node --check` passed on `public/app.js`, `public/wrapped-video.js`, `public/wrapped-poster.js`; `npm run clean && npm run build && npm run typecheck && npm test` passed (`34/34` tests across 7 suites, 0 errors).

### 2026-12-10 — Session 46: Wallet Audit Horizontal Tabs, Chevron-Folded Paginated Holdings, Input Overlay Fix, Wrapped Prev/Next Frame Targeting & Square Green/Red Poster Graph
- **Code Shipped (`deepsight-wallet-audit-tabs-and-wrapped-polish.bundle.zip` -> branch `feat/wallet-audit-tabs-chevron-pagination-and-wrapped-polish`):**
  - **Wallet Audit Horizontal Tabs (`public/app.js`, `public/styles.css`):**
    - Added Liquid Glass horizontal tabs (`#wallet-audit-tabs`) below the KPI cards organizing the page into **Issuer Concentration** (Concentration bar + Portfolio Risk Scorecard + Cross-Issuer Rotation Advisor), **Audited Equity Holdings**, and **Session DNA** (24/7 Session DNA + Recent Stock Swaps) while preserving the active tab across progressive stage loads.
  - **Chevron-Folded & Paginated Audited Equity Holdings (`public/app.js`, `public/styles.css`):**
    - Upgraded `renderExpandableTableHtml` with `alwaysExpandable` + `foldAlways` support so the expandable chevron works on both desktop and mobile.
    - Renamed `Spread / Drift` to **`Drift`**, folded **`Drift`**, **`Exit Impact`**, and **`Status`** cleanly into the row chevron, and added **BEUI Pagination** (`10` rows/page via `wallet-holdings-pager`) per repo rules.
  - **Fixed Dark Box Covering Input After Scan (`public/styles.css`):**
    - Removed `backdrop-filter` / `position: absolute` from closed `.lg-search-host` inputs (applying them only when `.is-open` or `.is-apart`), added `isolation: isolate` on `.lg-search-wrap`, and styled `:-webkit-autofill` so Chromium never paints a stale opaque box over the search input during progressive DOM updates.
  - **Wrapped Prev/Next Frame Targeting (`public/wrapped-video.js`):**
    - Updated `prevSlide()` to jump to the **last frame** of the previous slide (`duration - 40ms`) and pause so the completed reveal is immediately visible; `nextSlide()` jumps to the **first frame** (`+40ms`) of the next slide and resumes playback.
  - **Shareable PNG Square Grid & Green/Red Gradient PnL Line (`public/wrapped-poster.js`):**
    - Updated `drawActivityMatrix` to compute exact 1:1 square blocks (`cellSize × cellSize`) centered vertically, and colored the overlaid PnL curve segment-by-segment in **green (`#22C55E`)** for positive slopes and **red (`#EF4444`)** for negative slopes with a subtle dark backing stroke for readability across all 5 themes.
- **Verification:** Extended `tests/review-fixes.test.ts`; `node --check` passed on `public/app.js`, `public/wrapped-video.js`, `public/wrapped-poster.js`; `npm run clean && npm run build && npm run typecheck && npm test` passed (`35/35` tests across 7 suites, 0 errors).

### Session 47 (2026-12-10) — Engineer Review #2 Fixes, Global 3-Dots Wave Loader & Centered Wallet Audit Tabs
- **Global 3-Dots Wave Loader (`public/styles.css`, `public/app.js`):** Replaced every blinking/pulsing dot animation across the entire app (`.audit-stage-dot` + `@keyframes ds-pulse` and `.embed-live-dot` + `@keyframes embedLivePulse`) with `<span class="ds-dots-loader"><i></i><i></i><i></i></span>` (`@keyframes dsDotsWave`).
- **Wallet Audit Centered Tabs (`public/styles.css`):** Centered `.audit-tabs-bar` (`display: flex; justify-content: center;`).
- **Unified ~98-RWA Matcher (`src/stockService.ts`):** Unified legacy `/audit` (`auditWalletEquities`) and 2026 Wrapped (`getWalletWrapped2026`) onto `buildKnownWrapperMap()` + `matchTokenToRwaEquity()` so Wallet Audit, legacy `/audit`, and Wrapped report identical holdings/counts/PnL (including Backpack Securities tickers).
- **RTH Parity & Depeg Fix (`src/stockScoring.ts`, `src/stockService.ts`):** Suppressed `offHoursDriftBps` (`null`) during `US_RTH` and evaluated `depegSeverity` strictly on `maxSpreadBps` during regular U.S. hours, eliminating false `SEVERE DEPEG` / `SEVERE PARITY` alerts on normal intraday equity moves.
- **Removed Fabricated Metrics (`public/app.js`, `public/graph-engine.js`, `src/stockService.ts`):** Removed hardcoded `2.5%` supply / `3×` holding / `2.5×` trade volume on Stock Detail graph nodes (now showing real CoinGecko Realized/Unrealized PnL & Tokens Traded) and removed the synthetic sine/cosine wave from Wrapped `weeklyCurve`.
- **Wrapped Telemetry & Download Fixes (`src/stockService.ts`, `public/wrapped-video.js`, `public/app.js`):** Collapsed split fills in `notableBuys` and diversified across tickers; scaled sampled monthly/daily trade distributions to `totalEquityTrades` for internal consistency; added live `Recording XX%…` progress & safety timeout on `Download Video`; synced `#wrapped-wallet-input` and URL on `Watch Sample Demo`.
- **Risk Scorecard, Rotation Advisor & UI Polish (`src/stockService.ts`, `src/stockTypes.ts`, `public/app.js`, `public/styles.css`):** Named the actual culprit ticker in max exit-impact flag; marked unscored holdings #16+ as `UNSCORED` with matching UI chip; deduplicated Rotation Advisor per underlying ticker and filtered out `<$5` savings; warmed `MSFT`/`META`/`GOOGL` in cache warmer; deduplicated concurrent `/heatmap` and `/markets` fetches; excluded `$0`-liquidity ghost wrappers from `Cheapest` badge; fixed public navbar overlap (`860px–1120px`) & mobile `390px` clipping; synced `/embed-widget` search pill state; removed hardcoded `(100 RWAs)` label; updated `/docs` endpoint table.
- **Verification:** `37/37` tests passing (`npm run clean && npm run build && npm run typecheck && npm test`).

### Session 48 (2026-12-11) — Wrapped PNG Title, Graph Line Legend + Lens 2 Baseline Flow & RWA Venue Address Resolution
- **Wrapped PNG Title (`public/wrapped-poster.js`):** Renamed Bento poster header from `"My 2026"` to `"2026 Stocks Wrapped"` with automatic width-fitting font sizing.
- **Lens 2 Baseline Flow & Wrapper Labels (`public/graph-engine.js`):** Preserved dim baseline `transfer` / `shadow_cabal` flow edges in Lens 2 (`Arb & Anomaly X-Ray`) when 0 wash loops are flagged so bubbles never float disconnected; shrunk wrapper inner labels down to `7px` so smaller wrapper bubbles never render blank.
- **Graph Line Explanations (`public/app.js`, `public/styles.css`):** Added visual line swatches (`Active Wrapper Flow` solid cyan, `Cross-Issuer Arb Link` dashed purple, `Flagged Wash Loop` dashed red) right in the graph legend and updated all 3 Lens header descriptions to explicitly explain both bubbles and lines (including zero-anomaly status on Lens 2).
- **Global RWA Venues Contract Resolution (`src/coingeckoStocks.ts`, `src/stockService.ts`, `public/app.js`):** Extracted `coin_id` / `target_coin_id` from CoinGecko `/rwas/:id/tickers`, expanded multi-chain quote & CoinGecko ID maps, and resolved all raw `0x...` / Base58 contract addresses into clean wrapper/quote ticker symbols (`NVDAon`, `NVDAx`, `USDC`, `USDG`, etc.) with zero raw addresses remaining in the Pair column.
- **Verification:** `38/38` tests passing (`npm run clean && npm run build && npm run typecheck && npm test`).

### Session 49 (2026-12-11) — True Solana Blink v2.2 (POST Memo Tx + dial.to), Dynamic Stock Card PNG, Lens 2 Green Healthy Flow & Embed Paste Sandbox
- **Lens 2 Healthy Flow Lines (`public/graph-engine.js`, `public/app.js`, `public/styles.css`):** Rendered non-wash edges in Lens 2 as solid green (`#22c55e`) representing healthy organic liquidity flow when 0 wash loops are flagged, with matching legend swatch and Lens 2 header description.
- **Stock Share Card PNG (`public/share-card.js`):** Removed the top-right orange radial glow and added `wrapCanvasLines()` with dynamic box + canvas height extension so `MICROSTRUCTURE SIGNAL` never truncates with `...`.
- **True Solana Blink v2.2 (`src/solanaBlinkTx.ts`, `src/server.ts`, `src/stockService.ts`, `public/blink-icon.png`, `public/app.js`):** Added 512×512 raster `blink-icon.png`, Solana Actions v2.2 spec headers (`X-Action-Version: 2.2.1`, `X-Blockchain-Ids: solana:5eykt4UsFv8P8NJdTREpY1vzqKqZKvdp`, `POST` CORS), real `POST /api/actions/stock/:ticker` returning a zero-dependency unsigned Solana mainnet SPL Memo transaction (`?action=memo`) and `external-link` (`?action=open`), and updated `Copy Blink URL` to copy the real interactive Dialect Blink URL (`https://dial.to/?action=solana-action:...`).
- **Embed Widget Paste & Preview Sandbox (`public/app.js`, `public/styles.css`):** Added a safe "Test / Paste Your `<iframe>` Code" card on `/embed-widget` that validates and renders pasted DeepSight `/embed/stock/:ticker` iframe snippets live.
- **Verification:** `39/39` tests passing (`npm run clean && npm run build && npm run typecheck && npm test`).

### Session 50 (Dec 10–11, 2026) — Zero Button Arrows, `|` Page Metadata, Heatmap PNG Fix, All-Wrappers RWA Venues Audit, First-Party Solana Blink `/blink/stock/:ticker`, Extended Parity Monitor
- **Branch (`deepsight`):** `feat/s50-clean-ui-heatmap-png-first-party-blink-and-parity-monitor` (off `ce3982f`)
- **Branch (`deepsight-lab`):** `docs/lab-sync-s50-clean-ui-blink-and-parity` (off `42a4066`)
- **Fixes & Features:**
  1. **UI Button Arrow Purge:** Removed all arrows (`↗`, `→`, `←`, `↓`, `↑`, `↺`) from every button and button-styled link across `public/app.js` (keeping non-button data indicators intact), locked by automated regex regression test.
  2. **Pipe-Delimited Page Metadata:** Replaced em dashes (`—`) with `|` across `public/index.html` `<title>`, `src/stockService.ts` Blink title, and dynamic `setPageTitle()` per-route `document.title` in `public/app.js`.
  3. **Fixed Blank Equity Heatmap PNG (`public/share-card.js`):** Fixed `downloadTreemapShareCardPng` to pass weighted items into `computeSquarifiedTreemap` and project returned percentage coordinates (`leftPct`, `topPct`, `widthPct`, `heightPct`) into canvas pixels instead of reading undefined `{ x, y, w, h }`.
  4. **Uppercased Solana Mint Resolution + All-Wrappers Audit Test:** Updated `isRawContractAddress` (`src/stockService.ts`) and `cleanSide` (`public/app.js`) to `/^0x[0-9a-f]{20,}$/i.test(s) || /^[A-Za-z0-9]{26,}$/.test(s)` so uppercased Solana mints containing `I`/`O`/`0` (e.g., `XSC9QVGR1EFVDFGLRVSMKZV3QI45LTBJEUKSPMX9QEH`) never leak into Global RWA Venues. Added `tests/rwa-venues-resolution.test.ts` testing all 22 curated wrappers across exact, uppercased, lowercased, unindexed, and EVM variants, plus opt-in live CoinGecko audit (`LIVE_VENUES_AUDIT=1 npm test`).
  5. **First-Party Interactive Solana Blink (`/blink/stock/:ticker`):** Replaced dead `dial.to` links with a native interactive Blink page at `/blink/stock/:ticker` (routed in `src/server.ts` and mapped in `/actions.json`) that loads live `GET /api/actions/stock/:ticker`, connects browser Solana wallets or accepts a sample/pasted pubkey, builds real unsigned Memo transactions via `POST /api/actions/stock/:ticker?action=memo`, and exposes the live Actions v2.2 spec + JSON inspector. Added `Open Blink` button on Stock Detail headers.
  6. **Extended Cross-Issuer Parity Monitor (`/app/parity-radar`):** Removed the 10-row cap, added BEUI pagination (`10`/page), filter pills (`All`, `Multi-Wrapper`, `Elevated / Severe`), verified-catalog ticker search/quick-scan, and a **"Scan +10 More RWAs"** batch scanner pulling additional RWAs from `knownMarkets` via `/api/stocks/heatmap?tickers=...`.
- **Verification:** `node --check` on all `public/*.js`, `npm run clean && npm run build && npm run typecheck && npm test` → **41 pass / 0 fail** (plus 1 opt-in `LIVE_VENUES_AUDIT=1` live CoinGecko test).

### Session 51 (Dec 11, 2026) — External Agent UI/UX Pro Max Audit Remediation (`ab3d309`, PR #46)
- **Commit (`deepsight` `main`):** `ab3d309` — `fix(ui-ux): UI/UX Pro Max audit remediation for contrast, accessibility, and mobile responsiveness (#46)` (4 files changed: `public/app.js`, `public/liquid-glass.js`, `public/styles.css`, `tests/review-fixes.test.ts`; +347/-75 lines).
- **UI/UX & Accessibility Changes to Preserve (Locked by Automated Regression Test):**
  1. **WCAG AA Contrast & Theme Tokens (`public/styles.css`):**
     - Changed `--accent-ink` from `#ffffff` to `#111318` (dark ink on amber CTA buttons & active pills for WCAG AA contrast).
     - Darkened light-mode semantic tokens: `--muted: #505a6b`, `--accent-text: #9a4700`, `--positive: #0b744d`, `--danger: #c0232b`, and deeper modal scrims (`--scrim: rgba(0, 0, 0, 0.65)` dark / `rgba(15, 23, 42, 0.52)` light).
     - Replaced faded `opacity: 0.42` disabled button styling with high-legibility `var(--surface-3)` / `var(--muted)` / `var(--border)` styling.
     - Styled `.embed-demo-iframe[data-embed-theme="dark"|"light"]` to match selected embed preview theme (`dataset.embedTheme`).
  2. **Keyboard Focus & Screen-Reader Accessibility (`public/app.js`, `public/styles.css`, `public/liquid-glass.js`):**
     - Added `<a href="#main-content" class="skip-link">Skip to main content</a>` and `<main id="main-content">` landmark across both public and app shells, plus `scroll-padding-top: 88px` on `html` and global `:focus-visible` outline (`2px solid var(--accent)`).
     - Added `aria-hidden="true"` to all decorative SVG icons in `ICONS` and heatmap tier separators; added `aria-current="page"` on active public and sidebar nav links; added `role="tab"` and dynamic `aria-selected` on heatmap tier tablist buttons.
     - Updated `public/liquid-glass.js` so inactive overflow tab scroll buttons set `hidden = !canLeft/!canRight` and `disabled` (hiding them from the accessibility tree) and added a `ResizeObserver` to recompute overflow hints dynamically, with `.lg-tabs-scroll-btn[hidden] { display: none; }` and conditional track padding.
  3. **Mobile & Responsive Navigation / Layout (`public/app.js`, `public/styles.css`):**
     - Added a dedicated mobile/tablet public navigation drawer (`appState.publicMenuOpen`, `data-action="open-public-menu"` / `"close-public-menu"`, Escape-key dismissal, `.public-menu-btn`, `.public-mobile-links`, `.public-drawer-root`), hiding `.public-launch-cta` on narrow viewports so the header stays uncluttered.
     - Raised `.drawer-root` `z-index` from `60` to `90` (above the sticky mobile navbar) with `backdrop-filter: blur(2px)`, and omitted the duplicate theme row inside the mobile sidebar drawer.
     - Stacked `.hero-stats` into 1 column below `640px`, improved `.data-table-wrap` horizontal scrollbar visibility and mobile `<code>` wrapping, and gave the Parity Monitor filter input its own pill class `.parity-search-input` (full-width below `640px`).
- **Sync Note:** Always keep `--accent-ink: #111318`, `.skip-link`, `aria-current="page"`, `role="tab"`/`aria-selected`, `open-public-menu`, `.parity-search-input`, and `liquid-glass.js` hidden overflow controls intact in future UI edits (`tests/review-fixes.test.ts` enforces all of them).

### Session 52 (Dec 11, 2026) — External Agent Unslop Craft Pass & Modern Web Guidance (`8dca109` PR #47 + `32c6472` PR #48)
- **Commits (`deepsight` `main`):**
  - `8dca109` / `eeee347` (PR #47) — `polish(unslop): remove amber glows, UI emojis, uppercase labels, heavy weights, and bouncy hover motion` (`public/app.js`, `public/styles.css`, `tests/review-fixes.test.ts`; +100/-85).
  - `32c6472` (PR #48) — `feat(web): modernize dark mode meta, native dialog, details accordion, interpolate-size, toSorted, and replaceChildren (#48)` (`public/app.js`, `public/index.html`, `public/liquid-glass.js`, `public/solana-wallet-adapter.js`, `public/styles.css`, `public/theme-init.js`, `public/theme.js`, `tests/review-fixes.test.ts`; +206/-124).
- **Unslop Craft Invariants to Preserve (PR #47):**
  - **Zero colored glows:** No amber `box-shadow` glows (`rgba(245, 146, 51, ...)`) anywhere in `public/styles.css`.
  - **Typography & casing:** No `text-transform: uppercase;` in CSS, no heavy `800`/`900` font weights (capped at `600`), sentence-case chip/section labels (no `LIVE PUBLISHER DEMO`), and calm interface confirmations without exclamation marks (no `Copied!`).
  - **Icons & motion:** Replaced all UI emojis (`🔊`, `🔇`, `⚠`) with unified inline SVG icons (`ICONS.volumeOn`, `ICONS.volumeOff`, `ICONS.alert`), replaced bouncy overshoot spring `cubic-bezier(0.34, 1.38, 0.64, 1)` with calm `ease-out`, and standardized nested radii (`--card-radius: 16px`, `--control-radius: 10px`).
- **Modern Web Guidance Invariants to Preserve (PR #48):**
  - **Dark/Light Mode Platform Integration:** `<meta name="color-scheme" content="light dark" />` in `public/index.html`, pre-paint synchronization in `public/theme-init.js` (respecting `prefers-color-scheme`), and `syncColorSchemeMeta` + cross-tab `window.addEventListener("storage", ...)` sync in `public/theme.js`.
  - **Native `<dialog>` & `<details>`:** Wallet selector in `public/solana-wallet-adapter.js` uses native modal `<dialog closedby="any">` via `dialog.showModal()` with `"closedBy" in HTMLDialogElement.prototype` Safari fallback and `dialog:modal { overscroll-behavior: contain; }`. FAQ accordion in `public/app.js` uses native `<details class="bouncy-row-card">` + `<summary class="bouncy-trigger">` animated via `interpolate-size: allow-keywords;` and `.bouncy-row-card::details-content`.
  - **Modern JS/DOM Primitives:** Non-mutating `.toSorted(...)` instead of `[...arr].sort(...)` in `public/app.js`, and `.replaceChildren()` instead of `.innerHTML = ""` in `public/app.js` and `public/liquid-glass.js`.
- **Sync Note:** All PR #47 and PR #48 invariants are locked by automated tests in `tests/review-fixes.test.ts` — keep them intact in all future sessions.
### Session 53 (Dec 11, 2026) — TradingView-Style Static Live Pill on Embed Frame Only
- **Branch (`deepsight`):** `feat/s53-embed-tradingview-live-pill` (off `32c6472`)
- **Branch (`deepsight-lab`):** `docs/lab-sync-s53-embed-tradingview-live-pill` (off `262ed00` — note: Session 52 sync `6d7b197` should be applied first or merged alongside)
- **Change:** Replaced the 3-dot loader in `/embed/stock/:ticker` footer with a TradingView-style rounded status pill (`.embed-tv-live-pill` + static `.embed-tv-live-dot`) using the exact sampled TradingView teal-green colors (`#42bda8` dot and text, `#d3eeea` light pill fill, `rgba(66, 189, 168, 0.16)` dark pill fill), `animation: none` (zero beaming/pulsing), labeled `Live`. Locked by automated test in `tests/review-fixes.test.ts` ensuring it appears strictly inside the embed frame only.
- **Verification:** `node --check public/app.js && npm run clean && npm run build && npm run typecheck && npm test` → **45 pass / 0 fail**.

### Session 54 (Dec 11, 2026) — Fix Bridged Quote Token Resolution (`ROBINHOOD` Bug), Real-Token Audit Test & Clean Embed Footer
- **Branch (`deepsight`):** `feat/s54-rwa-quote-token-resolution-and-clean-embed-footer` (off `59595c4`)
- **Branch (`deepsight-lab`):** `docs/lab-sync-s54-rwa-quote-token-and-embed-footer` (off `6d7b197`)
- **Fixes:**
  1. **Root Cause of `NVDA / ROBINHOOD`:** `formatTickerSymbol` in `src/stockService.ts` previously split CoinGecko `target_coin_id` on `-` and took `parts[0]`, turning bridged slugs like `robinhood-bridged-usdc-robinhood` / `robinhood-bridged-weth-robinhood` into `"ROBINHOOD"`. Replaced with a 3-tier resolver: (1) canonical stablecoins (`USDC`, `USDT`, `USDT0`, `PYUSD`, `USDG`, `USDe`, `USDS`, `USD1`, `FDUSD`, `TUSD`, `BUSD`, `DAI`, `EURC`, `RLUSD`, etc.), (2) wrapped/native crypto quote assets (`WETH`, `WBTC`, `cbBTC`, `SOL`, `WBNB`, `ETH`, `BTC`, etc.), and (3) `NON_TOKEN_CHAIN_OR_VENUE_SLUGS` denylist preventing any chain, bridge, or venue name (`robinhood`, `uniswap`, `arbitrum`, `base`, `wormhole`, `l2`, etc.) from ever being emitted as a token symbol.
  2. **All-Names Real-Token Audit Test (`tests/rwa-venues-resolution.test.ts`):** Added bridged/chain `coin_id` unit tests + upgraded `LIVE_VENUES_AUDIT=1` to collect and print every base/target symbol across all curated equities and fail on any raw contract or non-token chain/venue name.
  3. **Clean Embed Footer (`public/app.js`):** Removed `60s (HH:MM:SS) ·` from `/embed/stock/:ticker` footer — now displays only the TradingView-style static `Live` pill + `Data by CoinGecko API`.
- **Verification:** `node --check public/app.js && npm run clean && npm run build && npm run typecheck && npm test` → **47 pass / 0 fail**.

### Session 55 (Dec 11, 2026) — Full-Canvas BEUI Churning Square-Block Loader & `COIN` Live Audit Fix
- **Branch (`deepsight`):** `feat/s55-churning-canvas-loader-ref-close-audit-and-coin-fix` (off `f9a24fa`)
- **Branch (`deepsight-lab`):** `docs/lab-sync-s55-churning-loader-and-ref-close` (off `87624d8`)
- **Changes:**
  1. **BEUI Churning Full-Canvas Loader (`public/skeletons.js`, `public/styles.css`):** Replaced the old floating bubble orbit + text pill in `renderStockDetailSkeleton` with `.ds-churn-canvas` / `.ds-churn-grid` — a full-canvas responsive grid of small square blocks (`22px` cells, `border-radius: 3px`) animated using BEUI's exact Churning motion (`1.55s ease-in-out infinite`, `scale(0.72) -> scale(1) -> scale(0.72)`, `opacity: 0.14 -> 0.62 -> 0.14`, organic staggered delays, `prefers-reduced-motion` opacity-only fallback) with zero text and zero timer. Also removed the stale `←` arrow from the skeleton breadcrumb.
  2. **Fixed `COIN` False Positive in `LIVE_VENUES_AUDIT=1` (`tests/rwa-venues-resolution.test.ts`):** Live CoinGecko audit passed 100% on raw contracts and `ROBINHOOD` (zero leaks across all 22 curated wrappers!), only tripping because real stock ticker `COIN` matched `"coin"` in `NON_TOKEN_CHAIN_OR_VENUE_SLUGS`. Updated the live audit check to exempt `row.base` when it matches the stock's own canonical `eq.symbol`.
  3. **Off-Hours Drift Verification:** Confirmed `Off-Hours Drift` (e.g. `-523 bps` for `NVDA`, `Median $125.74` vs `Ref Close $132.68`) is real live math computed from CoinGecko's 7-day `/rwas/:id/market_chart` via `findLastRegularClosePrice`.
- **Verification:** `node --check public/skeletons.js public/app.js && npm run clean && npm run build && npm run typecheck && npm test` → **48 pass / 0 fail**.

### Session 56 (Dec 11, 2026) — Final Touches: CoinGecko `/news` Strip, Stock-Quoted DeFi Graph & 900-Cell Full-Canvas Churning Grid
- **Branch (`deepsight`):** `feat/s56-stock-quoted-graph-news-strip-and-full-churn-canvas` (off `5506572`)
- **Branch (`deepsight-lab`):** `docs/lab-sync-s56-stock-quoted-graph-and-news` (off `b892ccf`)
- **Changes:**
  1. **CoinGecko `/news` Backend (`src/coingeckoStocks.ts`, `src/stockService.ts`, `src/server.ts`):** Added `StockNewsItem`, `CoinGeckoStocksClient.getRelatedNews` (supporting both array and `{ data }` payloads with strict `http(s)://` URL filtering), 5m-cached `StockForensicsService.getTickerNews`, and CORS-protected `GET /api/stocks/:ticker/news`.
  2. **Related Headlines Strip (`public/app.js`, `public/styles.css`):** Rendered non-blocking `#ticker-news-strip` right below `.insight-callout` on `/app/stocks/:ticker` showing up to 4 clickable headline pills (`Data by CoinGecko API`), hidden automatically if empty.
  3. **Stock-Quoted DeFi Graph (`public/stock-quoted-chart.js`, `public/app.js`, `public/styles.css`):** Built zero-dependency theme-aware SVG chart (`Hub & Spoke` + `Liquidity vs Volume` log-scale scatter + clickable pool inspector card with `escapeHtml` and `.toSorted()`), mounted right above the paginated table inside Tab 2 (`Stock-Quoted Solana DeFi Pools`) of `/app/parity-radar`.
  4. **Full-Canvas Churning Loader Fix (`public/skeletons.js`, `public/styles.css`):** Expanded `.ds-churn-grid` from `240` to `900` cells with `position: absolute; inset: 12px; overflow: hidden;` inside `.ds-churn-canvas` (`min-height: 460px`) so the square blocks fill 100% of the canvas edge-to-edge on wide desktop displays.
- **Verification:** `node --check public/stock-quoted-chart.js public/skeletons.js public/app.js && npm run clean && npm run build && npm run typecheck && npm test` → **49 pass / 0 fail**.

### Session 57 (Dec 11, 2026) — 4 CoinGecko-Native Derived Intelligence Views + 30-Day Historical Basis + Headless Chromium Layout Audit
- **Headless Chromium Pre- & Post-Build Layout Verification:** Rendered all 5 in-app pages (`/app/stocks`, `/app/stocks/NVDA`, `/app/session-xray`, `/app/parity-radar`, `/app/wallet-audit`) in headless Chromium (both dark and light themes) to place all 4 new CoinGecko-native intelligence items with zero clutter and zero UI regressions.
- **30-Day Historical Basis / Depeg Sparkline (`days = 30`):** Upgraded `getRwaMarketChart(rwaId, 30)` in `src/stockService.ts` (from 7 days to 30 days) and added `buildBasisHistory30d()` in `src/stockScoring.ts` (tracks rolling bps drift vs. prior U.S. RTH close and preserves peak off-hours spikes during downsampling). Rendered as a pure-SVG area/line chart via `public/derived-charts.js` on both `/app/stocks/:ticker` (2-col Derived Intelligence row) and `/app/session-xray` (wide full-width card below Session Buy/Sell Imbalance).
- **Institutional Exit Slippage Depth ($50K / $100K / $250K):** Added `computeExitSlippageTiers()` (`x*y=k` sell impact against deepest Solana DEX pool) and `sunday100kSlippageBps` on `StockLens3Score`. Placed as a compact 3-tier card in the `/app/stocks/:ticker` right rail (below `DEX Liquidity Breakdown`, balancing the graph canvas height) and as a new `$100K Exit` column in `/app/parity-radar` Tab 1 (`Cross-Issuer Parity Monitor`).
- **Multi-Chain RWA Fragmentation Share (Zero Extra API Calls):** Added `computeChainFragmentation()` aggregating `rwaTickers` into `Solana DEX`, `Other Chains DEX`, and `Centralized (CEX)` 24h volume share & venue counts. Placed beside the 30-day basis sparkline in the 2-column Derived Intelligence row on `/app/stocks/:ticker`.
- **Secondary Velocity / Turnover Ratio (Cross-Issuer):** Added `computeWrapperVelocities()` computing `24h DEX Turnover` (`volume24hUsd / reserveUsd`), `Market Cap Velocity` (`volume24hUsd / marketCapUsd`), and sentence-case regime chips (`Active arb` / `Moderate` / `Idle / hold`), surfaced in a new `24h Turnover` column inside `Cross-Issuer Wrapper Comparison` on `/app/stocks/:ticker`.
- **Zero-Regression Compliance:** Strictly obeyed all `MEMORY.md` UI rules (WCAG AA contrast tokens, zero button arrows, zero blinking dots, zero amber glow shadows, zero `text-transform: uppercase`, font-weight `<= 600`, zero UI emojis, `escapeHtml()`). Verified `51/51` tests passing (`tests/review-fixes.test.ts` + `tests/stealth-guard.test.ts`).

### Session 58 (Dec 12, 2026) — Media-Grade 1920x1080 Heatmap PNG + 3-Tier 30d Basis Fix + Centered Tabs + Equal-Height 3-Col Row
- **Media-Grade Heatmap PNG (`1920x1080`, 16:9 HD):** Overhauled `downloadTreemapShareCardPng` in `public/share-card.js` to carry every live heatmap detail: circular CoinGecko token icons (loaded via a new strict allowlisted same-origin `/api/img-proxy` in `src/server.ts` restricted to `coin-images.coingecko.com` & `assets.coingecko.com` so canvas export never taints), rank badges (`1` gold / `2` pink / `3` amber / `#4+` slate), price + market cap, `%` change, 7d sparklines, header summary pills (`MCap`, `24h Vol`, `Breadth`), color-scale legend, and crisp DeepSight brand footer.
- **Fixed Live 30-Day Historical Basis Missing Bug (e.g. ASML):** Added `vs_currency: "usd"` to `/rwas/:id/market_chart` and implemented a 3-tier resilient fallback chain in `src/coingeckoStocks.ts` + `src/stockService.ts`: (1) `/rwas/:id/market_chart?vs_currency=usd&days=30` → (2) `/coins/:coinId/market_chart?vs_currency=usd&days=30` → (3) Solana pool 4h OHLCV (`/onchain/networks/solana/pools/:addr/ohlcv/hour?aggregate=4&limit=180`), eliminating empty 30-day basis states on live tickers like ASML.
- **Centered Smart-Money Graph Tabs:** Updated `.explorer-toolbar--centered` (`1fr auto 1fr` grid) so `1. Smart-Money Graph | 2. Arb & Anomaly X-Ray | 3. Multi-DEX Pool Core` sits dead-center across desktop & mobile.
- **Equal-Height 3-Column Derived Intelligence Row & Pagination-Only Right Rail:** Moved `Institutional Exit Slippage` out of the right rail into the 3-column `.di-grid` row alongside `30-Day Historical Basis & Off-Hours Drift` and `Multi-Chain RWA Share`. Hardcoded equal card height (`height: 368px; min-height: 368px; max-height: 368px; overflow: hidden`) across all screen sizes (zero inline scrollbars), and paginated `DEX Liquidity Breakdown` at 5 rows/page to eliminate awkward whitespace below the graph canvas. Verified `52/52` tests passing.

### Session 59 (Dec 12, 2026) — Final Pre-Lock QA Fixes: Decoupled Cross-Issuer Depeg, Embed Pill Sync, Tightened Wrapper Filter & Warm Heatmap Cache
- **Branch (`deepsight`):** `feat/s59-decouple-depeg-embed-radio-cache-warm` (off `a71046b`)
- **Branch (`deepsight-lab`):** `docs/lab-sync-s59-decouple-depeg-embed-radio-cache-warm` (off `ba41999`)
- **Changes:**
  1. **Decoupled Cross-Issuer `depegSeverity` from Off-Hours Drift (`src/stockScoring.ts`, `src/stockService.ts`):** `scoreStockLens3` now computes `depegSeverity` strictly from `parity.maxSpreadBps` when `parity.wrapperCount >= 2` (single-wrapper `0 bps` tickers like `COIN`/`MSFT`/`MRNA` and tight-spread tickers like `SPCX` stay `NORMAL` regardless of weekend drift). Updated Wallet Audit warning strings to report cross-issuer spread (`Severe cross-issuer spread (${maxSpreadBps} bps)`) instead of conflating spread/drift, and `/embed/stock/:ticker` now renders `0 bps spread` in a green `chip-positive` badge.
  2. **`/embed-widget` Radio Pill Sync (`public/liquid-glass.js`, `public/app.js`):** Added `setGlassTabsValue(container, id, nextVal)` to `public/liquid-glass.js` (syncs `.lg-tab-item` `is-selected`, `aria-checked`, `tabindex`, and hides `.lg-tabs-lens` when a non-preset ticker is loaded) and wired it into `syncWidget` in `public/app.js`, replacing the dead `input[type="radio"]` selector. Searching `COIN` after clicking `TSLA` now cleanly unchecks `TSLA`.
  3. **Tightened Tradable Wrapper Filter (`src/stockScoring.ts`, `public/app.js`):** Tightened `computeCrossIssuerParity` and Wrapper Comparison `isLiquid` to require both `reserve >= $5,000` and `24h volume >= $100` (with safe fallback when zero wrappers pass both in preview fixtures), ensuring `$1`-volume wrappers (`NVDAON`, `SPYON`, `METAON`, `GOOGLON`) display `Illiquid` and cannot win `Cheapest`.
  4. **Eliminated `/api/stocks/heatmap` Cold Render Wait (`src/cache.ts`, `src/stockService.ts`, `src/server.ts`):** Added stale-while-refreshing `TtlCache.refresh()`, raised `EVAL_CACHE_TTL_MS` to `12m` (well above `CACHE_WARMER_INTERVAL_MS = 4m`), started initial warming at `500ms`, and updated `warmTopTickersCache()` to warm all curated + flagship tickers in parallel batches of 5 (`Promise.allSettled`) with `forceRefresh: true` before expiry.
- **Verification:** `node --check public/*.js && npm run clean && npm run build && npm run typecheck && npm test` → **53 pass / 0 fail** (1 opt-in live test skipped).

### External Agent Sync — PR #56 (`9b84318`, Dec 12, 2026) — Web3 Judge Audit Findings
- **Commit (`deepsight`):** `9b84318` (*fix(product): resolve all Web3 judge audit findings*)
- **Recorded Changes:**
  - **Canonical `evalCache` Key (`src/stockService.ts`):** Canonicalized `rwaId` and `symbol` lookups to the same warm cache key (`curatedMatch ? curatedMatch.symbol.toLowerCase() : key`) so `/app/stocks/nvidia` and `/app/stocks/NVDA` share one warm cache entry.
  - **Wallet Audit Demo Whale & Sidebar Wallet Connect (`public/app.js`):** Wired 1-click `DEMO_AUDIT_WALLET` (`m7VmSjdSN6isudY6PVRa7GuZbG8rPBpB2X2DGHR5awz`) on the Wallet Audit empty state and added a global `Connect Wallet` button (`data-action="open-wallet-modal"`) in the sidebar.
  - **Zero-Liquidity Turnover Guard & Graph Disambiguation (`public/app.js`):** Prevented zero-reserve/zero-volume wrappers from borrowing another wrapper's turnover (`reserve > 0 && vol24h > 0`), added `shortIssuerTag` for duplicate wrapper symbols in the force graph, and documented cyan `Active Trader` nodes in the graph legend.
  - **Parity Radar, Landing Visuals & Mobile Polish (`public/app.js`, `public/styles.css`):** Added `m?.underlyingSymbol || m?.symbol` fallback across all 98 tracked RWAs, renamed status column to `Parity`, rendered live Lens 1 (`#landing-l1-rows`) and Lens 2 (`#landing-l2-bars`) mini visuals on the landing page, added inline `Copy <iframe>` button (`#btn-demo-copy-inline`) on `/embed-widget`, replaced Unicode triangle in Wrapped demo button with SVG, wrapped `.di-basis-stats` pills, and kept mobile heatmap tier tabs single-line.

### Session 60 (Dec 12, 2026) — PNG Overlap & Zero Orange Gradients, Wallet Modal Cleanup, Pure Orange Audit Buttons, N/A Zero-Equity Grade & Clean Heatmap KPIs
- **Branch (`deepsight`):** `feat/s60-png-overlap-wallet-modal-grade-tags` (off `9b84318`)
- **Branch (`deepsight-lab`):** `docs/lab-sync-s60-pr56-and-ui-grade-fixes` (off `ede6b19`)
- **Changes:**
  1. **Zero Orange Gradients in All PNGs & Non-Overlapping Audit Grade Pill (`public/share-card.js`, `public/wrapped-poster.js`):** Removed the orange radial glow in `downloadWalletAuditShareCardPng`, replaced the orange linear gradient in `drawBrandFooter` with flat `#f59233`, and removed the radial glow in `wrapped-poster.js`. Dynamically measured `Grade X` and `score/100` widths in `downloadWalletAuditShareCardPng` so the top-right pill expands cleanly with guaranteed spacing and zero text overlap.
  2. **Removed "More Solana Wallets" Section (`public/solana-wallet-adapter.js`):** Removed the `More Solana Wallets` install list (`Install ↗` rows) from the Connect Solana Wallet modal so it only shows installed/detected wallets.
  3. **Pure Orange Audit Action Buttons (`public/styles.css`):** Styled `.audit-callout-actions .pill-btn` (`Share Audit PNG` and `2026 Wrapped Video`) as solid pure orange (`var(--accent)`) with WCAG AA dark ink (`var(--accent-ink)`).
  4. **Fixed Zero-Equity Risk Grade Bug (`src/stockTypes.ts`, `src/stockService.ts`, `public/app.js`, `public/styles.css`):** Wallets with `0` tokenized equity positions (`$0.00`) now return `grade: "N/A"`, `score: null`, `pillars: []` instead of a bogus `Grade A (100/100)` with 4 green `GOOD 100` bars. Updated the KPI card (`N/A` / `No Positions`), Scorecard panel (`Not Graded` + neutral badge), and Rotation Advisor empty copy.
  5. **Removed Decorative Heatmap KPI Tags (`public/app.js`):** Stripped the `CoinGecko`, `Onchain`, and `24/7` chips from the first 3 Heatmap KPI cards while preserving the live `advancers↑ / decliners↓` chip on Card 4 (`24h Breadth`).
- **Verification:** `node --check public/*.js && npm run clean && npm run build && npm run typecheck && npm test` → **55 pass / 0 fail** (1 opt-in live test skipped).

### Session 61 (Dec 12, 2026) — True Wallet Disconnect, 5 Featured Wrapped Whale Cards & Clean Stock-Quoted DeFi Graphs
- **Branch (`deepsight`):** `feat/s61-wallet-disconnect-wrapped-whales-clean-sq-graph` (off `174982c`)
- **Branch (`deepsight-lab`):** `docs/lab-sync-s61-wallet-disconnect-whales-sq-graph` (off `2bb2d02`)
- **Changes:**
  1. **True Solana Wallet Disconnect & Modal UX (`public/solana-wallet-adapter.js`, `public/app.js`):** `disconnectSolanaWallet()` now sweeps `standard:disconnect` across all registered Wallet Standard wallets and `disconnect()` across all legacy injected providers, wipes stored wallet keys, and broadcasts `deepsight:wallet-change` so sidebar, Wallet Audit, and Wrapped buttons reset immediately. Connecting now revokes stale sessions and passes `{ silent: false }` / `{ onlyIfTrusted: false }` to force a fresh wallet prompt. Clicking `Disconnect` inside the modal removes the connected banner in-place and keeps the sheet open with inline feedback so users can immediately switch wallets.
  2. **5 Featured 2026 Equity Whales on `/app/wrapped` (`src/stockService.ts`, `src/server.ts`, `public/app.js`, `public/styles.css`):** Added `StockForensicsService.getFeaturedWrappedWhales()` and `GET /api/stocks/wrapped/whales` (pinned flagship whale `m7VmS...5awz` + top 4 live smart-money whales harvested from warmed evaluations, cached 10m). Rendered a 5-card `#wrapped-whale-cards` grid visible to everyone on `/app/wrapped`; clicking any card immediately loads that whale's 2026 Wrapped video. Also replaced the remaining `▶` triangle on `#btn-wrapped-try-demo` with the SVG icon.
  3. **Overhauled Stock-Quoted DeFi Graphs (`public/stock-quoted-chart.js`):** Fixed double-escaped `&amp;` labels (`S&P5`), redesigned `Hub & Spoke` into 4 isolated 2×2 quadrant cards with rounded spoke pills (zero cross-hub collisions or circle text clipping), and rebuilt `Liquidity vs Volume` as a Top-18 filtered log-scale scatter with dashed gridlines, `$1K–$10M` axis ticks, quote-equity color legend, and bounding-box collision-free label placement.
- **Verification:** `node --check public/*.js && npm run clean && npm run build && npm run typecheck && npm test` → **56 pass / 0 fail** (1 opt-in live test skipped).

### Session 62 — Direct Blink Wallet Signing, Global "onchain" Rename, Sidebar Footer Reorder, Basis Chart Hover Tooltips & Entity Decoding (Dec 12, 2026)
- **HTML entity decoding in Stock-Quoted DeFi Pools:** Decoded `&amp;`, `&lt;`, `&gt;`, `&quot;`, and `&#39;` at ingest in `src/coingeckoStocks.ts` (`getRwaStockQuotedPools`) and defensively in `public/app.js` (`renderPoolsPage`) so pairs like `S&P500 / SPYx` render cleanly instead of `S&amp;P500 / SPYx`.
- **Direct one-click Blink wallet signing (`/blink/stock/:ticker`):** Removed the `SIGNER SOLANA PUBLIC KEY` text input, `Connect Wallet`, `Use Sample Pubkey`, and raw Base64 transaction dump (`Unsigned Solana Memo Tx Built` / `Copy Base64 Tx` / `<pre>`). Clicking `Log ${sym} Signal Onchain` now opens the `Connect Solana Wallet` modal if disconnected and immediately builds + signs/sends the Solana Memo transaction via Wallet Standard (`solana:signAndSendTransaction` / `solana:signTransaction`) or legacy provider fallback (`public/solana-wallet-adapter.js`), showing a clean Solscan confirmation or error banner.
- **Global `"on-chain"` → `"onchain"` rename + test:** Replaced all user-facing `"on-chain"` copy across `public/` and `src/stockService.ts` with `"onchain"` / `"Onchain"` and added a regression test in `tests/review-fixes.test.ts` asserting zero `on-chain` strings in UI files.
- **Sidebar footer reorder:** Moved `Data by CoinGecko API` above the theme toggle (`Dark mode`), kept footer nav links below, and docked `Connect Wallet` to the very bottom of `.sidebar-footer`.
- **30-Day Historical Basis & Off-Hours Drift polish:** Renamed `Avg |drift|` → `Avg Drift` (removed vertical bars) and added interactive hover crosshair, highlight dot, and floating value tooltip (date, signed bps drift, price) across the SVG chart (`public/derived-charts.js` + `public/styles.css`).
- **Verification:** `node --check public/*.js`, `npm run clean && npm run build && npm run typecheck && npm test` — **57/57 passed** (0 failed).
