module

public import Mathlib.Analysis.Calculus.Deriv.Polynomial
public import Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts
public import Mathlib.Analysis.SpecialFunctions.ExpDeriv
public import Mathlib.Analysis.SpecialFunctions.Pow.Continuity
public import Mathlib.Topology.Instances.ENNReal.Lemmas
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring

/-!
# Online loss under a change of coordinates

Histories are stored in reverse time order. The first label is free, and
`H` specifies the allowed numbers of subsequent predictions. All scales,
labels and exponents are real. The minimax value may be infinite.
-/

@[expose] public section
noncomputable section
open scoped ENNReal Topology
open Set Filter
namespace ExpTraces

abbrev Point := Icc (0 : ℝ) 1
abbrev ClassOfTargets := Set (Point → ℝ)
abbrev History := List (Point × ℝ)
abbrev Learner := History → Point → ℝ

def loss (p : ℝ) (A : Learner) (f : Point → ℝ) : History → List Point → ℝ≥0∞
  | _, [] => 0
  | hist, x :: xs =>
    ENNReal.ofReal (|A hist x - f x| ^ p) + loss p A f ((x, f x) :: hist) xs

def risk (p : ℝ) (H : Set ℕ) (C : ClassOfTargets) (A : Learner) : ℝ≥0∞ :=
  ⨆ f ∈ C, ⨆ x : Point, ⨆ xs : List Point, ⨆ _ : xs.length ∈ H, loss p A f [(x, f x)] xs

def opt (p : ℝ) (H : Set ℕ) (C : ClassOfTargets) : ℝ≥0∞ :=
  ⨅ A : Learner, risk p H C A

def transform (τ : Point → Point) (c : ℝ) (hist : History) : History :=
  hist.map (fun xy => (τ xy.1, c * xy.2))

def simulate (τ : Point → Point) (c : ℝ) (A : Learner) : Learner :=
  fun hist x => A (transform τ c hist) (τ x) / c

