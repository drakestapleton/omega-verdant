import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";

const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), "../..");
const dir = path.join(root, "showcase-water");
const html = fs.readFileSync(path.join(dir, "index.html"), "utf8");
const css = fs.readFileSync(path.join(dir, "water-flow.css"), "utf8");
const js = fs.readFileSync(path.join(dir, "water-flow.js"), "utf8");
const om3d = fs.readFileSync(path.join(dir, "water-basins.om3d"));
const om3dSha = crypto.createHash("sha256").update(om3d).digest("hex");
const payloadSha = om3d.subarray(32, 64).toString("hex");

const bodyDigest = crypto
  .createHash("sha256")
  .update(html)
  .update(css)
  .update(js)
  .update(om3d)
  .digest("hex");

const holo = {
  schema: "verdant-ui/holo/1",
  digest: "sha256:" + bodyDigest,
  name: "Omega Water Flow - Zero-WASM Pure-OM OM3D & WebGPU 512x512 Hydraulics",
  summary:
    "Interactive 512x512 GPU-resident shallow-water hydraulics showcase powered by Pure Seeded OM-2 compiled OM3D stone landmarks verified live via FIPS 180-4 SHA-256, WebGPU Compute + Zero-Upload WebGL2 ping-pong FBOs, CBF 4K frame pacing, and 12 Lean 4.35.0 proofs (zero WASM, zero tracking).",
  provenance: {
    compiler: "om/water/water_om3d_gen.om",
    om3d_file: "water-basins.om3d",
    om3d_bytes: om3d.length,
    om3d_file_sha256: om3dSha,
    om3d_payload_sha256: payloadSha,
    lean4_proof: "docs/proofs/WaterFlowSafety.lean",
    csp: "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'"
  },
  streams: {
    inputs: {
      type: "object",
      properties: {
        regime: { type: "integer", minimum: 0, maximum: 5 },
        action: { type: "string", enum: ["surge", "clear-dye", "reset", "toggle-backend"] }
      }
    },
    outputs: {
      type: "object",
      properties: {
        backend: { type: "string" },
        gridSize: { type: "integer" },
        om3dVerified: { type: "boolean" }
      }
    }
  },
  assets: {
    html_bytes: Buffer.byteLength(html),
    css_bytes: Buffer.byteLength(css),
    js_bytes: Buffer.byteLength(js),
    om3d_bytes: om3d.length
  }
};

fs.writeFileSync(path.join(dir, "omega-water-flow.holo"), JSON.stringify(holo, null, 2) + "\n");
console.log("OMEGA_WATER_HOLO_BUILT", { digest: holo.digest, om3dSha: om3dSha.slice(0, 16) });
