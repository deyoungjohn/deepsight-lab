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
