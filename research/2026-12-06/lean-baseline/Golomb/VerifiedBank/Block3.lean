import Golomb.Placements

namespace Golomb

def verifiedBankBlock3 := (bases.drop 24).take 8

set_option maxRecDepth 8192
set_option maxHeartbeats 0

private theorem base24_ok : baseCheck bases[24]! = true := Eq.refl true
private theorem base25_ok : baseCheck bases[25]! = true := Eq.refl true
private theorem base26_ok : baseCheck bases[26]! = true := Eq.refl true
private theorem base27_ok : baseCheck bases[27]! = true := Eq.refl true
private theorem base28_ok : baseCheck bases[28]! = true := Eq.refl true
private theorem base29_ok : baseCheck bases[29]! = true := Eq.refl true
private theorem base30_ok : baseCheck bases[30]! = true := Eq.refl true
private theorem base31_ok : baseCheck bases[31]! = true := Eq.refl true

theorem verifiedBankBlock3_ok : verifiedBankBlock3.all baseCheck = true := by
  have slice : verifiedBankBlock3 = [bases[24]!, bases[25]!, bases[26]!, bases[27]!, bases[28]!, bases[29]!, bases[30]!, bases[31]!] := rfl
  rw [slice]
  simp only [List.all_cons, base24_ok, base25_ok, base26_ok, base27_ok, base28_ok, base29_ok, base30_ok, base31_ok, List.all_nil, Bool.true_and]

end Golomb
