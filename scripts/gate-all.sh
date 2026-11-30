#!/bin/sh
set -eu

REPO_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$REPO_ROOT"

OS="$(uname -s)"
ARCH="$(uname -m)"
echo "=== omega-verdant Complete M1-M4 Gate ($OS/$ARCH) ==="

if [ -n "${OMC:-}" ]; then
  OMC_BIN="$OMC"
elif [ -x "$HOME/.local/bin/omc" ]; then
  OMC_BIN="$HOME/.local/bin/omc"
elif [ -x "/tmp/omc-pin" ]; then
  OMC_BIN="/tmp/omc-pin"
else
  OMC_BIN="$HOME/canon/omega-mv/seed/out/omc"
fi

# 1. Zero-C / Zero-GCC / Zero-CUDA / Zero-node_modules purity check
FORBIDDEN="$(find . -not -path './.git/*' \( \
  -name '*.c' -o -name '*.h' -o -name '*.cc' -o -name '*.cpp' -o -name '*.cu' -o -name '*.ptx' \
  -o -name 'package.json' -o -name 'package-lock.json' -o -name 'yarn.lock' -o -name 'pnpm-lock.yaml' \
  -o -name 'node_modules' -o -name 'Cargo.toml' -o -name '*.rs' -o -name '*.py' \
\))"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden non-Omega files found:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS purity_check (0 C/CUDA/Rust/Python/node_modules files)"

# 2. Negative control: unlocked/tampered omc must fail closed with exit 3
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

# 3. 2x Deterministic rebuild across all 13 pure-OM binaries
BUILD1="$(./om/build.sh)"
BUILD2="$(./om/build.sh)"
if [ "$BUILD1" != "$BUILD2" ]; then
  echo "FAIL: non-deterministic binary build!" >&2
  exit 1
fi
echo "$BUILD1"
echo "PASS deterministic_rebuild (all binaries bit-identical)"

# 4. Run M1-M4 pure-OM self-test & refusal suites
OUT_VRAM="$(./om/bin/omega-vram < /dev/null)"
OUT_AQM="$(./om/bin/omega-aqm < /dev/null)"
OUT_VTK="$(./om/bin/omega-vtk < /dev/null)"
OUT_CODECS="$(./om/bin/omega-codecs < /dev/null)"
OUT_PE="$(./om/bin/omega-world-pe < /dev/null)"
OUT_MEMO="$(./om/bin/omega-memo-replay < /dev/null)"
OUT_PHYS="$(./om/bin/omega-physics < /dev/null)"
OUT_CRYST="$(./om/bin/omega-slm-cryst < /dev/null)"
OUT_SRV_TEST="$(OMEGA_SERVE_TEST=1 ./om/bin/omega-verdant-serve < /dev/null)"

printf '%s\n' "$OUT_VRAM" "$OUT_AQM" "$OUT_VTK" "$OUT_CODECS" "$OUT_PE" "$OUT_MEMO" "$OUT_PHYS" "$OUT_CRYST" "$OUT_SRV_TEST"

# 5. Futamura projection check: world_pe_jit --emit -> omc -> bit-exact zero-RAM execution
PE_EMIT="/tmp/omega-verdant-pe-emit-$$.om"
PE_BIN="/tmp/omega-verdant-pe-bin-$$"
./om/bin/omega-world-pe --emit > "$PE_EMIT"
if [ "$OS/$ARCH" = "Darwin/arm64" ]; then
  { printf 'target a64macos\n'; cat "$PE_EMIT"; } | "$OMC_BIN" > "$PE_BIN"
  chmod +x "$PE_BIN"
  codesign -s - -f "$PE_BIN" >/dev/null 2>&1
else
  "$OMC_BIN" < "$PE_EMIT" > "$PE_BIN"
  chmod +x "$PE_BIN"
fi
OUT_PE_SYNTH="$("$PE_BIN" < /dev/null)"
rm -f "$PE_EMIT" "$PE_BIN"
echo "$OUT_PE_SYNTH"

