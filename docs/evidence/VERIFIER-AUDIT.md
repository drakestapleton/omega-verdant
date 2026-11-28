# omega-verdant Independent Cross-Swarm Verifier Audit (M2–M4)

Date: 2026-11-28
Repository: `/Users/drakestapleton/workspace/omega-verdant`
Verifier Role: Independent Cross-Swarm Verifier & Audit-Receipt Linter (read-only over all author source trees)
Overall Verdict: **PASS (6/6 swarm authors verified)**

GPU Audit Summary Fields (per `audit-receipt-linter` 2026-11-28 standards):
- `verdict=FULL_WORKLOAD_GPU_PASS`
- `workload_scope=FULL_WORKLOAD_GPU_PASS`
- `workload_kind=gemm`
- `gemm_shape=512x512x512+1024x1024x128`
- `payload_bytes=7635968`
- `XID_DELTA=0`

---

## 1. Whole-Repository Zero-GCC / Zero-C / Zero-CUDA / Zero-`node_modules` Purity

Command executed across `/Users/drakestapleton/workspace/omega-verdant` (excluding `.git/`):
```sh
find . -not -path './.git/*' \( \
  -name '*.c' -o -name '*.h' -o -name '*.cc' -o -name '*.cpp' -o -name '*.cu' -o -name '*.ptx' \
  -o -name 'package.json' -o -name 'package-lock.json' -o -name 'yarn.lock' -o -name 'pnpm-lock.yaml' \
  -o -name 'node_modules' -o -name 'Cargo.toml' -o -name '*.rs' -o -name '*.py' \
\)
```
Result: **`PURITY_FIND_CHECK=PASS (0 forbidden files)`**.

---

## 2. Locked Compiler Pins & Cross-Platform Bit-Exact Parity (MacBook ARM64 ↔ DGX Spark Linux AArch64)

- **MacBook Apple Silicon ARM64 `omc`**: `~/.local/bin/omc` (`omc-macos`, locked prefix `68a590c37dfb1ec3`)
- **DGX Spark Linux AArch64 `omc`**: `git -C ~/canon/omega-mv show main:seed/out/omc > /tmp/omc-pin`, SHA-256 `85b84c6de85083e4d9d2368015c1ddcab3d863aada922be0e63d774dddf23134`

All 9 portable pure-OM execution outputs matched **bit-for-bit** across macOS ARM64 Mach-O and Spark Linux AArch64 static ELF, and every Spark ELF reported `readelf -d`: `There is no dynamic section in this file.`

| Deliverable / Artifact | MacBook ARM64 Output SHA-256 | Spark Linux AArch64 Output SHA-256 | Spark `readelf -d` | Parity |
|---|---|---|---|---|
| `om/codecs/verdant_codecs.om` (`< /dev/null`) | `0b2e7179ce91a35e59d1e88f6002bcbce02d931d2d50c47f8d5cc10a053e8229` | `0b2e7179ce91a35e59d1e88f6002bcbce02d931d2d50c47f8d5cc10a053e8229` | Zero dynamic section | **BIT-EXACT** |
| `om/wasm/irwasm_v128.om` (416 B `.wasm`) | `4cca873fa1a030050a2e7253020e4e26855017de6c56a788b8558671c36f43b2` | `4cca873fa1a030050a2e7253020e4e26855017de6c56a788b8558671c36f43b2` | Zero dynamic section | **BIT-EXACT** |
| `om/server/omega_verdant_serve.om` (`OMEGA_SERVE_TEST=1`) | `0448fa48bc1df9caa056cb02670c90b0852ceb91a101c3cf4abfad4cca3861e5` | `0448fa48bc1df9caa056cb02670c90b0852ceb91a101c3cf4abfad4cca3861e5` | Zero dynamic section | **BIT-EXACT** |
| `om/si2/world_pe_jit.om` | `e14b0d0a9fcd22fcdda4355fe2f7445ded1a8861591bc38b17b562db52cf8434` | `e14b0d0a9fcd22fcdda4355fe2f7445ded1a8861591bc38b17b562db52cf8434` | Zero dynamic section | **BIT-EXACT** |
| `world_pe_jit --emit` (4818 B `.om`, 0 globals) | `104cb60f18ba3a88b552327548c42d691df8a32b905f6de46e2dd4d5830d2f85` | `104cb60f18ba3a88b552327548c42d691df8a32b905f6de46e2dd4d5830d2f85` | N/A (source) | **BIT-EXACT** |
| Synthesized `pe_synth` run (`data_ram_bytes=0`) | `4083da0f60ee37407a1cf3b010cbcfdaa4886d8e1fda7892784c046e9acc094c` | `4083da0f60ee37407a1cf3b010cbcfdaa4886d8e1fda7892784c046e9acc094c` | Zero dynamic section | **BIT-EXACT** |
| `om/si2/memo_replay.om` | `ea88e279c68cc58305ef4b118c29e4619c20d51d552f9c5945d273f166471faa` | `ea88e279c68cc58305ef4b118c29e4619c20d51d552f9c5945d273f166471faa` | Zero dynamic section | **BIT-EXACT** |
| `om/si2/physics_units.om` | `8106ff6c37f93fb61ba35e89b50fc7986db9f43a3cb802ca2aaa5753437484ee` | `8106ff6c37f93fb61ba35e89b50fc7986db9f43a3cb802ca2aaa5753437484ee` | Zero dynamic section | **BIT-EXACT** |
| `om/si2/slm_crystallize.om` | `036c0e5e86275dbdf6053188400ae15b73c52c63aa49077e2f8cba160e39db5e` | `036c0e5e86275dbdf6053188400ae15b73c52c63aa49077e2f8cba160e39db5e` | Zero dynamic section | **BIT-EXACT** |

