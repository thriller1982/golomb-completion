import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover631767 : walk0 coverageAccept 35 5 [35, 36] 6 2 103079215104 = true := Eq.refl true

theorem cover388523 : walk0 coverageAccept 33 5 [33, 34] 6 2 25769803776 = true := Eq.refl true

theorem cover556261 : walk0 coverageAccept 29 5 [29, 36] 258 128 69256347648 = true := Eq.refl true

theorem cover139639 : walk0 coverageAccept 29 5 [29, 30] 6 2 1610612736 = true := Eq.refl true

theorem cover215874 : walk0 coverageAccept 28 5 [28, 32] 34 16 4563402752 = true := Eq.refl true

end Golomb
