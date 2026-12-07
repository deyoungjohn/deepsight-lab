# MEMORY.md — Permanent Build Memory & Changelog

Permanent operational memory for all agents working on **Deepsight**. Always read this file after `git pull` (Rule 0) and append an entry for every milestone, shipped bundle, bug fix, or decision change.

---

## Current Project State
- **Active Phase:** Phase 1 — Data Validation & Golden Specimen Discovery (Not yet executed; awaiting CoinGecko Analyst API key / Phase 1 script run)
- **Hackathon Deadline:** December 15, 2026 (23:59 UTC)
- **Lab Repo (`deepsight-lab`):** `~/Projects/deepsight-lab` (`deyoungjohn/deepsight-lab`, default branch: `main`)
- **Code Repo (`deepsight`):** `~/Projects/deepsight` (`deyoungjohn/deepsight`, currently empty — 0 commits)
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
- **Lab Governance & Cloud-Mode Bootstrapped (`chore/bootstrap-lab-docs`):**
  - Created `AGENTS.md`, `ORCHESTRATOR.md`, `MEMORY.md`, `FRICTION_LOG.md`, `CLOUD_MODE.md`, `handoffs/.gitkeep`, and customized WSL shipping scripts (`scripts/fetch-deepsight-bundles.sh`, `scripts/apply-deepsight-bundles.sh`) for the sibling repo layout (`~/Projects/deepsight-lab` and `~/Projects/deepsight`).
- **Next Action:**
  - Apply `deepsight-lab-bootstrap.bundle.zip` in WSL and install the shipping scripts into `~/bin/`.
  - Bootstrap `deepsight` repo with Phase 1 discovery script (`scripts/discover.ts`) and run it against live CoinGecko Analyst API data to evaluate the Phase 1 Go/Pivot/Kill gate.
