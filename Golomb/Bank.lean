import Golomb.Placements

namespace Golomb

private def block (i : Nat) := (bases.drop (8*i)).take 8

set_option maxRecDepth 65536
set_option maxHeartbeats 100000000

private theorem block0 : (block 0).all baseCheck = true := Eq.refl true
private theorem block1 : (block 1).all baseCheck = true := Eq.refl true
private theorem block2 : (block 2).all baseCheck = true := Eq.refl true
private theorem block3 : (block 3).all baseCheck = true := Eq.refl true
private theorem block4 : (block 4).all baseCheck = true := Eq.refl true
private theorem block5 : (block 5).all baseCheck = true := Eq.refl true

theorem verified_bases : bases.all baseCheck = true := by
  have split : block 0 ++ block 1 ++ block 2 ++ block 3 ++ block 4 ++ block 5 = bases := by rfl
  rw [← split]
  simp only [List.all_append, block0, block1, block2, block3, block4, block5, Bool.true_and]

end Golomb
