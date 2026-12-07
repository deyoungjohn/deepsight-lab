# Deepsight — Phased Build Blueprint

**Event:** Superteam × CoinGecko Long Tail Hackathon (Dec 1–15, 2026)  
**Target Track:** Analytics, Data & Media  
**Submission Deadline:** December 15, 2026 (23:59 UTC)  
**Attribution Requirement:** Every UI screen and API response must visibly display `Data by CoinGecko API`.

---

## Executive Summary

**Deepsight** is a Bubblemaps-style behavioral analytics tool for Solana that surfaces CoinGecko `Analyst+` API data **absent from CoinGecko's and GeckoTerminal's user-facing UIs** and **unmapped by existing Solana analytics tools** (Bubblemaps, Birdeye, GMGN, RugCheck).

Where Bubblemaps only renders static token holder balances and direct transfers of a single token, Deepsight renders **behavioral clusters** across three toggleable graph lenses:

1. **Lens 1 — Ghost-Bubble PnL & Shadow Cabal Map:** Combines current top holders with already-exited top-PnL wallets ("ghost bubbles") and links air-gapped wallets that share obscure long-tail token portfolios even without direct transfers.
2. **Lens 2 — Anomalous Volume & Wash-Trade Ring X-Ray:** Surfaces CoinGecko's hidden `is_anomalous` trades (`include_anomalous=true`), highlighting wallets driving spoofed/irregular volume versus organic flow.
3. **Lens 3 — PumpSwap & Meteora DAMM v2 LP Choreography + CEX Overhang:** Correlates live pool liquidity add/remove events with whale selling windows and, for CEX-listed tokens, compares cluster USD holdings against CEX `-2%` orderbook depth (`cost_to_move_down_usd`).

---

## Verified CoinGecko API Surface & Hard Constraints

All endpoints below are unlocked by the free **CoinGecko Analyst API plan** provided to registered Long Tail Hackathon builders through December 31, 2026.

