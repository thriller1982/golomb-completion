import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover245482 : walk0 coverageAccept 27 6 [33] 128 0 8589934592 = true := Eq.refl true

theorem cover458372 : walk0 coverageAccept 31 5 [31, 35] 34 16 36507222016 = true := Eq.refl true

theorem cover235246 : walk0 coverageAccept 31 5 [31, 32] 6 2 6442450944 = true := Eq.refl true

theorem cover543909 : walk0 coverageAccept 27 5 [27, 36] 1026 512 68853694464 = true := Eq.refl true

end Golomb
