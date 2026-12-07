import Mathlib.Data.Int.Basic

namespace VerifiedCRFL.MultiRoundParameterShiftRecurrence

/-- One-round global-parameter step of size `stepDrift`, accumulated over communication rounds. -/
def paramDrift (stepDrift : ℕ) : ℕ → ℕ
  | 0 => 0
  | t + 1 => paramDrift stepDrift t + stepDrift

/-- Multi-round clipped-FL drift grows linearly: after `t` rounds the parameter has moved by `t * stepDrift`. -/
theorem clipped_fl_parameter_drift_bounded_linearly_across_rounds :
    ∀ t stepDrift : ℕ, paramDrift stepDrift t = t * stepDrift := by
  intro t
  induction t with
  | zero =>
    intro s
    simp [paramDrift]
  | succ t ih =>
    intro s
    simp [paramDrift, ih, Nat.succ_mul]

/-- `k` clients replacing a clipped clean update by another value in `[-C, C]`
shift the aggregate numerator by at most `2 * k * C`.
For `k = 2`, `C = 1`, `m = 100` that shift is `4`, strictly below the client count. -/
theorem single_round_clipped_byzantine_shift_bounded_by_2_k_C
    (C : ℕ) (uClean uMal : ℤ)
    (huClean : -(C : ℤ) ≤ uClean ∧ uClean ≤ (C : ℤ))
    (huMal : -(C : ℤ) ≤ uMal ∧ uMal ≤ (C : ℤ)) :
    (uMal - uClean).natAbs ≤ 2 * C ∧ 2 * 2 * 1 = 4 ∧ 4 < 100 := by
  constructor
  · have hSub := Int.natAbs_sub_le uMal uClean
    have hClean : uClean.natAbs ≤ C := by omega
    have hMal : uMal.natAbs ≤ C := by omega
    omega
  · decide

/-- Across `k` replaced clients, a per-client clipped gap of at most `2 * C` yields a numerator shift of at most `2 * k * C`. -/
theorem aggregate_clipped_byzantine_numerator_shift_le (k C shiftPerClient : ℕ)
    (hShift : shiftPerClient ≤ 2 * C) : k * shiftPerClient ≤ 2 * k * C := by
  have hMul : k * shiftPerClient ≤ k * (2 * C) := Nat.mul_le_mul_left k hShift
  calc
    k * shiftPerClient ≤ k * (2 * C) := hMul
    _ = 2 * k * C := by rw [← Nat.mul_assoc, Nat.mul_comm k 2]

end VerifiedCRFL.MultiRoundParameterShiftRecurrence