| Feature / Lens | CoinGecko API Endpoint | Hidden / Non-UI Fields Used | Verified Constraints (Dec 2026) |
| :--- | :--- | :--- | :--- |
| **Pool Discovery** | `GET /onchain/pools/megafilter`<br>`GET /onchain/networks/solana/trending_pools` | `reserve_in_usd`, `volume_usd`, `dex`, `pool_age` | Filter to `pumpswap` and `meteora-damm-v2` to ensure Lens 3 coverage. |
| **Top Holders** | [`GET /onchain/networks/solana/tokens/{address}/top_holders`](https://docs.coingecko.com/reference/top-token-holders-token-address) | `rank`, `address`, `label`, `amount`, `percentage`, `value` | Beta endpoint; max **40** holders returned on Solana. |
| **Top Traders (Ghost Bubbles)** | [`GET /onchain/networks/solana/tokens/{token_address}/top_traders`](https://docs.coingecko.com/reference/top-token-traders-token-address) | `realized_pnl_usd`, `unrealized_pnl_usd`, `average_buy_price_usd` | Max **50** traders; supports tokens created after Sept 1, 2023; excludes stablecoins & wSOL; 60s cache. |
| **Direct Transfers** | [`GET /onchain/networks/solana/wallets/{address}/transfers`](https://docs.coingecko.com/reference/wallet-token-transfers) | `direction`, `from_address`, `to_address`, `token_address`, `amount` | **SPL tokens only** — native SOL transfers are not yet supported. |
| **Shadow Cabal Overlap** | [`GET /onchain/wallets/{address}/balances?networks=solana`](https://docs.coingecko.com/reference/wallet-token-balances)<br>[`GET /onchain/wallets/{address}/pnl?networks=solana`](https://docs.coingecko.com/reference/wallet-pnl) | Full SPL token list, `value_usd`, `total_reserve_in_usd`, per-token PnL | Must pass single VM family (`networks=solana`); mixing EVM + Solana returns `400`. |
| **Anomalous Trades** | [`GET /onchain/networks/solana/tokens/{token_address}/trades`](https://docs.coingecko.com/reference/onchain-trades-overview)<br>[`GET /onchain/networks/solana/wallets/{address}/trades`](https://docs.coingecko.com/reference/wallet-trades) | `include_anomalous=true`, `is_anomalous`, `volume_in_usd`, `tx_from_address` | Anomalous trades are excluded by default; `from`/`to` windows must be paired (max 30d) or omitted for last 7d. |
| **LP Choreography** | [`GET /onchain/networks/solana/pools/{pool_address}/liquidity_events`](https://docs.coingecko.com/reference/pool-liquidity-events-contract-address) | `kind` (`add` / `remove`), `base_token_amount`, `quote_token_amount`, `volume_in_usd`, `block_number` | Solana support is strictly **PumpSwap** and **Meteora DAMM v2** (other DEXes return `400`). History available from May 2026+. |
| **CEX Dump-to-Depth** | [`GET /coins/{id}/tickers?depth=true`](https://docs.coingecko.com/reference/coins-id-tickers) | `cost_to_move_up_usd`, `cost_to_move_down_usd`, `bid_ask_spread_percentage`, `is_anomaly`, `is_stale` | Requires `coingecko_coin_id` from `/onchain/networks/solana/tokens/{address}/info`. |

---

## Phase 1: Data Validation & Golden Specimen Discovery (Day 1 — Dec 7–8)

**Goal:** Prove that real, live Solana tokens and wallets produce clear, visually compelling signals across all three lenses **before** writing any application or UI code. If compelling real-world specimens cannot be found, stop or pivot here.

### 1.1 Automated Discovery Script (`scripts/discover.ts`)
Build a lightweight standalone CLI script (Node/TypeScript) that:
1. Harvests 40–60 active Solana candidate pools from:
   - `GET /onchain/pools/megafilter?networks=solana&dexes=pumpswap,meteora-damm-v2&reserve_usd_min=25000&volume_24h_usd_min=100000&sort=h24_volume_usd_desc`
   - `GET /onchain/networks/solana/trending_pools` (filtered to PumpSwap and Meteora DAMM v2).
2. Probes each `(token_address, pool_address)` pair across all three lenses and computes quantitative scores:
   - **Lens 1 Probe (Ghost & Shadow Cabal):**
     - Fetch `top_holders` (40) and `top_traders` (50, `sort=realized_pnl_usd_desc`).
     - Count **ghost wallets**: top-20 realized-PnL traders whose current balance is `0` (or `< 5%` of peak).
     - Fetch `transfers` and `balances?networks=solana` for the top 15 union wallets.
     - Count direct SPL transfer components and **shadow-cabal pairs** (wallet pairs with zero direct transfers sharing `>= 3` non-bluechip SPL tokens, excluding SOL/wSOL, USDC, USDT, JLP, JitoSOL).
   - **Lens 2 Probe (Anomalous Wash-Ring):**
     - Fetch 2–3 pages (`per_page=300`, cursor pagination) of `/tokens/{mint}/trades?include_anomalous=true&trading_period=7d`.
     - Measure total `is_anomalous === true` trade count, `% of sampled volume`, and repeat wallet addresses appearing in `>= 5` anomalous trades.
   - **Lens 3 Probe (LP Choreography & Overhang):**
     - Fetch `/pools/{pool}/liquidity_events?per_page=50`.
     - Measure total `add`/`remove` events, largest single `remove` (`volume_in_usd / reserve_in_usd`), and temporal overlap (`±30 min`) with top-trader exits or anomalous trade bursts.
     - If `/tokens/{mint}/info` includes a `coingecko_coin_id`, fetch `/coins/{id}/tickers?depth=true` and compute `Dump-to-Depth Ratio = top_cluster_usd / sum(cost_to_move_down_usd)`.

### 1.2 Go / Pivot / Kill Criteria
Phase 1 succeeds **only** if `scripts/discover.ts` locks in **3 verified Golden Specimens** in `data/specimens.json`:

| Specimen | Target Lens | Pass Threshold |
| :--- | :--- | :--- |
| **Specimen A** | Lens 1 (Ghost & Shadow Cabal) | `>= 3` exited ghost wallets with `> $25K` `realized_pnl_usd` each, **and** `>= 1` multi-wallet cluster linked by SPL transfers or `>= 3` shared long-tail holdings. |
| **Specimen B** | Lens 2 (Anomalous Wash-Ring) | `>= 15` `is_anomalous: true` trades accounting for `>= 10%` of sampled volume (or a `>= 3`-wallet anomalous loop). |
| **Specimen C** | Lens 3 (LP Choreography) | PumpSwap or Meteora DAMM v2 pool with `>= 20` `liquidity_events` and at least one distinct LP drain/injection spike aligned with heavy swap activity. |

**Decision Gate:**
- **GO:** All 3 specimens pass → freeze their raw API payloads into `data/snapshots/` (guaranteeing deterministic demo playback) and proceed to Phase 2.
- **PARTIAL PIVOT:** If `is_anomalous` is sparse across 50+ Solana pools, replace Lens 2 with **Synchronized Entry-Band Clustering** (grouping wallets that entered within the same price band/minute using `/trades/range` + `/top_traders`).
- **KILL:** If Solana support on `/wallets/{address}/transfers` or `/balances` returns empty or errored responses in live testing, drop the Bubblemaps graph concept before investing in Phase 2.

---

## Phase 2: Secure Proxy Backend & Graph Engine (Days 2–3 — Dec 9–10)

**Goal:** Transform raw CoinGecko Analyst API responses into a fast, normalized graph payload for any Solana SPL mint without leaking API keys or blowing rate limits.

### 2.1 Server-Side API Proxy
- **Runtime:** Next.js Route Handlers or Cloudflare Worker (`COINGECKO_PRO_API_KEY` stored in server environment only — leaked keys disqualify hackathon entries).
- **Caching & Deduplication:** 60-second TTL cache per `(endpoint, params)` + in-flight request deduplication.
- **Per-Scan Request Budget:** Cap live scans at **30–35 API calls max** (1 holders, 1 traders, 1 info, 1 pools, 1–2 trades, 1 liquidity_events, and up to 24 wallet calls for the top 12 union wallets at concurrency `4–5`) so any live token renders in `< 3` seconds.
- **Snapshot Replay Mode:** Passing `?demo=1` or selecting one of the 3 Golden Specimens serves frozen Phase 1 snapshots in `< 100ms`.

### 2.2 Normalized Graph Schema (`lib/graphBuilder.ts`)
- **`GraphNode`:** `address`, `label`, `nodeType` (`"holder" | "ghost" | "both"`), `supplyPct`, `holdingUsd`, `realizedPnlUsd`, `unrealizedPnlUsd`, `avgBuyPriceUsd`, `anomalyRatio`, `anomalousTxCount`, `sharedLongTailCount`.
- **`GraphEdge`:** `source`, `target`, `edgeType` (`"transfer" | "shadow_cabal" | "wash_loop"`), `weight`, `metadata` (transferred token/amount, shared token symbols, or co-occurring anomalous tx hashes).
- **`TimelineBucket`:** 5-minute or 1-hour buckets merging OHLCV price, organic vs. anomalous trade volume, and PumpSwap/Meteora `liquidity_events` (`addUsd`, `removeUsd`).
- **`OverhangSummary`:** Optional `coingeckoCoinId`, `cexCostToMoveDownUsd`, `cexCostToMoveUpUsd`, and `dumpToDepthRatio` per cluster.

---

## Phase 3: Interactive 3-Lens Bubble Map UI (Days 4–6 — Dec 11–13)

**Goal:** Ship a sharp, Bubblemaps-grade interactive canvas where a judge understands the hidden insight within 3 seconds.

### 3.1 Core Visualization (`D3-force` Canvas / SVG)
- **Visual Encoding:**
  - Solid bubbles = current holders (radius proportional to `% supply`).
  - Dashed hollow bubbles = exited "ghost" extractors (radius proportional to `realized_pnl_usd`).
  - Solid edges = direct SPL transfers; dotted edges = shadow-cabal portfolio overlap; pulsing red edges/rings = anomalous trade activity.
- **3-Lens Switcher:**
  - **Lens 1 (Ghost & Shadow Cabal):** Highlights transfer + portfolio-overlap clusters and ghost extractors.
  - **Lens 2 (Anomalous X-Ray):** Dims organic wallets, highlights high-`Anomaly Ratio` wallets, and displays an **Organic vs. Anomalous Volume** split bar.
  - **Lens 3 (LP Choreography):** Opens a synchronized bottom **Liquidity & Trade Timeline Scrubber** (green = LP add, red = LP remove on PumpSwap / Meteora DAMM v2) that highlights active wallets at the scrubbed timestamp.

### 3.2 Inspector Drawer & Navigation
- **Right-Hand Inspector:** Click any bubble or cluster to inspect wallet label, Solscan link, realized/unrealized PnL, average buy price, anomalous trade log, shared long-tail tokens, and CEX **Dump-to-Depth Overhang** (when listed).
- **Top Bar:** SPL mint address search input + 3 one-click **Golden Specimen** pills (`Ghost Cabal`, `Wash Ring`, `LP Drain`).
- **Attribution:** Persistent `Data by CoinGecko API` badge in the header and footer of every view.

---

## Phase 4: Hardening, Demo & Submission (Days 7–8 — Dec 14–15)

**Goal:** Bulletproof live edge cases, record a tight 2-minute walkthrough, and submit on Superteam Earn before **December 15, 2026 (23:59 UTC)**.

1. **Graceful Degradation & Security Audit:**
   - Handle unsupported DEX pools cleanly in Lens 3 (e.g., show *"LP Choreography currently supports PumpSwap & Meteora DAMM v2"* rather than throwing a `400`).
   - Audit git history and client bundles to confirm zero exposed API keys.
2. **2-Minute Demo Video Script:**
   - `0:00–0:20`: Side-by-side contrast of standard CoinGecko UI / Bubblemaps (static balances) vs. Deepsight.
   - `0:20–1:30`: Click through the 3 Golden Specimens one lens at a time (real ghost extractor cluster → real `is_anomalous` wash ring → real PumpSwap/Meteora LP drain).
   - `1:30–2:00`: Paste a live trending Solana mint to prove real-time execution.
3. **Superteam Earn Submission:**
   - Public GitHub repo URL, live deployed URL, 2-minute demo video, and README documenting each lens's exact CoinGecko `Analyst+` endpoints.
