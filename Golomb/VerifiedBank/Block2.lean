import Golomb.Placements

namespace Golomb

def verifiedBankBlock2 := (bases.drop 16).take 8

set_option maxRecDepth 65536 in
set_option maxHeartbeats 0 in
theorem verifiedBankBlock2_ok : verifiedBankBlock2.all baseCheck = true := Eq.refl true

end Golomb
