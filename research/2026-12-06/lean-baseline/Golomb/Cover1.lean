import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover145841 : walk0 coverageAccept 28 6 [31] 16 0 2147483648 = true := Eq.refl true

theorem cover376597 : walk0 coverageAccept 32 5 [32, 34] 10 4 21474836480 = true := Eq.refl true

theorem cover281003 : walk0 coverageAccept 29 5 [29, 33] 34 16 9126805504 = true := Eq.refl true

theorem cover227734 : walk0 coverageAccept 30 5 [30, 32] 10 4 5368709120 = true := Eq.refl true

end Golomb
