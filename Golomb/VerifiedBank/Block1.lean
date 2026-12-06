import Golomb.Placements

namespace Golomb

def verifiedBankBlock1 := (bases.drop 8).take 8

set_option maxRecDepth 65536 in
set_option maxHeartbeats 0 in
theorem verifiedBankBlock1_ok : verifiedBankBlock1.all baseCheck = true := Eq.refl true

end Golomb
