import Golomb.Placements

namespace Golomb

def verifiedBankBlock2 := (bases.drop 16).take 8

set_option maxRecDepth 8192
set_option maxHeartbeats 0

private theorem base16_ok : baseCheck bases[16]! = true := Eq.refl true
private theorem base17_ok : baseCheck bases[17]! = true := Eq.refl true
private theorem base18_ok : baseCheck bases[18]! = true := Eq.refl true
private theorem base19_ok : baseCheck bases[19]! = true := Eq.refl true
private theorem base20_ok : baseCheck bases[20]! = true := Eq.refl true
private theorem base21_ok : baseCheck bases[21]! = true := Eq.refl true
private theorem base22_ok : baseCheck bases[22]! = true := Eq.refl true
private theorem base23_ok : baseCheck bases[23]! = true := Eq.refl true

theorem verifiedBankBlock2_ok : verifiedBankBlock2.all baseCheck = true := by
  have slice : verifiedBankBlock2 = [bases[16]!, bases[17]!, bases[18]!, bases[19]!, bases[20]!, bases[21]!, bases[22]!, bases[23]!] := rfl
  rw [slice]
  simp only [List.all_cons, base16_ok, base17_ok, base18_ok, base19_ok, base20_ok, base21_ok, base22_ok, base23_ok, List.all_nil, Bool.true_and]

end Golomb
