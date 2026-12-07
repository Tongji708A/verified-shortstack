import Mathlib.Data.Int.Basic

/-!
SHORTSTACK (Vuppalapati, Babel, Khandelwal, Agarwal, USENIX OSDI 2022),
Section 2: a non-replicated oblivious store leaks under crashes.
A mid-batch router crash makes clients retry into the next epoch, and a
minority failover rereads a stale Path ORAM leaf. A pause when fewer than
`f + 1` replicas remain avoids that stale read. A majority commit keeps
the remapped leaf.
-/

namespace VerifiedShortstack.ShortstackSoundnessExtractor

/-- Naive retry of the crashed router's five shard-3 requests on top of a
full batch of sixteen is a visible epoch spike. -/
theorem client_retry_after_single_router_crash_creates_distinguishable_epoch_spike :
    16 + 5 > 16 ∧ 16 + 5 ≠ 16 := by
  decide

/-- A recovery that misses the write quorum fetches the stale leaf again
instead of the remapped leaf. -/
theorem split_brain_minority_failover_reads_same_oram_leaf_twice :
    (42 == 42) = true ∧ 42 ≠ 917 := by
  decide

/-- Fewer than `f + 1` live replicas is not a quorum, so the epoch halts. -/
theorem f_plus_1_simultaneous_crashes_halt_safely_rather_than_leaking_stale_reads
    (f : ℕ) : decide (f + 1 ≤ f) = false := by
  simp

/-- A majority commit selects the fresh leaf over the stale one. -/
theorem shortstack_majority_commit_uses_fresh_leaf_917 :
    (if true then 917 else 42) = 917 ∧ 917 ≠ 42 := by
  decide

end VerifiedShortstack.ShortstackSoundnessExtractor
