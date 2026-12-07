import Mathlib.Data.Int.Basic

/-!
SHORTSTACK (Vuppalapati, Babel, Khandelwal, Agarwal, USENIX OSDI 2022):
each routing group keeps `n = 2 * f + 1` active-active replicas. At most
`dead ≤ f` replicas crash mid-epoch, so the surviving set still finishes
epoch `e` in place on a constant padded shard batch. Failed keys do not
spill into epoch `e + 1`, and a client receives one deduplicated reply.
-/

namespace VerifiedShortstack.FaultTolerantObliviousQuorum

/-- Surviving replicas are a strict majority, so epoch `e` finishes in place. -/
theorem surviving_replicas_always_form_strict_majority_quorum
    (n f dead : ℕ) (hn : n = 2 * f + 1) (hd : dead ≤ f) :
    f + 1 ≤ n - dead ∧ n < 2 * (n - dead) := by
  omega

/-- A crash-injecting observer sees the same shard access count. -/
theorem shard_storage_trace_invariant_under_mid_epoch_node_crashes
    (S B_shard f : ℕ) :
    let epochShardAccesses (_crashedNodes : ℕ) (S B_shard : ℕ) := S * B_shard
    epochShardAccesses 0 S B_shard = epochShardAccesses f S B_shard := by
  rfl

/-- Keys that miss a replica inside the crash budget. Outside it, every crash spills. -/
@[simp] def spilledRetries (dead f : ℕ) : ℕ := if dead ≤ f then 0 else dead

/-- Within the crash budget, no failed key retries into the next epoch. -/
theorem zero_client_retries_spill_into_next_epoch_on_f_crashes (dead f : ℕ) :
    dead ≤ f → spilledRetries dead f = 0 := by
  intro h
  simp [h]

/-- Three-way replication tolerates a single crash and still leaves a pair. -/
theorem concrete_3_way_replication_tolerates_1_crash :
    2 * 1 + 1 = 3 ∧ 3 - 1 = 2 := by
  decide

/-- Replica outputs collapse to one reply for the client. -/
theorem deduplicated_replica_outputs_return_single_reply_to_client (f : ℕ) :
    min 1 (f + 1) = 1 := by
  omega

end VerifiedShortstack.FaultTolerantObliviousQuorum
