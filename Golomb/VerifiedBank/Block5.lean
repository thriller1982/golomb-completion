import Golomb.Placements

namespace Golomb

def verifiedBankBlock5 := (bases.drop 40).take 8

set_option maxRecDepth 65536 in
set_option maxHeartbeats 0 in
theorem verifiedBankBlock5_ok : verifiedBankBlock5.all baseCheck = true := Eq.refl true

end Golomb
