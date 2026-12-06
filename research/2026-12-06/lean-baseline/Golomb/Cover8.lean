import Golomb.CoverageCore

namespace Golomb

set_option maxHeartbeats 0
set_option maxRecDepth 65536

theorem cover520501 : walk0 coverageAccept 27 6 [36] 1024 0 68719476736 = true := Eq.refl true

theorem cover597066 : walk0 coverageAccept 33 5 [33, 36] 18 8 77309411328 = true := Eq.refl true

theorem cover358973 : walk0 coverageAccept 30 5 [30, 34] 34 16 18253611008 = true := Eq.refl true

theorem cover269584 : walk0 coverageAccept 27 5 [27, 33] 130 64 8724152320 = true := Eq.refl true

end Golomb