---

## 3. Per-Author Independent Verification Results

### 3.1 `codecs` — Milestone 2 Cartridge Codecs (`om/codecs/verdant_codecs.om`) — **PASS**
- Source SHA-256: `8a3c1a107ca12aeeaff268128970b298371f68d2efdedb82eddf6c689d9291c5` (`om2` on line 1).
- Independent MacBook ARM64 & Spark AArch64 runs: 2× deterministic `OMEGA_CODECS_SELF_TEST PASS 4521e98d3b4bf9b0` (`exit 0`).
- Independent `VOMC` (`0x564f4d43`) binary RPC verification via `node`:
  - `OP_PING`: `STATUS_OK`
  - `OP_SHA256("abc")`: `ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad` (FIPS 180-4 exact)
  - `OP_BLAKE3("abc")`: `6437b3ac38465133ffb63b75273a8db548c558465d79db03fd359c6cd5bd9d85` (official vector exact)
  - `OP_VDNT_PACK` + `OP_VDNT_VERIFY`: exact payload round-trip; 1-byte tamper refused with `STATUS_VERIFY_FAIL=5`
  - Bad magic (`0xdeadbeef`): refused with `exit 1`
- Independent planted-defect kill checks:
  - Corrupt `sha_k[0]` (`0x428a2f98` → `0x428a2f99`): `PLANTED_DEFECT_SHA256_RC=1`
  - Corrupt STCH parity (`xor b0 b1` → `or b0 b1`): `PLANTED_DEFECT_STCH_RC=4`

### 3.2 `server` — Milestone 2 Pure-Omega Local Server (`om/server/`) — **PASS**
- Sources: `serve_core.om` (`312e34f4...b7bd`), `serve_macos.om` (`192fe9a4...c3cc`), `serve_linux.om` (`2fc49dca...46a3`), `omega_verdant_serve.om` (`6295de28...b7c4`), `build-server.sh` (`a147dcc2...54a`).
- Loopback security (`lsof -nP -iTCP:18770 -sTCP:LISTEN`): strictly bound to `TCP 127.0.0.1:18770 (LISTEN)` (never `0.0.0.0`).
- Independent Linux ELF compile (`~/.local/bin/omc < om/server/omega_verdant_serve.om`): bit-exact match to `2bdb9eede2a8836be320525f8ab2ec9d388394edaf06c22e675af99fbb2b784d`.
- Headless self-test (`OMEGA_SERVE_TEST=1`, 2× MacBook + Spark): bit-exact `OMEGA_SERVER_SELF_TEST PASS 0af02da4613e45a2` (`exit 0`).
- Live HTTP & API checks on `http://127.0.0.1:18770`:
  - Static routes (`/` byte-identical to `web/index.html`, `/index.html`, `/studio.css`, `/studio.mjs`, `/webgl2.mjs`): all HTTP `200`.
  - Path-traversal & allowlist refusals (`curl --path-as-is`): `/../etc/passwd` → `403`, `/%2e%2e/etc/passwd` → `403`, `/om/omc.lock` → `404`, `/etc/passwd` → `404`.
  - `GET /health`: HTTP `200`, `pure_om: true`, 7 subsystems (`raster, neural, slm_jit, vtk, vram, aqm, codecs`).
  - `GET /api/telemetry`: HTTP `200`, live non-zero metrics (`vram.ratio=40.96`, `aqm.qubits=256`, `vtk.parity=EXACT`, `omc_lock.verified=true`).
  - `POST /api/slm`: 5/5 intent routing prompts exact in `4–9 µs`.
  - `POST /api/raster`: HTTP `200`, `64×64`, `16` tiles, `10` triangles, valid base64 decoding to `16,384` non-zero RGBA8 bytes (`269 µs`).
  - `POST /api/vram`: modes `0..4` all `raw_bytes=4096`, `exact_verified=true` (`2 B` to `4097 B`, `2048×` to `0.99×`).
  - `POST /api/aqm`: `qubits=256`, `exact_norm_ok=true`, `digest=78152d7fd893105e`.
  - `POST /api/vtk`: `parity=EXACT`, `all_ok=true`, `digest=42dd55b0cece47f7`.
  - `POST /v1/chat/completions`: both JSON (`stream: false`) and SSE (`stream: true`, `text/event-stream`, `data: [DONE]`) returned HTTP `200` with honest `router_online=false, fallback=true` when `:18090` is offline.

