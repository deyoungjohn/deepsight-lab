# FRICTION_LOG.md — Bugs, Wrong Assumptions & Verified Fixes

Log every wrong assumption, API quirk, schema mismatch, tooling bug, and its verified fix here so no agent hits the same wall twice.

---

## Entry Format
- **ID / Date:** `F-NNN` (YYYY-MM-DD)
- **Area:** API / Graph / Backend / UI / Tooling / Cloud-Mode
- **Symptom / Wrong Assumption:** What we expected vs. what actually happened.
- **Root Cause:** Why it happened.
- **Fix / Guardrail:** Permanent rule or code fix applied.

---

## Logged Entries

### F-001 (2026-12-07) — API: Liquidity Events DEX Restriction on Solana
- **Area:** CoinGecko Onchain API (`Lens 3`)
- **Symptom / Wrong Assumption:** Assumed `/onchain/networks/solana/pools/{pool_address}/liquidity_events` works for any Solana DEX pool (Raydium, Orca, Meteora, PumpSwap).
- **Root Cause:** CoinGecko docs explicitly restrict Solana liquidity events to **PumpSwap** and **Meteora DAMM v2** (history from May 2026+); querying any other DEX returns HTTP `400`.
- **Fix / Guardrail:** Phase 1 pool harvesting MUST filter strictly to `pumpswap` and `meteora-damm-v2`. Phase 3 UI must gracefully show an informational state for unsupported DEX pools instead of failing.

### F-002 (2026-12-07) — API: No Native SOL Transfers in Wallet Transfers Endpoint
- **Area:** CoinGecko Onchain API (`Lens 1`)
- **Symptom / Wrong Assumption:** Assumed `/onchain/networks/solana/wallets/{address}/transfers` returns SOL funding edges (e.g., a deployer wallet funding 10 sniper wallets with 0.5 SOL each).
- **Root Cause:** CoinGecko docs state native token transfers (`SOL` on Solana, `ETH` on Ethereum) are **not yet supported** on `/transfers` — only SPL token transfers are indexed.
- **Fix / Guardrail:** Build Lens 1 transfer edges strictly from SPL token transfers (target mint + USDC/SPL transfers) and rely on **Shadow Cabal portfolio overlap** (`/wallets/{address}/balances?networks=solana`) to link wallets that were funded via native SOL without direct SPL transfers.

### F-003 (2026-12-07) — API: Single-VM Family Rule on Wallet Balances & PnL
- **Area:** CoinGecko Onchain API (`Lens 1`)
- **Symptom / Wrong Assumption:** Assumed `/onchain/wallets/{address}/balances` and `/pnl` can query mixed chains in one request.
- **Root Cause:** Every network in a single request must belong to the same VM family or CoinGecko returns HTTP `400`.
- **Fix / Guardrail:** Always pass `networks=solana` explicitly on all Solana wallet balance and PnL calls.

### F-004 (2026-12-07) — API: Solana Top Holders Cap (40) & Top Traders Exclusions
- **Area:** CoinGecko Onchain API (`Lens 1`)
- **Symptom / Wrong Assumption:** Assumed `top_holders` returns 50–100 wallets like Bubblemaps and `top_traders` works on all Solana tokens.
- **Root Cause:** On Solana, `top_holders` (Beta) is capped at **40** holders (vs. 50 on EVM), and `top_traders` (max 50) excludes tokens created before September 1, 2023, stablecoins, and wrapped native tokens (`wSOL`).
- **Fix / Guardrail:** Size graph normalization and rate-limit budgets around a maximum of 40 holders + 50 traders, and exclude pre-Sept-2023 / wrapped / stablecoin mints in Phase 1 screening.

### F-005 (2026-12-07) — Cloud-Mode: Sibling vs. Nested Code Repo Path
- **Area:** Cloud-Mode Tooling
- **Symptom / Wrong Assumption:** Template `cloud_mode.md` nested `<project>/` inside `<project>-lab/`, adding `<project>/` to `lab/.git/info/exclude`.
- **Root Cause:** User's actual WSL paths are sibling directories: `~/Projects/deepsight-lab` and `~/Projects/deepsight`.
- **Fix / Guardrail:** Customized `fetch-deepsight-bundles.sh` and `apply-deepsight-bundles.sh` to use `LAB_DIR=$HOME/Projects/deepsight-lab` and `DEEPSIGHT_DIR=$HOME/Projects/deepsight`, keeping `WORKTREE_ROOT=$LAB_DIR/worktrees` inside the lab repo without adding a bogus `deepsight/` exclude entry to `deepsight-lab`.

