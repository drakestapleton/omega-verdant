# Omega Water Flow — Zero-WASM Pure Seeded OM-2 `OM3D` + WebGPU Compute & Zero-Upload WebGL2 `512×512` Hydraulics Showcase

**Real-time `512×512` (`262,144`-cell) GPU-resident shallow-water hydraulics and Snell refractive optics paired with cryptographically SHA-256-sealed Pure Seeded `OM-2` `OM3D` v2 architectural geometry (`water-basins.om3d`, `86,168` bytes, `3,349` vertices, `5,420` triangles) — zero WASM, zero C/GCC, zero Rust runtime dependencies, zero `node_modules`, zero per-frame CPU-to-GPU uploads, and strict `script-src 'self'` CSP.**

Nothing for sale. No login, no email wall, no waitlist, no telemetry, no cookies.

---

## Six Interactive Hydraulic Regimes

| # | Regime | Hydraulic & Optical Phenomena Demonstrated |
|---|---|---|
| `00` | **Canyon Cascade & Plunge Pool** | Stepped travertine waterfall ledge, Pure-OM aqueduct arch, aerated plunge foam, focused Snell caustics, and Wolfram-verified Beer-Lambert `(0.42, 0.065, 0.018)` turquoise depth absorption. |
| `01` | **Boulder Vortex Street** | Fast `512×512` flume splitting past four Pure-OM hydrodynamic basalt pillars with GPU vorticity confinement shedding Karman vortices revealed by cyan and gold streamline dye. |
| `02` | **Ogee Spillway & Hydraulic Jump** | Subcritical reservoir accelerating over an ogee weir crest into a thin supercritical chute (`Fr > 1`) slamming into a turbulent standing hydraulic-jump roller past Pure-OM training arches and baffle piers. |
| `03` | **Braided Golden Sandbars** | Shallow meandering channels weaving across sculpted sandbars and Pure-OM island cairns under Lean-4-proved wet-bed positivity (`h >= h_min`). |
| `04` | **Sluice Gate Surge** | Canal lock-gate bore release surging beneath a Pure-OM arched stone portal past twin bridge piers with live `Surge Wave` re-triggering. |
| `05` | **Zen Courtyard Rill** | Tranquil dark-slate basin fed by a Pure-OM bronze spout and steady raindrop cadence over polished river stones. |

---

## Verify It Yourself Today

```sh
# 1. Run the full Pure-Omega Water Flow Zero-WASM OM3D + strict inspector + tamper gate
sh scripts/gate-water.sh

# 2. Launch the 100% Pure Seeded OM-2 local loopback server (127.0.0.1:18786)
./om/bin/omega-water-serve
# Open http://127.0.0.1:18786/ in your browser

# 3. Verify all immutable SHA-256 checksums from the repo root
shasum -a 256 -c docs/evidence/water/SHA256SUMS.txt
```

---

## Formal & Cross-Platform Evidence Ledger

| Verification Layer | Scope & Status | Artifact |
|---|---|---|
| **Wolfram Symbolic & Optical Checks (`math-check`)** | `PASS` (gravity celerities, Bélanger jump ratio `3.070714214`, Snell window `48.625676 deg`, Beer-Lambert `(0.42, 0.065, 0.018)` transmittances, `Q32.32` vs `float32` `62.5 mm` collapse at `1,000 km`) | [`WOLFRAM-WATER-RECEIPT.md`](../evidence/water/WOLFRAM-WATER-RECEIPT.md) |
| **Lean 4.35.0 Kernel Proof** | `PASS` (`7` positive theorems, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Quot.sound]`, `5/5` broken-model negative controls refuted) | [`WaterFlowSafety.lean`](../proofs/WaterFlowSafety.lean), [`LEAN4-WATER-RECEIPT.json`](../evidence/water/LEAN4-WATER-RECEIPT.json) |
| **Cross-Platform Parity (MacBook ARM64 ↔ Linux AArch64 Host)** | `HOST-VERIFIED` bit-exact `water-basins.om3d` SHA-256 (`da83365a…bc7160d`) & FIPS 180-4 payload SHA-256 (`549dd437…04737c`), `readelf -d` zero dynamic section, `omega-inspector --strict` `CLEAN` | [`WATER-PARITY-RECEIPT.txt`](../evidence/water/WATER-PARITY-RECEIPT.txt) |
| **Dual-GPU Chrome CDP Visual Audit (WebGPU Compute + Zero-Upload WebGL2)** | `HOST-VERIFIED` (`WebGPU Compute 512x512` `60 fps` `p95=16.8 ms` & `WebGL2 Zero-Upload FBO 512x512 RGBA16F`, `0 B/frame` CPU bus upload, `om3dVerified=true`, 1-byte tamper `OM3D_SHA256_MISMATCH_REFUSED`, strict `script-src 'self'`, `0` console/page/external errors, `0px` overflow at `1440px` & `390px`) | `showcase-water/index.html`, `showcase-water/omega-water-flow.holo` |
| **Dedicated Hardware Ray-Tracing Silicon** | `NOT_RUN` (browser WebGPU Compute / WebGL2 FBO + host Apple Silicon & Linux AArch64 CPU verified; dedicated hardware ray-tracing silicon is outside this standalone browser showcase scope) | Honest boundary |

---

## Canonical Mirrors

- **Interplane Forge:** https://interplane.io/ (`spark:git/omega-verdant.git` canonical store)
- **GitHub Mirror:** https://github.com/drakestapleton/omega-verdant
