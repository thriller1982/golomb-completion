import Golomb.Placements

namespace Golomb

def verifiedBankBlock5 := (bases.drop 40).take 8

set_option maxRecDepth 8192
set_option maxHeartbeats 0

private theorem base40_ok : baseCheck bases[40]! = true := Eq.refl true
private theorem base41_ok : baseCheck bases[41]! = true := Eq.refl true
private theorem base42_ok : baseCheck bases[42]! = true := Eq.refl true
private theorem base43_ok : baseCheck bases[43]! = true := Eq.refl true
private theorem base44_ok : baseCheck bases[44]! = true := Eq.refl true
private theorem base45_ok : baseCheck bases[45]! = true := Eq.refl true
private theorem base46_ok : baseCheck bases[46]! = true := Eq.refl true
private theorem base47_ok : baseCheck bases[47]! = true := Eq.refl true

theorem verifiedBankBlock5_ok : verifiedBankBlock5.all baseCheck = true := by
  have slice : verifiedBankBlock5 = [bases[40]!, bases[41]!, bases[42]!, bases[43]!, bases[44]!, bases[45]!, bases[46]!, bases[47]!] := rfl
  rw [slice]
  simp only [List.all_cons, base40_ok, base41_ok, base42_ok, base43_ok, base44_ok, base45_ok, base46_ok, base47_ok, List.all_nil, Bool.true_and]

end Golomb