### F-006 (2026-12-07) — Cloud-Mode: Nested Code Repo Path (`~/Projects/deepsight-lab/deepsight`)
- **Area:** Cloud-Mode Tooling
- **Symptom / Wrong Assumption:** `apply-deepsight-bundles.sh` failed with `fatal: not a git repository` because `DEEPSIGHT_DIR` defaulted to `~/Projects/deepsight`, whereas the actual git checkout is nested at `~/Projects/deepsight-lab/deepsight`.
- **Root Cause:** Initial path interpretation treated `deepsight` as a sibling of `deepsight-lab` instead of nested inside `deepsight-lab/` (matching the Voucha Cloud-Mode architecture).
- **Fix / Guardrail:** Updated `DEEPSIGHT_DIR` default to `$HOME/Projects/deepsight-lab/deepsight` in both shipping scripts and restored `ensure_exclude "$LAB_DIR" "$(basename "$DEEPSIGHT_DIR")/"` so the nested repo stays invisible to `deepsight-lab` git status.

### F-007 (2026-12-07) — Cloud-Mode: Unborn `main` Refused on Initial Bundle Fetch
- **Area:** Cloud-Mode Tooling
- **Symptom / Wrong Assumption:** `git fetch <bundle> refs/heads/main:refs/heads/main` failed on an empty repo with `fatal: refusing to fetch into branch 'refs/heads/main' checked out at ...`.
- **Root Cause:** Git refuses to update a checked-out branch via refspec even when the branch is unborn.
- **Fix / Guardrail:** For empty-repo bootstrap, use `git fetch <bundle> refs/heads/main && git reset --hard FETCH_HEAD`.

### F-008 (2026-12-07) — API: Wrong Megafilter Query Parameter Names Flooded Run 1 with Rug Clones
- **Area:** CoinGecko Onchain API (`megafilter`)
- **Symptom / Wrong Assumption:** Phase 1 Run 1 passed `reserve_usd_min=25000&volume_24h_usd_min=100000`, yet CoinGecko returned 19 pools with `$0.000002` reserve created `<15h` ago (serial rug clones), causing Lens 1 and Lens 3 to fail.
- **Root Cause:** CoinGecko's verified `megafilter` query parameters are `reserve_in_usd_min`, `h24_volume_usd_min`, and `pool_created_hour_min`. Unrecognized params were silently ignored.
- **Fix / Guardrail:** Updated `src/coingecko.ts` to use exact verified params (`reserve_in_usd_min`, `h24_volume_usd_min`, `pool_created_hour_min`), enforced a `$25K` client-side reserve floor, and split pool harvesting into 3 targeted buckets (`mature_ghost`, `lp_active`, `wash_turnover`) with a 2-stage funnel.

### F-009 (2026-12-07) — API: `top_holders` Defaults to 10 & `408` Timeouts on Trades
- **Area:** CoinGecko Onchain API (`Lens 1` & `Lens 2`)
- **Symptom / Wrong Assumption:** Run 1 returned only `10` holders per token and `GAYTES` failed `/trades` with `HTTP 408 Request timed out`.
- **Root Cause:** `/top_holders` defaults to `holders=10` unless `holders=max` is explicitly passed; transient `408` timeouts weren't in the retry set.
- **Fix / Guardrail:** Passed `holders=max&include_pnl_details=true` on `/top_holders`, `traders=max&include_address_label=true` on `/top_traders`, added dust-aware ghost detection (`<= 5%` remaining), and added `408`/5xx to `RETRYABLE_STATUS`.

### F-010 (2026-12-07) — Lens 3: Recent `/trades` Window Missed Older LP Remove Spikes
- **Area:** Discovery / Lens 3 (`LP Choreography`)
- **Symptom / Wrong Assumption:** In Run 2, `PUMP` (84 LP events, `$1.08M` max remove), `1WIN` (100 LP events, `$28K` max remove), `ANSEM` (100 LP events), `MET` (100 LP events), and `CATE` (89 LP events) all scored `alignedSpikeCount: 0`.
- **Root Cause:** `/tokens/{mint}/trades` returns the most recent 300–600 swaps (often only minutes/hours on active pools), whereas `/pools/{pool}/liquidity_events` spans days/weeks. Comparing timestamps across disjoint time windows produced zero overlap.
- **Fix / Guardrail:** Added `getPoolTradesInRange()` using `/onchain/networks/solana/pools/{pool}/trades/range` for a `±30 minute` window around the largest LP `remove` event in Stage 2, and lowered the heavy-trade threshold to `$1,500`.

