import Std

/-! Small explicit constructions. These are existence certificates only;
    they do not prove the corresponding lower bounds or classifications. -/

namespace GolombRelease

def ordinaryDistances : List Nat → List Nat
  | [] => []
  | x :: xs => xs.map (fun y => max x y - min x y) ++ ordinaryDistances xs

def foldedDistances (n : Nat) (xs : List Nat) : List Nat :=
  (ordinaryDistances xs).map fun d => min d (n - d)

def OrdinaryRuler (xs : List Nat) : Prop :=
  xs.length = 8 ∧ xs.Nodup ∧ (ordinaryDistances xs).Nodup

def FoldedRuler (n : Nat) (xs : List Nat) : Prop :=
  xs.length = 8 ∧ xs.Nodup ∧ (∀ x ∈ xs, x < n) ∧ (foldedDistances n xs).Nodup

def directedDistances (n : Nat) (xs : List Nat) : List Nat :=
  xs.flatMap fun x => (xs.filter fun y => x != y).map fun y => (x + n - y) % n

def StrictRuler (n : Nat) (xs : List Nat) : Prop :=
  xs.length = 8 ∧ xs.Nodup ∧ (∀ x ∈ xs, x < n) ∧ (directedDistances n xs).Nodup

def ExactCover (n : Nat) (rows : List (List Nat)) : Prop :=
  let marks := rows.flatten
  marks.Nodup ∧ (∀ x ∈ marks, x < n) ∧ (∀ x ∈ List.range n, x ∈ marks)

instance (xs : List Nat) : Decidable (OrdinaryRuler xs) := by
  unfold OrdinaryRuler
  infer_instance

instance (n : Nat) (xs : List Nat) : Decidable (FoldedRuler n xs) := by
  unfold FoldedRuler
  infer_instance

instance (n : Nat) (xs : List Nat) : Decidable (StrictRuler n xs) := by
  unfold StrictRuler
  infer_instance

instance (n : Nat) (rows : List (List Nat)) : Decidable (ExactCover n rows) := by
  unfold ExactCover
  infer_instance

def h78Rows : List (List Nat) :=
  [[5,13,20,26,31,48,50,51], [0,11,16,18,30,33,53,54],
   [2,10,12,27,34,39,40,43], [6,17,21,22,24,41,47,55],
   [8,14,15,19,29,37,46,49], [1,3,7,23,28,35,38,52],
   [4,9,25,32,36,42,44,45]]

def rows64 : List (List Nat) := [[0, 4, 5, 17, 19, 25, 28, 35], [10, 26, 32, 36, 37, 45, 57, 60], [1, 14, 20, 31, 51, 55, 56, 63], [9, 21, 23, 34, 40, 41, 44, 49], [2, 3, 7, 13, 29, 43, 46, 58], [12, 15, 16, 24, 48, 54, 59, 61], [11, 18, 33, 38, 39, 42, 50, 52], [6, 8, 22, 27, 30, 47, 53, 62]]

def base88 : List Nat := [0,1,10,15,21,28,51,54]
def base96 : List Nat := [0,1,3,10,15,28,54,77]

def translates (n k : Nat) (xs : List Nat) : List (List Nat) :=
  (List.range k).map fun j => xs.map fun x => (x + 8*j) % n

set_option maxRecDepth 20000
set_option maxHeartbeats 2000000

theorem h78_construction :
    h78Rows.length = 7 ∧ (∀ row ∈ h78Rows, OrdinaryRuler row) ∧ ExactCover 56 h78Rows := by
  decide

theorem seven_folded_parts_and_ordinary_residual :
    rows64.length = 8 ∧ (rows64.take 7).length = 7 ∧
    (∀ row ∈ rows64.take 7, FoldedRuler 64 row) ∧
    OrdinaryRuler (rows64.getLast!) ∧ ¬ FoldedRuler 64 (rows64.getLast!) ∧
    ExactCover 64 rows64 := by
  decide

theorem folded_translate_construction_88 :
    FoldedRuler 88 base88 ∧ (translates 88 11 base88).length = 11 ∧
    ExactCover 88 (translates 88 11 base88) := by
  decide

theorem strict_translate_construction_96 :
    StrictRuler 96 base96 ∧ (translates 96 12 base96).length = 12 ∧
    ExactCover 96 (translates 96 12 base96) := by
  decide

#print axioms h78_construction
#print axioms seven_folded_parts_and_ordinary_residual
#print axioms folded_translate_construction_88
#print axioms strict_translate_construction_96

end GolombRelease