/-- Exact agreement is required only on the queried inputs. -/
theorem loss_transform (p : ℝ) (τ : Point → Point) {c : ℝ} (hc : 0 < c)
    (A : Learner) (f g : Point → ℝ) (hist : History) (xs : List Point)
    (hm : ∀ x ∈ xs, g (τ x) = c * f x) :
    ENNReal.ofReal (c ^ p) * loss p (simulate τ c A) f hist xs =
      loss p A g (transform τ c hist) (xs.map τ) := by
  induction xs generalizing hist with
  | nil => simp [loss]
  | cons x xs ih =>
    have hx := hm x (by simp)
    have ht : ∀ y ∈ xs, g (τ y) = c * f y := fun y hy => hm y (by simp [hy])
    rw [List.map_cons, loss, loss, mul_add, ih _ ht, hx]
    congr 1
    rw [← ENNReal.ofReal_mul (Real.rpow_nonneg hc.le _),
        ← Real.mul_rpow hc.le (abs_nonneg _)]
    have he : c * (simulate τ c A hist x - f x) = A (transform τ c hist) (τ x) - c * f x := by
      unfold simulate
      rw [mul_sub, mul_div_cancel₀ _ hc.ne']
    rw [← he, abs_mul, abs_of_pos hc]

def Copies (C D : ClassOfTargets) (c : ℝ) (τ : Point → Point) : Prop :=
  ∀ f ∈ C, ∀ us : List Point, ∃ g ∈ D, ∀ x ∈ us, g (τ x) = c * f x

theorem opt_transfer (p : ℝ) (H : Set ℕ) {C D : ClassOfTargets}
    {c : ℝ} (hc : 0 < c) {τ : Point → Point} (h : Copies C D c τ) :
    ENNReal.ofReal (c ^ p) * opt p H C ≤ opt p H D := by
  refine le_iInf fun A => ?_
  apply le_trans (mul_le_mul_right (iInf_le (risk p H C) (simulate τ c A)) _)
  unfold risk
  simp only [ENNReal.mul_iSup]
  refine iSup_le fun f => iSup_le fun hf => iSup_le fun x => iSup_le fun xs =>
    iSup_le fun hn => ?_
  obtain ⟨g, hg, hm⟩ := h f hf (x :: xs)
  have hx := hm x (by simp)
  rw [loss_transform p τ hc A f g _ xs (fun y hy => hm y (by simp [hy]))]
  refine le_iSup_of_le g <| le_iSup_of_le hg <| le_iSup_of_le (τ x) <|
    le_iSup_of_le (xs.map τ) <| le_iSup_of_le (show (xs.map τ).length ∈ H by simpa using hn) ?_
  rw [hx]
  exact le_rfl

theorem opt_mono (p : ℝ) (H : Set ℕ) {C D : ClassOfTargets} (h : C ⊆ D) :
    opt p H C ≤ opt p H D := by
  have h1 : Copies C D 1 id :=
    fun f hf _ => ⟨f, h hf, fun _ _ => by simp⟩
  simpa using opt_transfer p H one_pos h1

/-- Taking a limit works even if the class has infinite worst-case loss. -/
theorem opt_limit (p : ℝ) (H : Set ℕ) {C D : ClassOfTargets}
    (h : ∀ t : ℝ, 0 < t → ∃ τ, Copies C D (Real.exp (-t)) τ) :
    opt p H C ≤ opt p H D := by
  have h₀ : Tendsto (fun t : ℝ => Real.exp (-t)) (𝓝[>] 0) (𝓝 1) := by
    simpa [Function.comp_def] using! (Real.continuous_exp.comp continuous_neg).continuousWithinAt
      (x := (0 : ℝ)) (s := Ioi 0) |>.tendsto
  have h₁ : Tendsto (fun t : ℝ => ENNReal.ofReal (Real.exp (-t) ^ p)) (𝓝[>] 0) (𝓝 1) := by
    simpa using ENNReal.tendsto_ofReal (h₀.rpow_const (p := p) (Or.inl one_ne_zero))
  have h₂ := ENNReal.Tendsto.mul_const (b := opt p H C) h₁ (Or.inl one_ne_zero)
  rw [one_mul] at h₂
  refine le_of_tendsto h₂ ?_
  filter_upwards [self_mem_nhdsWithin] with t ht
  obtain ⟨τ, ht'⟩ := h t ht
  exact opt_transfer p H (Real.exp_pos _) ht'

/-! ## A normalized exponential map of the unit interval -/

open Real Polynomial MeasureTheory

def phi (t x : ℝ) : ℝ := (exp (t * x) - 1) / (exp t - 1)
def weight (t x : ℝ) : ℝ := exp (t * x) * t / (exp t - 1)

lemma denom (t : ℝ) : t ≤ exp t - 1 := by linarith [Real.add_one_le_exp t]

lemma phi_deriv (t x : ℝ) : HasDerivAt (phi t) (weight t x) x := by
  unfold phi weight
  simpa using!
    ((((hasDerivAt_id' x).const_mul t).exp.sub_const 1).div_const (exp t - 1))

lemma phi_cont (t : ℝ) : Continuous (phi t) :=
  continuous_iff_continuousAt.mpr fun x => (phi_deriv t x).continuousAt

lemma weight_cont (t : ℝ) : Continuous (weight t) :=
  ((Real.continuous_exp.comp (continuous_const.mul continuous_id')).mul
    continuous_const).div_const _

lemma phi_zero (t : ℝ) : phi t 0 = 0 := by simp [phi]

lemma phi_one {t : ℝ} (ht : 0 < t) : phi t 1 = 1 := by
  simp [phi, (ht.trans_le (denom t)).ne']

lemma phi_mem {t : ℝ} (ht : 0 < t) {x : ℝ} (hx : x ∈ Icc (0 : ℝ) 1) :
    phi t x ∈ Icc (0 : ℝ) 1 := by
  have hD := ht.trans_le (denom t)
  exact ⟨div_nonneg (sub_nonneg.mpr (Real.one_le_exp (mul_nonneg ht.le hx.1))) hD.le,
    (div_le_one hD).mpr (sub_le_sub
      (Real.exp_le_exp.mpr (mul_le_of_le_one_right ht.le hx.2)) le_rfl)⟩

lemma inverse_exists {t : ℝ} (ht : 0 < t) :
    ∃ τ : Point → Point, ∀ x, phi t (τ x) = (x : ℝ) := by
  have h : ∀ x : Point, ∃ y : Point, phi t y = (x : ℝ) := by
    intro x
    have hx : (x : ℝ) ∈ Icc (phi t 0) (phi t 1) := by
      rw [phi_zero, phi_one ht]
      exact x.property
    obtain ⟨y, hy, hxy⟩ := intermediate_value_Icc zero_le_one
      (phi_cont t).continuousOn hx
    exact ⟨⟨y,hy⟩, hxy⟩
  exact Classical.axiomOfChoice h

lemma weight_pos {t : ℝ} (ht : 0 < t) (x : ℝ) : 0 < weight t x :=
  div_pos (mul_pos (exp_pos _) ht) (ht.trans_le (denom _))

lemma scaled_weight {t : ℝ} (ht : 0 < t) {x : ℝ} (hx : x ∈ Icc (0 : ℝ) 1) :
    exp (-t) * weight t x ≤ 1 := by
  unfold weight
  rw [← mul_div_assoc, ← mul_assoc, ← Real.exp_add, div_le_one (ht.trans_le (denom _))]
  have htx := mul_le_of_le_one_right ht.le hx.2
  have he : exp (-t + t * x) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
  exact (mul_le_of_le_one_left ht.le he).trans (denom _)

/-! ## The polynomial and exponential targets, with their actual derivative budgets -/

/-- `none` is the uniform derivative bound. Only applied to smooth functions. -/
def Budget (q : Option ℝ) (f : ℝ → ℝ) : Prop :=
  match q with
  | none => ∀ x ∈ Icc (0 : ℝ) 1, |deriv f x| ≤ 1
  | some r => (∫ x in (0 : ℝ)..1, |deriv f x| ^ r) ≤ 1

def Valid (q : Option ℝ) : Prop := ∀ r, q = some r → 1 ≤ r

def polys (q : Option ℝ) : ClassOfTargets :=
  {f | ∃ R : ℝ[X], Budget q (fun x => R.eval x) ∧ ∀ x : Point, f x = R.eval (x : ℝ)}

def IsExpSum (g : ℝ → ℝ) : Prop :=
  ∃ (n : ℕ) (b rates : ℕ → ℝ), ∀ x : ℝ,
    g x = ∑ k ∈ Finset.range n, b k * exp (rates k * x)

def sums (q : Option ℝ) : ClassOfTargets :=
  {g | ∃ G : ℝ → ℝ, IsExpSum G ∧ Budget q G ∧ ∀ x : Point, g x = G x}

def liftPoly (t : ℝ) (R : ℝ[X]) (x : ℝ) : ℝ := exp (-t) * R.eval (phi t x)

theorem lift_is_sum (t : ℝ) (R : ℝ[X]) : IsExpSum (liftPoly t R) := by
  let Q : ℝ[X] := C (exp (-t)) * R.comp ((X - 1) * C (exp t - 1)⁻¹)
  refine ⟨Q.natDegree + 1, Q.coeff, fun k => (k : ℝ) * t, fun x => ?_⟩
  have h : liftPoly t R x = Q.eval (exp (t * x)) := by
    simp [Q, liftPoly, phi, eval_comp, div_eq_mul_inv]
  rw [h, Polynomial.eval_eq_sum_range]
  apply Finset.sum_congr rfl
  intro k _
  rw [mul_assoc (k : ℝ), Real.exp_nat_mul]

lemma lift_deriv (t : ℝ) (R : ℝ[X]) (x : ℝ) :
    deriv (liftPoly t R) x =
      R.derivative.eval (phi t x) * (exp (-t) * weight t x) := by
  have h := (((R.hasDerivAt (phi t x)).comp x (phi_deriv t x)).const_mul (exp (-t))).deriv
  unfold liftPoly
  rw [show deriv (fun u => exp (-t) * R.eval (phi t u)) x =
      exp (-t) * (R.derivative.eval (phi t x) * weight t x) from h]
  ring

lemma scale_power {t : ℝ} (ht : 0 < t) {x : ℝ} (hx : x ∈ Icc (0 : ℝ) 1)
    {r : ℝ} (hr : 1 ≤ r) :
    (exp (-t) * weight t x) ^ r ≤ weight t x := by
  have hw := (weight_pos ht x).le
  exact (Real.rpow_le_self_of_le_one (mul_nonneg (exp_pos _).le hw)
    (scaled_weight ht hx) hr).trans
      (mul_le_of_le_one_left hw (Real.exp_le_one_iff.mpr (neg_nonpos.mpr ht.le)))

/-- The change of variables uses the full Jacobian, also at r = 1. -/
theorem lift_action {t : ℝ} (ht : 0 < t) (R : ℝ[X]) {r : ℝ} (hr : 1 ≤ r) :
    (∫ x in (0 : ℝ)..1, |deriv (liftPoly t R) x| ^ r) ≤
    (∫ x in (0 : ℝ)..1, |deriv (fun u => R.eval u) x| ^ r) := by
  let F := fun u : ℝ => |R.derivative.eval u| ^ r
  have hr0 : 0 ≤ r := zero_le_one.trans hr
  have hc : Continuous (fun x : ℝ => R.derivative.eval x) :=
    continuous_iff_continuousAt.mpr fun x => (R.derivative.hasDerivAt x).continuousAt
  have hF : Continuous F := hc.abs.rpow_const fun _ => Or.inr hr0
  have hG : Continuous (fun x => |deriv (liftPoly t R) x| ^ r) := by
    simp only [lift_deriv]
    exact ((hc.comp (phi_cont t)).mul (continuous_const.mul (weight_cont t))).abs.rpow_const
      fun _ => Or.inr hr0
  have he := intervalIntegral.integral_comp_mul_deriv (a := (0 : ℝ)) (b := 1)
    (fun x _ => phi_deriv t x) (weight_cont t).continuousOn hF
  rw [phi_zero, phi_one ht] at he
  simp only [Polynomial.deriv]
  change _ ≤ ∫ u in (0 : ℝ)..1, F u
  rw [← he]
  refine intervalIntegral.integral_mono_on zero_le_one (hG.intervalIntegrable _ _)
    (((hF.comp (phi_cont t)).mul (weight_cont t)).intervalIntegrable _ _) ?_
  intro x hx
  have hn := mul_nonneg (exp_pos (-t)).le (weight_pos ht x).le
  rw [lift_deriv, abs_mul, abs_of_nonneg hn, Real.mul_rpow (abs_nonneg _) hn]
  exact mul_le_mul_of_nonneg_left (scale_power ht hx hr) (Real.rpow_nonneg (abs_nonneg _) _)

theorem lift_budget {t : ℝ} (ht : 0 < t) (R : ℝ[X]) {q : Option ℝ} (hq : Valid q)
    (h : Budget q (fun u => R.eval u)) : Budget q (liftPoly t R) := by
  cases q with
  | some r => exact (lift_action ht R (hq r rfl)).trans h
  | none =>
    simp only [Budget, Polynomial.deriv] at h
    intro x hx
    have hn := mul_nonneg (exp_pos (-t)).le (weight_pos ht x).le
    rw [lift_deriv, abs_mul, abs_of_nonneg hn]
    exact (mul_le_of_le_one_left hn (h _ (phi_mem ht hx))).trans (scaled_weight ht hx)

/-- Each transformed polynomial gives one witness for *all* query lists. -/
theorem poly_copies {t : ℝ} (ht : 0 < t) {q : Option ℝ} (hq : Valid q) :
    ∃ τ, Copies (polys q) (sums q) (exp (-t)) τ := by
  obtain ⟨τ, hτ⟩ := inverse_exists ht
  refine ⟨τ, ?_⟩
  rintro f ⟨R, hR, hf⟩ us
  refine ⟨fun x => liftPoly t R x, ⟨liftPoly t R, lift_is_sum t R,
    lift_budget ht R hq hR, fun _ => rfl⟩, ?_⟩
  intro x _
  simp only [liftPoly, hτ x, hf x]

/-- Unconditional minimax comparison for exponential sums versus polynomials.
Take H = Set.univ for the original game, or a singleton for a fixed horizon. -/
theorem polynomial_le_exponential (p : ℝ) (H : Set ℕ) {q : Option ℝ} (hq : Valid q) :
    opt p H (polys q) ≤ opt p H (sums q) :=
  opt_limit p H fun _ ht => poly_copies ht hq

/-- The full absolutely continuous class, expressed by primitives of
integrable densities. At infinity a bounded representative can be chosen. -/
def full (q : Option ℝ) : ClassOfTargets :=
  {f | ∃ (b : ℝ) (d : ℝ → ℝ), IntervalIntegrable d volume 0 1 ∧
    (match q with
     | none => ∀ x ∈ Icc (0 : ℝ) 1, |d x| ≤ 1
     | some r => IntervalIntegrable (fun x => |d x| ^ r) volume 0 1 ∧
         (∫ x in (0 : ℝ)..1, |d x| ^ r) ≤ 1) ∧
    ∀ x : Point, f x = b + ∫ u in (0 : ℝ)..(x : ℝ), d u}

lemma exp_sum_smooth {G : ℝ → ℝ} (hs : IsExpSum G) :
    (∀ x, HasDerivAt G (deriv G x) x) ∧ Continuous (deriv G) := by
  obtain ⟨n, b, rates, hG⟩ := hs
  let d := fun x : ℝ => ∑ k ∈ Finset.range n, b k * (exp (rates k * x) * rates k)
  have hd : ∀ x, HasDerivAt G (d x) x := by
    intro x
    rw [funext hG]
    refine HasDerivAt.fun_sum (A := fun k u => b k * exp (rates k * u))
      (A' := fun k => b k * (exp (rates k * x) * rates k)) ?_
    intro k _
    simpa using (((hasDerivAt_id' x).const_mul (rates k)).exp.const_mul (b k))
  have he : deriv G = d := funext fun x => (hd x).deriv
  rw [he]
  refine ⟨hd, continuous_finsetSum _ fun k _ => ?_⟩
  exact continuous_const.mul
    ((Real.continuous_exp.comp (continuous_const.mul continuous_id')).mul continuous_const)

theorem sums_subset {q : Option ℝ} (hq : Valid q) : sums q ⊆ full q := by
  rintro g ⟨G, hs, hb, hg⟩
  obtain ⟨hd, hc⟩ := exp_sum_smooth hs
  refine ⟨G 0, deriv G, hc.intervalIntegrable _ _, ?_, ?_⟩
  · cases q with
    | none => exact hb
    | some r =>
      have hr : 0 ≤ r := zero_le_one.trans (hq r rfl)
      exact ⟨(hc.abs.rpow_const (p := r) (fun _ => Or.inr hr)).intervalIntegrable _ _, hb⟩
  · intro x
    rw [hg, intervalIntegral.integral_eq_sub_of_hasDerivAt (fun y _ => hd y)
      (hc.intervalIntegrable _ _)]
    ring

/-- The unconditional comparison in the exact game. -/
theorem sandwich (p : ℝ) (H : Set ℕ) {q : Option ℝ} (hq : Valid q) :
    opt p H (polys q) ≤ opt p H (sums q) ∧ opt p H (sums q) ≤ opt p H (full q) :=
  ⟨polynomial_le_exponential p H hq, opt_mono p H (sums_subset hq)⟩

/-- The polynomial benchmark is the sole external mathematical input here.
It is a hypothesis, discharged on paper by Bernstein interpolation. -/
theorem minimax_eq (p : ℝ) (H : Set ℕ) {q : Option ℝ} (hq : Valid q)
    (benchmark : opt p H (full q) ≤ opt p H (polys q)) :
    opt p H (sums q) = opt p H (full q) :=
  le_antisymm (sandwich p H hq).2 (benchmark.trans (sandwich p H hq).1)

/-- An equivalent route to the conclusion uses only the scaled interpolation
property from the paper, with no external hypothesis about game values. -/
theorem minimax_of_interpolation (p : ℝ) (H : Set ℕ) {q : Option ℝ} (hq : Valid q)
    (interp : ∀ c : ℝ, 0 < c → c < 1 → Copies (full q) (polys q) c id) :
    opt p H (sums q) = opt p H (full q) := by
  apply minimax_eq p H hq
  apply opt_limit
  intro t ht
  exact ⟨id, interp _ (exp_pos _) (Real.exp_lt_one_iff.mpr (neg_neg_of_pos ht))⟩

end ExpTraces