### F-011 (2026-12-07) — API: `/trades/range` Rejects `.toISOString()` Milliseconds/Seconds
- **Area:** CoinGecko Onchain API (`Lens 3` `/trades/range`)
- **Symptom / Wrong Assumption:** Assumed CoinGecko's `/pools/{pool}/trades/range` accepts standard JS `Date.toISOString()` (`YYYY-MM-DDTHH:MM:SS.sssZ`). Run 3 returned `HTTP 400: Invalid from. must be a UNIX timestamp in seconds, or an ISO date/datetime (YYYY-MM-DD or YYYY-MM-DDTHH:MM)`.
- **Root Cause:** CoinGecko's `/trades/range` parser only accepts integer UNIX seconds or truncated `YYYY-MM-DDTHH:MM` (without `:SS.sssZ`).
- **Fix / Guardrail:** Switched `getPoolTradesInRange()` to pass `Math.floor(ms / 1000)` UNIX timestamps in seconds.

### F-012 (2026-12-07) — UI: Sidebar Toggle Re-Rendered Full DOM, Killing Collapse Animation
- **Area:** UI (`public/app.js`)
- **Symptom / Wrong Assumption:** Clicking the sidebar collapse button snapped instantaneously instead of smoothly sliding between `244px` and `72px`.
- **Root Cause:** The click handler called `renderRoute()`, wiping `rootEl.innerHTML` and destroying the CSS `width` transition mid-frame.
- **Fix / Guardrail:** Replaced full re-render with `toggleSidebarInPlace()`, mutating `.sidebar-card.collapsed` in place and calling `canvasCtrl.fitToView()` after `240ms`.

### F-013 (2026-12-07) — Graph/UI: Spoofed 100B-Supply Token Showed "$73.97B" Shadow Cabal Holding
- **Area:** Graph Engine (`src/graphBuilder.ts`) & Explorer UI
- **Symptom / Wrong Assumption:** On Specimen B (`ՍЅᎠТ`), Cluster C1 displayed `Shadow Cabal · Holding $73.97B` despite the pool holding only `$477.54M` in liquidity.
- **Root Cause:** `ՍЅᎠТ` minted 100B spoofed tokens pegged near `$0.86`, so CoinGecko's `top_holders.value` (`balance * spot_price`) reported `$86B` nominal paper FDV.
- **Fix / Guardrail:** Added `isPaperFdvInflated` and `effectiveHoldingUsd` to `ClusterSummary` when `totalHoldingUsd > poolReserve * 2` on DEX-only pools, displaying supply % + pool-bounded FDV context instead of cash holding.

### F-014 (2026-12-07) — UI: Canvas Hover Tooltip Rendered Over Empty-Lens CTA Card
- **Area:** UI (`public/styles.css`)
- **Symptom / Wrong Assumption:** On `PUMP` Lens 2 (0% anomalous flow), hovering bubbles behind the centered "Switch to ՍЅᎠТ Wash Ring" CTA rendered the node tooltip directly on top of the button.
- **Root Cause:** `.tooltip` had `z-index: 20` while `.empty-lens-cta` had `z-index: 15` and sat dead-center over the graph.
- **Fix / Guardrail:** Moved `.empty-lens-cta` to a compact frosted top-center banner with `z-index: 25` (above `.tooltip` at `z-index: 20`).

### F-015 (2026-12-07) — Cloud-Mode: Lab Governance Docs Lagged Behind Code Bundles
- **Area:** Cloud-Mode Discipline (`deepsight-lab`)
- **Symptom / Wrong Assumption:** Shipped PR #8, PR #9, and `feat/liquidglass-beui-pagination` on `deepsight` without updating `MEMORY.md`, `ORCHESTRATOR.md`, `DESIGN.md`, and `FRICTION_LOG.md` in `deepsight-lab`.
- **Root Cause:** Focused solely on `deepsight` code bundles during rapid UI iteration turns.
- **Fix / Guardrail:** Always update `deepsight-lab` governance docs (`MEMORY.md`, `FRICTION_LOG.md`, and `ORCHESTRATOR.md`/`DESIGN.md` when architecture or design tokens change) and ship a companion `deepsight-lab-*.bundle.zip` on every milestone.

