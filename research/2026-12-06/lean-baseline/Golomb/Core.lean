import Std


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

end Golomb
