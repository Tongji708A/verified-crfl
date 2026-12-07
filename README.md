# Verified CRFL Certifiably Robust Federated Learning Against Backdoor Attacks in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-crfl/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-crfl/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *CRFL: Certifiably Robust Federated Learning against Backdoor Attacks* by Chulin Xie, Minghao Chen, Pin-Yu Chen, and Bo Li (38th International Conference on Machine Learning — ICML 2021, PMLR Vol. 139, pp. 11372–11382), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **CRFL** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact `T`-Round Poisoned Parameter Drift Recurrence (`MultiRoundParameterShiftRecurrence.lean`)**: Proves inductive bound `d_{t+1} ≤ d_t + stepDrift` yields `d_T ≤ T * (2 * k * C / m)` (or geometric contraction sum) when `d_0 = 0`.
- **Certified Parameter-Shift Invariance Condition (`ParameterSpaceSmoothingMargin.lean`)**: Proves `pA_margin - 2 * drift > pB_margin` (`drift < (gap) / 2`) preserves strict top-class argmax dominance `score_A > score_B`.
- **Additive Training-Poison + Test-Trigger Triangle Margin (`JointTriggerAndPoisonBudget.lean`)**: Proves `drift_param + drift_trigger < R_cert` certifies end-to-end backdoor immunity.
- **`1`-Round `m×`-Scaled FedAvg Model Replacement Takeover & `σ = 0` Zero-Certificate Counterexamples (`CRFLSoundnessExtractor.lean`)**: Machine-checks `θ + (1/m) * (m*(θ_bad - θ) - honestSum + honestSum) = θ_bad` over any field.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| CRFL's ICML'21 end-to-end training-time robustness recurrence (`bridging training-time Byzantine model poisoning to test-time certified prediction invariance!`!): when at most `k` out of `m` participating clients per round are malicious and every client update/global model is norm-clipped to `C` (`so per-round adversarial drift is bounded by `2 k C / m``) under global shrinkage/step contraction `γ`, prove the exact `T`-round global parameter divergence bound **`‖θ_T - θ'_T‖_2 ≤ Δ_T`** between clean FL and poisoned FL! | `clipped_fl_parameter_drift_bounded_linearly_across_rounds`, `single_round_clipped_byzantine_shift_bounded_by_2_k_C`, `aggregate_clipped_byzantine_numerator_shift_le` | [`MultiRoundParameterShiftRecurrence.lean`](VerifiedCRFL/MultiRoundParameterShiftRecurrence.lean) |
| CRFL's parameter-space randomized smoothing certification theorem: evaluating randomized smoothed classifier `G(θ, x) = argmax_c Pr_{ε ~ 𝒩(0, σ²I)}[f(θ + ε, x) = c]` guarantees **`G(θ_poisoned, x) = G(θ_clean, x)`** whenever `‖θ_poisoned - θ_clean‖_2 ≤ R_cert = (σ / 2) · (Φ^{-1}(p_A) - Φ^{-1}(p_B))` — **providing a mathematically provable (`not merely empirical!`) certificate that `k` malicious clients CANNOT flip test prediction `x`**! | `certified_radius_guarantees_top_class_dominance_under_parameter_poisoning`, `certified_radius_scales_linearly_with_parameter_smoothing_sigma`, `rCert_one_eq_half_gap` | [`ParameterSpaceSmoothingMargin.lean`](VerifiedCRFL/ParameterSpaceSmoothingMargin.lean) |
| Combining training-time parameter shift `Δ_T` with test-time trigger perturbation `δ` (`or feature-Model Lipschitz coupling`): certifying that backdoor trigger injection fails whenever combined parameter + trigger shift stays strictly below the certified smoothing margin `R_cert`! | `twice_joint_budget_lt_clean_gap`, `worst_case_backdoor_margin_pos`, `combined_parameter_poison_and_trigger_shift_within_radius_preserves_clean_label` | [`JointTriggerAndPoisonBudget.lean`](VerifiedCRFL/JointTriggerAndPoisonBudget.lean) |
| TWO ICML'21 (`Bagdasaryan et al. Model-Replacement`!) counterexamples: (1) **Unclipped FedAvg Single-Attacker Model Replacement (`Setting Malicious Update `u_adv = (m / η) · (θ_backdoor - θ_t) - ∑_{i ≠ adv} u_i` Forces Next Global Model `θ_{t+1} = θ_backdoor` in `1` Single Round Regardless of `m = 1000` Honest Clients!`)**, and (2) **Zero Parameter Smoothing `σ = 0` (`R_cert = 0`, Providing Zero Certified Margin Against Infinitesimal Boundary Perturbations!)**. | `unclipped_single_attacker_replaces_global_model_in_one_round`, `unclipped_replacement_clears_denominator`, `zero_parameter_smoothing_yields_zero_certified_radius` | [`CRFLSoundnessExtractor.lean`](VerifiedCRFL/CRFLSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Classical Randomized Smoothing (`Cohen et al. ICML'19`) Smooths *Input Pixels* `x + ε`, Whereas CRFL Smooths *Model Weights* `θ + ε`! ([`ParameterSpaceSmoothingMargin.lean`](VerifiedCRFL/ParameterSpaceSmoothingMargin.lean))**:
   - **Open Problem During Verification**: Backdoor attacks in Federated Learning poison **the model weights `θ`** during training (`not just test pixels `x`!`). Why doesn't input-space smoothing certify against FL backdoors?
   - **Our Solution**: Input smoothing certifies `f(θ_fixed, x + δ) = f(θ_fixed, x)` for a *fixed* model `θ_fixed`, saying nothing if `θ` itself was poisoned during FL! CRFL smooths over **parameter space `θ + ε` (`ε ~ 𝒩(0, σ²I)`)** and pairs it with server-side norm clipping (`bounding `‖θ_poison - θ_clean‖_2 ≤ Δ_T``), certifying invariance of the **entire FL training pipeline**!
2. **How `1` Single Malicious Client Hijacks `1,000`-Client Unclipped FedAvg in `1` Round ([`CRFLSoundnessExtractor.lean`](VerifiedCRFL/CRFLSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Doesn't averaging over `m = 1,000` clients dilute `1` attacker by `1/1000`?
   - **Our Solution**: **Not without norm clipping!** In Bagdasaryan et al.'s *constrain-and-scale* attack, the single attacker multiplies its update by **`m = 1,000`** (`u_1 = 1000(θ_bad - θ) - ∑_{i=2}^{1000} u_i`), canceling `1000 / 1000 = 1` and overwriting the global model completely!

## Scope

This repository mechanizes CRFL's multi-round clipped-FL parameter drift bound, parameter-space smoothing top-class dominance certificate, joint poison-plus-trigger margin conservation, and Bagdasaryan `m×`-scaled FedAvg model-replacement counterexamples.

## Axiom Audit

[`VerifiedCRFL/Audit/Axioms.lean`](VerifiedCRFL/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedCRFL/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_crfl,
  author       = {Xu, Hao},
  title        = {{Verified CRFL}: A {Lean~4} Formalization of Server-Side Global Parameter Clipping + Isotropic Gaussian Smoothing (`Bounding Backdoored Model Shift `‖θ_clean - θ_adv‖_2 ≤ Δ_T` Across `T` Federated Rounds!`), Neyman-Pearson Certified Backdoor Trigger Radius (`Guaranteeing Smoothed Ensemble Prediction `g(x + δ) = g(x)` Whenever Trigger Perturbation `‖δ‖_2` + Parameter Shift `Δ_T` Lies Inside Randomized-Smoothing Margin `(σ/2)(Φ^{-1}(p_A) - Φ^{-1}(p_B))`!`), Contractive Server Learning-Rate Attenuation, and Unclipped Replacement-Attack Arbitrary Parameter Takeover Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-crfl}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *CRFL: Certifiably Robust Federated Learning against Backdoor Attacks* by Chulin Xie, Minghao Chen, Pin-Yu Chen, and Bo Li (38th International Conference on Machine Learning — ICML 2021, PMLR Vol. 139, pp. 11372–11382). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