### F-016 (2026-12-07) — Cloud-Mode: Creating Bundle with Bare `HEAD` Caused `git push` Rejection
- **Area:** Cloud-Mode Shipping (`git bundle create`)
- **Symptom / Wrong Assumption:** Running `git bundle create <file> origin/main..HEAD` stored ref `HEAD` instead of `refs/heads/<branch>`, causing `apply-deepsight-bundles.sh` to fail with `! [rejected] HEAD -> HEAD (stale info)`.
- **Root Cause:** `git bundle create` records whatever ref name is passed as the range endpoint.
- **Fix / Guardrail:** Always pass the explicit branch name (`origin/main..<branch-name>` or `origin/main..main` for lab) and verify with `git bundle list-heads` that it outputs `refs/heads/<branch>`, never bare `HEAD`.

### F-017 (2026-12-07) — CSS: `overflow-x: hidden` Disabled Sticky Sidebar & `flex: 1 1 220px` Stretched Sidebar Search
- **Area:** UI (`public/styles.css`)
- **Symptom / Wrong Assumption:** The sidebar scrolled with the page instead of staying docked, and the sidebar search bar stretched vertically to `220px`, pushing sidebar nav links out of view.
- **Root Cause:** `overflow-x: hidden` on `html, body` creates a scroll container that breaks `position: sticky`, and `flex: 1 1 220px` inside a `flex-direction: column` container sets height basis to `220px`.
- **Fix / Guardrail:** Use `overflow-x: clip` on `html, body` (never `overflow-x: hidden` when sticky sidebars exist) and keep `.lg-search-wrap` at `flex: 0 0 auto` by default, applying horizontal `flex: 1 1 260px` only inside horizontal filter rows.

### F-018 (2026-12-07) — Data: >1-Year-Old Memes Leaked Into `Latest Memes` Tab
- **Area:** Token Explorer (`src/memeExplorer.ts`)
- **Symptom / Wrong Assumption:** Curated tokens like `BILLY` (2.5y), `MUMU` (2.7y), and `HARAMBE` (2.9y) appeared under the `Latest Memes` tab.
- **Root Cause:** Older curated memes were tagged `category: "latest_meme"` without enforcing an `ageHours` ceiling.
- **Fix / Guardrail:** Reclassified all `>30d` curated memes to `og_meme`, added `/onchain/networks/solana/new_pools` to live enrichment, enforced `t.ageHours <= 720` on `tab === "latest"`, and added a CI assertion in `tests/server.test.ts`.

### F-019 (2026-12-08) — API: `/rwas/{id}` Omits `tokens` Array Unless `tokens=true` Is Passed
- **Area:** CoinGecko RWA API (`src/coingeckoStocks.ts`)
- **Symptom / Wrong Assumption:** `npm run smoke:stocks` passed `/rwas/markets` (50 RWAs) but found `0` Solana SPL mints inside the top 15 `/rwas/{id}` responses.
- **Root Cause:** CoinGecko's `/rwas/{id}` endpoint returns metadata only by default (`tokens=false`, `tokenized_market_data=false`), and nests issuer metadata under `tokens[].issuer_details.name` and market figures under `tokens[].tokenized_market_data`.
- **Fix / Guardrail:** Always pass `{ tokens: true, tokenized_market_data: true }` on `/rwas/{id}` and parse `issuer_details.name` + `tokenized_market_data`.

### F-020 (2026-12-08) — Ops: `lightsail-ops.sh --deploy` Would Have Overwritten Multi-Site `/etc/caddy/Caddyfile`
- **Area:** Deployment Tooling (`scripts/lightsail-ops.sh`)
- **Symptom / Wrong Assumption:** Assumed `lightsail2` was a single-app server and piped `deploy/lightsail/Caddyfile` directly to `/etc/caddy/Caddyfile`.
- **Root Cause:** Other web apps and servers already run behind `/etc/caddy/Caddyfile` on `lightsail2`.
- **Fix / Guardrail:** Switched `--deploy` to write a drop-in file at `/etc/caddy/sites-enabled/deepsight.caddy`, back up `/etc/caddy/Caddyfile` with a timestamp, append a single `import /etc/caddy/sites-enabled/*.caddy` line only if absent, and automatically roll back on `caddy validate` failure.

