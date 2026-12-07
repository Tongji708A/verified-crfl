import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace VerifiedCRFL.ParameterSpaceSmoothingMargin

/-- Certified radius in inverse-Gaussian-CDF quantile space: half the gap between
the top-class quantile `qA` and the runner-up quantile `qB`, scaled by the
parameter-space smoothing width `sigma`. -/
def rCert (sigma qA qB : ℚ) : ℚ := (sigma / 2) * (qA - qB)

/-- A parameter shift strictly inside the half-gap `(qA - qB) / 2` cannot swap
the top class and the runner-up. Each class quantile moves by at most `deltaParam`,
so the poisoned top quantile stays above the poisoned runner-up quantile. -/
theorem certified_radius_guarantees_top_class_dominance_under_parameter_poisoning
    (qA qB qA_adv qB_adv deltaParam : ℚ)
    (hDelta : deltaParam < (qA - qB) / 2)
    (hA : qA_adv ≥ qA - deltaParam)
    (hB : qB_adv ≤ qB + deltaParam) :
    qB_adv < qA_adv := by
  linarith

/-- Widening the parameter-space smoothing scale strictly increases the certified
radius whenever the clean top-class quantile is strictly above the runner-up. -/
theorem certified_radius_scales_linearly_with_parameter_smoothing_sigma
    (qA qB s1 s2 : ℚ)
    (hGap : qA > qB)
    (hPos : 0 < s1)
    (hScale : s1 < s2) :
    rCert s1 qA qB < rCert s2 qA qB := by
  unfold rCert
  suffices hChain :
      0 < (s1 / 2) * (qA - qB) ∧
        (s1 / 2) * (qA - qB) < (s2 / 2) * (qA - qB) by
    exact hChain.2
  refine ⟨?_, ?_⟩
  · nlinarith [hPos, hGap]
  · nlinarith [hGap, hScale]

/-- Unit smoothing width recovers the half-gap certified radius `(qA - qB) / 2`. -/
theorem rCert_one_eq_half_gap (qA qB : ℚ) :
    rCert 1 qA qB = (qA - qB) / 2 := by
  unfold rCert
  ring

end VerifiedCRFL.ParameterSpaceSmoothingMargin
