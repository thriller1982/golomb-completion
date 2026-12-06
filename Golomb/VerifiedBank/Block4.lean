import Golomb.Placements

namespace Golomb

def verifiedBankBlock4 := (bases.drop 32).take 8

set_option maxRecDepth 65536 in
set_option maxHeartbeats 0 in
theorem verifiedBankBlock4_ok : verifiedBankBlock4.all baseCheck = true := Eq.refl true

end Golomb