### F-021 (2026-12-08) — Data: Silent Preview Fallback Injected Synthetic `Retail888111...` Wallets Into Live MSTR Canvas
- **Area:** Stock Microstructure Service (`src/stockService.ts`)
- **Symptom / Wrong Assumption:** Opening `/app/stocks/MSTR` rendered a red wash-actor bubble (`Retail8881111111111111111111111111111111111`) linking to a non-existent Solscan account alongside hardcoded `$284.5K / $146.2K / $64.8K` smart-money bubbles.
- **Root Cause:** When live `/rwas/{id}` returned `0` wrappers for a curated ticker (or API key wasn't loaded), `evaluateStock()` silently fell back to `buildPreviewEvaluation(curatedMatch)` which contained fabricated wallet and pool addresses.
- **Fix / Guardrail:** Removed all synthetic wallets and placeholder mints from `src/stockService.ts`. Live mode now falls back strictly to real verified Solana SPL mints (e.g. `MSTRx`: `XsP7xzNPvEHS1m6qfanPUGjNmdnmsLKEoNAnHjdxxyZ`) and runs the live CoinGecko Onchain pipeline. Added a CI regression assertion in `tests/server.test.ts` blocking `Retail888` and `111111111111` from all API responses.

### F-022 (2026-12-08) — Live CoinGecko RWA Data: Reversed Pool Pairs, Identical Oracle Prices, `$5K` PnL Cutoff & `market_chart` Fallback
- **Area:** Live Telemetry (`src/coingeckoStocks.ts`, `src/stockService.ts`, `src/stockScoring.ts`)
- **Symptom / Wrong Assumption:** Live `/api/stocks/NVDA` returned `smartMoneyWalletCount: 0` (despite `150` top traders & `611` trades), `maxSpreadBps: 0` (all 4 wrappers showed identical oracle price `$130.76`), `NVDAON`'s top pool reported `$226.50` (SOL's price on `SOL / NVDAON`), and `referenceCloseUsd: null`.
- **Root Cause:** (1) `getTokenPoolsAllDexes()` always read `base_token_price_usd` even when the wrapper mint was the quote token; (2) `wrapper.priceUsd` kept CoinGecko's shared underlying oracle price instead of each wrapper's deepest live Solana DEX pool price; (3) `$5,000` single-swap threshold skipped active swaps (`$200–$350`) and ignored `topTraders`; (4) `/rwas/{id}/market_chart` returned empty/nested shapes with no fallback anchor.
- **Fix / Guardrail:** Match `base_token` vs. `quote_token` mint in `getTokenPoolsAllDexes()`, anchor each wrapper's price to its deepest live DEX pool (`>=$10K` reserve with `0.5x–2x` outlier guard), seed up to 10 wallet PnL lookups from swaps `>=$250` + cross-wrapper shared wallets + top traders, and fall back to canonical underlying RWA reference price when `market_chart` is empty.

### F-023 (2026-12-08) — UI/Physics: Force-Graph Jitter & Dust-Pool `3508 bps` Spread After Enabling Live Smart-Money Whales
- **Area:** Graph Engine (`public/graph-engine.js`) & Parity Pricing (`src/stockService.ts`)
- **Symptom / Wrong Assumption:** Once live smart-money whales (10 nodes) populated Lens 1, bubbles shook violently nonstop, green wrapper hubs overlapped with `"C1"` labels instead of ticker symbols, tooltips showed `(ghost)`, and MSTR reported a bogus `3508 bps` spread.
- **Root Cause:** (1) Fixed `targetLen = 86` fought collision `minDist = a.r + b.r + 14` (~84px) with no alpha cooling; (2) `clusterId: "C1"` overrode wrapper symbols in bubble text rendering; (3) `bestLivePool` fell back to `validPools[0]` even when pool liquidity was `< $10K`, letting a thin stale `MSTRON` pool skew parity by 35%.
- **Fix / Guardrail:** Added simulation `alpha` cooling (`* 0.965`, stops `< 0.015`, reheats on drag), radius-aware spring lengths (`src.r + tgt.r + 68`), velocity clamping (`maxSpeed = 6`), radial hub/whale spawn rings, Equities role/ticker labels (`MSTRX`, `Smart Money`, `Wrapper Pool`), and strict `reserveUsd >= 25_000` + `0.85x–1.15x` outlier guard for DEX parity pricing.

