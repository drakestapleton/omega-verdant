# Non-Commercial Open-Science Collaboration Brief: Pure-Omega Polar Edge Node

**Author:** M. Drake Stapleton (`drake@aienos.com` · `https://www.aienos.com`)  
**License:** `Apache-2.0 WITH LLVM-exception` (100% non-commercial, open source, zero telemetry, zero licensing fees)  
**Target Deployment:** Antarctic coastal or interior research stations (e.g., USAP/NSF McMurdo, Palmer, King George Island / INACH, BAS, AWI, Princess Elisabeth Station)

---

## 1. What I Am Proposing
I want to partner with an Antarctic field research team to host a **single, non-commercial, `< 10 W` ARM64 edge node** (such as a Raspberry Pi 5 on a read-only root filesystem) running my Pure-Omega (`OM-2`) telemetry and store-and-forward verification stack during an austral summer or winter season.

Rather than shipping gigabytes of Docker containers, Python runtimes, or cloud agents that break when satellite links drop, my node runs a **10,072-byte (`9.8 KiB`) statically linked Linux AArch64 ELF binary** compiled with zero C, zero libc, zero external shared libraries, and zero cloud phone-home.

## 2. Why This Solves Real Polar Field Pain Points
- **Survives 6+ months completely offline:** Zero dependency updates, zero container daemon, zero writable root-filesystem wear (`cloud-init-polar-pi5.yaml` + read-only overlay).
- **Recovers science telemetry through 50% satellite blackout:** Every `OMPL01` sensor frame (temperature, wind, barometric pressure, battery millivolts, draw in milliwatts) is erasure-coded with **GF($2^8$) Cauchy Reed-Solomon 4-of-8 (`STCH2`)**. Even if all 4 data shards are lost over flaky Iridium/Starlink passes, the remaining 4 parity shards reconstruct the exact original telemetry bit-for-bit.
- **Protects station power buses (`WattCBF` + cold-battery deferral):** Hard-enforces a **`<= 10,000 mW` (`10 W`)** draw ceiling (refusal code `81`) and automatically defers radio/uplink bursts whenever cold-soaked battery voltage drops below **`11,400 mV`** (deferral code `82`), queuing frames safely instead of causing brownouts.
- **Tamper-evident & replay-resistant science provenance:** Every capsule carries a keyed `OMTN01` integrity tag (1-bit shard tamper refused deterministically with code `75`) and a monotonic `(epoch, seq)` counter (stale replay refused with code `77`).

## 3. Current Verified Engineering Receipts
| Check | Scope / Target | Status |
| --- | --- | --- |
| **Static Linux AArch64 ELF** (`om/bin/omega-polar-edge-linux-aarch64`) | `10,072` bytes, `statically linked`, zero dynamic section, compiled under pinned `om/omc.lock` | **BUILT & VERIFIED** |
| **macOS ARM64 Verification** (`om/bin/omega-polar-edge-macos`) | `POLAR_EDGE_SELFTEST PASS fnv64=dc833abe12b30222` (`50%` blackout RS 4-of-8 `BIT_EXACT`, `watt_cbf=81`, `batt_defer=82`, `tamper=75`, `replay=77`) | **PASS** |
| **Raspberry Pi 5 Live Verification** (`Linux hub 7.0.0-1023-raspi aarch64`) | `readelf -d`: `There is no dynamic section in this file.`; `POLAR_EDGE_SELFTEST PASS fnv64=dc833abe12b30222` (bit-exact with macOS ARM64) | **PASS** |
| **Provisioning Profile** (`docs/polar-edge/cloud-init-polar-pi5.yaml`) | Zero-SSH, `PrivateNetwork=true`, `ProtectSystem=strict`, `MemoryMax=16M` | **READY** |
| **Physical Antarctic Station Deployment** | Requires host station / PI approval & polar logistics | **`NOT_RUN`** |

## 4. What I Need From a Partnering Polar PI / Station Team
- Zero commercial usage and zero external internet exposure required (strictly offline store-and-forward or station-approved outbound science relay).
- A single 5V/12V `< 10 W` power tap or shared Pi 5 test slot, plus an optional serial/I2C weather sensor feed.
- Full reproducible source (`om/polar_edge/polar_edge.om`), compiler lock (`om/omc.lock`), and SHA-256 checksums (`docs/evidence/polar-edge/SHA256SUMS.txt`) are open for station IT and security audit before anything ever ships south.
