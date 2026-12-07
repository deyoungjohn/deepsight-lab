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
  - In-App: `/app/overview`, `/app/explorer`, `/app/wash-xray`, `/app/lp-monitor`, `/app/specimens`