### F-024 (2026-12-08) — UX: Tab-Switch Scrollbar Shake, Non-Invertible Inspector, Tall DEX Rail, Half-Height Skeletons & Leftover Default Audit Wallet
- **Area:** Frontend UX (`public/app.js`, `public/graph-engine.js`, `public/skeletons.js`, `public/styles.css`)
- **Symptom / Wrong Assumption:** (1) Switching ticker tabs on `24/7 Session X-Ray` shifted the page horizontally when the vertical scrollbar toggled; (2) clicking a selected bubble did not deselect it; (3) 11-venue DEX liquidity lists stretched past the bottom of the bubble canvas; (4) `"1 shared"` edge labels + raw metrics made bubbles intimidating for retail users; (5) page skeletons stopped halfway down the viewport; (6) `/app/wallet-audit` prefilled a fake `7xKqNVDA...1111` address and auto-ran an audit on page load.
- **Root Cause:** Missing `scrollbar-gutter: stable`, one-way selection in `bindEvents()`, unbounded DEX breakdown list, noisy edge labels, short 4-row skeleton templates, and leftover preview default address in `renderWalletAuditPage()`.
- **Fix / Guardrail:** Added `scrollbar-gutter: stable` on `html`, drag-aware toggle selection on bubbles + background click clear, bounded scrollable DEX breakdown grouping `<$1K` dust venues, removed `"1 shared"` edge clutter, added plain-English Node Inspector takeaways + `24px` min wrapper radius, removed `↗` from `Inspect` buttons, stretched skeletons to full viewport height, and cleared the Wallet Audit default to an inviting empty state.

### F-025 (2026-12-08) — Data/UX: Dead `$0`-Volume Pool Triggered Bogus `800 bps` Spread on META & Long Subtitle Wrapped Canvas Header Buttons
- **Area:** Parity Pricing (`src/stockService.ts`) & Canvas Header (`public/styles.css`, `public/app.js`)
- **Symptom / Wrong Assumption:** `META [Backpack Securities]` reported `$708.44` (`+800 bps` spread) even though its active `$914K` Orca `META / USDC` pool (`$416K` 24h volume) traded at `$656.42` (`+28 bps` vs `METAx`). Additionally, a longer Lens 1 subtitle wrapped `Fit View` / `Pause` onto a second row.
- **Root Cause:** (1) `validPools` sorted only by `reserveUsd` without requiring `volume24hUsd >= 1_000`, picking a dead `$0`-volume CLMM pool with stale tick pricing; (2) `.canvas-header-bar` had `flex-wrap: wrap` without `flex: 1; min-width: 0` on `.canvas-header-meta`.
- **Fix / Guardrail:** Require `volume24hUsd >= 1_000` (and sort by `volume24hUsd` desc) for live DEX parity pricing, set `.canvas-header-bar` to `flex-wrap: nowrap` with `flex-shrink: 0` on `.canvas-actions`, and keep lens subtitles concise.

