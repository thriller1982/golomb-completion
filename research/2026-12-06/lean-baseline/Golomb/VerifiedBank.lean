import Golomb.VerifiedBank.Block0
import Golomb.VerifiedBank.Block1
import Golomb.VerifiedBank.Block2
import Golomb.VerifiedBank.Block3
import Golomb.VerifiedBank.Block4
import Golomb.VerifiedBank.Block5

namespace Golomb

theorem verified_bases : bases.all baseCheck = true := by
  have split : verifiedBankBlock0 ++ verifiedBankBlock1 ++ verifiedBankBlock2 ++ verifiedBankBlock3 ++ verifiedBankBlock4 ++ verifiedBankBlock5 = bases := rfl
  rw [← split]
  simp only [List.all_append, verifiedBankBlock0_ok, verifiedBankBlock1_ok, verifiedBankBlock2_ok, verifiedBankBlock3_ok, verifiedBankBlock4_ok, verifiedBankBlock5_ok, Bool.true_and]

end Golomb
