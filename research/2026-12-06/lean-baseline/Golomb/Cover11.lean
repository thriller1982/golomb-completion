import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover501785 : walk0 coverageAccept 34 5 [34, 35] 6 2 51539607552 = true := Eq.refl true

theorem cover613537 : walk0 coverageAccept 34 5 [34, 36] 10 4 85899345920 = true := Eq.refl true

theorem cover366697 : walk0 coverageAccept 31 5 [31, 34] 18 8 19327352832 = true := Eq.refl true

theorem cover429071 : walk0 coverageAccept 27 5 [27, 35] 514 256 34493956096 = true := Eq.refl true

end Golomb