### F-026 (2026-12-08) — Data/UX: Window `mouseup` Broke Inspector Solscan Link, `$3.07B` MEV Router Misclassified as Trader, X-Ray Full DOM Wipe Caused Shake, Bright Placeholders
- **Area:** Graph Engine (`public/graph-engine.js`), Stock Service (`src/stockService.ts`), Session X-Ray (`public/app.js`), CSS (`public/styles.css`)
- **Symptom / Wrong Assumption:** (1) Clicking the Solscan link in the Node Inspector cleared the selected node before the link could open; (2) `MfDuWeqS...` (`$3.07B` PnL) and `GCvHhEUY...` (`$344M` PnL) MEV/arb routers appeared as human stock traders; (3) switching tabs on `24/7 Session X-Ray` still shook because `renderSessionXrayPage()` rebuilt `#root` via `renderAppShell()`; (4) `.lg-search-input::placeholder` referenced undefined `--text-subtle`, rendering bright white placeholders.
- **Root Cause:** (1) `window` `mouseup` cleared selection even when `mousedown` happened outside the canvas; (2) no ceiling or blocklist on Solana MEV/router PnL accounts; (3) full-shell re-render on tab switch; (4) missing `--text-subtle` token.
- **Fix / Guardrail:** Scoped deselect strictly to `_pointerDownInCanvas`, added `isExcludedInfraWallet()` (`>$250M` PnL + `MfDuWeqS...` router blocklist), added 400-trial property-based invariant test suite (`tests/stockInvariants.test.ts`), refactored `renderSessionXrayPage()` to keep header + new `GlassSearch` bar + 10 starter tabs mounted while swapping `#session-xray-body` in-place + `overflow-y: scroll`, and dimmed all `input::placeholder` rules (`opacity: 0.45`).
### F-027 (2026-12-08) — Full 100-RWA Audit: `{1,24}` Route Regex 404s on 28 Long `rwaId`s & `$0`-Liquidity Wrapper Inflating `STRC` Spread to `1100 bps`
- **Area:** HTTP Routing (`src/server.ts`) & Cross-Issuer Parity (`src/stockScoring.ts`)
- **Symptom / Wrong Assumption:** Auditing all 100 RWAs in `/api/stocks/markets` against live `https://deepsight.incepture.dev` uncovered: (1) 28 equities/ETFs (`TSM` [`taiwan-semiconductor-manufacturing`], `TTWO` [`take-two-interactive-software`], `SQQQ`, `SOXL`, `SOXS`, `SGOV`, `TLT`, `EEM`, `AGG`, etc.) returned `HTTP 404` when queried by `rwaId`; (2) `STRC` (`strategy-pp-variable`) showed a bogus `1100 bps` spread (`STRCX` at `$100.52` on Raydium CLMM `$214.8K` reserve vs untradable `$0`-reserve `STRCON`/`STRC` at `$90.51`).
- **Root Cause:** (1) Stock API & SPA route regexes in `src/server.ts` capped the path parameter at `{1,24}` characters, rejecting every CoinGecko `rwaId` longer than 24 chars; (2) `computeCrossIssuerParity()` included `$0`-reserve wrappers with stale oracle prices in `maxSpreadBps` even when active tradable Solana pools existed.
- **Fix / Guardrail:** Raised stock route parameter cap from `{1,24}` to `{1,80}` across all stock API, Blink, embed, and SPA routes; updated `computeCrossIssuerParity()` to compute `maxSpreadBps` across tradable Solana wrappers (`reserveUsd >= $5,000`) when present; added Property 5 (`STRC` regression) and 34-char `rwaId` HTTP `200` server test (`17/17` passing).
### F-028 (2026-12-08) — `/rwas/markets` Nested `tokenized_market_data` Returned Null Metrics & Unstructured Search Inputs Accepted Arbitrary Strings
- **Area:** RWA Markets Parser (`src/coingeckoStocks.ts`) & Frontend Validation/Heatmap (`public/app.js`, `public/treemap.js`)
- **Symptom / Wrong Assumption:** (1) `/api/stocks/markets` returned `null` for `currentPriceUsd`, `marketCapUsd`, `volume24hUsd`, and `priceChange24hPct` across all 100 RWAs; (2) the Basis Heatmap showed only 10 flat cards instead of a true area-proportional treemap across all 100 RWAs; (3) Wallet Audit and Session X-Ray search bars allowed clicking Submit on arbitrary text (`lolo`); (4) Embed iframe showed plain text + scrollbars while loading and lived inside the terminal sidebar instead of an external public page.
- **Root Cause:** (1) CoinGecko `/rwas/markets` nests price, market cap, volume, 24h/7d/30d % changes, and `sparkline_in_7d.price` inside `row.tokenized_market_data`; (2) missing client-side structured validation and disabled submit states; (3) `.embed-shell` had `min-height: 100dvh` without `overflow: hidden`.
- **Fix / Guardrail:** Parsed `row.tokenized_market_data` with `sparkline=true&price_change_percentage=24h,7d,30d`; built a zero-dependency Bruls–Huizing–van Wijk squarified treemap (`public/treemap.js`) across all 100 RWAs (`Top 20`, `Top 21–50`, `Top 51–100`) with 7d SVG sparklines; enforced structured live validation (button disabled until valid) on Wallet Audit, Session X-Ray, and Embed Widget; added a large centered tab switcher on Parity & DeFi Radar; moved Embed Demo to external `/embed-widget` with shimmer loading skeleton and zero iframe scrollbars.
