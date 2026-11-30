/-!
# FrontierGraphicsSafety.lean

Self-contained Lean 4 formal safety & precision invariants for the 5 Hardest Computer Graphics
Frontiers in `omega-verdant` (`om/frontier/frontier_gen.om` & `showcase/index.html`).

Model-to-system link:
- `q32RelOffset` models `q32_rel_offset` and Wasm export `q32_rel_offset_m` in `om/frontier/frontier_gen.om`.
- `snap500mmQ32` / `brokenF32RelOffset` models IEEE-754 `binary32` ULP (`0.5 m` = `500 mm`) at Earth radius `6,371,000 m`.
- `gerstnerJacobianQ16` models `gerstner_jacobian_q16` in `om/frontier/frontier_gen.om`.
- `filterRoughnessQ16` models `filter_roughness_q16` and Wasm export `filter_multiscale_v128` in `om/frontier/frontier_gen.om`.
- `stepHullCcd` models `step_hull_ccd_q16` (`SolidBoundary = 0` vs `FluidVolume = 1`) in `om/frontier/frontier_gen.om`.
- `wattCbfAdmit` models `check_watt_cbf` (`WATT_CBF_MAX_MW = 80000`, refusal status `81`) in `om/frontier/frontier_gen.om`.

Verification discipline: 0 `sorry`, 0 `native_decide`, standard core axioms only, plus 5 broken-model negative controls.
-/

namespace FrontierGraphicsSafety

/-- 1. Vast-Scale Precision: Q32.32 (`i64`) camera-anchor subtraction preserves exact sub-nanometer
    local offsets at planetary coordinates (`6,371,000 m`). -/
def q32RelOffset (worldQ32 anchorQ32 : Int) : Int :=
  worldQ32 - anchorQ32

theorem q32_cell_rel_exact_roundtrip (anchorQ32 localDeltaQ32 : Int) :
    q32RelOffset (anchorQ32 + localDeltaQ32) anchorQ32 = localDeltaQ32 := by
  unfold q32RelOffset
  omega

/-- Broken-model negative control 1: 500 mm world-space `binary32` quantization (`2147483648` Q32.32 units = 0.5 m)
    collapses two distinct 0.8 mm escapement gear teeth (`3435974` Q32.32 units apart) at `6,371,000 m` (`27363237986304000`). -/
def snap500mmQ32 (worldQ32 : Int) : Int :=
  (worldQ32 / 2147483648) * 2147483648

def brokenF32RelOffset (worldQ32 anchorQ32 : Int) : Int :=
  snap500mmQ32 worldQ32 - snap500mmQ32 anchorQ32

theorem neg_ctrl_f32_collapses_millimeter_gear :
    ∃ anchorQ32 d1 d2 : Int,
      d1 ≠ d2 ∧
      brokenF32RelOffset (anchorQ32 + d1) anchorQ32 =
      brokenF32RelOffset (anchorQ32 + d2) anchorQ32 := by
  refine ⟨27363237986304000, 0, 3435974, ?_, ?_⟩ <;> decide

/-- 2. Caustics & Gerstner Wave Jacobian Non-Folding Invariant (`Q16.16`):
    Total wave steepness `qSum ≤ 65536` guarantees non-negative surface Jacobian `65536 - qSum ≥ 0`. -/
def gerstnerJacobianQ16 (qSum : Int) : Int :=
  65536 - qSum

theorem gerstner_no_fold_crest (qSum : Int) (hSteep : qSum ≤ 65536) :
    0 ≤ gerstnerJacobianQ16 qSum := by
  unfold gerstnerJacobianQ16
  omega

/-- Broken-model negative control 2: admitting steepness up to `90000` folds crests negative. -/
def brokenSteepnessAdmit (qSum : Int) : Bool := decide (qSum ≤ 90000)

theorem neg_ctrl_oversteep_wave_folds :
    ¬ (∀ qSum : Int, brokenSteepnessAdmit qSum = true → 0 ≤ gerstnerJacobianQ16 qSum) := by
  intro h
  have hbad := h 80000 (by decide)
  unfold gerstnerJacobianQ16 at hbad
  omega

/-- 3. Multi-Scale LEAN/Toksvig Roughness Variance Filter Monotonicity & Upper Bound (`Q16.16` `[0, 65536]`):
    Footprint-broadened roughness stays `≥ r0` and `≤ 65536` (`1.0`). -/
