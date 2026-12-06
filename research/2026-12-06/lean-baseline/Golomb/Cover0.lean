import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover12 : walk0 coverageAccept 25 7 [] 0 0 0 = true := Eq.refl true

theorem cover572813 : walk0 coverageAccept 31 5 [31, 36] 66 32 70866960384 = true := Eq.refl true

theorem cover289232 : walk0 coverageAccept 30 5 [30, 33] 18 8 9663676416 = true := Eq.refl true

theorem cover549956 : walk0 coverageAccept 28 5 [28, 36] 514 256 68987912192 = true := Eq.refl true

theorem cover171990 : walk0 coverageAccept 28 5 [28, 31] 18 8 2415919104 = true := Eq.refl true

end Golomb
