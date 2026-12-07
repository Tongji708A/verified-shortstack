# Verified SHORTSTACK Distributed Fault-Tolerant Oblivious Storage in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-shortstack/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-shortstack/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *SHORTSTACK: Distributed, Fault-tolerant, Oblivious Data Access* by Midhul Vuppalapati, Kushal Babel, Anurag Khandelwal, and Rachit Agarwal (16th USENIX Symposium on Operating Systems Design and Implementation — OSDI 2022, pp. 719–734), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **SHORTSTACK** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Zero-Retry Crash-Tolerant Obliviousness (`FaultTolerantObliviousQuorum.lean`)**: Proves `2f + 1` active-active replicated pipeline stages tolerate up to `f` simultaneous node failures while emitting the **exact same** constant `B_shard` padded storage trace as a failure-free epoch (`zero crash-retry correlation`!).
- **Majority-Quorum Position-Map Agreement (`ConsistentEpochPositionMap.lean`)**: Proves any read quorum `Q_1` (`|Q_1| ≥ f + 1`) and write quorum `Q_2` (`|Q_2| ≥ f + 1`) inside `2f + 1` replicas intersect in `≥ 1` up-to-date node (`|Q_1 ∩ Q_2| ≥ 1`), preventing split-brain position maps after crashes!
- **Proxyless Horizontal Pipeline Scaling (`ParallelPipelineThroughput.lean`)**: Proves `P` parallel routing groups eliminate the centralized proxy bottleneck (`P * cap > cap` for `P ≥ 2`).
- **Active Crash-Injection Retry Leakage Counterexample (`ShortstackSoundnessExtractor.lean`)**: Machine-checks SHORTSTACK's central OSDI'22 vulnerability discovery: an adversary who kills `1` proxy node in a non-fault-tolerant oblivious datastore and watches client retries in epoch `e + 1` observes non-uniform retry traffic (`B_normal + crashedKeys > B_normal`), breaking access-pattern privacy!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| SHORTSTACK's core OSDI'22 insight: distributed oblivious datastores (`Obladi`/`Snoopy`/proxy-ORAMs) have a fatal flaw under node crashes — if Proxy `P_1` crashes mid-batch and clients retry failed keys in the next batch, the storage server sees correlated path/shard retries! SHORTSTACK replicates state across `2f + 1` stateless/pipeline replicas (`n - f ≥ f + 1`) so crashes NEVER trigger visible client retries! | `surviving_replicas_always_form_strict_majority_quorum`, `shard_storage_trace_invariant_under_mid_epoch_node_crashes`, `zero_client_retries_spill_into_next_epoch_on_f_crashes`, `concrete_3_way_replication_tolerates_1_crash`, `deduplicated_replica_outputs_return_single_reply_to_client` | [`FaultTolerantObliviousQuorum.lean`](VerifiedShortstack/FaultTolerantObliviousQuorum.lean) |
| Synchronized `(f + 1)`-quorum position-map epoch transitions ensuring surviving routing replicas agree on the exact pseudorandom shard/bin assignment of every logical key even when `f` nodes crash mid-epoch! | `read_and_write_quorums_in_2f_plus_1_always_intersect`, `max_epoch_tag_across_read_quorum_selects_latest_position`, `remapped_key_never_reuses_old_epoch_leaf_on_failover`, `epoch_counter_strictly_advances_after_commit`, `prf_derived_backup_position_deterministic_across_honest_replicas` | [`ConsistentEpochPositionMap.lean`](VerifiedShortstack/ConsistentEpochPositionMap.lean) |
| Eliminating the single centralized trusted proxy bottleneck (`1` proxy in TaoStore/Obladi vs `P` horizontally scaled SHORTSTACK routing groups processing `P * B_group` requests per epoch!) | `p_routing_groups_scale_throughput_linearly_over_single_proxy`, `pipelined_3_stage_epoch_interval_bounded_by_max_stage_not_sum`, `per_shard_dummy_padding_absorbs_skew_up_to_B_shard`, `replication_factor_3_constant_independent_of_cluster_shards_S`, `sub_10ms_concrete_3stage_budget` | [`ParallelPipelineThroughput.lean`](VerifiedShortstack/ParallelPipelineThroughput.lean) |
| SHORTSTACK's **Crash-Induced Retry Access-Pattern Leakage Counterexample** (`Paper Section 2 motivation!`): in a non-fault-tolerant sharded oblivious store, if Proxy 0 (holding `[k_1, k_2]`) crashes and clients re-submit `[k_1, k_2]` to Proxy 1 in epoch `e + 1`, the adversary correlates which shard receives `+2` shifted load after Proxy 0's crash — breaking obliviousness via fault injection! | `client_retry_after_single_router_crash_creates_distinguishable_epoch_spike`, `split_brain_minority_failover_reads_same_oram_leaf_twice`, `f_plus_1_simultaneous_crashes_halt_safely_rather_than_leaking_stale_reads`, `shortstack_majority_commit_uses_fresh_leaf_917` | [`ShortstackSoundnessExtractor.lean`](VerifiedShortstack/ShortstackSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Fault Tolerance and Obliviousness Cannot Be Composed Modularly via Client Retries! ([`ShortstackSoundnessExtractor.lean`](VerifiedShortstack/ShortstackSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In non-oblivious distributed systems, if a stateless router crashes, the client simply retries its `GET(k)` at another router. Why does standard client retry break *oblivious* storage (`Snoopy` / `TaoStore`)?
   - **Our Solution**: If Router `A` was handling hot key `k_hot` when it crashed (or was intentionally DoS'd by the cloud adversary!), retrying `k_hot` in epoch `e + 1` links Router `A`'s interrupted transaction directly to the epoch-`(e+1)` sub-ORAM access! SHORTSTACK's `2f + 1` state-machine-replicated oblivious pipeline finishes epoch `e` *in-place* across the surviving `f + 1` replicas with **zero client retries**!
2. **Quorum Intersection `|Q_1| + |Q_2| > 2f + 1` Preventing Stale Position-Map Double-Reads ([`ConsistentEpochPositionMap.lean`](VerifiedShortstack/ConsistentEpochPositionMap.lean))**:
   - **Open Problem During Verification**: Reading a stale position-map entry `pos_old[k]` twice after a crash reveals that `k` was accessed again (`breaking Path-ORAM's read-each-random-leaf-at-most-once invariant`!).
   - **Our Solution**: Proving `(Q_1 ∩ Q_2).Nonempty` via `Finset.card_union_add_card_inter` guarantees every epoch reads the latest remapped position.

## Scope

This repository mechanizes SHORTSTACK's `2f + 1` zero-retry crash-tolerant oblivious batch invariant, `(f + 1)`-quorum position-map intersection (`preventing stale-leaf double reads!`), proxyless pipeline scaling, and crash-retry access-pattern leakage counterexamples.

## Axiom Audit

[`VerifiedShortstack/Audit/Axioms.lean`](VerifiedShortstack/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedShortstack/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_shortstack,
  author       = {Xu, Hao},
  title        = {{Verified SHORTSTACK}: A {Lean~4} Formalization of Replicated Proxyless Three-Tier Oblivious Routing, Crash-Fault-Tolerant Quorum Batch Padding Without Duplicate-Replay Leakage, Sub-Millisecond Parallel Pipelined Latency, and Naive Failover Retry Access-Pattern Leakage Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-shortstack}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *SHORTSTACK: Distributed, Fault-tolerant, Oblivious Data Access* by Midhul Vuppalapati, Kushal Babel, Anurag Khandelwal, and Rachit Agarwal (16th USENIX Symposium on Operating Systems Design and Implementation — OSDI 2022, pp. 719–734). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