def filterRoughnessQ16 (r0 slopeVar : Nat) : Nat :=
  if 65536 ≤ r0 + slopeVar then 65536 else r0 + slopeVar

theorem multiscale_roughness_monotone_bounded (r0 slopeVar : Nat) (hr0 : r0 ≤ 65536) :
    r0 ≤ filterRoughnessQ16 r0 slopeVar ∧ filterRoughnessQ16 r0 slopeVar ≤ 65536 := by
  unfold filterRoughnessQ16
  split <;> omega

/-- Broken-model negative control 3: omitting the `65536` clamp exceeds physical `[0, 1]` roughness. -/
def brokenUnclampedRoughness (r0 slopeVar : Nat) : Nat :=
  r0 + slopeVar

theorem neg_ctrl_unclamped_roughness_overflows :
    ¬ (∀ r0 slopeVar : Nat, r0 ≤ 65536 → brokenUnclampedRoughness r0 slopeVar ≤ 65536) := by
  intro h
  have hbad := h 32768 40000 (by decide)
  unfold brokenUnclampedRoughness at hbad
  omega

/-- 4. Coupled Fluid Buoyancy vs. Solid Tank Floor CCD (`role = 0` SolidBoundary, `role = 1` FluidVolume). -/
def stepHullCcd (y targetY floorY rad role : Int) : Int :=
  if role = 1 then
    targetY
  else
    let minY := floorY + rad
    if y ≥ minY ∧ targetY < minY then minY else targetY

theorem hull_never_tunnels_tank_floor (y targetY floorY rad : Int) (hy : y ≥ floorY + rad) :
    stepHullCcd y targetY floorY rad 0 ≥ floorY + rad := by
  unfold stepHullCcd
  simp only [show (0 : Int) ≠ 1 by decide, ↓reduceIte]
  split
  · exact Int.le_refl _
  · omega

theorem hull_passes_fluid_surface (y targetY floorY rad : Int) :
    stepHullCcd y targetY floorY rad 1 = targetY := by
  simp [stepHullCcd]

/-- Broken-model negative control 4: omitting the solid CCD clamp allows hull penetration below `floorY + rad`. -/
def brokenHullNoCcd (_y targetY _floorY _rad _role : Int) : Int := targetY

theorem neg_ctrl_hull_tunnels_without_ccd :
    ¬ (∀ y targetY floorY rad : Int, y ≥ floorY + rad → brokenHullNoCcd y targetY floorY rad 0 ≥ floorY + rad) := by
  intro h
  have hbad := h 131072 (-65536) 0 32768 (by omega)
  simp [brokenHullNoCcd] at hbad

/-- 5. Frontier Frame Pacer WattCBF Thermal Safety (`cpuMw + gpuMw < 80,000 mW`). -/
def wattCbfAdmit (cpuMw gpuMw : Nat) : Bool := decide (cpuMw + gpuMw < 80000)

theorem watt_cbf_strict_ceiling (cpuMw gpuMw : Nat) (h : wattCbfAdmit cpuMw gpuMw = true) :
    cpuMw + gpuMw < 80000 := by
  unfold wattCbfAdmit at h
  exact of_decide_eq_true h

/-- Broken-model negative control 5: admitting `<= 95,000 mW` breaches the 80 W thermal ceiling. -/
def brokenWattCbfAdmit (cpuMw gpuMw : Nat) : Bool := decide (cpuMw + gpuMw ≤ 95000)

theorem neg_ctrl_watt_cbf_breach :
    ¬ (∀ cpuMw gpuMw : Nat, brokenWattCbfAdmit cpuMw gpuMw = true → cpuMw + gpuMw < 80000) := by
  intro h
  have hbad := h 50000 40000 (by decide)
  omega

#print axioms q32_cell_rel_exact_roundtrip
#print axioms neg_ctrl_f32_collapses_millimeter_gear
#print axioms gerstner_no_fold_crest
#print axioms neg_ctrl_oversteep_wave_folds
#print axioms multiscale_roughness_monotone_bounded
#print axioms neg_ctrl_unclamped_roughness_overflows
#print axioms hull_never_tunnels_tank_floor
#print axioms hull_passes_fluid_surface
#print axioms neg_ctrl_hull_tunnels_without_ccd
#print axioms watt_cbf_strict_ceiling
#print axioms neg_ctrl_watt_cbf_breach

end FrontierGraphicsSafety
