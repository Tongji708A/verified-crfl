import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.Linarith

namespace VerifiedCRFL.JointTriggerAndPoisonBudget

/-- Twice the joint poison-plus-trigger budget sits strictly below the clean
margin gap whenever that budget is strictly inside half the gap. -/
theorem twice_joint_budget_lt_clean_gap
    (qA qB dParam dTrig : ℚ)
    (hBudget : dParam + dTrig < (qA - qB) / 2) :
    2 * (dParam + dTrig) < qA - qB := by
  linarith

/-- After a parameter shift of size at most `dParam` and a trigger shift of size
at most `dTrig`, the worst-case backdoored margin stays strictly positive when
the joint budget is inside half the clean gap. -/
theorem worst_case_backdoor_margin_pos
    (qA qB dParam dTrig : ℚ)
    (hBudget : dParam + dTrig < (qA - qB) / 2) :
    0 < (qA - dParam - dTrig) - (qB + dParam + dTrig) := by
  linarith

/-- End-to-end backdoor immunity under combined training poisoning and test-time
trigger perturbation. A parameter shift drops each class quantile by at most
`dParam`, and a trigger `δ` drops each class quantile by at most `dTrig`. When
the joint budget is strictly inside half the clean margin gap,
`dParam + dTrig < (qA - qB) / 2`, the backdoored runner-up quantile stays
strictly below the backdoored top-class quantile, so the clean label is preserved. -/
theorem combined_parameter_poison_and_trigger_shift_within_radius_preserves_clean_label
    (qA qB qA_backdoor qB_backdoor dParam dTrig : ℚ)
    (hGap : qA - qB > 0)
    (hA : qA_backdoor ≥ qA - dParam - dTrig)
    (hB : qB_backdoor ≤ qB + dParam + dTrig)
    (hBudget : dParam + dTrig < (qA - qB) / 2) :
    qB_backdoor < qA_backdoor := by
  have hMargin :
      0 < (qA - dParam - dTrig) - (qB + dParam + dTrig) :=
    worst_case_backdoor_margin_pos qA qB dParam dTrig hBudget
  have hPack : qA - qB > 0 ∧ qB_backdoor < qA_backdoor := by
    refine ⟨hGap, ?_⟩
    linarith [hA, hB, hMargin]
  exact hPack.2

end VerifiedCRFL.JointTriggerAndPoisonBudget
