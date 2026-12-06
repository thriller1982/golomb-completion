import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover65909 : walk0 coverageAccept 28 6 [28] 2 0 268435456 = true := Eq.refl true

theorem cover483633 : walk0 coverageAccept 33 5 [33, 35] 10 4 42949672960 = true := Eq.refl true

theorem cover440892 : walk0 coverageAccept 29 5 [29, 35] 130 64 34896609280 = true := Eq.refl true

theorem cover184877 : walk0 coverageAccept 30 5 [30, 31] 6 2 3221225472 = true := Eq.refl true

end Golomb
