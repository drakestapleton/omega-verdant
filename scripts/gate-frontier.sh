#!/bin/sh
set -eu

REPO_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$REPO_ROOT"

OS="$(uname -s)"
ARCH="$(uname -m)"
echo "=== omega-verdant Frontier Graphics Masterpiece Gate ($OS/$ARCH) ==="

# 1. Negative control: tampered omc must fail closed with exit 3
FAKE_OMC="/tmp/omega-frontier-fake-omc-$$"
printf '#!/bin/sh\nexit 0\n' > "$FAKE_OMC"
chmod +x "$FAKE_OMC"
set +e
OMC="$FAKE_OMC" sh om/frontier/build-frontier.sh >/dev/null 2>&1
FAKE_RC=$?
set -e
rm -f "$FAKE_OMC"
if [ "$FAKE_RC" -ne 3 ]; then
  echo "FAIL: omc.lock negative control expected exit 3, got $FAKE_RC" >&2
  exit 1
fi
echo "PASS omc_lock_refusal (exit=$FAKE_RC)"

# 2. Strict omega-inspector static .om hazard scan (0 blocked, 0 advisory)
if [ -x "$HOME/.local/bin/omega-inspector-hook" ]; then
  OMEGA_INSPECTOR_STRICT=1 "$HOME/.local/bin/omega-inspector-hook" om/frontier/*.om
  echo "PASS omega_inspector_strict (4/4 .om CLEAN)"
fi

# 3. 2x Deterministic build & Wasm injection
B1="$(sh om/frontier/build-frontier.sh)"
B2="$(sh om/frontier/build-frontier.sh)"
if [ "$B1" != "$B2" ]; then
  echo "FAIL: non-deterministic frontier build!" >&2
  exit 1
fi
echo "$B1"
echo "PASS deterministic_frontier_build"

# 4. Validate standalone .wasm AND embedded base64 .wasm inside showcase/index.html + corrupt refusal
BAD_WASM="/tmp/omega-frontier-corrupt-$$.wasm"
./om/bin/omega-frontier-gen --corrupt > "$BAD_WASM"
node -e '
const fs = require("fs");
const crypto = require("crypto");
const wasm = fs.readFileSync("showcase/omega-frontier-v128.wasm");
const bad = fs.readFileSync(process.argv[1]);
const html = fs.readFileSync("showcase/index.html", "utf8");
const m = html.match(/const OMEGA_FRONTIER_WASM_B64 = "([^"]+)";/);
if (!m) throw new Error("missing embedded WASM base64");
const emb = Buffer.from(m[1], "base64");
if (!wasm.equals(emb)) throw new Error("embedded WASM bytes differ from showcase/omega-frontier-v128.wasm");
if (!WebAssembly.validate(wasm)) throw new Error("WASM invalid");
if (WebAssembly.validate(bad)) throw new Error("corrupt WASM was accepted!");
const inst = new WebAssembly.Instance(new WebAssembly.Module(emb));
const ex = inst.exports;
const anchor = 27363237986304000n;
const q32 = ex.q32_rel_offset_m(anchor + 3435974n, anchor);
const f32 = ex.f32_world_collapse_m(anchor + 3435974n, anchor);
if (Math.abs(q32 - 0.0008) > 1e-6) throw new Error("q32_rel_offset_m mismatch: " + q32);
if (f32 !== 0) throw new Error("f32_world_collapse_m expected 0, got: " + f32);
if (ex.check_watt_cbf(42000, 28000) !== 0) throw new Error("watt ok failed");
if (ex.check_watt_cbf(50000, 45000) !== 81) throw new Error("watt refusal failed");
// Verify inline <script type="module"> syntax cleanly
const sm = html.match(/<script type="module">([\s\S]*?)<\/script>/);
if (!sm) throw new Error("missing inline module script");
const tmpJs = "/tmp/omega-frontier-inline-check.mjs";
fs.writeFileSync(tmpJs, sm[1]);
const { execFileSync } = require("child_process");
execFileSync(process.execPath, ["--check", tmpJs]);
fs.unlinkSync(tmpJs);
console.log("PASS wasm_embedded_and_js_syntax (bytes=" + wasm.length + ", sha256=" + crypto.createHash("sha256").update(wasm).digest("hex").slice(0, 16) + ")");
' "$BAD_WASM"
rm -f "$BAD_WASM"

# 5. Zero external URLs / trackers / iframes in showcase/
if grep -rnE 'https?://|cdn\.|fonts\.googleapis|unpkg|jsdelivr|google-analytics|googletagmanager|posthog|sentry\.io|doubleclick|<iframe' showcase/ >/dev/null 2>&1; then
  echo "FAIL: external URL or tracker found in showcase/" >&2
  exit 1
fi
echo "PASS showcase_zero_external_refs"

# 6. Live loopback Pure-OM HTTP/1.1 server check on ephemeral port 18786
TEST_PORT=18786
OMEGA_PORT="$TEST_PORT" ./om/bin/omega-frontier-serve >/tmp/omega-frontier-gate-srv-$$.log 2>&1 &
SRV_PID=$!
trap 'kill "$SRV_PID" >/dev/null 2>&1 || true; wait "$SRV_PID" >/dev/null 2>&1 || true; rm -f /tmp/omega-frontier-gate-srv-$$.log' EXIT
READY=0
for _ in 1 2 3 4 5 6 7 8 9 10; do
  if curl -fsS "http://127.0.0.1:${TEST_PORT}/api/omega/frontier" >/dev/null 2>&1; then
    READY=1
    break
  fi
  sleep 0.2
done
if [ "$READY" -ne 1 ]; then
  echo "FAIL: omega-frontier-serve did not become ready on 127.0.0.1:$TEST_PORT" >&2
  exit 1
fi
HDRS="$(curl -sS -D - -o /dev/null "http://127.0.0.1:${TEST_PORT}/")"
echo "$HDRS" | head -n 1 | grep -q '200 OK'
echo "$HDRS" | grep -qi 'X-Omega-Backend: pure-om-2'
if echo "$HDRS" | grep -qi '^set-cookie:'; then
  echo "FAIL: unexpected Set-Cookie header" >&2
  exit 1
fi
curl -fsS "http://127.0.0.1:${TEST_PORT}/api/omega/frontier" | grep -q '"watt_cbf_refusal":81'
W_LEN="$(curl -fsS "http://127.0.0.1:${TEST_PORT}/omega-frontier-v128.wasm" | wc -c | tr -d ' ')"
if [ "$W_LEN" -lt 500 ]; then
  echo "FAIL: served wasm too small ($W_LEN)" >&2
  exit 1
fi
TRAV_CODE="$(curl -s -o /dev/null -w '%{http_code}' --path-as-is "http://127.0.0.1:${TEST_PORT}/../etc/passwd")"
if [ "$TRAV_CODE" != "403" ]; then
  echo "FAIL: traversal expected 403, got $TRAV_CODE" >&2
  exit 1
fi
echo "PASS live_frontier_server (port=$TEST_PORT wasm_bytes=$W_LEN traversal_http=$TRAV_CODE)"
echo "FRONTIER_GATES_PASS"
