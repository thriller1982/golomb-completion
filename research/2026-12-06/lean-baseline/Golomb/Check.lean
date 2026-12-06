import Golomb.Core

namespace Golomb

/-- Encode a list of distinct naturals by its bits. A repeated value gives none. -/
def pack : List Nat → Option Nat
  | [] => some 0
  | x :: xs => do
    let m ← pack xs
    if m.testBit x then none else some (m ||| (1 <<< x))

private theorem pack_spec {xs : List Nat} {m : Nat} (h : pack xs = some m) :
    xs.Nodup ∧ ∀ i, xs.count i = (m.testBit i).toNat := by
  induction xs generalizing m with
  | nil => simp [pack] at h; subst m; simp
  | cons x xs ih =>
    simp only [pack] at h
    cases hp : pack xs with
    | none => simp [hp] at h
    | some b =>
      by_cases hb : b.testBit x = true
      · simp [hp, hb] at h
      · simp [hp, hb] at h
        subst m
        obtain ⟨nd, cnt⟩ := ih hp
        have absent : x ∉ xs := List.count_eq_zero.mp (by simpa [hb] using cnt x)
        refine ⟨List.nodup_cons.mpr ⟨absent, nd⟩, fun i => ?_⟩
        by_cases eq : i = x
        · subst i
          simp [cnt, hb, Nat.shiftLeft_eq, Nat.testBit_two_pow]
        · simp [List.count_cons_of_ne eq, cnt, Nat.shiftLeft_eq, Nat.testBit_two_pow, Ne.symm eq]

def rowCheck (r : List Nat) : Bool :=
  r.length == 8 && (pack r).isSome && (pack (distances r)).isSome

private theorem nodup_of_packed {r : List Nat} (h : (pack r).isSome) : r.Nodup := by
  cases e : pack r with
  | none => simp [e] at h
  | some m => exact (pack_spec e).1

private theorem rowCheck_sound {r : List Nat} (h : rowCheck r) : IsRuler r := by
  simp only [rowCheck, Bool.and_eq_true, beq_iff_eq] at h
  exact ⟨h.1.1, nodup_of_packed h.1.2, nodup_of_packed h.2⟩

def familyCheck (f : List (List Nat)) : Bool :=
  f.length == 8 && f.all rowCheck && pack f.flatten == some (2^64-1)

private theorem range_pack : pack (List.range 64) = some (2^64-1) := rfl

theorem familyCheck_sound {f : List (List Nat)} (h : familyCheck f) : IsPartition f := by
  simp only [familyCheck, Bool.and_eq_true, beq_iff_eq, List.all_eq_true] at h
  refine ⟨h.1.1, fun r hr => rowCheck_sound (h.1.2 r hr), ?_⟩
  have p : f.flatten.Perm (List.range 64) :=
    List.perm_iff_count.mpr fun x => ((pack_spec h.2).2 x).trans ((pack_spec range_pack).2 x).symm
  apply List.Perm.eq_of_sorted (le := fun a b : Nat => decide (a ≤ b))
  · intro a b _ _ hab hba
    exact Nat.le_antisymm (of_decide_eq_true hab) (of_decide_eq_true hba)
  · apply List.sorted_mergeSort
    · simp only [decide_eq_true_eq]; exact fun _ _ _ => Nat.le_trans
    · intro a b; simp only [Bool.or_eq_true, decide_eq_true_eq]; omega
  · exact (List.pairwise_le_range _).imp fun h => decide_eq_true h
  · exact (List.mergeSort_perm _ _).trans p

end Golomb
