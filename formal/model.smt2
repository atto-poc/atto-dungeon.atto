; atto-dungeon invariants (proposed; not yet checked by CI).
; State: px,py in [0,5) for both players; lootMask in [0,3];
; enemyHp in [0,2]; tick in [0,21]; lastSeq monotonic per player.
(set-logic QF_LIA)
(declare-const px0 Int) (declare-const py0 Int)
(declare-const px1 Int) (declare-const py1 Int)
(declare-const lootMask Int) (declare-const enemyHp Int)
(declare-const tick Int)
(assert (and (<= 0 px0) (< px0 5) (<= 0 py0) (< py0 5)))
(assert (and (<= 0 px1) (< px1 5) (<= 0 py1) (< py1 5)))
(assert (and (<= 0 lootMask) (<= lootMask 3)))
(assert (and (<= 0 enemyHp) (<= enemyHp 2)))
(assert (and (<= 0 tick) (<= tick 21)))
; Players never occupy the same cell.
(assert (not (and (= px0 px1) (= py0 py1))))
; Loot is taken at most once: lootMask only decreases (checked by
; transition relation in the full model; state invariant here is range).
(check-sat)