# 6. Pure-OM WebAssembly v128 SIMD128 emitter + Node execution + invalid wasm refusal
WASM_GOOD="/tmp/omega-verdant-v128-$$.wasm"
WASM_BAD="/tmp/omega-verdant-v128-bad-$$.wasm"
./om/bin/omega-irwasm-v128 > "$WASM_GOOD"
./om/bin/omega-irwasm-v128 --corrupt > "$WASM_BAD"
if command -v node >/dev/null 2>&1; then
  node -e '
    const fs = require("fs");
    const good = fs.readFileSync(process.argv[1]);
    const bad = fs.readFileSync(process.argv[2]);
    if (!WebAssembly.validate(good)) throw new Error("good wasm invalid");
    if (WebAssembly.validate(bad)) throw new Error("corrupt wasm was accepted!");
    const instance = new WebAssembly.Instance(new WebAssembly.Module(good));
    const mem = new Int32Array(instance.exports.memory.buffer);
    const fmem = new Float32Array(instance.exports.memory.buffer);
    const bmem = new Int8Array(instance.exports.memory.buffer);
    mem.set([10, 20, 30, 40], 0);
    mem.set([32, 5, 59970, 660], 4);
    instance.exports.vec_i32x4_add(0, 16, 32);
    const gotAdd = Array.from(mem.slice(8, 12));
    if (JSON.stringify(gotAdd) !== "[42,25,60000,700]") throw new Error("i32x4.add mismatch");
    fmem.set([1.5, -2.0, 3.25, 0.5], 16);
    fmem.set([4.0, 1.5, 2.0, -2.0], 20);
    fmem.set([0.25, 0.0, -1.0, 2.0], 24);
    instance.exports.vec_f32x4_fma(64, 80, 96, 112);
    const gotFma = Array.from(fmem.slice(28, 32));
    if (JSON.stringify(gotFma) !== "[6.25,-3,5.5,1]") throw new Error("f32x4.fma mismatch");
    mem.set([1, 2, 3, 4, -1, 0, 2, 1], 40);
    mem.set([2, -1, 0, 5, 3, 7, 1, -2], 48);
    if (instance.exports.qdot_i32x4(160, 192, 2) !== 17) throw new Error("qdot_i32x4 mismatch");
    bmem.fill(2, 256, 272); bmem.fill(3, 272, 288);
    if (instance.exports.qdot_i8x16_scaled(256, 272, 1, 0.5, 10.0) !== 480) throw new Error("qdot_i8x16_scaled mismatch");
    console.log("PASS wasm_v128_node_verify (bytes=" + good.length + ", invalid_refused=true)");
  ' "$WASM_GOOD" "$WASM_BAD"
fi
rm -f "$WASM_GOOD" "$WASM_BAD"

