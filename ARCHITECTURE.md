# `omega-verdant` Architecture (No-Compromise Sovereign Spec)

`omega-verdant` is a standalone, 100% pure seeded-Omega (`OM-2`) engine and Studio designed to
interoperate with the open formats and exact mathematical contracts of the Verdant ecosystem
(`verdant-engine`, `vTensor`, `vRAM`, `verdant-aqm`, `VerdantUI`, `stitch`) while running natively
on pure-Omega silicon paths — zero C, zero GCC, zero Rust runtime dependencies, zero CUDA, zero
`node_modules`.

## Five Unified Subsystems

| Subsystem | Role | Pure-Omega Path |
| --- | --- | --- |
| **1. 3D + Tensor + Raster Core** | `16x16` tile PBR rasterizer, LIF-SSM observer, `coded_gemm`, tropical `(min, +)` closures, zero-weight-RAM SLM JIT | `om/core/` (`verdant_neural.om`, `verdant_raster.om`, `verdant_slm_jit.om`, `verdant_gb10_coded.om`) → Omega NG NEON SIMD + 48-SM GB10 SM121 SASS |
| **2. `vTensor` / `VTK` Quantized Inference Engine** | Full `llama.cpp` quantized matmul & activation primitives (`Q8_0`, `Q4_0`, `Q4_K`, `Q6_K`, `IQ*`, ternary, `RMSNorm`, `RoPE`, `SwiGLU`, `FlashAttention`) + dual-layer AI bridge to `omega-router` / `omega-engine` | `om/vtk/` → Omega NG 128-bit NEON SIMD + GB10 SM121 SASS + zero-copy coherent shm / `omega-link` |
| **3. `vRAM` Lossless Tensor-Page Codec** | Userspace `4 KiB` memory page compression (Uniform Fill, Repeated-Pattern, Sparse Exceptions, Tiled/Delta Predictor, Literal fallback) with mandatory byte-exact round-trip verification | `om/vram/` (`vram_codec.om`) |
| **4. `AQM` Exact Algebraic Quantum Engine** | Unbounded $\mathbb{F}_2$ bit-plane `StabilizerTableau` (Clifford + measurement) and exact $\mathbb{Z}[\zeta_8]/(\sqrt{2})^k$ `CyclotomicExact` (Clifford+T with exact integer $\ell_2$ norm preservation) | `om/aqm/` (`aqm_engine.om`) |
| **5. Sovereign Omega Studio Frontend** | Native macOS `@ng a64 macho` AppKit HUD + zero-`node_modules` vanilla TypeScript WebGL2 Studio served directly from pure `.om` HTTP/SSE/binary-RPC + `irwasm.om` `v128` SIMD Wasm | `om/server/`, `om/macos/`, `web/` (Milestones 2–3) |

## Six Omega-Only Capabilities

1. **Zero-Data-RAM Partial Evaluation** for SLM weights, static `.uorc`/`.glb` scenes, `vRAM` page codecs, and `AQM` quantum circuits — compiling invariant data directly into native instructions.
2. **Embedded Self-Compiling `omc` + SM121 Emitter** with Ed25519-verified zero-reboot live hot-swapping (`W^X`, single `PT_LOAD R E`).
3. **SI 2.0 `OMEGA-MEMO` Reversible Time-Travel & Counterfactual World Forking** via `@ng sem-id` + hash-chained `OTKJ` journals (`seed/ng/replay/`).
4. **Compile-Time Physics-Typed Computing** enforcing physical units (meters, seconds, newtons, watts) and `WattCBF < 80 W` thermal ceilings with zero runtime overhead.
5. **Single-Frame Full-APU Silicon Fusion** on DGX Spark GB10: 48 Blackwell SMs + 20 Grace ARMv9 cores executing simultaneously over coherent NVLink-C2C shared memory.
6. **Zero-Backprop Live SLM Crystallization** via `omega-helix` `spforge`/`spcryst` `OLLMSP01` Merkle strands recompiled live into zero-weight-RAM code.

## Milestones

- **M1 (Active):** Repo scaffold, `omc.lock`, unified PR #71 core (`verdant_neural`, `verdant_raster`, `verdant_slm_jit`, `verdant_gb10_coded`), plus brand-new pure-OM `vram_codec.om`, `aqm_engine.om`, and `vtk_quant.om` (`Q8_0`, `Q4_0`, `Q4_K`, `Q6_K`, `RMSNorm`, `SwiGLU`) verified on macOS ARM64 Mach-O + DGX Spark Linux AArch64 ELF.
- **M2:** Pure-OM cartridge codecs (`.glb`, `.uorc` SHA-256 chain, `STCH` 2-of-3/4-of-8 shards, `VDNT`, full `.holo` v6 BLAKE3 Merkle verification), zero-copy shm + `omega-link` binary RPC + HTTP/SSE bridge to `omega-router`, and full `vTensor` op coverage.
- **M3:** 1-click Launchpad Omega Studio (zero-`node_modules` Web Studio + native macOS `@ng a64 macho` AppKit HUD + `irwasm.om` `v128` SIMD).
- **M4:** Omega NG 128-bit NEON SIMD + 48-SM GB10 SM121 tile rasterizer & quantized GEMM volume push, SI 2.0 `OMEGA-MEMO` replay + `spforge` crystallization, full hardware receipts & `SHA256SUMS.txt`.
