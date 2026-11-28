# omega-verdant

**A standalone, 100% pure seeded-Omega (`OM-2`) engine that unifies 3D tile PBR rendering, quantized LLM/vTensor math, lossless 4 KiB tensor-page memory compression (`vRAM`), and exact algebraic quantum simulation (`AQM`) — with zero C, zero GCC, zero Rust runtime dependencies, zero CUDA, and zero `node_modules`.**

Nothing for sale. No login, no email wall, no waitlist, no telemetry, no cookies.

---

## Plain-English Summary

Think of open ecosystems like Verdant (`verdant-engine`, `vTensor`, `vRAM`, `verdant-aqm`) as defining clean **cartridge formats and exact math contracts** (`.glb`, `.uorc`, `STCH` shards, GGML quantized blocks, 4 KiB lossless pages, and exact stabilizer/cyclotomic quantum rings). Instead of running those workloads through heavy multi-language toolchains, `omega-verdant` compiles every core engine subsystem straight from plain-text `.om` files into tiny static native binaries on Apple Silicon macOS (`a64macos` Mach-O) and DGX Spark Linux (`aarch64` ELF + Blackwell SM121 SASS), verified bit-for-bit against exact oracles.

See [ARCHITECTURE.md](ARCHITECTURE.md) for the complete 4-milestone blueprint.

---

## Verify It Yourself Today (Milestone 1)

Requires a locked seeded `omc` compiler matching [`om/omc.lock`](om/omc.lock):

```sh
sh scripts/gate-m1.sh
```

What `scripts/gate-m1.sh` verifies:

| Check | What It Proves |
| --- | --- |
| **`omc.lock` refusal control** | Spoofed/unpinned compiler binary fails closed (`exit 3`). |
| **2× deterministic rebuild** | All 6 pure-`.om` binaries (`verdant-neural`, `verdant-slm-jit`, `verdant-raster`, `omega-vram`, `omega-aqm`, `omega-vtk`) compile bit-identically across consecutive builds. |
| **`omega-vram` (`om/vram/vram_codec.om`)** | Exact 4 KiB lossless round-trip across all 5 page modes (Uniform `2 B`, 64 B Repeat `66 B`, Sparse `40 B`, Tiled Affine `513 B`, Literal `4097 B`) + tamper refusal (`ded2a30eebfcff94`). |
| **`omega-aqm` (`om/aqm/aqm_engine.om`)** | 256-qubit $\mathbb{F}_2$ bit-plane GHZ state + symplectic commutation + $Z_0$ phase flip + out-of-range/self-CNOT refusal + exact $\mathbb{Z}[\zeta_8]/(\sqrt{2})^k$ Clifford+T circuit with integer $\ell_2$ norm $= 2^k$ and $T^8 = I$ (`e949546c0d887651`). |
| **`omega-vtk` (`om/vtk/vtk_quant.om`)** | Exact IEEE-754 `f16 -> f32` (including subnormals), `Q8_0 × Q8_0`, `Q4_0 × Q8_0`, `Q4_K × Q8_K` (6-bit packed scales/mins), `Q6_K × Q8_K` (`ql`+`qh`), and `f64` `RMSNorm` (`VT-46`) + `n=0` refusal (`f04f12852c0f2fb7`). |
| **Planted-defect kill test** | Injecting a `+1.0` perturbation into `dot_q4_k_q8_k` causes the gate to fail non-zero (`rc != 0`). |

Hardware verification receipts and checksums live in [`docs/evidence/`](docs/evidence/).

---

## What Is Built vs. What Is NOT Built Yet

| Milestone | Component | Status |
| --- | --- | --- |
| **M1** | Locked `omc.lock` + unified PR #71 core (`verdant_neural`, `verdant_raster`, `verdant_slm_jit`, `verdant_gb10_coded`) | **VERIFIED** (macOS ARM64 + Spark Linux AArch64) |
| **M1** | Pure-`.om` `vRAM` 4 KiB lossless page codec (`om/vram/vram_codec.om`) | **VERIFIED** (macOS ARM64 + Spark Linux AArch64) |
| **M1** | Pure-`.om` `AQM` $\mathbb{F}_2$ 256-qubit stabilizer + $\mathbb{Z}[\zeta_8]$ cyclotomic engine (`om/aqm/aqm_engine.om`) | **VERIFIED** (macOS ARM64 + Spark Linux AArch64) |
| **M1** | Pure-`.om` `VTK` quantized engine (`f16`, `Q8_0`, `Q4_0`, `Q4_K`, `Q6_K`, `RMSNorm`) (`om/vtk/vtk_quant.om`) | **VERIFIED** (macOS ARM64 + Spark Linux AArch64) |
| **M2** | Pure-`.om` `.glb`, `.uorc`, `STCH`, `VDNT`, `.holo` v6 codecs + zero-copy shm / `omega-link` / `omega-router` server | **NOT BUILT YET** |
| **M3** | 1-click Omega Studio Web UI (zero `node_modules`) + native macOS `@ng a64 macho` AppKit HUD + `irwasm.om` `v128` SIMD | **NOT BUILT YET** |
| **M4** | Omega NG 128-bit NEON SIMD + 48-SM GB10 SM121 tile rasterizer & full `vTensor` GEMM + SI 2.0 `OMEGA-MEMO` replay + `spforge` live crystallization | **NOT BUILT YET** |

Licensed under [Apache-2.0 OR MIT](LICENSE).
