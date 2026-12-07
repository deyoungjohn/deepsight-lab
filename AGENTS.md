# AGENTS.md — Hard Rules for Deepsight Agents

These rules are **mandatory** for every agent operating on Deepsight. Currently, there is **one active agent** acting as both Orchestrator and Builder.

---

## 0. Sync Before Any Work (Rule 0)
- Before reading, editing, branching, or running commands, always verify and sync `main` on both repos (`git pull --ff-only origin main` on `deepsight-lab` and `deepsight`).
- Never build on stale local state or unverified assumptions from earlier turns.

## 1. Two-Repository Separation & Exact WSL Paths
All work follows a strict two-repository split:
- **Internal Lab Repo (`deepsight-lab`):** `~/Projects/deepsight-lab` (GitHub: `deyoungjohn/deepsight-lab`)
  - Houses `AGENTS.md`, `ORCHESTRATOR.md`, `MEMORY.md`, `FRICTION_LOG.md`, `deepsight_blueprint.md`, `CLOUD_MODE.md`, `handoffs/`, `prompts/`, and shipping `scripts/`.
  - Also hosts git-excluded `bundles/` and `worktrees/` directories.
- **Public Code Repo (`deepsight`):** `~/Projects/deepsight-lab/deepsight` (GitHub: `deyoungjohn/deepsight`)
  - Houses production application code, Phase 1 discovery scripts, tests, and `.github/workflows/ci.yml`.
  - **NEVER** commit internal lab docs, prompts, handoffs, or friction logs into `deepsight`.
- **Windows Downloads Path (WSL):** `/mnt/c/users/dell/downloads`

## 2. Branching, PRs & Cloud-Mode Shipping Rules
- **Main Branch Authority:** Default branch on both repos is `main` (`master` is disallowed).
- **Feature Branches Only for Code:** All code changes in `deepsight` enter `main` via feature branches (`feat/<phase-name>`, `fix/<issue>`) → PR → passing CI → auto-merge via `apply-deepsight-bundles.sh`.
- **Structured Commit Bodies:** Every commit in `deepsight` and `deepsight-lab` must include a multi-line body with `## Summary`, `## Key Changes`, and `## Verification` so PR descriptions auto-populate cleanly from git history.
- **Worktrees Inside Lab Only:** All temporary PR worktrees MUST live under `~/Projects/deepsight-lab/worktrees/<branch>` — never outside `deepsight-lab`.
- **Zero Untracked Noise:** `bundles/` and `worktrees/` are excluded locally via `.git/info/exclude` (never dirty tracked `.gitignore` files).
- **Verified Bundles Only:** Every cloud-sandbox export must pass `git bundle verify <file>.bundle` and be wrapped in `<file>.bundle.zip` before attaching to chat.
  - For an empty repo with 0 commits on `origin`, export `main` directly (`git bundle create ... main`).
  - Once `origin/main` exists, always export incremental bundles (`main..<branch>`).

## 3. Hackathon Compliance & Security Hard Rules
- **Zero API Key Leaks:** `COINGECKO_PRO_API_KEY` (Analyst plan) MUST ONLY exist in server-side environment variables or local `.env` (gitignored). Never hardcode keys, never expose keys in client bundles, and never commit `.env` or raw keys in logs/snapshots. A leaked key disqualifies the entry.
- **Mandatory Attribution:** Every UI screen, JSON API response, and exported report displaying market or on-chain data MUST visibly carry `Data by CoinGecko API`.
- **Deadline Discipline:** Superteam × CoinGecko Long Tail Hackathon submissions close **December 15, 2026 (23:59 UTC)**.

## 4. Phase Gate & Verification Discipline
- **Phase 1 Kill/Go Gate Is Binding:** Do NOT write Phase 2 backend proxy code or Phase 3 UI code until Phase 1 (`scripts/discover.ts`) validates live Solana responses and locks 3 Golden Specimens in `data/specimens.json` (or triggers a documented Orchestrator pivot/kill decision).
- **Verify Live Schemas First:** Never assume an endpoint supports Solana or returns a field without checking live API responses and CoinGecko docs.
- **Quality Gate Before Bundling Code:** Before exporting any `deepsight` code bundle, run the full local check suite (`build`, `typecheck`, `test`) and log exact results in the commit body and `MEMORY.md`.

## 5. Mandatory Memory & Friction Logging
- **Update `MEMORY.md` on every milestone:** Log every phase transition, shipped bundle, architectural update, bug fix, and key build decision.
- **Update `FRICTION_LOG.md` on every surprise:** Whenever an API constraint, rate limit, schema mismatch, bug, or wrong assumption occurs, record the root cause and verified fix immediately so it is never repeated.
- **Update `ORCHESTRATOR.md` on every ADR:** Any change in scope, stack, lens design, or kill/pivot decision must be recorded as a numbered ADR.
