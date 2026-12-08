# ORCHESTRATOR.md — Architectural Decision Records (ADRs)

All strategic, architectural, scope, and go/no-go decisions made by the Orchestrator for **Deepsight** are logged here in chronological order.

---

## ADR-001: Two-Repository Sibling Layout & Cloud-Mode Git-Bundle Shipping
- **Date:** 2026-12-07
- **Status:** Accepted
- **Decision:** Separate internal governance/planning docs (`deyoungjohn/deepsight-lab` at `~/Projects/deepsight-lab`) from public production code (`deyoungjohn/deepsight` at `~/Projects/deepsight`), using the **Cloud-Mode** Git-Bundle workflow (`fetch-deepsight-bundles.sh` + `apply-deepsight-bundles.sh`) with Windows Downloads at `/mnt/c/users/dell/downloads`.
- **Rationale:** Keeps the public hackathon repo clean for judges, prevents accidental leaks of internal scratchpads/prompts, and automates PR creation, CI polling, worktree cleanup (inside `~/Projects/deepsight-lab/worktrees/`), and auto-merge to `main`.
- **Customization Note:** Unlike the Voucha template where the code repo was nested inside `<project>-lab/`, `deepsight` is a sibling folder at `~/Projects/deepsight`. Scripts are customized accordingly (no nested folder exclusion needed in `deepsight-lab/.git/info/exclude`).

## ADR-002: Product Wedge — 3-Lens Behavioral Bubble Map Using Hidden CoinGecko Analyst+ Data
- **Date:** 2026-12-07
- **Status:** Accepted (Pending Phase 1 Validation)
- **Decision:** Target the **Analytics, Data & Media** track of the Superteam × CoinGecko Long Tail Hackathon with a Bubblemaps-style Solana graph powered by late-2026 CoinGecko `Analyst+` endpoints not shown on CoinGecko.com or GeckoTerminal:
  1. **Lens 1 (Ghost-Bubble PnL & Shadow Cabal):** `/top_holders` + `/top_traders` + `/wallets/{addr}/transfers` + `/wallets/{addr}/balances?networks=solana`.
  2. **Lens 2 (Anomalous Volume & Wash-Ring X-Ray):** `/tokens/{mint}/trades?include_anomalous=true` + `is_anomalous` field.
  3. **Lens 3 (PumpSwap & Meteora DAMM v2 LP Choreography + CEX Overhang):** `/pools/{pool}/liquidity_events` + `/coins/{id}/tickers?depth=true` (`cost_to_move_down_usd`).
- **Rationale:** Bubblemaps only maps static token balances and direct transfers of a single token. Visualizing exited high-PnL "ghost" extractors, cross-portfolio shadow cabals, `is_anomalous` wash rings, and PumpSwap/Meteora LP drains creates an immediately legible visual differentiator no Solana tool currently ships.

## ADR-003: Mandatory Phase 1 Go/Pivot/Kill Gate Before Application Code
- **Date:** 2026-12-07
- **Status:** Active
- **Decision:** Phase 1 must run a live discovery script against CoinGecko's Analyst API to lock in **3 real Solana Golden Specimens** (`data/specimens.json`) before any Phase 2 backend or Phase 3 frontend code is written.
- **Pass Criteria:**
  - Specimen A (Lens 1): `>= 3` exited ghost wallets (`> $25K` `realized_pnl_usd`) + `>= 1` multi-wallet cluster (SPL transfers or `>= 3` shared non-bluechip SPL holdings).
  - Specimen B (Lens 2): `>= 15` `is_anomalous: true` trades representing `>= 10%` of sampled volume (or `>= 3`-wallet anomalous loop).
  - Specimen C (Lens 3): PumpSwap or Meteora DAMM v2 pool with `>= 20` `liquidity_events` and at least one visible LP drain/injection aligned with heavy swaps.
- **Contingency:**
  - If `is_anomalous` is too sparse on Solana, pivot Lens 2 to **Synchronized Entry-Band Clustering** (`/trades/range` + `/top_traders`).
  - If Solana `/wallets/{addr}/transfers` or `/balances` fails or returns empty live payloads, **kill** the Bubblemaps graph concept immediately.

## ADR-004: Single-Agent Execution Model (Current)
- **Date:** 2026-12-07
- **Status:** Active
- **Decision:** A single agent currently acts as Orchestrator and Builder until additional specialized agents are introduced. All governance files (`AGENTS.md`, `ORCHESTRATOR.md`, `MEMORY.md`, `FRICTION_LOG.md`) are still maintained strictly so future agents can onboard cleanly with zero context loss.

