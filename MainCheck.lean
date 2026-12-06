import Golomb.Placements
import Golomb.Search

namespace Golomb

theorem completion_of_checks
    (checked : bases.all baseCheck = true)
    (covered : walk (fun a => !a.contains 0 || shapes.contains a) 37 8 [] 0 0 = true)
    (a : List Nat) (sub : a.Sublist (List.range 37))
    (origin : 0 ∈ a) (ruler : IsRuler a) (t : Nat)
    (fits : ∀ x ∈ a, x + t < 64) :
    ∃ f, IsPartition f ∧ a.map (· + t) ∈ f := by
  have small : t < 64 := by simpa using fits 0 origin
  have mem : a ∈ shapes := by
    simpa [origin] using walk_sound sub ruler.1 ruler.2.2 covered
  obtain ⟨b, hb, ha⟩ := List.mem_map.mp mem
  change b.head! = a at ha
  have hfit : b.head!.all (fun x => decide (x+t < 64)) = true := by
    rw [ha]; exact List.all_eq_true.mpr fun x hx => decide_eq_true (fits x hx)
  have hbase := List.all_eq_true.mp checked b hb
  have hmove := List.all_eq_true.mp hbase t (List.mem_range.mpr small)
  simp only [hfit, Bool.not_true, Bool.false_or] at hmove
  refine ⟨move b t, familyCheck_sound hmove, ?_⟩
  have ha' : a ∈ b := by
    cases b with
    | nil => have hl := (familyCheck_sound hmove).1; simp [move] at hl
    | cons x xs => change x = a at ha; rw [← ha]; exact List.mem_cons_self _ _
  have hm := List.mem_map.mpr (⟨a, ha', List.map_congr_left (fun x hx => Nat.mod_eq_of_lt (fits x hx))⟩ :
    ∃ z ∈ b, List.map (fun x => (x+t)%64) z = a.map (· + t))
  exact hm

end Golomb
