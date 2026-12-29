-- A finite horizon may extend beyond every change and every requested time.
-- Each branch records the first microsecond on its right and a cached peak.
namespace Occupancy

inductive Tree where
  | leaf (load : Nat)
  | split (atTime : Int) (cached : Nat) (left right : Tree)

def top : Tree → Nat
  | .leaf n => n
  | .split _ n _ _ => n

def valid : Tree → Int → Int → Prop
  | .leaf _, lo, hi => lo < hi
  | .split t peak a b, lo, hi =>
    lo < t ∧ t < hi ∧ peak = max (top a) (top b) ∧ valid a lo t ∧ valid b t hi

-- The pointwise specification never reads a cache.
def seats : Tree → Int → Nat
  | .leaf n, _ => n
  | .split t _ a b, x => if x < t then seats a x else seats b x

-- Each flag represents an omitted bound in the Elixir lookup. The numeric
-- endpoint in that case is the corresponding end of the current subtree.
def query : Tree → Int → Int → Bool → Bool → Nat
  | .leaf n, _, _, _, _ => n
  | .split t peak a b, first, last, fullLeft, fullRight =>
    if fullLeft && fullRight then peak
    else if last ≤ t then query a first last fullLeft fullRight
    else if t ≤ first then query b first last fullLeft fullRight
    else max (query a first t fullLeft true) (query b t last true fullRight)

-- A maximum must be attained as well as being an upper bound.
def Peak (tree : Tree) (first last : Int) (value : Nat) : Prop :=
  (∀ x, first ≤ x → x < last → seats tree x ≤ value) ∧
  ∃ x, first ≤ x ∧ x < last ∧ seats tree x = value

theorem leaf_peak (n : Nat) {a b : Int} (h : a < b) : Peak (.leaf n) a b n :=
  ⟨fun _ _ _ => Nat.le_refl _, a, Int.le_refl _, h, rfl⟩

theorem join {l r : Tree} {a b t : Int} {n i j : Nat}
    (hl : Peak l a t i) (hr : Peak r t b j) :
    Peak (.split t n l r) a b (max i j) := by
  constructor
  · intro x hx hy
    simp only [seats]
    split
    · have := hl.1 x hx (by omega)
      omega
    · have := hr.1 x (by omega) hy
      omega
  · by_cases h : j ≤ i
    · obtain ⟨x, hx, ht, eq⟩ := hl.2
      obtain ⟨y, ht', hy, _⟩ := hr.2
      exact ⟨x, hx, by omega, by simp [seats, ht, eq, Nat.max_eq_left h]⟩
    · obtain ⟨x, ht, hy, eq⟩ := hr.2
      obtain ⟨y, ha, ht', _⟩ := hl.2
      exact ⟨x, by omega, hy, by simp [seats, Int.not_lt.mpr ht, eq, Nat.max_eq_right (by omega : i ≤ j)]⟩

theorem cache {tree : Tree} {lo hi : Int} (v : valid tree lo hi) :
    Peak tree lo hi (top tree) := by
  induction tree generalizing lo hi with
  | leaf n => exact leaf_peak n v
  | split t n l r left right =>
    obtain ⟨_, _, eq, vl, vr⟩ := v
    rw [top, eq]
    exact join (left vl) (right vr)

theorem lookup (tree : Tree) {lo hi a b : Int} {fl fr : Bool}
    (v : valid tree lo hi) (ha : lo ≤ a) (hab : a < b) (hb : b ≤ hi)
    (lf : fl = true → a = lo) (rf : fr = true → b = hi) :
    Peak tree a b (query tree a b fl fr) := by
  induction tree generalizing lo hi a b fl fr with
  | leaf n => exact leaf_peak n hab
  | split t n l r left right =>
    have ⟨_, _, _, vl, vr⟩ := v
    rw [query]
    split
    · rename_i all
      have ⟨x, y⟩ := Bool.and_eq_true _ _ |>.mp all
      rw [lf x, rf y]
      exact cache v
    · split
      · rename_i h
        have result := left vl ha hab h lf (fun p => by have := rf p; omega)
        obtain ⟨x, hx, hy, eq⟩ := result.2
        constructor
        · intro y low high
          simpa only [seats, ite_eq_left (show y < t by omega)] using result.1 y low high
        · exact ⟨x, hx, hy, by simp [seats, show x < t by omega, eq]⟩
      · split
        · rename_i h
          have result := right vr h hab hb (fun p => by have := lf p; omega) rf
          obtain ⟨x, hx, hy, eq⟩ := result.2
          constructor
          · intro y low high
            simpa only [seats, ite_eq_right (show ¬y < t by omega)] using result.1 y low high
          · exact ⟨x, hx, hy, by simp [seats, show ¬x < t by omega, eq]⟩
        · exact join (left vl ha (by omega) (Int.le_refl t) lf (fun _ => rfl))
            (right vr (Int.le_refl t) (by omega) hb (fun _ => rfl) rf)

theorem exact_peak (tree : Tree) {lo hi a b : Int}
    (v : valid tree lo hi) (ha : lo ≤ a) (hab : a < b) (hb : b ≤ hi) :
    Peak tree a b (query tree a b false false) :=
  lookup tree v ha hab hb (by simp) (by simp)

#print axioms exact_peak
end Occupancy
