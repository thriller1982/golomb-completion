import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover403723 : walk0 coverageAccept 27 6 [35] 512 0 34359738368 = true := Eq.refl true

theorem cover309383 : walk0 coverageAccept 32 5 [32, 33] 6 2 12884901888 = true := Eq.refl true

theorem cover564180 : walk0 coverageAccept 30 5 [30, 36] 130 64 69793218560 = true := Eq.refl true

theorem cover351805 : walk0 coverageAccept 29 5 [29, 34] 66 32 17716740096 = true := Eq.refl true

end Golomb
