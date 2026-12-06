import Golomb.Placements
import Golomb.Kernel
import Golomb.Search
open Golomb
set_option maxHeartbeats 200000000
set_option maxRecDepth 65536
def accept (a : List Nat) := !a.contains 0 || shapes.contains a
theorem enumeration_ok : walk accept 37 8 [] 0 0 = true := by kernel_bool
#print axioms enumeration_ok
