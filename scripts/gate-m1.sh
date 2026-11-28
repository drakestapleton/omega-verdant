#!/bin/sh
set -eu

REPO_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$REPO_ROOT"

OS="$(uname -s)"
ARCH="$(uname -m)"
echo "=== omega-verdant M1 Gate ($OS/$ARCH) ==="

# 1. Negative control: unlocked/tampered omc must fail closed with exit 3
FAKE_OMC="/tmp/omega-verdant-fake-omc-$$"
printf '#!/bin/sh\nexit 0\n' > "$FAKE_OMC"
chmod +x "$FAKE_OMC"
set +e
OMC="$FAKE_OMC" ./om/build.sh >/dev/null 2>&1
FAKE_RC=$?
set -e
rm -f "$FAKE_OMC"
if [ "$FAKE_RC" -ne 3 ]; then
  echo "FAIL: omc.lock negative control expected exit 3, got $FAKE_RC" >&2
  exit 1
fi
echo "PASS omc_lock_refusal (exit=$FAKE_RC)"

# 2. Deterministic rebuild check (2 consecutive builds must emit identical binaries)
BUILD1="$(./om/build.sh)"
BUILD2="$(./om/build.sh)"
if [ "$BUILD1" != "$BUILD2" ]; then
  echo "FAIL: non-deterministic binary build!" >&2
  exit 1
fi
echo "$BUILD1"
echo "PASS deterministic_rebuild (6/6 binaries bit-identical)"

# 3. Execute all 3 new M1 subsystem self-test & refusal suites
OUT_VRAM="$(./om/bin/omega-vram < /dev/null)"
OUT_AQM="$(./om/bin/omega-aqm < /dev/null)"
OUT_VTK="$(./om/bin/omega-vtk < /dev/null)"
echo "$OUT_VRAM"
echo "$OUT_AQM"
echo "$OUT_VTK"

if [ "$OUT_VRAM" != "OMEGA_VRAM_SELF_TEST PASS ded2a30eebfcff94" ]; then
  echo "FAIL: vRAM digest mismatch: $OUT_VRAM" >&2
  exit 1
fi
if [ "$OUT_AQM" != "OMEGA_AQM_SELF_TEST PASS e949546c0d887651" ]; then
  echo "FAIL: AQM digest mismatch: $OUT_AQM" >&2
  exit 1
fi
if [ "$OUT_VTK" != "OMEGA_VTK_SELF_TEST PASS f04f12852c0f2fb7" ]; then
  echo "FAIL: VTK digest mismatch: $OUT_VTK" >&2
  exit 1
fi

# 4. Planted-defect kill test on vtk_quant.om (off-by-1 in Q4_K dot product must fail!)
MUT_SRC="/tmp/omega-verdant-mut-$$.om"
MUT_BIN="/tmp/omega-verdant-mut-$$.bin"
if [ -n "${OMC:-}" ]; then
  OMC_BIN="$OMC"
elif [ -x "$HOME/.local/bin/omc" ]; then
  OMC_BIN="$HOME/.local/bin/omc"
elif [ -x "/tmp/omc-pin" ]; then
  OMC_BIN="/tmp/omc-pin"
else
  OMC_BIN="$HOME/canon/omega-mv/seed/out/omc"
fi

if [ "$OS/$ARCH" = "Darwin/arm64" ]; then
  { printf 'target a64macos\n'; sed 's/ret sub (mul (mul d_w d_x) (f64 sum_sc)) (mul (mul dmin_w d_x) (f64 sum_min))/ret add 1.0f64 (sub (mul (mul d_w d_x) (f64 sum_sc)) (mul (mul dmin_w d_x) (f64 sum_min)))/' om/vtk/vtk_quant.om; } > "$MUT_SRC"
else
  sed 's/ret sub (mul (mul d_w d_x) (f64 sum_sc)) (mul (mul dmin_w d_x) (f64 sum_min))/ret add 1.0f64 (sub (mul (mul d_w d_x) (f64 sum_sc)) (mul (mul dmin_w d_x) (f64 sum_min)))/' om/vtk/vtk_quant.om > "$MUT_SRC"
fi
"$OMC_BIN" < "$MUT_SRC" > "$MUT_BIN"
chmod +x "$MUT_BIN"
if [ "$OS/$ARCH" = "Darwin/arm64" ]; then
  codesign -s - -f "$MUT_BIN" >/dev/null 2>&1
fi
set +e
"$MUT_BIN" < /dev/null >/dev/null 2>&1
MUT_RC=$?
set -e
rm -f "$MUT_SRC" "$MUT_BIN"
if [ "$MUT_RC" -eq 0 ]; then
  echo "FAIL: planted Q4_K defect was NOT killed!" >&2
  exit 1
fi
echo "PASS planted_defect_killed (Q4_K +1.0 perturbation exited rc=$MUT_RC)"

COMBINED_DIGEST="$(printf '%s\n%s\n%s\n' "$OUT_VRAM" "$OUT_AQM" "$OUT_VTK" | (command -v shasum >/dev/null 2>&1 && shasum -a 256 || sha256sum) | awk '{print $1}')"
echo "M1_GATE_PASS platform=$OS/$ARCH stdout_sha256=$COMBINED_DIGEST"