## ADR-005: Phase 1 GO Gate Passed — Lock 3 Golden Specimens & Enter Phase 2
- **Date:** 2026-12-07
- **Status:** Accepted
- **Decision:** Official **GO** sign-off on Phase 1 (`deepsight` commit `c69d96e`). All three Golden Specimens cleared ADR-003 thresholds using live CoinGecko `Analyst+` Solana endpoints and are frozen in `deepsight/data/snapshots/`:
  - **Specimen A (Ghost Cabal):** `PUMP` (`pumpCmXqMfrsAkQ5r49WcJnRayYRqmXz6ae8H7H9Dfn`, PumpSwap) — `25` ghosts `>$25K`, `3` shadow-cabal pairs (21 shared tokens), `84` LP events (`2` aligned), `108.88x` CEX Dump-to-Depth ratio.
  - **Specimen B (Wash Ring):** `ՍЅᎠТ` (`8dusxw3ypZFFQ8Cv5eSY7QqrcyN3JtyEeeQKS5y3DzFv`, Meteora DAMM v2) — `345` anomalous txs (`55.59%` of `$1.71B` volume), `8` repeat wallets (`5` overlapping top wallets), `2` transfer clusters + `1` shadow pair.
  - **Specimen C (LP Choreography):** `1WIN` (`FjPKUGnF5zBpdEv18gT8FJCtxh3MKrFkoeYekgYr1win`, Meteora DAMM v2) — `100` LP events (`3` aligned spikes, `$28K` max remove), `23` ghosts `>$25K`, `1` transfer cluster, `1,372x` CEX Dump-to-Depth ratio.
- **Phase 2 Directive:** Build `src/graphBuilder.ts` (normalizing raw CoinGecko payloads into `DeepsightGraph` with `nodes`, `edges`, `timeline`, `overhang`) and a secure server-side API proxy (`src/server.ts`) with 60s TTL caching, in-flight deduplication, 30–35 call live scan budget, and instant `<100ms` snapshot replay for the 3 Golden Specimens. Validate `graphBuilder` directly against all 3 frozen 4.4MB real snapshots in CI tests.

## ADR-006: Public Repo Stealth README Guard & Dec 14 Pre-Deadline Unmasking
- **Date:** 2026-12-07
- **Status:** Active (Expires 2026-12-14)
- **Decision:** Scrubbed `deepsight/README.md` and `deepsight/package.json` description of CoinGecko, Long Tail Hackathon, Superteam, Bubblemaps, PumpSwap, Meteora, and lens strategy keywords to prevent GitHub-scanning bots/competitors from scraping the product plan before submission. Enforced via `tests/stealth-guard.test.ts` in CI.
- **Pre-Deadline Action (Reminder set for 2026-12-14 09:00 AM):** Remove `tests/stealth-guard.test.ts` and publish the full judge-ready `README.md` with all CoinGecko `Analyst+` endpoint mappings, 3-lens walkthrough, and mandatory `Data by CoinGecko API` attribution 24 hours before the Dec 15 (23:59 UTC) deadline.

## ADR-007: Dual-Theme AppShell (app-dark/app-light + Solverr + beui Rectangle VT)
- **Date:** 2026-12-07
- **Status:** Accepted
- **Decision:** Adopted `UI/app-dark.webp` and `UI/app-light.webp` color tokens (`#f59233` amber accent, obsidian dark / stone-alabaster light), Solverr's floating-card AppShell (`22px` rounded cards, collapsible sidebar, mobile drawer, `PageHeader` + `KpiCard` + `SectionCard`), and `beui.dev`'s rectangle View Transition theme toggle across 3 public routes (`/`, `/how-it-works`, `/docs`) and 5 in-app routes (`/app/overview`, `/app/explorer`, `/app/wash-xray`, `/app/lp-monitor`, `/app/specimens`).

