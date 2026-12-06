import Golomb.Cover0
import Golomb.Cover1
import Golomb.Cover2
import Golomb.Cover3
import Golomb.Cover4
import Golomb.Cover5
import Golomb.Cover6
import Golomb.Cover7
import Golomb.Cover8
import Golomb.Cover9
import Golomb.Cover10
import Golomb.Cover11

namespace Golomb

private theorem cover11 : walk0 coverageAccept 26 7 [] 0 0 0 = true :=
  walk0_join (x := 25) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover12 (Or.inr cover27043)

private theorem cover10 : walk0 coverageAccept 27 7 [] 0 0 0 = true :=
  walk0_join (x := 26) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover11 (Or.inr cover36918)

private theorem cover9 : walk0 coverageAccept 28 7 [] 0 0 0 = true :=
  walk0_join (x := 27) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover10 (Or.inr cover47985)

private theorem cover8 : walk0 coverageAccept 29 7 [] 0 0 0 = true :=
  walk0_join (x := 28) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover9 (Or.inr cover65909)

private theorem cover85510 : walk0 coverageAccept 29 6 [29] 2 0 536870912 = true :=
  walk0_join (x := 28) (j := 5) (cur := [29]) (p := 2) (d := 0) (z := 536870912)
    cover85511 (Or.inr cover109179)

private theorem cover7 : walk0 coverageAccept 30 7 [] 0 0 0 = true :=
  walk0_join (x := 29) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover8 (Or.inr cover85510)

private theorem cover114280 : walk0 coverageAccept 30 6 [30] 2 0 1073741824 = true :=
  walk0_join (x := 29) (j := 5) (cur := [30]) (p := 2) (d := 0) (z := 1073741824)
    cover114281 (Or.inr cover139639)

private theorem cover6 : walk0 coverageAccept 31 7 [] 0 0 0 = true :=
  walk0_join (x := 30) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover7 (Or.inr cover114280)

private theorem cover145840 : walk0 coverageAccept 29 6 [31] 8 0 2147483648 = true :=
  walk0_join (x := 28) (j := 5) (cur := [31]) (p := 8) (d := 0) (z := 2147483648)
    cover145841 (Or.inr cover171990)

private theorem cover145839 : walk0 coverageAccept 30 6 [31] 4 0 2147483648 = true :=
  walk0_join (x := 29) (j := 5) (cur := [31]) (p := 4) (d := 0) (z := 2147483648)
    cover145840 (Or.inr cover177167)

private theorem cover145838 : walk0 coverageAccept 31 6 [31] 2 0 2147483648 = true :=
  walk0_join (x := 30) (j := 5) (cur := [31]) (p := 2) (d := 0) (z := 2147483648)
    cover145839 (Or.inr cover184877)

private theorem cover5 : walk0 coverageAccept 32 7 [] 0 0 0 = true :=
  walk0_join (x := 31) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover6 (Or.inr cover145838)

private theorem cover192578 : walk0 coverageAccept 29 6 [32] 16 0 4294967296 = true :=
  walk0_join (x := 28) (j := 5) (cur := [32]) (p := 16) (d := 0) (z := 4294967296)
    cover192579 (Or.inr cover215874)

private theorem cover192577 : walk0 coverageAccept 30 6 [32] 8 0 4294967296 = true :=
  walk0_join (x := 29) (j := 5) (cur := [32]) (p := 8) (d := 0) (z := 4294967296)
    cover192578 (Or.inr cover221153)

private theorem cover192576 : walk0 coverageAccept 31 6 [32] 4 0 4294967296 = true :=
  walk0_join (x := 30) (j := 5) (cur := [32]) (p := 4) (d := 0) (z := 4294967296)
    cover192577 (Or.inr cover227734)

private theorem cover192575 : walk0 coverageAccept 32 6 [32] 2 0 4294967296 = true :=
  walk0_join (x := 31) (j := 5) (cur := [32]) (p := 2) (d := 0) (z := 4294967296)
    cover192576 (Or.inr cover235246)

private theorem cover4 : walk0 coverageAccept 33 7 [] 0 0 0 = true :=
  walk0_join (x := 32) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover5 (Or.inr cover192575)

