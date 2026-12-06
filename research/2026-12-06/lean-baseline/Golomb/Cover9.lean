import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover192579 : walk0 coverageAccept 28 6 [32] 32 0 4294967296 = true := Eq.refl true

theorem cover47985 : walk0 coverageAccept 27 6 [27] 2 0 134217728 = true := Eq.refl true

theorem cover177167 : walk0 coverageAccept 29 5 [29, 31] 10 4 2684354560 = true := Eq.refl true

theorem cover346409 : walk0 coverageAccept 28 5 [28, 34] 130 64 17448304640 = true := Eq.refl true

end Golomb
