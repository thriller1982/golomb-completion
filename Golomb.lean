import Std
import Certificates

namespace Golomb

/-- One distance for each unordered pair of positions in the list. -/
def distances : List Nat → List Nat
  | [] => []
  | x :: xs => xs.map (fun y => max x y - min x y) ++ distances xs

def IsRuler (xs : List Nat) : Prop :=
  xs.length = 8 ∧ xs.Nodup ∧ (distances xs).Nodup

instance (xs : List Nat) : Decidable (IsRuler xs) := by
  unfold IsRuler
  infer_instance

/-- Sorting all marks of the family must give 0,...,63, with multiplicity one. -/
def IsPartition (f : List (List Nat)) : Prop :=
  f.length = 8 ∧ (∀ r ∈ f, IsRuler r) ∧ f.flatten.mergeSort = List.range 64

instance (f : List (List Nat)) : Decidable (IsPartition f) := by
  unfold IsPartition
  infer_instance

private theorem suffix_distances (front back : List Nat) :
    (distances back).Sublist (distances (front ++ back)) := by
  induction front with
  | nil => exact List.Sublist.refl _
  | cons x xs ih =>
    exact List.sublist_append_of_sublist_right ih

/-- Select marks from the available list, discarding repeated distances early. -/
def enumerate (k : Nat) (available current : List Nat) : List (List Nat) :=
  match available, k with
  | _, 0 => [current]
  | [], _ + 1 => []
  | x :: xs, j + 1 =>
    let skip := enumerate (j+1) xs current
    if (distances (x :: current)).Nodup then enumerate j xs (x :: current) ++ skip
    else skip
termination_by available.length

private theorem enumerate_complete {picked available : List Nat}
    (h : picked.Sublist available) (cur : List Nat)
    (good : (distances (picked.reverse ++ cur)).Nodup) :
    picked.reverse ++ cur ∈ enumerate picked.length available cur := by
  induction h generalizing cur with
  | slnil => simp [enumerate]
  | @cons l₁ l₂ a h ih =>
    cases l₁ with
    | nil => simp [enumerate]
    | cons b bs =>
      have keep := ih cur good
      simp only [List.length_cons, enumerate]
      split
      · exact List.mem_append_right _ keep
      · exact keep
  | @cons₂ l₁ l₂ a h ih =>
    simp only [List.reverse_cons, List.append_assoc, List.singleton_append] at good ⊢
    have nextGood := (suffix_distances l₁.reverse (a :: cur)).nodup good
    simpa only [List.length_cons, enumerate, if_pos nextGood, List.mem_append] using
      (Or.inl (ih (a :: cur) good) :
        l₁.reverse ++ a :: cur ∈ enumerate l₁.length l₂ (a :: cur) ∨
        l₁.reverse ++ a :: cur ∈ enumerate (l₁.length + 1) l₂ cur)

private def bank : List (List Nat × List (List Nat)) := certificates.flatMap fun f =>
  let width := (f.head!).getLast!
  (List.range (64-width)).flatMap fun t =>
    let moved := f.map (fun r => (r.map (fun x => (x+t)%64)).mergeSort)
    let mirror := moved.map (fun r => (r.map (fun x => 63-x)).mergeSort)
    [(moved.head!, moved), (mirror.head!, mirror)]

private def anchors := bank.map Prod.fst

private theorem bank_valid : ∀ e ∈ bank, IsPartition e.2 ∧ e.1 ∈ e.2 := by
  native_decide

set_option maxRecDepth 10000 in
private theorem bank_covers :
    ∀ a ∈ enumerate 8 (List.range 37).reverse [], 0 ∈ a →
      ∀ t : Fin 64, (∀ x ∈ a, x + t.val < 64) → a.map (· + t.val) ∈ anchors := by
  native_decide

/-- Every normalized eight-mark ruler of span at most 36, at every placement
    fitting in [0,63], belongs to a partition into eight eight-mark rulers. -/
theorem short_ruler_completion (a : List Nat) (sub : a.Sublist (List.range 37))
    (origin : 0 ∈ a) (ruler : IsRuler a) (t : Nat)
    (fits : ∀ x ∈ a, x + t < 64) :
    ∃ f, IsPartition f ∧ a.map (· + t) ∈ f := by
  have small : t < 64 := by simpa using fits 0 origin
  have hsub : a.reverse.Sublist (List.range 37).reverse := List.reverse_sublist.mpr sub
  have good : (distances (a.reverse.reverse ++ [])).Nodup := by simpa using ruler.2.2
  have enumerated := enumerate_complete hsub [] good
  simp only [List.reverse_reverse, List.append_nil, List.length_reverse, ruler.1] at enumerated
  have hit := bank_covers a enumerated origin ⟨t, small⟩ fits
  obtain ⟨e, he, eq⟩ := List.mem_map.mp hit
  exact ⟨e.2, (bank_valid e he).1, eq ▸ (bank_valid e he).2⟩

#print axioms short_ruler_completion

end Golomb

