import Golomb.Placements
import Golomb.Kernel
open Golomb
set_option maxHeartbeats 200000000
set_option maxRecDepth 65536
example : baseCheck bases.head! = true := by kernel_bool
