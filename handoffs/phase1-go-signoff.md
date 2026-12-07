# Phase 1 Go/No-Go Handoff Report

- **Date:** 2026-12-07
- **Verdict:** **GO** (ADR-005)
- **Code Commit:** `deyoungjohn/deepsight@c69d96e`
- **Attribution:** Data by CoinGecko API

## Locked Golden Specimens

| Slot | Token | DEX | Mint | Pool | Snapshot File |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Specimen A (Ghost Cabal) | **PUMP** | `pumpswap` | `pumpCmXqMfrsAkQ5r49WcJnRayYRqmXz6ae8H7H9Dfn` | `2uF4Xh61rDwxnG9woyxsVQP7zuA6kLFpb3NvnRQeoiSd` | `data/snapshots/specimen-a-ghost-cabal.json` |
| Specimen B (Wash Ring) | **ՍЅᎠТ** | `meteora-damm-v2` | `8dusxw3ypZFFQ8Cv5eSY7QqrcyN3JtyEeeQKS5y3DzFv` | `EDJdCNijPJwEL28mHWQteNDoRC1RfZG1iqB5XezW9bp7` | `data/snapshots/specimen-b-wash-ring.json` |
| Specimen C (LP Choreography) | **1WIN** | `meteora-damm-v2` | `FjPKUGnF5zBpdEv18gT8FJCtxh3MKrFkoeYekgYr1win` | `3Uq381E8SfUit1AG5zXMQC9VmjJJJDMzenPm26DkvLeK` | `data/snapshots/specimen-c-lp-choreography.json` |

## Ready for Phase 2
All 3 real frozen snapshots are committed in `deepsight/data/snapshots/`, enabling deterministic CI tests for `graphBuilder.ts` and instant zero-key demo replay in the UI.
