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
