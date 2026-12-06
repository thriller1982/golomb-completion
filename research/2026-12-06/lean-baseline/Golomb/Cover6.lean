import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover85511 : walk0 coverageAccept 28 6 [29] 4 0 536870912 = true := Eq.refl true

theorem cover584253 : walk0 coverageAccept 32 5 [32, 36] 34 16 73014444032 = true := Eq.refl true

theorem cover36918 : walk0 coverageAccept 26 6 [26] 2 0 67108864 = true := Eq.refl true

theorem cover435198 : walk0 coverageAccept 28 5 [28, 35] 258 128 34628173824 = true := Eq.refl true

end Golomb
