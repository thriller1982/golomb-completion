import Lean.Elab.Tactic.Basic

open Lean Elab Tactic in
/-- Supply `Eq.refl true` for a closed Boolean check. The declaration is
    accepted only if the kernel reduces the left side to true. -/
elab "kernel_bool" : tactic => do
  closeMainGoal `kernel_bool (← Meta.mkEqRefl (mkConst ``Bool.true))
