#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
OM_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
OUT_DIR="${OUT_DIR:-$OM_DIR/bin}"
mkdir -p "$OUT_DIR"

OS="$(uname -s)"
ARCH="$(uname -m)"

if [ -n "${OMC:-}" ]; then
  OMC_BIN="$OMC"
elif [ -x "$HOME/.local/bin/omc" ]; then
  OMC_BIN="$HOME/.local/bin/omc"
elif [ -x "/tmp/omc-pin" ]; then
  OMC_BIN="/tmp/omc-pin"
elif [ -x "$HOME/canon/omega-mv/seed/out/omc" ]; then
  OMC_BIN="$HOME/canon/omega-mv/seed/out/omc"
else
  echo "error: omc not found (set OMC=/path/to/omc)" >&2
  exit 1
fi

LOCK_FILE="$OM_DIR/omc.lock"
if [ ! -f "$LOCK_FILE" ]; then
  echo "error: missing compiler lock $LOCK_FILE" >&2
  exit 3
fi

case "$OS/$ARCH" in
  Darwin/arm64)  LOCK_KEY="darwin-arm64" ;;
  Linux/aarch64) LOCK_KEY="linux-aarch64" ;;
  *)
    echo "error: unsupported platform $OS/$ARCH" >&2
    exit 1
    ;;
esac

EXPECTED_OMC_SHA="$(sed -n "s/^${LOCK_KEY} = \"\([0-9a-f]\{64\}\)\"$/\1/p" "$LOCK_FILE" | head -n 1)"
if command -v shasum >/dev/null 2>&1; then
  ACTUAL_OMC_SHA="$(shasum -a 256 "$OMC_BIN" | awk '{print $1}')"
else
  ACTUAL_OMC_SHA="$(sha256sum "$OMC_BIN" | awk '{print $1}')"
fi
if [ "$ACTUAL_OMC_SHA" != "$EXPECTED_OMC_SHA" ]; then
  echo "error: omc digest mismatch for $LOCK_KEY: expected=$EXPECTED_OMC_SHA actual=$ACTUAL_OMC_SHA" >&2
  exit 3
fi

# Always regenerate standalone Linux single-file unit from shared core
cat "$SCRIPT_DIR/studio_backend_linux.om" "$SCRIPT_DIR/studio_backend_core.om" > "$SCRIPT_DIR/omega_studio_backend.om"

if [ "$OS/$ARCH" = "Darwin/arm64" ]; then
  OMEGA_MV_DIR="${OMEGA_MV_DIR:-$HOME/workspace/omega-mv}"
  NG_BIN="${NG_BIN:-/tmp/omega-verdant-ng-macos}"
  if [ ! -x "$NG_BIN" ]; then
    if [ ! -f "$OMEGA_MV_DIR/seed/ng/ng.units" ]; then
      echo "error: missing $OMEGA_MV_DIR/seed/ng/ng.units (set OMEGA_MV_DIR or NG_BIN)" >&2
      exit 1
    fi
    tmp_ng_src="/tmp/omega-verdant-ng.build.om"
    {
      printf 'target a64macos\n'
      while read -r _ p; do
        cat "$OMEGA_MV_DIR/$p"
      done < "$OMEGA_MV_DIR/seed/ng/ng.units"
    } > "$tmp_ng_src"
    "$OMC_BIN" < "$tmp_ng_src" > "$NG_BIN.tmp"
    rm -f "$tmp_ng_src"
    chmod +x "$NG_BIN.tmp"
    codesign -s - -f "$NG_BIN.tmp" >/dev/null 2>&1
    mv -f "$NG_BIN.tmp" "$NG_BIN"
  fi

  OUT_MAC="${OUT_BIN:-$OUT_DIR/omega-studio-backend-macos}"
  tmp_src="/tmp/omega-studio-backend-macos.om"
  tmp_ir="/tmp/omega-studio-backend-macos.ir"
  tmp_opt="/tmp/omega-studio-backend-macos.opt.ir"
  cat "$SCRIPT_DIR/studio_backend_macos.om" "$SCRIPT_DIR/studio_backend_core.om" > "$tmp_src"
  { printf '@ng front-ir\n'; cat "$tmp_src"; } | "$NG_BIN" > "$tmp_ir"
  { printf '@ng opt\n'; cat "$tmp_ir"; } | "$NG_BIN" > "$tmp_opt"
  { printf '@ng a64 macho\n'; cat "$tmp_opt"; } | "$NG_BIN" > "$OUT_MAC.tmp"
  rm -f "$tmp_src" "$tmp_ir" "$tmp_opt"
  chmod +x "$OUT_MAC.tmp"
  codesign --force --sign - "$OUT_MAC.tmp" >/dev/null 2>&1
  mv -f "$OUT_MAC.tmp" "$OUT_MAC"
  ln -sf omega-studio-backend-macos "$OUT_DIR/omega-studio-backend"
  sha_mac="$(shasum -a 256 "$OUT_MAC" | awk '{print $1}')"
  echo "BUILT_MACOS $OUT_MAC sha256=$sha_mac"

  # Also cross-compile Linux AArch64 static ELF with locked omc
  OUT_LX="$OUT_DIR/omega-studio-backend-linux-aarch64"
  "$OMC_BIN" < "$SCRIPT_DIR/omega_studio_backend.om" > "$OUT_LX.tmp"
  chmod +x "$OUT_LX.tmp"
  mv -f "$OUT_LX.tmp" "$OUT_LX"
  sha_lx="$(shasum -a 256 "$OUT_LX" | awk '{print $1}')"
  echo "BUILT_LINUX_ELF $OUT_LX sha256=$sha_lx"
else
  OUT_LX="${OUT_BIN:-$OUT_DIR/omega-studio-backend-linux-aarch64}"
  "$OMC_BIN" < "$SCRIPT_DIR/omega_studio_backend.om" > "$OUT_LX.tmp"
  chmod +x "$OUT_LX.tmp"
  mv -f "$OUT_LX.tmp" "$OUT_LX"
  ln -sf omega-studio-backend-linux-aarch64 "$OUT_DIR/omega-studio-backend"
  sha_lx="$(sha256sum "$OUT_LX" | awk '{print $1}')"
  echo "BUILT_LINUX_ELF $OUT_LX sha256=$sha_lx"
fi
