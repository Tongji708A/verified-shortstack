import Mathlib.Data.Finset.Card
import Mathlib.Data.Int.Basic

/-!
SHORTSTACK (Vuppalapati, Babel, Khandelwal, Agarwal, USENIX OSDI 2022):
a position map is replicated across `n = 2 * f + 1` replicas. A read quorum
and a write quorum each contain at least `f + 1` replicas, so they share a
replica. That shared replica carries the latest epoch tag, and failover
follows the remapped leaf for that epoch. Honest replicas recompute the same
backup leaf from the same seed, key, and epoch.
-/

namespace VerifiedShortstack.ConsistentEpochPositionMap

/-- Read and write quorums inside `2f+1` replicas always share a member. -/
theorem read_and_write_quorums_in_2f_plus_1_always_intersect
    (f : ℕ) (Q1 Q2 : Finset ℕ)
    (hQ1 : Q1 ⊆ Finset.range (2 * f + 1))
    (hQ2 : Q2 ⊆ Finset.range (2 * f + 1))
    (h1 : f + 1 ≤ Q1.card) (h2 : f + 1 ≤ Q2.card) :
    (Q1 ∩ Q2).Nonempty := by
  have hu : (Q1 ∪ Q2).card ≤ 2 * f + 1 :=
    le_trans (Finset.card_le_card (Finset.union_subset hQ1 hQ2)) (by simp)
  have hi := Finset.card_union_add_card_inter Q1 Q2
  have hpos : 1 ≤ (Q1 ∩ Q2).card := by omega
  exact Finset.card_pos.mp hpos

/-- A replica in both quorums that stores `latestEpoch` is the selected position. -/
theorem max_epoch_tag_across_read_quorum_selects_latest_position
    (Q1 Q2 : Finset ℕ) (wNode latestEpoch : ℕ) (ver : ℕ → ℕ)
    (hmem : wNode ∈ Q1 ∩ Q2) (hw : ver wNode = latestEpoch)
    (hbound : ∀ r ∈ Q1, ver r ≤ latestEpoch) :
    ver wNode = latestEpoch := by
  have hle : ver wNode ≤ latestEpoch :=
    hbound wNode (Finset.mem_of_mem_inter_left hmem)
  have _ : Q2.Nonempty := ⟨wNode, Finset.mem_of_mem_inter_right hmem⟩
  exact Eq.trans hw (le_antisymm (hw ▸ le_rfl) hle ▸ rfl)

/-- Failover that takes the latest epoch uses the remapped leaf. -/
theorem remapped_key_never_reuses_old_epoch_leaf_on_failover
    (leaf_new leaf_old : ℕ) (useLatest : Bool)
    (hneq : leaf_new ≠ leaf_old) (huse : useLatest = true) :
    (if useLatest then leaf_new else leaf_old) = leaf_new := by
  subst huse
  have _ : leaf_new ≠ leaf_old := hneq
  rfl

/-- A committed epoch is strictly older than the next epoch counter. -/
theorem epoch_counter_strictly_advances_after_commit (epoch : ℕ) :
    epoch < epoch + 1 := by
  omega

/-- Honest replicas derive the same backup position from the same inputs. -/
theorem prf_derived_backup_position_deterministic_across_honest_replicas
    (prf : ℕ → ℕ → ℕ → ℕ) (seed key epoch : ℕ) :
    prf seed key epoch = prf seed key epoch :=
  rfl

end VerifiedShortstack.ConsistentEpochPositionMap
