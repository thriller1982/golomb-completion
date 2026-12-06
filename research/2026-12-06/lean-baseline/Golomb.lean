import Golomb.VerifiedBank
import Golomb.Coverage

namespace Golomb

private theorem completion_of_verified_inputs
    (checked : bases.all baseCheck = true)
    (a : List Nat) (origin : 0 ∈ a) (mem : a ∈ shapes) (t : Nat)
    (fits : ∀ x ∈ a, x + t < 64) :
    ∃ f, IsPartition f ∧ a.map (· + t) ∈ f := by
  have small : t < 64 := by simpa using fits 0 origin
  obtain ⟨b, hb, ha⟩ := List.mem_map.mp mem
  change b.head! = a at ha
  have hfit : b.head!.all (fun x => decide (x+t < 64)) = true := by
    rw [ha]; exact List.all_eq_true.mpr fun x hx => decide_eq_true (fits x hx)
  have hbase := List.all_eq_true.mp checked b hb
  have hmove := List.all_eq_true.mp hbase t (List.mem_range.mpr small)
  simp only [hfit, Bool.not_true, Bool.false_or] at hmove
  refine ⟨move b t, familyCheck_sound hmove, ?_⟩
  have ha' : a ∈ b := by
    cases b with
    | nil => have hl := (familyCheck_sound hmove).1; simp [move] at hl
    | cons x xs => change x = a at ha; rw [← ha]; exact List.mem_cons_self _ _
  have hm := List.mem_map.mpr (⟨a, ha', List.map_congr_left (fun x hx => Nat.mod_eq_of_lt (fits x hx))⟩ :
    ∃ z ∈ b, List.map (fun x => (x+t)%64) z = a.map (· + t))
  exact hm

/-- Every normalized eight-mark ruler of span at most 36, at every placement
    fitting in [0,63], belongs to a partition into eight eight-mark rulers. -/
theorem short_ruler_completion (a : List Nat) (sub : a.Sublist (List.range 37))
    (origin : 0 ∈ a) (ruler : IsRuler a) (t : Nat)
    (fits : ∀ x ∈ a, x + t < 64) :
    ∃ f, IsPartition f ∧ a.map (· + t) ∈ f := by
  apply completion_of_verified_inputs verified_bases a origin _ t fits
  cases a with
  | nil => simp at origin
  | cons x xs =>
    have zero : x = 0 := by
      rcases List.mem_cons.mp origin with h | h
      · exact h.symm
      · have bad := (List.pairwise_cons.mp ((List.pairwise_lt_range 37).sublist sub)).1 0 h
        exact (Nat.not_lt_zero _ bad).elim
    subst x
    have len : xs.length = 7 := by have h := ruler.1; simp at h; omega
    simpa [coverageAccept] using walk0_sound sub len ruler.2.2 verified_coverage

#print axioms short_ruler_completion

end Golomb