# 6b. Live VOMC OP 11..14 RPC verification (Seed -> OMK01 -> WASM v128 WebAssembly.validate + GLB + STCH 2-of-3 + R5 refusals)
if command -v node >/dev/null 2>&1; then
  node -e '
    const { execFileSync } = require("child_process");
    const MAGIC = 0x564f4d43;
    function frame(op, payload) {
      const hdr = Buffer.alloc(12);
      hdr.writeUInt32LE(MAGIC, 0);
      hdr.writeUInt32LE(op, 4);
      hdr.writeUInt32LE(payload.length, 8);
      return Buffer.concat([hdr, payload]);
    }
    function parseFrames(buf) {
      const res = [];
      let off = 0;
      while (off + 12 <= buf.length) {
        const m = buf.readUInt32LE(off);
        const st = buf.readUInt32LE(off + 4);
        const ln = buf.readUInt32LE(off + 8);
        if (m !== MAGIC) throw new Error("bad VOMC reply magic");
        res.push({ status: st, body: buf.subarray(off + 12, off + 12 + ln) });
        off += 12 + ln;
      }
      return res;
    }
    const seed = Buffer.from("omega-verdant-prism-seed-v1", "utf8");
    const seedReq = Buffer.alloc(44 + seed.length);
    for (let i = 0; i < 32; i++) seedReq[i] = (i * 13 + 7) & 255;
    seedReq.writeUInt32LE(0x0f, 32);
    seedReq.writeUInt16LE(4000, 36);
    seedReq.writeUInt16LE(3500, 38);
    seedReq.writeUInt16LE(2500, 40);
    seedReq.writeUInt16LE(seed.length, 42);
    seed.copy(seedReq, 44);
    const badUtf8Req = Buffer.alloc(44 + 3);
    seedReq.copy(badUtf8Req, 0, 0, 42);
    badUtf8Req.writeUInt16LE(3, 42);
    badUtf8Req[44] = 0xed; badUtf8Req[45] = 0xa0; badUtf8Req[46] = 0x80; // UTF-16 surrogate
    const r1 = parseFrames(execFileSync("./om/bin/omega-codecs", { input: Buffer.concat([frame(12, seedReq), frame(12, badUtf8Req)]) }));
    if (r1[0].status !== 0 || r1[0].body.length !== 128) throw new Error("OP 12 seed failed");
    if (r1[1].status !== 13) throw new Error("OP 12 bad UTF-8 expected status 13, got " + r1[1].status);
    const omk = r1[0].body;
    const mkTarget = (t, buf) => { const b = Buffer.alloc(4 + buf.length); b.writeUInt32LE(t, 0); buf.copy(b, 4); return b; };
    const omkBad = Buffer.from(omk); omkBad[50] ^= 1; // 1-bit OMH01 witness flip
    const r2 = parseFrames(execFileSync("./om/bin/omega-codecs", {
      input: Buffer.concat([frame(13, mkTarget(0, omk)), frame(13, mkTarget(2, omk)), frame(13, mkTarget(0, omkBad))])
    }));
    if (r2[0].status !== 0 || !WebAssembly.validate(r2[0].body)) throw new Error("OP 13 WASM v128 invalid");
    if (r2[1].status !== 0 || r2[1].body.subarray(0, 4).toString("ascii") !== "glTF") throw new Error("OP 13 GLB invalid");
    if (r2[2].status !== 14) throw new Error("OP 13 tampered OMH expected status 14, got " + r2[2].status);
    const inst = new WebAssembly.Instance(new WebAssembly.Module(r2[0].body));
    const mem = new Int32Array(inst.exports.memory.buffer);
    mem.set([100, 200, 300, 400], 0);
    mem.set([11, 22, 33, 44], 4);
    inst.exports.prism_step_v128(0, 16, 32);
    const got = Array.from(mem.slice(8, 12));
    if (JSON.stringify(got) !== "[111,222,333,444]") throw new Error("OP 13 prism_step_v128 mismatch: " + got);
    const lawId = inst.exports.prism_law_id();
    const wasm = r2[0].body, glb = r2[1].body;
    const sealReq = Buffer.alloc(24 + wasm.length + glb.length);
    sealReq.writeUInt32LE(wasm.length, 0);
    sealReq.writeUInt32LE(glb.length, 4);
    omk.copy(sealReq, 8, 48, 64);
    wasm.copy(sealReq, 24);
    glb.copy(sealReq, 24 + wasm.length);
    const r3 = parseFrames(execFileSync("./om/bin/omega-codecs", { input: frame(14, sealReq) }));
    if (r3[0].status !== 0 || r3[0].body.length < 300) throw new Error("OP 14 seal failed");
    console.log("PASS vomc_prism_rpc_verify (wasm=" + wasm.length + "B, glb=" + glb.length + "B, stch_bundle=" + r3[0].body.length + "B, law_id=" + lawId + ", r5_refusals=13,14)");
  '
fi

# 7. Web frontend syntax & zero-external-URL check
if command -v node >/dev/null 2>&1; then
  node --check web/webgl2.mjs && node --check web/studio.mjs
fi
if grep -rnE 'https?://|cdn\.|fonts\.googleapis|unpkg|jsdelivr|google-analytics|googletagmanager|posthog|sentry\.io|doubleclick|<iframe' web/ >/dev/null 2>&1; then
  echo "FAIL: external URL or tracker found in web/" >&2
  exit 1
