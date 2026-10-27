---
name: temporal-proof
description: Change or diagnose civil-time/provider resolution, recurrence continuation, date windows, slot grids or DST semantics when deterministic alternatives, ordering or cursor identity can change. Excludes UI and persistence mechanisms.
user-invocable: false
---

# Prove temporal meaning and continuation

Input: the explicit query, provider/context and temporal policy, expected
original coordinates and actual result. Output: a minimized causal case or
conforming change with independent temporal assertions and consumer proof limits.

Read the affected facade operation in [ExBooking](../../../lib/ex_booking.ex),
[TimeZoneProvider](../../../lib/ex_booking/time_zone_provider.ex) and its owner
under `lib/ex_booking/`. Preserve the distinction between supplied `now`, nominal
local labels, original UTC instants, clipped availability and query horizons.
Capture duration/grid, timezone basis, complete ambiguity alternatives, policy,
ordering and cursor state before changing an algorithm.

For civil queries, use [civil multiplicity tests](../../../test/ex_booking/civil_multiplicity_test.exs).
A provider may return more than two alternatives: validate the complete native
shape and increasing UTC order, apply the selected fold policy to that complete
set, then apply the query horizon as the contract requires. Do not replace the
provider's original coordinates with clipped or reconstructed dates. Preserve
malformed-output refusal, redacted provider errors and visible implementation
faults according to the actual callback contract.

For recurrence, use [occurrence tests](../../../test/ex_booking/occurrences_test.exs).
Check global COUNT, inclusive rule UNTIL versus exclusive query `until`, stable
original ordinal/instant, cursor advancement and the empty final continuation.
Resume binds the immutable original provider/context and timezone basis; changed
basis must not silently continue. Concatenating pages should equal the same
bounded query without duplication or loss. Civil queries have no recurrence
cursor; do not transfer one mechanism's state to the other.

Use independent expected instants and a relevant algebraic/property oracle,
not a second copy of the implementation. Include the affected equality,
microsecond, half-open adjacency, gap/fold and grid/duration boundaries.
[Stockholm/New York fixtures](../../../test/ex_booking/dst_fixtures_test.exs)
and [slotting assertions](../../../test/ex_booking/slotting_test.exs) are existing
starting points. Availability gap snapping and recurrence gap skipping are
different policies; deterministic inputs cannot consult ambient clock/config.

For a regression, retain the seed and minimized input and rerun the discriminating
assertion. Use [verification](../verify/SKILL.md) for the existing full gate and
packaged provider/cursor examples when the public seam changes. A pure snapshot
or returned intent never proves consumer-owned atomic reservation or effect
execution. Keep those downstream claims separate from kernel correctness.
