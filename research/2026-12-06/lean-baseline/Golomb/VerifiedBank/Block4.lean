import Golomb.Placements

namespace Golomb

def verifiedBankBlock4 := (bases.drop 32).take 8

set_option maxRecDepth 8192
set_option maxHeartbeats 0

private theorem base32_ok : baseCheck bases[32]! = true := Eq.refl true
private theorem base33_ok : baseCheck bases[33]! = true := Eq.refl true
private theorem base34_ok : baseCheck bases[34]! = true := Eq.refl true
private theorem base35_ok : baseCheck bases[35]! = true := Eq.refl true
private theorem base36_ok : baseCheck bases[36]! = true := Eq.refl true
private theorem base37_ok : baseCheck bases[37]! = true := Eq.refl true
private theorem base38_ok : baseCheck bases[38]! = true := Eq.refl true
private theorem base39_ok : baseCheck bases[39]! = true := Eq.refl true

theorem verifiedBankBlock4_ok : verifiedBankBlock4.all baseCheck = true := by
  have slice : verifiedBankBlock4 = [bases[32]!, bases[33]!, bases[34]!, bases[35]!, bases[36]!, bases[37]!, bases[38]!, bases[39]!] := rfl
  rw [slice]
  simp only [List.all_cons, base32_ok, base33_ok, base34_ok, base35_ok, base36_ok, base37_ok, base38_ok, base39_ok, List.all_nil, Bool.true_and]

end Golomb