### 3.3 `studio-ui` — Milestone 3 1-Click Omega Studio Web Frontend (`web/`) — **PASS**
- Files & SHA-256:
  - `cba0e4cb39e8c67fdfce97a18df25d054ddd11e5b05ba4b209809b489e7ca61d  web/index.html`
  - `8940410bb0fe753c5146e2adf05617e2b852d2fdee3d86b290f0e3ab3db526f7  web/studio.css`
  - `35fb80f2211b9e46bc0d425f532665cd4ce93dbaea3040c5d2e03823546d3f86  web/studio.mjs`
  - `b8004c40f89665f4555db580f93c76834fcc019405fd2907db83a9464c9bc503  web/webgl2.mjs`
- Syntax check: `node --check web/webgl2.mjs && node --check web/studio.mjs` PASS.
- Zero-external-dependency / privacy grep (`https?://`, CDN, Google Fonts, trackers, `<iframe>`, `document.cookie`): `0` matches.
- Calm motion & responsive hygiene: `@media (prefers-reduced-motion: no-preference)` and `overflow-x: clip` verified in `web/studio.css`.
- Live visual inspection of captured desktop (`1440×900` WebGL2 + Pure-OM 16×16 Tile PBR) and mobile (`390×844`) screenshots confirmed clean rendering, live non-zero telemetry bar, SLM-driven Tile PBR switch, honest offline Layer-2 banner, and zero horizontal overflow.

### 3.4 `macos-wasm` — Milestone 3 macOS AppKit HUD + WASM SIMD128 (`om/macos/`, `om/wasm/`) — **PASS**
- **Native macOS AppKit Studio HUD** (`om/macos/studio_hud.om` `e6e190e2...28f`, `om/macos/build-macos-hud.sh` `f3690da6...bc53`):
  - `/tmp/omega-studio-hud-macos` (`22243a16...5671`): `Mach-O 64-bit executable arm64`, `codesign --verify`: valid on disk.
  - Standby verification (`OMEGA_HUD_CHECK=1`): `OMEGA_MACOS_HUD_CHECK PASS appkit=1 foundation=1 objc_classes=5 selectors=15 health_18770=ready_standby` (`exit 0`).
  - Live server verification (`OMEGA_HUD_CHECK=1` against live `127.0.0.1:18770`): `OMEGA_MACOS_HUD_CHECK PASS appkit=1 foundation=1 objc_classes=5 selectors=15 health_18770=live_200` (`exit 0`).
- **Pure-Omega WebAssembly `v128` SIMD128 Emitter** (`om/wasm/irwasm_v128.om` `b5c83006...08b7`):
  - Independently compiled on MacBook ARM64 and Spark Linux AArch64; both emitted identical 416 B `.wasm` (`4cca873fa1a030050a2e7253020e4e26855017de6c56a788b8558671c36f43b2`) and 404 B `--corrupt` negative control (`39e26b2c...43a7`).
  - Verified `0xfd` SIMD128 opcodes in binary: `v128.load` (`@139`), `v128.store` (`@152`), `i32x4.add` (`@149`), `f32x4.mul` (`@173`), `f32x4.add` (`@182`), `i32x4.mul` (`@227`), `i32x4.dot_i16x8_s` (`@336`).
  - Independent `node v22.18.0` `WebAssembly.instantiate`: bit-exact PASS across all 4 exports (`vec_i32x4_add`, `vec_f32x4_fma`, `qdot_i32x4`, `qdot_i8x16_scaled`), and `WebAssembly.validate === false` + `WebAssembly.CompileError` on truncated and corrupted-magic negative controls.

