import Golomb.Core

namespace Golomb

def walk0 (accept : List Nat → Bool) (n k : Nat) (cur : List Nat) (p d z : Nat) : Bool :=
  match k, n with
  | 0, _ => accept (0 :: cur)
  | _+1, 0 => true
  | j+1, x+1 =>
    if x == 0 || x < j then true else
      walk0 accept x (j+1) cur (p <<< 1) d z &&
      (p &&& d != 0 || p &&& z != 0 || d.testBit x || p.testBit x ||
        walk0 accept x j (x :: cur) ((p ||| 1) <<< 1) (d ||| p) (z ||| (1 <<< x)))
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


/-- Combine two verified sub-searches without reducing either search again. -/
theorem walk0_join {accept : List Nat → Bool} {x j : Nat}
    {cur : List Nat} {p d z : Nat}
    (skipped : walk0 accept x (j+1) cur (p <<< 1) d z = true)
    (chosen : (p &&& d != 0 || p &&& z != 0 || d.testBit x || p.testBit x) = true ∨
      walk0 accept x j (x :: cur) ((p ||| 1) <<< 1) (d ||| p) (z ||| (1 <<< x)) = true) :
    walk0 accept (x+1) (j+1) cur p d z = true := by
  rcases chosen with dead | live
  · simp [walk0, skipped, dead]
  · simp [walk0, skipped, live]


private def ZeroUsed (z : Nat) (cur : List Nat) :=
  ∀ i, z.testBit i = true → i ∈ cur

private def Free (a : List Nat) :=
  ∀ i ∈ a, i ∉ distances a

private theorem next_zero {z x : Nat} {cur : List Nat} (hz : ZeroUsed z cur) :
    ZeroUsed (z ||| (1 <<< x)) (x :: cur) := by
  intro i hi
  simp only [Nat.testBit_or, Bool.or_eq_true, Nat.shiftLeft_eq,
    Nat.one_mul, Nat.testBit_two_pow] at hi
  rcases hi with h | h
  · exact List.mem_cons_of_mem _ (hz i h)
  · have eq : x = i := of_decide_eq_true h
    simp [eq]

private theorem walk0_complete {accept : List Nat → Bool} {n p d z : Nat}
    {picked cur : List Nat}
    (sub : picked.Sublist (List.range n).reverse)
    (pos : ∀ i ∈ picked, 0 < i)
    (hp : Marks n p cur) (hd : Used d cur) (hz : ZeroUsed z cur)
    (good : (distances (picked.reverse ++ cur)).Nodup)
    (free : Free (picked.reverse ++ cur))
    (ok : walk0 accept n picked.length cur p d z = true) :
    accept (0 :: (picked.reverse ++ cur)) = true := by
  induction n generalizing picked cur p d z with
  | zero =>
    have hg := sub.length_le
    have empty : picked = [] := by simpa using hg
    subst picked
    simpa [walk0] using ok
  | succ x ih =>
    cases picked with
    | nil => simpa [walk0] using ok
    | cons b bs =>
      have hl := sub.length_le
      have enough : ¬x < bs.length := by simp at hl; omega
      have bx : b < x+1 := List.mem_range.mp (by simpa using sub.subset (List.mem_cons_self b bs))
      have xp : x ≠ 0 := by have := pos b (List.mem_cons_self b bs); omega
      have guard : (x == 0 || decide (x < bs.length)) = false := by simp [xp, enough]
      simp only [List.length_cons, walk0, guard, Bool.false_eq_true, if_false, Bool.and_eq_true] at ok
      rw [List.range_succ, List.reverse_append] at sub
      rcases List.sublist_cons_iff.mp sub with hs | ⟨l, he, hs⟩
      · exact ih hs pos (advance hp) hd hz good free ok.1
      · cases he
        simp only [List.reverse_cons, List.append_assoc, List.singleton_append] at good free ⊢
        have ss := suffix_distances bs.reverse (x :: cur)
        have clean := ss.nodup good
        have f : Free (x :: cur) := fun i mi di => free i
          (List.mem_append_right _ mi) (ss.subset di)
        have dp := disjoint_gaps hp hd clean
        have zp : p &&& z = 0 := by
          apply Decidable.byContradiction
          intro ne
          obtain ⟨i, hi⟩ := Nat.ne_zero_implies_bit_true ne
          simp only [Nat.testBit_and, Bool.and_eq_true] at hi
          exact f i (List.mem_cons_of_mem _ (hz i hi.2))
            (List.mem_append.mpr (Or.inl (gap_mem hp hi.1)))
        have dx : d.testBit x = false := Bool.eq_false_iff.mpr fun h =>
          f x (List.mem_cons_self _ _) (List.mem_append.mpr (Or.inr (hd x h)))
        have px : p.testBit x = false := Bool.eq_false_iff.mpr fun h =>
          f x (List.mem_cons_self _ _) (List.mem_append.mpr (Or.inl (gap_mem hp h)))
        exact ih hs (fun i mi => pos i (List.mem_cons_of_mem _ mi)) (include_marks hp)
          (include_used hp hd) (next_zero hz) good free
          (by simpa [dp, zp, dx, px] using ok.2)

theorem walk0_sound {accept n a k} (sub : (0 :: a).Sublist (List.range n))
    (len : a.length = k) (nd : (distances (0 :: a)).Nodup)
    (ok : walk0 accept n k [] 0 0 0 = true) : accept (0 :: a) = true := by
  have pos := (List.pairwise_cons.mp ((List.pairwise_lt_range n).sublist sub)).1
  have hsub := (List.sublist_cons_self 0 a).trans sub
  have hdist : distances (0 :: a) = a ++ distances a := by
    simp [distances]
  rw [hdist] at nd
  have hnd := List.pairwise_append.mp nd
  have h := walk0_complete (accept := accept) (cur := []) (p := 0) (d := 0) (z := 0)
    (List.reverse_sublist.mpr hsub) (by simpa using pos)
    (by simp [Marks]) (by simp [Used]) (by simp [ZeroUsed])
    (by simpa using hnd.2.1) (by
      intro i mi di
      exact hnd.2.2 i (by simpa using mi) i (by simpa using di) rfl)
    (by simpa [len] using ok)
  simpa using h

end Golomb
