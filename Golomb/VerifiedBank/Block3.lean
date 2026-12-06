import Golomb.Placements

namespace Golomb

def verifiedBankBlock3 := (bases.drop 24).take 8

set_option maxRecDepth 65536 in
set_option maxHeartbeats 0 in
theorem verifiedBankBlock3_ok : verifiedBankBlock3.all baseCheck = true := Eq.refl true

end Golomb