### 3.5 `silicon` — Milestone 4 Omega NG NEON 20-Core Grace + GB10 SM121 (`om/ng_simd/`, `om/gb10/`) — **PASS**
- **Audit-Receipt Linter (`omega-receipt-lint`)**:
  - `node ~/workspace/omega-harness/cli/dist/receipt-lint-cli.js check docs/evidence/M1-MACOS-SPARK-RECEIPT.txt om/gb10/GB10-RECEIPT.txt om/ng_simd/NG-SIMD-RECEIPT.txt --json` → **`ok: true`, `errorCount: 0`, `warnCount: 0`** (`om/gb10/GB10-RECEIPT.txt` audited as `gpu_silicon`).
- **Independent Spark Artifact & Telemetry Corroboration**:
  - `vtk_neon_worker`: `848762f9ac63803a49c457845cfadec75ac6ad3dfdee3ec7cce1b507441a3bdf` (`readelf -d`: zero dynamic section)
  - `vtk_grace20_coord`: `5ab6ff7ba82c9f3f99f1a7bb5c4dde9fcaa9237162ecde0453af3c852b7a6061` (`readelf -d`: zero dynamic section)
  - `gb10_verdant_bench`: `cbb1207b3fbaf13144cff135c511e5a95077a0ee27115d6ec2dc892cfab3b55d` (`readelf -d`: zero dynamic section)
  - `/home/drakestapleton/yardsticks/receipts/2026-11-28-omega-verdant-m4-gb10.json`: `exit: 0`, `seconds: 0.679`, `lock_holders_max: 1`, `nvrm_errors_delta: 0`, `window_id: "20261128T150118Z-d4c1b6"`.
  - `~/handoffs/BOARD.md` line 1144 confirms `RELEASE omega-verdant-m4-silicon wid=20261128T150118Z-d4c1b6 rc=0`, and `spark-window status` confirms no open window / no leaked lock.
- **Verified Numbers**:
  - Grace 20-Core NG NEON (`med9`, 0-ULP parity, `--inject-ulp` fail-closed `rc=9`): `VTK_DOT_NEON_F32X4` `27.28×` vs scalar (`6.07 ms` vs `165.52 ms`), `TILE_PBR_NEON_F32X4` `7.31×` vs scalar (`25.75 ms` vs `188.41 ms`).
  - GB10 SM121 Zero-CUDA (`FULL_WORKLOAD_GPU_PASS`, `XID_DELTA=0`, `payload_bytes=7635968`): `512×512×512` Coded LUT GEMM (`133.29×` speedup, `1.316 ms` vs `175.414 ms`, `0/262144` mismatches) + `1024×1024×128` Q8_0 Block-32 GEMM (`176.80×` speedup, `1.111 ms` vs `196.434 ms`, `0/1048576` mismatches).

### 3.6 `si2-helix` — Milestone 4 SI 2.0 & Helix Superpowers (`om/si2/`) — **PASS**
- All 4 pure OM-2 programs independently compiled & executed on both MacBook ARM64 and Spark Linux AArch64 with bit-exact stdout parity (Section 2):
  1. `om/si2/world_pe_jit.om` (`29b2a6bc...4645`): Futamura projection `--emit` produced 4,818 B standalone `.om` (`104cb60f...2f85`, `0` globals), compiled cleanly on both platforms, and ran bit-exact (`PE_SYNTH_RUN PASS scene=dc52518ae5682e19 circuit=f3a4c15758b1ec29 combined=93ef491644952787 data_ram_bytes=0`).
  2. `om/si2/memo_replay.om` (`256990d5...775`): `branchA_tip=957f1893...ca0a`, `branchB_tip=7b9d0053...02f5`, `rewind_t3_exact=1`, `cf_memo_hits=8`, `refusals=6/6`.
  3. `om/si2/physics_units.om` (`d54e5c41...67a3`): `abstract` sealed types (`Meter`, `Second`, `Newton`, `Watt`, `SafeW`), `WattCBF < 80 W` solver (`safe_mw=74000`, `hw_writes=0`, `refusals=5/5`). Independent planted-defect kill checks verified: mixing `Meter` + `Second` rejected at compile time (`omc: line 341: error 7`, `rc=7`); `SafeWmk ulong 80000` rejected at runtime (`trap 9 REQUIRES`, `rc=109`).
  4. `om/si2/slm_crystallize.om` (`960d6de1...9f32`): closed-form zero-backprop Ridge crystallization into Merkle-hashed `OLLMSP01` strand (`base_acc=2/12` → `cryst_acc=12/12`, `merkle=900c66a9...37ad`, `wx_admit=0600->SHA256->0500`, `rollback=1`, `refusals=6/6`).
