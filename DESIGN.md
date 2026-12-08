---
name: Deepsight Design System
dark_bg: "#0e0f12"
dark_surface: "#141518"
dark_surface_2: "#1b1d21"
dark_border: "#25282e"
light_bg: "#e6e8ec"
light_surface: "#f4f5f7"
light_surface_2: "#eaedf1"
light_border: "#d7dbe2"
accent: "#f59233"
positive: "#22c58b"
danger: "#f0565c"
shadow_accent: "#a78bfa"
---

# Deepsight Design System

- **Theme Source:** Extracted directly from `UI/app-dark.webp` and `UI/app-light.webp` (warm amber-tangerine `#f59233` accent over obsidian charcoal `#0e0f12`/`#141518` in dark mode and architectural stone `#e6e8ec`/`#f4f5f7` in light mode).
- **AppShell Pattern:** Adapted from Solverr's floating-card shell (`22px` card radius, sticky collapsible `244px`/`74px` sidebar with cookie persistence, mobile slide-in drawer, live command/SPL-mint search, `animate-page-in` backwards route transition, `PageHeader` + `KpiCard` + `SectionCard` anatomy).
- **Theme Transition:** Wired `beui.dev/components/motion/theme-toggle` rectangle variant (`clip-path: inset(100% 0 0 0)` -> `inset(0 0 0 0)` at `400ms ease-out`).
- **Route Architecture:**
  - Public: `/`, `/how-it-works`, `/docs`
  - In-App (DeepSight Equities): `/app/stocks` (Basis Heatmap), `/app/stocks/:ticker` (Consolidated Tape & Smart-Money Graph), `/app/session-xray` (24/7 Session X-Ray), `/app/parity-radar` (Parity & Stock-Quoted DeFi Radar), `/app/wallet-audit` (Wallet Equity Audit), `/embed/stock/:ticker` (Embed Card)
- **Brand Icon & Favicon:** `public/deepsight.svg` wrapped in the `#f59233` orange rounded-corner gradient box (`public/favicon.svg` `12 KB` for browser tab favicon; `.brand-mark` in UI).
- **Interactive Component Standards:**
  - **Theme Toggle:** Exact `beui.dev/components/motion/theme-toggle` circular `ActionSwapIcon` (`animation="blur"`) button everywhere (Sidebar footer, Public Navbar, Mobile Navbar), wired to the `rectangle` View Transition.
  - **Tabs, Select & Search:** Ported from `liquidglass.onemorethink.dev` (`public/liquid-glass.js`) — sliding frosted-glass lens tabs, frosted spring popover selects (zero native `<select>`), and frosted capsule search bars with clear controls site-wide.
  - **Pagination & FAQ:** Ported from `beui.dev` (`public/beui-pagination.js` enforcing `<= 10` rows per table everywhere; `BouncyAccordion` on `/` FAQ).
- **Copy Hygiene:** Zero raw API parameter booleans or internal cache/call-budget/latency strings in user-facing copy.
