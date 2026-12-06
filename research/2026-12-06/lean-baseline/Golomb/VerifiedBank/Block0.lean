import Golomb.Placements

namespace Golomb

def verifiedBankBlock0 := (bases.drop 0).take 8

set_option maxRecDepth 8192
set_option maxHeartbeats 0

private theorem base0_ok : baseCheck bases[0]! = true := Eq.refl true
private theorem base1_ok : baseCheck bases[1]! = true := Eq.refl true
private theorem base2_ok : baseCheck bases[2]! = true := Eq.refl true
private theorem base3_ok : baseCheck bases[3]! = true := Eq.refl true
private theorem base4_ok : baseCheck bases[4]! = true := Eq.refl true
private theorem base5_ok : baseCheck bases[5]! = true := Eq.refl true
private theorem base6_ok : baseCheck bases[6]! = true := Eq.refl true
private theorem base7_ok : baseCheck bases[7]! = true := Eq.refl true

theorem verifiedBankBlock0_ok : verifiedBankBlock0.all baseCheck = true := by
  have slice : verifiedBankBlock0 = [bases[0]!, bases[1]!, bases[2]!, bases[3]!, bases[4]!, bases[5]!, bases[6]!, bases[7]!] := rfl
  rw [slice]
  simp only [List.all_cons, base0_ok, base1_ok, base2_ok, base3_ok, base4_ok, base5_ok, base6_ok, base7_ok, List.all_nil, Bool.true_and]

end Golomb
