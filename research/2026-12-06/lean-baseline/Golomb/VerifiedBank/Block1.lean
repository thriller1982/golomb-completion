import Golomb.Placements

namespace Golomb

def verifiedBankBlock1 := (bases.drop 8).take 8

set_option maxRecDepth 8192
set_option maxHeartbeats 0

private theorem base8_ok : baseCheck bases[8]! = true := Eq.refl true
private theorem base9_ok : baseCheck bases[9]! = true := Eq.refl true
private theorem base10_ok : baseCheck bases[10]! = true := Eq.refl true
private theorem base11_ok : baseCheck bases[11]! = true := Eq.refl true
private theorem base12_ok : baseCheck bases[12]! = true := Eq.refl true
private theorem base13_ok : baseCheck bases[13]! = true := Eq.refl true
private theorem base14_ok : baseCheck bases[14]! = true := Eq.refl true
private theorem base15_ok : baseCheck bases[15]! = true := Eq.refl true

theorem verifiedBankBlock1_ok : verifiedBankBlock1.all baseCheck = true := by
  have slice : verifiedBankBlock1 = [bases[8]!, bases[9]!, bases[10]!, bases[11]!, bases[12]!, bases[13]!, bases[14]!, bases[15]!] := rfl
  rw [slice]
  simp only [List.all_cons, base8_ok, base9_ok, base10_ok, base11_ok, base12_ok, base13_ok, base14_ok, base15_ok, List.all_nil, Bool.true_and]

end Golomb
