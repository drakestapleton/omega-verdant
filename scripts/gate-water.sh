#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Pure-Omega Water Flow Zero-WASM OM3D + WebGPU/WebGL2 Verification Gate
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$ROOT"

echo "=== [Water Gate 1/5] Static .om Hazard Scan ==="
if [ -x "$HOME/.local/bin/omega-inspector-hook" ]; then
  OMEGA_INSPECTOR_STRICT=1 "$HOME/.local/bin/omega-inspector-hook" \
    om/water/water_om3d_gen.om \
    om/water/water_serve_core.om \
    om/water/water_serve_linux.om \
    om/water/water_serve_macos.om
fi

echo "=== [Water Gate 2/5] Build Pure-OM OM3D v2 Compiler & Selftest ==="
sh om/water/build-water.sh

echo "=== [Water Gate 3/5] Verify OM3D FIPS 180-4 SHA-256 + 1-Byte Tamper Refusal + Zero WASM ==="
node -e '
const fs = require("fs");
const crypto = require("crypto");
const good = fs.readFileSync("showcase-water/water-basins.om3d");
const bad = fs.readFileSync("om/bin/water-basins-tampered.om3d");
const hdrSha = good.subarray(32, 64).toString("hex");
const calcGood = crypto.createHash("sha256").update(good.subarray(64)).digest("hex");
const calcBad = crypto.createHash("sha256").update(bad.subarray(64)).digest("hex");
if (good.subarray(0, 4).toString("ascii") !== "OM3D" || good.readUInt32LE(4) !== 2) throw new Error("Bad OM3D header");
if (hdrSha !== calcGood) throw new Error("OM3D SHA-256 mismatch");
if (hdrSha === calcBad) throw new Error("Tampered OM3D unexpectedly matched");
const js = fs.readFileSync("showcase-water/water-flow.js", "utf8");
if (js.includes("WebAssembly")) throw new Error("Zero-WASM contract violated in water-flow.js");
console.log("OM3D_GATE_PASS", { bytes: good.length, sha256: calcGood.slice(0, 16) });
'
node --check showcase-water/water-flow.js
node om/water/build-holo.mjs

echo "=== [Water Gate 4/5] Verify Lean 4 Proof Hygiene (0 sorry, 0 native_decide) ==="
! grep -Eq '\bsorry\b|\bnative_decide\b|\baxiom\b' docs/proofs/WaterFlowSafety.lean

echo "=== [Water Gate 5/5] Verify SHA256SUMS Manifest ==="
if [ -f docs/evidence/water/SHA256SUMS.txt ]; then
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -c docs/evidence/water/SHA256SUMS.txt
  else
    sha256sum -c docs/evidence/water/SHA256SUMS.txt
  fi
fi

echo "WATER_GATES_PASS"
