import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover114281 : walk0 coverageAccept 29 6 [30] 4 0 1073741824 = true := Eq.refl true

theorem cover297314 : walk0 coverageAccept 31 5 [31, 33] 10 4 10737418240 = true := Eq.refl true

theorem cover449424 : walk0 coverageAccept 30 5 [30, 35] 66 32 35433480192 = true := Eq.refl true

theorem cover221153 : walk0 coverageAccept 29 5 [29, 32] 18 8 4831838208 = true := Eq.refl true

end Golomb
