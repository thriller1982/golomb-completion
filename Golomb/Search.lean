import Golomb.Core

namespace Golomb

/-- Scan marks downwards. At x the bits of p are distances from x to
    selected marks; d records distances already used inside the selection. -/
def walk (accept : List Nat → Bool) (n k : Nat) (cur : List Nat) (p d : Nat) : Bool :=
  match k, n with
  | 0, _ => accept cur
  | _+1, 0 => true
  | j+1, x+1 =>
    if x < j then true else
      walk accept x (j+1) cur (p <<< 1) d &&
      (p &&& d != 0 || walk accept x j (x :: cur) ((p ||| 1) <<< 1) (d ||| p))
termination_by structural n

private def Marks (n p : Nat) (cur : List Nat) :=
  ∀ i, p.testBit i = true → ∃ y ∈ cur, y+1 = n+i

private def Used (d : Nat) (cur : List Nat) :=
  ∀ i, d.testBit i = true → i ∈ distances cur

private theorem advance {x p cur} (h : Marks (x+1) p cur) :
    Marks x (p <<< 1) cur := by
  intro i hi
  simp only [Nat.testBit_shiftLeft, Bool.and_eq_true, decide_eq_true_eq] at hi
  obtain ⟨y, hy, eq⟩ := h _ hi.2
  exact ⟨y, hy, by omega⟩

private theorem gap_mem {x p cur} (h : Marks (x+1) p cur) {i} (hi : p.testBit i = true) :
    i ∈ cur.map (fun y => max x y - min x y) := by
  obtain ⟨y, hy, eq⟩ := h _ hi
  exact List.mem_map.mpr ⟨y, hy, by omega⟩

private theorem suffix_distances (front back : List Nat) :
    (distances back).Sublist (distances (front ++ back)) := by
  induction front with
  | nil => exact List.Sublist.refl _
  | cons x xs ih => exact List.sublist_append_of_sublist_right ih

private theorem disjoint_gaps {x p d cur} (hp : Marks (x+1) p cur) (hd : Used d cur)
    (good : (distances (x::cur)).Nodup) : p &&& d = 0 := by
  apply Decidable.byContradiction
  intro ne
  obtain ⟨i, hi⟩ := Nat.ne_zero_implies_bit_true ne
  simp only [Nat.testBit_and, Bool.and_eq_true] at hi
  exact (List.pairwise_append.mp good).2.2 i (gap_mem hp hi.1) i (hd i hi.2) rfl

private theorem include_marks {x p cur} (h : Marks (x+1) p cur) :
    Marks x ((p ||| 1) <<< 1) (x :: cur) := by
  apply advance
  intro i hi
  simp only [Nat.testBit_or, Bool.or_eq_true] at hi
  rcases hi with hi | hi
  · obtain ⟨y, hy, eq⟩ := h i hi
    exact ⟨y, List.mem_cons_of_mem _ hy, eq⟩
  · have hz : i = 0 := by
      change (2^0 : Nat).testBit i = true at hi
      exact (of_decide_eq_true (by simpa only [Nat.testBit_two_pow] using hi) : 0 = i).symm
    exact ⟨x, by simp, by omega⟩

private theorem include_used {x p d cur} (hp : Marks (x+1) p cur) (hd : Used d cur) :
    Used (d ||| p) (x :: cur) := by
  intro i hi
  simp only [Nat.testBit_or, Bool.or_eq_true] at hi
  exact List.mem_append.mpr (hi.elim (fun h => Or.inr (hd i h)) (fun h => Or.inl (gap_mem hp h)))

private theorem walk_complete {accept : List Nat → Bool} {n p d : Nat} {picked cur : List Nat}
    (sub : picked.Sublist (List.range n).reverse)
    (hp : Marks n p cur) (hd : Used d cur)
    (good : (distances (picked.reverse ++ cur)).Nodup)
    (ok : walk accept n picked.length cur p d = true) :
    accept (picked.reverse ++ cur) = true := by
  induction n generalizing picked cur p d with
  | zero =>
    have hg := sub.length_le
    have empty : picked = [] := by simpa using hg
    subst picked
    simpa [walk] using ok
  | succ x ih =>
    cases picked with
    | nil => simpa [walk] using ok
    | cons b bs =>
      have hl := sub.length_le
      have enough : ¬x < bs.length := by simp at hl; omega
      simp only [List.length_cons, walk, if_neg enough, Bool.and_eq_true] at ok
      rw [List.range_succ, List.reverse_append] at sub
      rcases List.sublist_cons_iff.mp sub with hs | ⟨l, he, hs⟩
      · exact ih hs (advance hp) hd good ok.1
      · cases he
        simp only [List.reverse_cons, List.append_assoc, List.singleton_append] at good ⊢
        have clean := (suffix_distances bs.reverse (x :: cur)).nodup good
        have compatible := disjoint_gaps hp hd clean
        exact ih hs (include_marks hp) (include_used hp hd) good (by simpa [compatible] using ok.2)

theorem walk_sound {accept n a k} (sub : a.Sublist (List.range n)) (len : a.length = k)
    (nd : (distances a).Nodup) (ok : walk accept n k [] 0 0 = true) : accept a = true := by
  have hs := List.reverse_sublist.mpr sub
  have h := walk_complete (accept := accept) (cur := []) (p := 0) (d := 0) hs
    (by simp [Marks]) (by simp [Used]) (by simpa using nd) (by simpa [len] using ok)
  simpa using h

end Golomb