## ADR-008: Solana Mini Meme Explorer, Liquid Glass & BeUI Component System, and Paper-FDV Guard
- **Date:** 2026-12-07
- **Status:** Accepted
- **Decision:**
  1. **Mini Meme Explorer (`/app/tokens` + Overview Quick-Scan Strip):** Provide a curated + live-enriched catalog of OG Solana tokens, latest Solana memes (filterable by Min MCap, Min Liquidity, Min Activity, Min Age), and Top Traders across `24H`, `7D`, `30D`, `90D`, `MTD`, and `YTD` windows with one-click on-demand scanning into Bubble Explorer. Keep all 3 Golden Specimens untouched.
  2. **Ported Motion & Glass Components:** Standardize all tabs (`GlassTabs`), selects (`GlassSelect`), and search bars (`GlassSearch`) on `liquidglass.onemorethink.dev`, and standardize theme switching (spring pill switch + rectangle View Transition), FAQ (`BouncyAccordion`), and table pagination (`Pagination`, max **10 rows per table**) on `beui.dev`.
  3. **User-Facing Copy & Data Honesty:** Never expose raw API booleans (`is_anomalous=true`, `depth=true`) or internal engineering metrics (`60s TTL`, `<=32 calls`, `<50ms`) in user-facing UI, and flag spoofed paper-FDV holdings (`isPaperFdvInflated`) whenever nominal cluster value exceeds `2x` pool reserve on DEX-only pools.

## ADR-009: Dynamic Per-Token `/app/bubble/<token-contract>` Explorer & Non-SOL/Non-Stock Token Universe
- **Date:** 2026-12-07
- **Status:** Accepted
- **Decision:** Remove the standalone Bubble Explorer sidebar tab so discovery begins in **Token Explorer** (`/app/tokens`). Every token opens its own dynamically generated behavioral Bubble Explorer at `/app/bubble/<token-contract>` (instant snapshot replay for the 3 Golden Specimen mints; live on-demand scan for any other SPL mint). Expand Token Explorer beyond memes to Solana ecosystem/DeFi/DePIN/Gaming tokens while strictly excluding SOL/wSOL/LST derivatives and tokenized stock tokens via `isExcludedExplorerToken()`.

## ADR-010: Strategic Pivot to DeepSight Equities — Solana Tokenized Stocks Microstructure Terminal
- **Date:** 2026-12-08
- **Status:** Accepted
- **Decision:** Pivot `deepsight` from memecoin forensics to **DeepSight Equities (EquiTape)**, a focused Solana Tokenized Stocks Microstructure & Smart-Money Terminal powered by CoinGecko Analyst API (`/rwas/*`, `/wallets/{addr}/pnl?networks=solana`, all-DEX `/tokens/{mint}/pools`, `quote_token_preset=rwa_stock`, and Meteora/PumpSwap-guarded `/liquidity_events`). Remove `src/memeExplorer.ts` and meme routes so judges see one cohesive tokenized-equities product.
- **3-Lens Equities Model:**
  1. **Lens 1 (Ticker → Issuer → Smart-Money Graph):** Unifies competing Solana wrappers (`NVDAx`/`NVDAon`/`NVDAr`, `TSLAx`/`TSLAon`/`TSLAr`) and scores large prints (`>=$5K`) against Solana wallet realized PnL.
  2. **Lens 2 (24/7 Session & Arb/Wash X-Ray):** DST-aware ET session bucketing (`US_RTH`, `US_AFTER_HOURS`, `ASIA_OVERNIGHT`, `EUROPE_PREMARKET`, `WEEKEND`) + anomalous flow share.
  3. **Lens 3 (Cross-Issuer Parity, Multi-DEX Liquidity & Stock-Quoted DeFi Radar):** Live cross-issuer bps spreads, off-hours drift vs. 16:00 ET close, Raydium/Orca/Meteora liquidity tracking, and `quote_token_preset=rwa_stock` DeFi pools.

## ADR-011: AWS Lightsail Multi-Site Caddy Hosting & Strict Live-Only Telemetry Policy
- **Date:** 2026-12-08
- **Status:** Accepted
- **Decision:**
  1. **Production Hosting (`lightsail2`):** Run DeepSight Equities via `systemd` (`127.0.0.1:8787`) behind Caddy automatic Let's Encrypt HTTPS at `https://deepsight.incepture.dev`, isolated in `/etc/caddy/sites-enabled/deepsight.caddy` (imported by `/etc/caddy/Caddyfile` alongside `voucha.incepture.dev -> 127.0.0.1:41780`). Manage deploys/updates/backups exclusively via `scripts/lightsail-ops.sh`.
  2. **Zero Synthetic Wallets Policy:** Never emit fabricated Solana addresses (`Retail888...`, `...111111111`) or mock bubbles in live or fallback responses. When `/rwas/{id}` misses a curated ticker, fall back strictly to verified Solana SPL mints and live CoinGecko Onchain endpoints, and anchor cross-issuer parity to deepest live DEX pools rather than identical oracle prices.

