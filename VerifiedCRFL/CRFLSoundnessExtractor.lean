import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

namespace VerifiedCRFL.CRFLSoundnessExtractor

/-- Bagdasaryan unclipped model replacement: one attacker update
`uAdv = m * (θ_bad - θ) - honestSum` makes one FedAvg step land on `θ_bad`.
Even among `m = 10,000` honest clients, `1` unclipped attacker overwrites `θ`
with `θ_bad` in `1` round with `100%` precision. -/
theorem unclipped_single_attacker_replaces_global_model_in_one_round
    (m theta honestSum thetaBad : ℚ) (hm : m ≠ 0) :
    let uAdv := m * (thetaBad - theta) - honestSum
    theta + (uAdv + honestSum) / m = thetaBad := by
  intro uAdv
  dsimp [uAdv]
  field_simp
  ring

/-- Multiplying the one-round residual by the client count `m` cancels the FedAvg
denominator and leaves the zero gap `m * (θ' - θ_bad) = 0`. -/
theorem unclipped_replacement_clears_denominator
    (m theta honestSum thetaBad : ℚ) (hm : m ≠ 0) :
    let uAdv := m * (thetaBad - theta) - honestSum
    m * (theta + (uAdv + honestSum) / m - thetaBad) = 0 := by
  intro uAdv
  dsimp [uAdv]
  field_simp
  ring

/-- With smoothing scale `σ = 0`, the certified radius `(σ / 2) * (qA - qB)` is zero. -/
theorem zero_parameter_smoothing_yields_zero_certified_radius :
    ∀ qA qB : ℚ, ((0 : ℚ) / 2) * (qA - qB) = 0 := by
  intros
  ring

end VerifiedCRFL.CRFLSoundnessExtractor
