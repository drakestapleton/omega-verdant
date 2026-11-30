/-!
# VerdantWorldSafety.lean

Self-contained Lean 4 formal safety & concurrency invariants for `omega-verdant` M5–M9
(`verdant_llm_worker.om`, `verdant_uhd_pbr.om`, `verdant_mesh.om`, `verdant_world.om`).

Model-to-system link:
- `sweptClamp` models `swept_clamp_q16` in `om/world/verdant_world.om`.
- `wattAdmit` models `handle_watt_cbf` (`WATT_CBF_MAX_MW = 80000`) in `om/world/verdant_world.om`.
- `mtpAdmit` models `STATUS_SERIAL_REFUSED` (`K >= 4`) in `om/llm/verdant_llm_worker.om`.
- `nonceAdmit` models `handle_session_verify` (`STATUS_NONCE_REPLAY = 77`) in `om/mesh/verdant_mesh.om`.
- `islandDisjoint` models canonical disjoint XPBD island sharding across `W` parallel workers.

Verification discipline: 0 `sorry`, 0 `native_decide`, standard axioms only, plus 4 broken-model negative controls.
-/

namespace VerdantWorldSafety

/-- 1. Swept-capsule & camera guard model (`role = 0` SolidBoundary, `role = 1` FluidVolume). -/
def sweptClamp (startZ targetZ wallZ rad role : Int) : Int :=
  if role = 1 then
    targetZ
  else
    let stopZ := wallZ - rad
    if startZ ≤ stopZ ∧ targetZ > stopZ then stopZ else targetZ

theorem swept_capsule_non_penetration
    (startZ targetZ wallZ rad : Int)
    (hStart : startZ ≤ wallZ - rad) :
    sweptClamp startZ targetZ wallZ rad 0 ≤ wallZ - rad := by
  unfold sweptClamp
  simp only [show (0 : Int) ≠ 1 by decide, ↓reduceIte]
  split
  · exact Int.le_refl _
  · rename_i hnot
    omega

theorem fluid_volume_camera_passthrough
    (startZ targetZ wallZ rad : Int) :
    sweptClamp startZ targetZ wallZ rad 1 = targetZ := by
  simp [sweptClamp]

/-- Broken-model negative control 1: omitting the SolidBoundary clamp allows penetration. -/
def brokenSweptClamp (_startZ targetZ _wallZ _rad _role : Int) : Int := targetZ

theorem broken_solid_penetration_refuted :
    ¬ (∀ startZ targetZ wallZ rad : Int,
        startZ ≤ wallZ - rad → brokenSweptClamp startZ targetZ wallZ rad 0 ≤ wallZ - rad) := by
  intro h
  have hbad := h 0 393216 131072 32768 (by omega)
  simp [brokenSweptClamp] at hbad

/-- 2. WattCBF < 80,000 mW hardware thermal guard. -/
def wattAdmit (cpuMw gpuMw : Nat) : Bool := decide (cpuMw + gpuMw < 80000)

theorem watt_cbf_thermal_safety (cpuMw gpuMw : Nat) (h : wattAdmit cpuMw gpuMw = true) :
    cpuMw + gpuMw < 80000 := by
  unfold wattAdmit at h
  exact of_decide_eq_true h

/-- Broken-model negative control 2: admitting >= 80,000 mW violates thermal safety. -/
def brokenWattAdmit (cpuMw gpuMw : Nat) : Bool := decide (cpuMw + gpuMw ≤ 95000)

theorem broken_watt_overrun_refuted :
    ¬ (∀ cpuMw gpuMw : Nat, brokenWattAdmit cpuMw gpuMw = true → cpuMw + gpuMw < 80000) := by
  intro h
  have hbad := h 45000 45000 (by decide)
  omega

/-- 3. Anti-single-token MTP-4 guard (`K >= 4` required; `K = 1` serial decode refused). -/
def mtpAdmit (k : Nat) : Bool := decide (4 ≤ k)

theorem mtp4_refuses_serial_k1 : mtpAdmit 1 = false := by decide

theorem mtp4_admit_ge_four (k : Nat) (h : mtpAdmit k = true) : 4 ≤ k := by
  unfold mtpAdmit at h
  exact of_decide_eq_true h

/-- Broken-model negative control 3: allowing k = 1 violates multi-token parallel law. -/
def brokenMtpAdmit (k : Nat) : Bool := decide (1 ≤ k)

theorem broken_k1_serial_refuted :
    ¬ (∀ k : Nat, brokenMtpAdmit k = true → 4 ≤ k) := by
  intro h
  have hbad := h 1 (by decide)
  omega

/-- 4. Monotonic `(epoch, nonce)` replay guard. -/
def nonceAdmit (lastEp lastNc ep nc : Nat) : Bool :=
  decide (lastEp < ep ∨ (lastEp = ep ∧ lastNc < nc))

theorem nonce_replay_strictly_monotone (ep nc : Nat) :
    nonceAdmit ep nc ep nc = false := by
  unfold nonceAdmit
  simp

/-- Broken-model negative control 4: `≤` instead of `<` admits duplicate replay. -/
def brokenNonceAdmit (lastEp lastNc ep nc : Nat) : Bool :=
  decide (lastEp ≤ ep ∧ lastNc ≤ nc)

theorem broken_replay_admitted_refuted :
    ¬ (∀ ep nc : Nat, brokenNonceAdmit ep nc ep nc = false) := by
  intro h
  have hbad := h 1 5
  simp [brokenNonceAdmit] at hbad

/-- 5. Disjoint parallel XPBD island ranges (`worker w` owns `[w*S, (w+1)*S)`). -/
theorem parallel_island_partition_disjoint
    (w1 w2 stride b : Nat) (hne : w1 ≠ w2)
    (h1 : w1 * stride ≤ b ∧ b < (w1 + 1) * stride)
    (h2 : w2 * stride ≤ b ∧ b < (w2 + 1) * stride) : False := by
  have hlt : w1 < w2 ∨ w2 < w1 := Nat.lt_or_gt_of_ne hne
  rcases hlt with h12 | h21
  · have hstep : (w1 + 1) * stride ≤ w2 * stride := Nat.mul_le_mul_right stride h12
    omega
  · have hstep : (w2 + 1) * stride ≤ w1 * stride := Nat.mul_le_mul_right stride h21
    omega

#print axioms swept_capsule_non_penetration
#print axioms fluid_volume_camera_passthrough
#print axioms broken_solid_penetration_refuted
#print axioms watt_cbf_thermal_safety
#print axioms broken_watt_overrun_refuted
#print axioms mtp4_refuses_serial_k1
#print axioms mtp4_admit_ge_four
#print axioms broken_k1_serial_refuted
#print axioms nonce_replay_strictly_monotone
#print axioms broken_replay_admitted_refuted
#print axioms parallel_island_partition_disjoint

end VerdantWorldSafety
