#!/bin/sh
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

echo "=== 1. Zero-C / Zero-Rust / Zero-node_modules Purity Check (M5-M10) ==="
BAD="$(find om/llm om/uhd om/mesh om/world om/cartridge om/vq05 -type f \( -name '*.c' -o -name '*.h' -o -name '*.rs' -o -name '*.py' -o -name '*.cu' -o -name '*.ptx' \) 2>/dev/null || true)"
if [ -n "$BAD" ]; then
  echo "PURITY FAIL: forbidden files found: $BAD" >&2
  exit 1
fi

echo "=== 2. Build M5-M10 Pure-Omega Binaries Under om/omc.lock ==="
sh om/build-m5-m9.sh

echo "=== 3. Execute M5-M10 Deterministic Self-Test Suites ==="
./om/bin/verdant-llm-worker --selftest
./om/bin/verdant-uhd-pbr --selftest
./om/bin/verdant-mesh --selftest
./om/bin/verdant-world --selftest
./om/bin/verdant-cartridge --selftest
./om/bin/verdant-vq05-engine --selftest

if [ "$(uname -s)" = "Linux" ] && [ -x ./om/bin/verdant-llm-coord ]; then
  echo "=== 4. Execute Native Linux All-Core W=1 vs W=8 MTP-4 Parallel Coordinator ==="
  ./om/bin/verdant-llm-coord ./om/bin/verdant-llm-worker
fi

echo "OMEGA_VERDANT_M5_M9_GATE PASS"
