import Certificates
import Golomb.Check

namespace Golomb

def bases := certificates.flatMap fun f =>
  let w := f.head!.getLast!
  [f, f.map fun r => r.reverse.map (fun x => (64 + w - x) % 64)]

def shapes := bases.map List.head!

def move (b : List (List Nat)) (t : Nat) :=
  b.map (List.map fun x => (x + t) % 64)

def baseCheck (b : List (List Nat)) : Bool :=
  (List.range 64).all fun t =>
    !(b.head!.all fun x => x + t < 64) || familyCheck (move b t)

end Golomb
