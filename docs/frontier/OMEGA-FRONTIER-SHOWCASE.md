# Omega Frontier — The Five Hardest Computer Graphics Problems in One Pure-Omega Webpage

**One single, zero-dependency webpage (`showcase/index.html`) powered by a 953-byte WebAssembly `v128` SIMD128 + `i64` binary compiled directly from Pure Seeded Omega (`OM-2`)—with zero C, zero GCC, zero LLVM, zero Rust runtime dependencies, zero `node_modules`, zero cookies, and zero external network requests.**

Nothing for sale. No login, no email wall, no waitlist, no telemetry, no cookies.

---

## Plain-English Summary: What This Unlocks

Most graphics demos fake hard physics with pre-baked textures or hide behind multi-gigabyte C++ engines. **Omega Frontier** tackles all **five** of the hardest frontier problems in computer graphics live in one interactive browser stage, backed by Wolfram-checked optics, Lean 4 kernel-proved safety invariants (`0 sorry`, `0 native_decide`, 5 broken-model negative controls refuted), and a 953-byte Pure Seeded `OM-2` WebAssembly `v128` + `i64` simulation engine running bit-identically across Apple Silicon macOS and DGX Spark Linux AArch64:

| Exhibit | Frontier Problem | What Conventional Engines Break On | How Pure-Omega Solves It Live |
| --- | --- | --- | --- |
| **00 · Grand Synthesis** | All 5 Frontiers Together | Siloed hacks that break when combined | Unified golden-hour Aegean marble sanctuary running all 5 kernels at 50–60 fps |
| **01 · Caustics & Volumetrics** | Global Light Transport | Noisy Monte Carlo grain or Vaseline TAA smear | Pure-OM Wasm `v128` Jacobian caustic solver (`eval_caustic_v128`), Cauchy RGB flint-glass lens ($n_R=1.514, n_G=1.520, n_B=1.528$), Henyey-Greenstein shafts ($g=0.76$) |
| **02 · Living Digital Human** | The Uncanny Valley | Wax-mannequin skin, dead painted eyes, isotropic hair | Corneal refraction ($n=1.376, R_0=0.02504$), involuntary micro-saccades, RGB dipole hemoglobin subsurface scattering, Marschner dual-lobe hair ($\alpha_R=-6^\circ, \alpha_{TRT}=+9^\circ$) |
| **03 · 1 µm → 10 km Zoom** | $10^{10}\times$ Multi-Scale Detail | Crawling Nyquist moiré & LOD popping | Screen-space derivative footprint integration + Pure-OM Wasm `v128` LEAN roughness variance filter (`filter_multiscale_v128`) |
| **04 · Fluid, Buoyancy & Cloth** | Coupled Multi-Physics | Static non-interacting floats & unstable cloth | Two-way `64×64` shallow-water PDE (`step_wave_v128`) coupled with 3 Archimedes hulls + `SolidBoundary` floor CCD + `16×12` Verlet silk sail (`step_cloth_verlet_v128`) |
| **05 · Q32.32 Orbital Precision** | Millimeters at Planetary Scale | IEEE-754 `binary32` snaps to `500 mm` bricks at `6,371 km` Earth radius | Live Split-Compare: Wasm `f32_world_collapse_m` shreds the `12 mm` Swiss escapement while signed `i64` `q32_rel_offset_m` holds **`0.2328 nm`** precision past Lunar orbit (`384,400 km`) + live `FNV-64` hash |

---

## Verify It Yourself Today

```sh
# 1. Run the full Pure-Omega Frontier build, Wasm v128, strict omega-inspector, and server gate
sh scripts/gate-frontier.sh

# 2. Launch the 100% Pure Seeded OM-2 local loopback server (127.0.0.1:18785)
./om/bin/omega-frontier-serve
# Open http://127.0.0.1:18785/ (or open showcase/index.html directly standalone)

# 3. Verify all immutable SHA-256 checksums from the repo root
shasum -a 256 -c docs/evidence/frontier/SHA256SUMS.txt
```

---

## Formal & Cross-Platform Evidence Ledger

| Verification Layer | Scope & Status | Artifact |
| --- | --- | --- |
| **Wolfram Symbolic & Optical Checks (`math-check`)** | `PASS` (Snell, Schlick Fresnel $R_0$, Henyey-Greenstein $= 1$, Marschner shifts, `binary32` `500 mm` ULP at `6,371 km`, `Q32.32` `0.2328306437 nm` LSB) | [`WOLFRAM-MATH-RECEIPT.md`](../evidence/frontier/WOLFRAM-MATH-RECEIPT.md) |
| **Lean 4.35.0 Kernel Proof** | `PASS` (`6` positive theorems, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `5/5` broken-model negative controls `REFUTED_AS_EXPECTED`) | [`FrontierGraphicsSafety.lean`](../proofs/FrontierGraphicsSafety.lean), [`LEAN4-FRONTIER-RECEIPT.json`](../evidence/frontier/LEAN4-FRONTIER-RECEIPT.json) |
| **Cross-Platform Parity (MacBook ARM64 ↔ Spark Grace Linux AArch64)** | `HOST-VERIFIED` bit-exact stdout (`fnv64=fd245ac44dee6148`) & 953-byte Wasm `v128` SHA-256 (`203be58f…6e04d1`), `readelf -d` zero dynamic section, `omega-inspector --strict` `4/4 CLEAN` | [`FRONTIER-PARITY-RECEIPT.txt`](../evidence/frontier/FRONTIER-PARITY-RECEIPT.txt) |
| **Interactive Chrome CDP + Visual Audit** | `HOST-VERIFIED` (`0` console errors, `0` page errors, `0` external network requests, `glError=0`, `0` horizontal overflow at `1440×900`, `1106×800`, `390×844`, standalone `file://` PASS) | `showcase/index.html` |
| **Dedicated Hardware Ray-Tracing Silicon** | `NOT_RUN` (browser WebGL2 + host Apple Silicon / Grace AArch64 CPU verified; dedicated hardware ray-tracing silicon is outside this standalone browser webpage scope) | Honest boundary |

---

## Canonical Mirrors

- **Interplane Forge:** https://interplane.io/ (`spark:git/omega-verdant.git` canonical store)
- **GitHub Mirror:** https://github.com/drakestapleton/omega-verdant
