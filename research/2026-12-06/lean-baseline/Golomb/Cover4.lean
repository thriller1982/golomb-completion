import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover321723 : walk0 coverageAccept 28 6 [34] 128 0 17179869184 = true := Eq.refl true

theorem cover471047 : walk0 coverageAccept 32 5 [32, 35] 18 8 38654705664 = true := Eq.refl true

theorem cover27043 : walk0 coverageAccept 25 6 [25] 2 0 33554432 = true := Eq.refl true

theorem cover275206 : walk0 coverageAccept 28 5 [28, 33] 66 32 8858370048 = true := Eq.refl true

theorem cover109179 : walk0 coverageAccept 28 5 [28, 29] 6 2 805306368 = true := Eq.refl true

end Golomb