private theorem cover245481 : walk0 coverageAccept 28 6 [33] 64 0 8589934592 = true :=
  walk0_join (x := 27) (j := 5) (cur := [33]) (p := 64) (d := 0) (z := 8589934592)
    cover245482 (Or.inr cover269584)

private theorem cover245480 : walk0 coverageAccept 29 6 [33] 32 0 8589934592 = true :=
  walk0_join (x := 28) (j := 5) (cur := [33]) (p := 32) (d := 0) (z := 8589934592)
    cover245481 (Or.inr cover275206)

private theorem cover245479 : walk0 coverageAccept 30 6 [33] 16 0 8589934592 = true :=
  walk0_join (x := 29) (j := 5) (cur := [33]) (p := 16) (d := 0) (z := 8589934592)
    cover245480 (Or.inr cover281003)

private theorem cover245478 : walk0 coverageAccept 31 6 [33] 8 0 8589934592 = true :=
  walk0_join (x := 30) (j := 5) (cur := [33]) (p := 8) (d := 0) (z := 8589934592)
    cover245479 (Or.inr cover289232)

private theorem cover245477 : walk0 coverageAccept 32 6 [33] 4 0 8589934592 = true :=
  walk0_join (x := 31) (j := 5) (cur := [33]) (p := 4) (d := 0) (z := 8589934592)
    cover245478 (Or.inr cover297314)

private theorem cover245476 : walk0 coverageAccept 33 6 [33] 2 0 8589934592 = true :=
  walk0_join (x := 32) (j := 5) (cur := [33]) (p := 2) (d := 0) (z := 8589934592)
    cover245477 (Or.inr cover309383)

private theorem cover3 : walk0 coverageAccept 34 7 [] 0 0 0 = true :=
  walk0_join (x := 33) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover4 (Or.inr cover245476)

private theorem cover321722 : walk0 coverageAccept 29 6 [34] 64 0 17179869184 = true :=
  walk0_join (x := 28) (j := 5) (cur := [34]) (p := 64) (d := 0) (z := 17179869184)
    cover321723 (Or.inr cover346409)

private theorem cover321721 : walk0 coverageAccept 30 6 [34] 32 0 17179869184 = true :=
  walk0_join (x := 29) (j := 5) (cur := [34]) (p := 32) (d := 0) (z := 17179869184)
    cover321722 (Or.inr cover351805)

private theorem cover321720 : walk0 coverageAccept 31 6 [34] 16 0 17179869184 = true :=
  walk0_join (x := 30) (j := 5) (cur := [34]) (p := 16) (d := 0) (z := 17179869184)
    cover321721 (Or.inr cover358973)

private theorem cover321719 : walk0 coverageAccept 32 6 [34] 8 0 17179869184 = true :=
  walk0_join (x := 31) (j := 5) (cur := [34]) (p := 8) (d := 0) (z := 17179869184)
    cover321720 (Or.inr cover366697)

private theorem cover321718 : walk0 coverageAccept 33 6 [34] 4 0 17179869184 = true :=
  walk0_join (x := 32) (j := 5) (cur := [34]) (p := 4) (d := 0) (z := 17179869184)
    cover321719 (Or.inr cover376597)

private theorem cover321717 : walk0 coverageAccept 34 6 [34] 2 0 17179869184 = true :=
  walk0_join (x := 33) (j := 5) (cur := [34]) (p := 2) (d := 0) (z := 17179869184)
    cover321718 (Or.inr cover388523)

private theorem cover2 : walk0 coverageAccept 35 7 [] 0 0 0 = true :=
  walk0_join (x := 34) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover3 (Or.inr cover321717)

private theorem cover403722 : walk0 coverageAccept 28 6 [35] 256 0 34359738368 = true :=
  walk0_join (x := 27) (j := 5) (cur := [35]) (p := 256) (d := 0) (z := 34359738368)
    cover403723 (Or.inr cover429071)

private theorem cover403721 : walk0 coverageAccept 29 6 [35] 128 0 34359738368 = true :=
  walk0_join (x := 28) (j := 5) (cur := [35]) (p := 128) (d := 0) (z := 34359738368)
    cover403722 (Or.inr cover435198)

private theorem cover403720 : walk0 coverageAccept 30 6 [35] 64 0 34359738368 = true :=
  walk0_join (x := 29) (j := 5) (cur := [35]) (p := 64) (d := 0) (z := 34359738368)
    cover403721 (Or.inr cover440892)

