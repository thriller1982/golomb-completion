import Golomb.Placements

namespace Golomb

def verifiedBankBlock0 := (bases.drop 0).take 8

set_option maxRecDepth 65536 in
set_option maxHeartbeats 0 in
theorem verifiedBankBlock0_ok : verifiedBankBlock0.all baseCheck = true := Eq.refl true

end Golomb