fi
echo "PASS web_purity_and_syntax (0 external refs)"

# 8. Live loopback HTTP/API + traversal refusal test on ephemeral port 18779
TEST_PORT=18779
OMEGA_PORT="$TEST_PORT" ./om/bin/omega-verdant-serve >/tmp/omega-verdant-gate-srv-$$.log 2>&1 &
SRV_PID=$!
trap 'kill "$SRV_PID" >/dev/null 2>&1 || true; wait "$SRV_PID" >/dev/null 2>&1 || true; rm -f /tmp/omega-verdant-gate-srv-$$.log' EXIT
READY=0
for _ in 1 2 3 4 5 6 7 8 9 10; do
  if curl -fsS "http://127.0.0.1:${TEST_PORT}/health" >/dev/null 2>&1; then
    READY=1
    break
  fi
  sleep 0.2
done
if [ "$READY" -ne 1 ]; then
  echo "FAIL: omega-verdant-serve did not become ready on 127.0.0.1:$TEST_PORT" >&2
  exit 1
fi
curl -fsS "http://127.0.0.1:${TEST_PORT}/health" | grep -q '"pure_om":true'
curl -fsS "http://127.0.0.1:${TEST_PORT}/api/telemetry" | grep -q '"omc_lock"'
curl -fsS -X POST "http://127.0.0.1:${TEST_PORT}/api/slm" -d '{"prompt":"switch to tile raster"}' | grep -q '"switch_raster"'
curl -fsS -X POST "http://127.0.0.1:${TEST_PORT}/api/vram" -d '{"mode":2}' | grep -q '"exact_verified":true'
curl -fsS -X POST "http://127.0.0.1:${TEST_PORT}/api/aqm" -d '{"qubits":256}' | grep -q '"exact_norm_ok":true'
curl -fsS -X POST "http://127.0.0.1:${TEST_PORT}/api/vtk" -d '{}' | grep -q '"parity":"EXACT"'
curl -fsS -X POST "http://127.0.0.1:${TEST_PORT}/api/raster" -d '{"angle_deg":45}' | grep -q '"rgba8_base64"'
TRAV_CODE="$(curl -s -o /dev/null -w '%{http_code}' --path-as-is "http://127.0.0.1:${TEST_PORT}/../etc/passwd")"
if [ "$TRAV_CODE" != "403" ] && [ "$TRAV_CODE" != "404" ]; then
  echo "FAIL: traversal expected 403/404, got $TRAV_CODE" >&2
  exit 1
fi
echo "PASS live_server_routes_and_refusal (port=$TEST_PORT traversal_http=$TRAV_CODE)"

# 9. Native macOS AppKit HUD check (when present on Darwin/arm64)
if [ "$OS/$ARCH" = "Darwin/arm64" ] && [ -x /tmp/omega-studio-hud-macos ]; then
  OMEGA_HUD_CHECK=1 /tmp/omega-studio-hud-macos
fi

# 10. Planted-defect kill test on vtk_quant.om
MUT_SRC="/tmp/omega-verdant-mut-$$.om"
MUT_BIN="/tmp/omega-verdant-mut-$$.bin"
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

# 11. Optional pure-OM-2 omega-inspector static scan gate
if [ -x "$HOME/.local/bin/omega-inspector-hook" ]; then
  "$HOME/.local/bin/omega-inspector-hook" --repo "$REPO_ROOT"
  echo "PASS omega_inspector_scan"
fi

COMBINED_DIGEST="$(printf '%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n' \
  "$OUT_VRAM" "$OUT_AQM" "$OUT_VTK" "$OUT_CODECS" "$OUT_PE" "$OUT_PE_SYNTH" "$OUT_MEMO" "$OUT_PHYS" "$OUT_CRYST" "$OUT_SRV_TEST" \
  | (command -v shasum >/dev/null 2>&1 && shasum -a 256 || sha256sum) | awk '{print $1}')"
echo "ALL_GATES_PASS platform=$OS/$ARCH combined_stdout_sha256=$COMBINED_DIGEST"