private theorem cover403719 : walk0 coverageAccept 31 6 [35] 32 0 34359738368 = true :=
  walk0_join (x := 30) (j := 5) (cur := [35]) (p := 32) (d := 0) (z := 34359738368)
    cover403720 (Or.inr cover449424)

private theorem cover403718 : walk0 coverageAccept 32 6 [35] 16 0 34359738368 = true :=
  walk0_join (x := 31) (j := 5) (cur := [35]) (p := 16) (d := 0) (z := 34359738368)
    cover403719 (Or.inr cover458372)

private theorem cover403717 : walk0 coverageAccept 33 6 [35] 8 0 34359738368 = true :=
  walk0_join (x := 32) (j := 5) (cur := [35]) (p := 8) (d := 0) (z := 34359738368)
    cover403718 (Or.inr cover471047)

private theorem cover403716 : walk0 coverageAccept 34 6 [35] 4 0 34359738368 = true :=
  walk0_join (x := 33) (j := 5) (cur := [35]) (p := 4) (d := 0) (z := 34359738368)
    cover403717 (Or.inr cover483633)

private theorem cover403715 : walk0 coverageAccept 35 6 [35] 2 0 34359738368 = true :=
  walk0_join (x := 34) (j := 5) (cur := [35]) (p := 2) (d := 0) (z := 34359738368)
    cover403716 (Or.inr cover501785)

private theorem cover1 : walk0 coverageAccept 36 7 [] 0 0 0 = true :=
  walk0_join (x := 35) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover2 (Or.inr cover403715)

private theorem cover520500 : walk0 coverageAccept 28 6 [36] 512 0 68719476736 = true :=
  walk0_join (x := 27) (j := 5) (cur := [36]) (p := 512) (d := 0) (z := 68719476736)
    cover520501 (Or.inr cover543909)

private theorem cover520499 : walk0 coverageAccept 29 6 [36] 256 0 68719476736 = true :=
  walk0_join (x := 28) (j := 5) (cur := [36]) (p := 256) (d := 0) (z := 68719476736)
    cover520500 (Or.inr cover549956)

private theorem cover520498 : walk0 coverageAccept 30 6 [36] 128 0 68719476736 = true :=
  walk0_join (x := 29) (j := 5) (cur := [36]) (p := 128) (d := 0) (z := 68719476736)
    cover520499 (Or.inr cover556261)

private theorem cover520497 : walk0 coverageAccept 31 6 [36] 64 0 68719476736 = true :=
  walk0_join (x := 30) (j := 5) (cur := [36]) (p := 64) (d := 0) (z := 68719476736)
    cover520498 (Or.inr cover564180)

private theorem cover520496 : walk0 coverageAccept 32 6 [36] 32 0 68719476736 = true :=
  walk0_join (x := 31) (j := 5) (cur := [36]) (p := 32) (d := 0) (z := 68719476736)
    cover520497 (Or.inr cover572813)

private theorem cover520495 : walk0 coverageAccept 33 6 [36] 16 0 68719476736 = true :=
  walk0_join (x := 32) (j := 5) (cur := [36]) (p := 16) (d := 0) (z := 68719476736)
    cover520496 (Or.inr cover584253)

private theorem cover520494 : walk0 coverageAccept 34 6 [36] 8 0 68719476736 = true :=
  walk0_join (x := 33) (j := 5) (cur := [36]) (p := 8) (d := 0) (z := 68719476736)
    cover520495 (Or.inr cover597066)

private theorem cover520493 : walk0 coverageAccept 35 6 [36] 4 0 68719476736 = true :=
  walk0_join (x := 34) (j := 5) (cur := [36]) (p := 4) (d := 0) (z := 68719476736)
    cover520494 (Or.inr cover613537)

private theorem cover520492 : walk0 coverageAccept 36 6 [36] 2 0 68719476736 = true :=
  walk0_join (x := 35) (j := 5) (cur := [36]) (p := 2) (d := 0) (z := 68719476736)
    cover520493 (Or.inr cover631767)

theorem verified_coverage : walk0 coverageAccept 37 7 [] 0 0 0 = true :=
  walk0_join (x := 36) (j := 6) (cur := []) (p := 0) (d := 0) (z := 0)
    cover1 (Or.inr cover520492)

end Golomb
