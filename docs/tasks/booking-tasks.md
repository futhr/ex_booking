# ExBooking Tasks

Single roadmap for `ex_booking`.

Specs explain the current code contracts. This file is the only place that tracks
planned, in-progress, or completed repo work. If a task belongs to a consumer app,
adapter package, Ash wrapper, UI, CRM/GTM layer, analytics layer, billing system,
or provider integration, do not add it here.

Legend:

```text
[x] complete
[ ] planned / not started
[~] in progress
[-] delegated / not an in-repo task
```

## Pool availability (SP.03 and SP.07, A17)

- [x] Reuse the occupancy index for a grid of requests. Check every
  queried peak against direct counts and confirm the same decisions
  through single-request validation.
- [x] Verify the boundary rules on compiled code and benchmark sparse,
  busy and single-slot grids. Keep proof tools out of the Hex archive.

## October dependency and CI cache maintenance

- [x] Refresh dependency versions and review their release notes.
- [x] Isolate dependency and PLT caches by resolved OTP/Elixir versions in CI
  and publication; retain regressions for runtime collisions and patch changes.
- [x] Pass the full local gate.
- [x] Qualify the maintenance commits in hosted CI and verify the final archive
  dependency matrix before tagging.

The runtime dependency surface remains `tz` and `nimble_options`. Cache
regressions first failed on the mixed 1.18/28 and 1.20/29 dependency key and
the publication PLT's unchanged key after an OTP patch change.

ExCheck is updated to 0.17.1; all other locked packages and pinned Actions
already match the current releases. `mix check --no-retry` passed 455 checks
(90 doctests, 35 properties, 330 tests; seed 25136), with 97.3% line coverage,
the extracted consumer and all six notebooks. The checks for absent optional
ex_knigge, gettext, knigge, sobelow and usage_rules packages remain skipped.

[Hosted CI](https://github.com/futhr/ex_booking/actions/runs/39988040643)
passed all six jobs for `2e4129c`, including Elixir 1.18/OTP 28,
Elixir 1.19/OTP 28 and Elixir 1.20/OTP 29 consumers. GitOps generated the
0.3.0 release metadata and notebook pins. The initial parallel release gate
encountered a local Hex 2.5.1 `cache.ets` write error (`:eaccess`) in the
archive helper. No dependency code or cache permissions were changed.
`mix check --no-retry --no-parallel` then passed all required checks and
455 ExUnit checks (seed 711129), with 97.5% line coverage.
`mix verify.package --matrix` passed locked, fresh, minimum
(`tz 0.28.0`, `nimble_options 1.1.0`) and optional-runtime dependency
consumers, no-start queries and every packaged notebook setup/example cell.

## Library boundary and UTC normalization review

Contracts: [SP.08](../specs/SP.08-occurrence-enumeration.md) and
[SP.09](../specs/SP.09-civil-occurrences.md).

- [x] Verify generic provider/consumer ownership, canonical UTC normalization
  for offset-bearing UTC-named values, supported-coordinate refusals and
  concurrent immutable contexts; qualify the full gate, archive dependency
  matrix and locally available supported runtimes.

Review of `3fa614c` on 2026-10-15 found a normalization defect in both new
query operations: a timezone shift to an already matching `Etc/UTC` name retained
supplied offsets and metadata, allowing unsupported UTC coordinates through the
year check. Independent regressions failed against that revision. Normalization
now computes the instant from native fields and total offset, emits canonical
UTC metadata and preserves microsecond value/precision. The regression property
covers generated offsets and fractional instants; literal cases cover both UTC
year boundaries and the wider civil offset profile. Thirty-two concurrent
queries retain independent immutable period tables.

The provider remains a public module/binary-context behaviour. The library owns
bounded temporal calculation; timezone parsing, clock trust, schedule identity,
persistence and execution remain consumer-owned. No runtime dependency, process,
global configuration or consumer-specific branch was introduced.

`mix check --no-retry` passed 436 checks (87 doctests, 33 properties, 316 tests;
seed 564498) with 97.2% line coverage on Elixir 1.20.4/OTP 29.0.4.
Compilation, formatter, Credo, Dialyzer, security/dependency audits, Doctor,
ExDoc and the actual extracted archive consumer passed. Doctor reported 100%
documentation, module documentation and public specification coverage. The five
absent optional packages listed in the earlier civil records remain inapplicable.
`mix verify.package --matrix` passed locked, fresh, minimum and optional
dependency consumers, no-start civil queries and all six packaged notebooks.
The same 436 ExUnit checks passed on Elixir 1.18.4 and 1.19.6 with OTP 28.5.0.7
(seeds 681410 and 294396).

An isolated public consumer snapshot at
`d1b2e87bdc82bd0138887931a9f40a2236ff2fdc` executed its unchanged archive
calendar/civil harness against producer archive
`sha256:47a7b823391e7710d69f10a31c541dd1ba76e60a66e0692802df5d7be6519dae`.
All 19 cases passed (seed 184799), including a separate no-application-start
civil query. The active consumer checkout was not modified. This is local
software evidence; hosted CI, publication and host scheduling remain separate.

## Bounded civil-time queries

Contract: [SP.09](../specs/SP.09-civil-occurrences.md).

- [x] Implement immutable CivilOccurrence and thin facade/domain operation;
  validate exact required options and native temporal values before callbacks.
- [x] Enumerate the explicit finite weekday/time span with selected gap/fold
  policy, original UTC filtering, round-trip checks and strict UTC ordering.
- [x] Execute independent CIV-T1–T5 UTC/DST, malformed-input, callback-bound,
  partition and retry cases, including the separately bounded civil offset profile.
- [x] Exercise CIV-T6 through doctests and the actual extracted archive consumer;
  run the full quality milestone and preserve existing recurrence/availability.

Development validation on 2026-10-15 used the working tree based on `f516b2d`,
Elixir 1.20.4/OTP 29.0.4 and unchanged repository dependencies/toolchain.
`mix check --no-retry` passed 425 checks (87 doctests, 31 properties, 307 tests;
seed 661512), with 97.1% line coverage, compiler/formatter/Credo, dependency and
security audits, Dialyzer, Doctor and ExDoc. Doctor reports 100% documentation,
module documentation and public specification coverage. Optional checks for
absent ex_knigge/gettext/knigge/sobelow/usage_rules packages were skipped.
The focused suite also exercised existing original occurrences and provider
compatibility. Civil cases cover both DST zones, maximum 366 resolutions and
732 localizations, strict ordering, late refusal without partial results and
independent Gregorian partition/retry properties.

The actual extracted archive passed a fresh production consumer, the README
quick start and all six notebooks. A separate process executed the civil API
with neither ex_booking nor tz started. Temporary consumers/archive/notebook
directories were removed by the verifier. This adds no runtime dependency,
process, clock confidence or consumer scheduling policy. These are local checks;
registry publication, hosted CI and downstream scheduling remain separate.

## Complete civil ambiguity

Contract: [SP.09 CIV-06](../specs/SP.09-civil-occurrences.md#optional-complete-civil-resolution).

- [x] Add the optional complete civil callback and local fold positions while
  preserving legacy provider helpers and original recurrence behavior.
- [x] Enforce the existing total localization budget before each complete label;
  cover all policies, malformed discarded alternatives, no fallback and exact bounds.
- [x] Execute CIV-T7 through independent providers and the actual no-start archive
  consumer; run the owning public-API quality milestone and record evidence.

Development validation on 2026-10-15 used the working tree based on `a0f61d6`,
Elixir 1.20.4/OTP 29.0.4 and unchanged repository dependencies/toolchain.
`mix check --no-retry` passed 429 checks (87 doctests, 31 properties, 311 tests;
seed 774847), with 97.1% line coverage, compiler/formatter/Credo, dependency and
security audits, Dialyzer, Doctor and ExDoc. Doctor reports 100% documentation,
module documentation and public specification coverage. Optional checks for
absent ex_knigge/gettext/knigge/sobelow/usage_rules packages were skipped.

Independent provider fixtures check complete sets of 2, 3, 9 and 732 alternatives,
literal original UTC coordinates, stable local fold positions after filtering,
every policy, invalid discarded candidates and legacy callback isolation.
A two-label query succeeds at exactly 732 localizations; a 367-alternative label
followed by another refuses before any localization of the second label.
A 733-candidate result refuses before localization. Refusal and faults never
invoke the legacy fallback. Existing original-occurrence/provider suites passed.

The actual extracted archive executed a threefold query and literal UTC/tag
assertions in a fresh process with neither ex_booking nor tz started. The fresh
production consumer, README quick start and all six notebooks also passed.
The verifier removed its temporary consumer/archive/notebook directories;
generated local documentation was removed after review. This is local software
evidence; registry publication, hosted CI and downstream adoption are separate.

An independent review of `16a9d0d` on 2026-10-15 added a coherent synthetic
period-table fixture: two successive backward transitions produce three valid
UTC interpretations of one local label. Boundary assertions and a generated
property check original coordinates, the filtered third fold and independent
immutable provider contexts. The API remains a pure calculation over supplied
data; serialization, clock trust, schedule identity, persistence and execution
policy belong to consumers. No production change or runtime dependency was
needed for this review.

The final `mix check --no-retry` passed 431 checks (87 doctests, 32 properties,
312 tests; seed 631696) with 97.1% line coverage and every required component
green. `mix verify.package --matrix` passed locked, fresh, minimum and optional
dependency consumers, including no-start civil queries and all six notebooks.
The same optional package checks listed above remained inapplicable.

An isolated consumer snapshot at `eb1380ae7a7d37d127143c1e0826467d01eda93d`
also executed its existing public calendar/civil archive harness against the
extracted producer archive
`sha256:5e1b12fbe5fa9e72f02ff7e79674dd35e415fb4aea87222f7ea01cfa50ae1fb2`.
All 19 cases passed (seed 994054), including threefold projection, filtering,
work refusal and legacy recurrence compatibility. A separate civil query kept
the producer, consumer library and timezone application unstarted. The active
consumer checkout was not modified. This verifies public integration with that
exact development archive; it does not claim registry publication or host
scheduling qualification.

## Explicit date windows

Contract: [SP.10](../specs/SP.10-date-windows.md).

- [x] Add DatedOccurrence and bounded inclusive date-window selection through
  the public facade; preserve optional instants and consumer input order.
- [x] Exercise DW-T1-T6, independent properties, malformed native inputs,
  exact bounds and the extracted archive consumer; pass the full quality gate.

Integration with the incoming civil-time queries passes the complete local
`mix check --no-retry --no-parallel` on 2026-10-15, Elixir 1.20.4/OTP 29.0.4:
448 checks (90 doctests, 34 properties, 324 tests), 97.2% project line coverage,
warnings-as-errors compilation, format, strict Credo, Dialyzer, Doctor, ExDoc,
both dependency audits and the extracted consumer/notebook corpus. CalendarWindow
has 100% reported line coverage; Doctor reports 100% docs, moduledocs and specs.
Additional regressions exercise the 100000-entry boundary, per-entry error
precedence and UTF-8 reference byte limits. The independent generated date
oracle spans years 0000-9999. Both new query APIs execute from the extracted
archive without starting ExBooking or Tz.

`mix verify.package --matrix` passes locked, fresh, minimum and optional-runtime
dependency consumers, including every packaged notebook setup/example cell.
Optional absent-package checks for ex_knigge, gettext, knigge, sobelow and
usage_rules remain skipped under the existing configuration. These are local
library/archive results; runtime dependencies and the lockfile remain unchanged.

The same 448 checks, warnings-as-errors compilation, fresh extracted consumer
and all notebook setup/examples also pass on Elixir 1.18.4/OTP 28.5.0.7 and
Elixir 1.19.6/OTP 28.5.0.7. The 1.18 coverage gate reports 97.2%. These local
runtime lanes do not certify hosted CI, downstream applications or publication.

## Original recurrence occurrences

Contract: [SP.08](../specs/SP.08-occurrence-enumeration.md).

- [x] Add immutable Occurrence/Page/Cursor values and public facade/domain API;
  validate the closed options, explicit time-zone database/basis and native inputs.
- [x] Implement original calendar enumeration, global COUNT/UNTIL and bounded
  query/cursor traversal; retain existing availability and interval APIs.
- [x] Exercise OCC-T1–T7 with independent calendar-day properties, both DST
  zones, tampered cursors, precision/year boundaries and exact work ceilings.
- [x] Exercise OCC-T8 through the real archive consumer; run the existing full
  validation gate and record actual limitations before completion.

- [x] Add bounded explicit immutable timezone providers and OCC-T9 independent
  contexts/DST/cursor/archive checks without changing module-based APIs.

Development validation on 2026-10-13 used the working tree based on `f73193c`,
Elixir 1.20.4/OTP 29.0.4 and unchanged repository locks. The complete
`mix check --no-retry` passed 401 tests (78 doctests, 29 properties, 294 tests)
with 97.0% line coverage, compiler/format/Credo/Dialyzer/Doctor/ExDoc, security
audits and the actual archive consumer/notebook setup corpus. Optional checks
for absent ex_knigge/gettext/knigge/sobelow/usage_rules packages were skipped;
they are not this repository's required tools. This is local software evidence,
not registry publication or a real application's durable scheduling.
The final pre-commit run repeated the full gate successfully and also passed
`mix verify.package --matrix` in locked, fresh, minimum-direct-dependency and
optional-Mint/CAStore modes, including all packaged notebook examples. Reference,
skill/discovery, whitespace and unchanged lock/toolchain checks also passed.

## September 11 production hardening

Progress: 7/7 batches verified. The [findings and resolution report](../research/R.06-production-hardening.md)
records reproductions, commit evidence, measurements and remaining limitations.

- [x] Validate temporal fields before arithmetic across intervals, options,
  schedule windows/overrides, daily counts, fairness, holds and recurrence (SP.02/SP.03).
- [x] Parse ICS quoted parameters, reject ambiguous FBTYPE and malformed encoding,
  and bound duration arithmetic (SP.06).
- [x] Validate native JSCalendar keys and exact tokens, bound duration arithmetic,
  and traverse nested Groups without repeated merges (SP.06).
- [x] Reject empty RRULE parts and BYDAY elements; check DTSTART zone conversion (SP.06).
- [x] Reject signs in RRULE numbers and in RRULE and FREEBUSY dates (SP.02).
- [x] Preflight supplied hold shape before availability rejection (SP.05).
- [x] Correct snapshot, metadata, precision and grid documentation; retain
  executable evidence for existing non-divisor clock steps (SP.00/SP.02/SP.03/SP.05).
- [x] Verify final archive consumers with locked, fresh and compatible minimum
  runtime dependencies, optional timezone dependencies present/absent, runtime
  matrix, notebooks, complete gate and comparable hot-path measurements (SP.07).

## Operating Rules

```text
[x] Read AGENTS.md before changing code.
[x] Keep lib/ex_booking.ex as the public facade.
[x] Keep implementation in flat modules under lib/ex_booking/.
[x] Keep specs descriptive, not roadmap-shaped.
[x] Keep this file as the single roadmap.
[x] Update the matching SP.NN spec with behavior changes.
[x] Run mix check --no-retry before every handoff commit.
[x] Do not add runtime dependencies beyond tz and nimble_options without discussion.
```

## Quality Gates

```text
[x] mix format --check-formatted
[x] mix compile --warnings-as-errors
[x] mix credo --strict
[x] mix deps.audit
[x] mix dialyzer
[x] mix doctor
[x] mix docs
[x] mix test --cover
[x] mix check --no-retry
```

## SP.00 — Repository Overview

Spec: `docs/specs/SP.00-overview.md`

```text
[x] Document the pure-kernel boundary.
[x] Document which concerns belong outside this repo.
[x] Document the purity and determinism contract.
[x] Document the ownership rule for in-repo versus delegated work.
[x] Keep repo navigation and module maps in docs/README.md.
[x] Point roadmap ownership to docs/tasks/booking-tasks.md only.
[x] Keep external repo architecture out of normative specs.
```

## SP.01 — Public Structs

Spec: `docs/specs/SP.01-data-model.md`

```text
[x] ExBooking.Interval struct and interval metadata.
[x] ExBooking.AvailabilityRule windows, overrides, blackouts, and policy fields.
[x] ExBooking.Resource generic busy intervals, capacity reservations,
    booking-specific daily counts, fairness, and metadata.
[x] ExBooking.Reservation explicit interval and capacity consumption.
[x] ExBooking.MeetingType duration, grid step, buffers, participants, policies.
[x] Validate availability-facing meeting fields and resource capacities/timezones
    before temporal or capacity work.
[x] ExBooking.Request slot, preferred resources, routing context, metadata.
[x] ExBooking.Decision status, alternatives, reasons, events, intents.
[x] ExBooking.Hold consumer-supplied temporary reservation data.
[x] ExBooking.Event canonical lifecycle event payload.
```

## SP.02 — Public Facade API

Spec: `docs/specs/SP.02-public-api.md`
File: `lib/ex_booking.ex`

```text
[x] available_slots/4 validates options and delegates to Availability.assemble/4.
[x] validate_request/5 validates one requested slot and returns all reasons.
[x] decide/5 validates, assigns, emits events/intents, and returns alternatives.
[x] reschedule/6 releases the existing slot in computation and emits move intents.
[x] evaluate_cancellation/3 returns pure cancellation-policy facts.
[x] cancel/3 emits pure cancellation decision and intents.
[x] expire_hold/2 emits pure hold-expiry decision and release intent.
[x] mark_no_show/3 emits pure no-show decision.
[x] assign/3 delegates standalone deterministic assignment.
[x] Reject absent and malformed standalone slots before invoking the scorer.
[x] expand_rrule/4 delegates RRULE subset expansion.
[x] import_ics_free_busy/1 delegates ICS FREEBUSY normalization.
[x] import_jscalendar_busy/1 delegates decoded JSCalendar busy mapping.
[x] Unknown options are rejected with stable malformed-input errors.
[x] Function-specific option schemas reject options that have no meaning at
    that entry point.
[x] Validate request meeting-type identity, exact slot duration, and horizon
    shape before decision work; return SP.02 tagged errors without raising.
[x] Preflight availability inputs with stable errors before assignment,
    timezone conversion, arithmetic, or slot generation.
```

## SP.03 — Temporal Availability Algorithms

Spec: `docs/specs/SP.03-algorithms.md`
Files: `interval.ex`, `schedule.ex`, `slotting.ex`, `availability.ex`, `policy.ex`

```text
[x] Interval.new/3 and new!/3 validate half-open intervals.
[x] Interval.overlaps?/2, contains?/2, subtract/2, subtract_all/2.
[x] Interval.merge/1, clip/2, inflate/3, duration_min/1.
[x] Schedule.expand/3 resolves DST ambiguity to first occurrence.
[x] Schedule.expand/3 snaps spring-forward gaps forward.
[x] Schedule.expand/3 handles cross-midnight windows.
[x] Schedule.expand/3 applies date overrides and blackouts.
[x] Schedule.expand/3 rejects invalid timezones and malformed weekly/override
    windows with stable tagged errors.
[x] Slotting.generate_slots/4 keeps slot interval independent of duration.
[x] Slotting.generate_slots/4 supports :free_start and :clock alignment.
[x] Availability.assemble/4 builds deterministic available slots.
[x] Availability.eligible/5 supports :one, :collective, and :pool.
[x] Availability.validate/5 returns all policy/conflict reasons.
[x] Policy.violations/4 covers lead time, booking window, and daily cap.
[x] Policy.notice_ok/3 covers cancellation/reschedule notice rules.
[x] Require requested slots to be wholly contained in expanded rule
    offerability, including overrides and blackout subtraction.
```

## SP.04 — Assignment

Spec: `docs/specs/SP.04-assignment.md`
File: `lib/ex_booking/assignment.ex`

```text
[x] :first_available strategy.
[x] :round_robin strategy.
[x] :least_recently_booked strategy.
[x] :weighted strategy.
[x] :priority strategy.
[x] :owner_first strategy with fallback.
[x] Opaque scorer ranks before strategy key.
[x] Single-resource selection agrees with the full ranking and preserves scorer errors.
[x] Routing context is passed to scorer and never inspected by the kernel.
[x] Final tie-break is resource id ascending.
[x] Empty eligible resource pool returns :no_eligible_resource.
[x] Reject unsupported strategy shapes/fallbacks and non-positive weighted
    strategy weights with SP.02 tagged errors before sorting or division.
[x] Validate all supplied fairness fields and convert invalid/raised scorer
    results into SP.02 tagged errors before sorting.
```

## SP.05 — Lifecycle Events And Intents

Spec: `docs/specs/SP.05-lifecycle-and-events.md`
Files: `decision.ex`, `event.ex`, `hold.ex`, `lib/ex_booking.ex`

```text
[x] Decision status vocabulary: :ok, :conflict, :policy_reject, :needs_routing.
[x] Decision reasons use stable tagged tuples.
[x] Decision alternatives are horizon-bound and deterministic.
[x] Hold is pure consumer-supplied data.
[x] Event vocabulary covers reserved, confirmed, rescheduled, canceled, expired, no_show.
[x] decide/5 emits confirmation or reservation events/intents.
[x] reschedule/6 emits reschedule events/intents.
[x] cancel/3 emits cancellation events/intents.
[x] expire_hold/2 emits expiry event and release intent.
[x] mark_no_show/3 emits no-show event.
[x] Intents are ordered persist-first.
[x] Consumers stamp event ids and occurred_at outside the kernel.
[x] Validate supplied holds against the canonical meeting type, requested slot,
    and deterministic assigned resource ids before emitting reservation output.
[x] Preflight lifecycle intervals, notice policies, and hold fields before
    policy arithmetic or event construction.
```

## SP.06 — Standards Interop Helpers

Spec: `docs/specs/SP.06-standards-interop.md`
Files: `rrule.ex`, `icalendar.ex`, `jscalendar.ex`

```text
[x] RRule supports FREQ=DAILY.
[x] RRule supports FREQ=WEEKLY.
[x] RRule supports INTERVAL, COUNT, UTC UNTIL, weekly BYDAY.
[x] RRule rejects unsupported parts explicitly.
[x] ICalendar normalizes UTC FREEBUSY start/end periods.
[x] ICalendar normalizes UTC FREEBUSY start/duration periods.
[x] ICalendar unfolds folded lines and merges busy intervals.
[x] ICalendar rejects unsupported local date-times.
[x] ICalendar treats FBTYPE=FREE as free and applies RFC 5545 defaults and
    unknown-token behavior without weakening malformed-period errors.
[x] ICalendar accepts RFC 5545 week durations and rejects invalid duration
    mixtures, empty time components, and zero durations.
[x] JSCalendar maps decoded Event objects to busy intervals.
[x] JSCalendar maps decoded Group entries to busy intervals.
[x] JSCalendar ignores free/cancelled events.
[x] JSCalendar rejects floating times and recurrence rules.
```

## SP.07 — Validation

Spec: `docs/specs/SP.07-validation.md`
Files: `test/**`, `mix.exs`, `.doctor.exs`, `.credo.exs`, `.formatter.exs`

```text
[x] Doctests cover public happy paths.
[x] Example tests cover module behavior and error vocabulary.
[x] Property tests cover interval algebra and slotting laws.
[x] DST corpus covers Europe/Stockholm and America/New_York.
[x] Determinism tests cover stable ordering and assignment tie-breaks.
[x] Coverage gate stays >= 95% excluding test/support.
[x] Doctor keeps moduledoc and public specs complete.
[x] mix check --no-retry is the final local gate.
[x] Verify archive consumers and notebook installs ignore all four inherited
    Mix path variables with the sentinel regression and complete local gate.
[x] Add regression tests for request/offerability/hold validation, malformed
    strategy/horizon/weight inputs, and iCalendar FBTYPE behavior.
[x] Add facade and Schedule regressions for malformed meeting fields,
    capacities, timezones, and schedule windows.
[x] Add nested availability/resource/reservation/count/rule/request validation,
    UTC interval invariants, lifecycle-policy validation, and scorer regressions.
```

## Documentation — Livebooks

```text
[x] Publish runnable Livebook tutorials for the full public surface
    (notebooks/, HexDocs Livebooks group, README Livebooks section).
[x] Guard notebook drift: evaluate every cell, verify saved outputs, and pin
    the setup-cell version to mix.exs (test/notebooks_test.exs,
    scripts/regen_notebook_outputs.exs).
```

## Completed Hardening Decisions

```text
[x] Redesign reschedule release inputs so only the identified booking/resource
    claims are removed; interval equality alone must not erase unrelated busy
    time (SP.02/SP.05, breaking API work).
[x] Add capacity-consumption facts to booking reservations; overlapping interval
    count is not a sufficient capacity model (SP.01/SP.03, breaking data-model
    work).
[x] Return an explicit seat allocation for :pool decisions (SP.01/SP.04,
    breaking decision-model work).
[x] Supply booking-specific daily-count facts instead of deriving daily caps
    from every generic :busy calendar interval (SP.01/SP.03).
[x] Complete the initial public-input hardening for temporal structs and timezones across
    availability/lifecycle entry points (SP.01/SP.02/SP.03).
[x] Validate hand-built RRULE values before stream construction, preserve zoned
    wall time across DST, and normalize recurrence output to UTC (SP.02/SP.06).
[x] Reject malformed FREEBUSY properties without a value separator
    (SP.02/SP.06).
[x] Align JSCalendar Group entries and duration/local-date-time parsing with RFC
    8984 arrays and fractional seconds; remove the invented id-keyed shape from
    the normative contract (SP.02/SP.06).
[x] Profile availability hot paths; replace Cartesian collective interval
    intersection with an equivalent linear two-pointer walk and quadratic
    rejection-reason appends with order-preserving reverse accumulation.
[x] Profile RRULE walking from distant DTSTART (historical R.04 decision).
    September audit A04 supersedes retaining the weekly day-by-day walk:
    large INTERVAL values required explicit horizon bounds and active-week jumps.
    COUNT ordinals and DST behavior remain regression-tested.
```

## Delegated Outside This Repo

These are intentionally not roadmap tasks for `ex_booking`:

```text
[-] Phoenix UI, routes, controllers, LiveView, embeds.
[-] Ash resources or action wrappers.
[-] Ecto schemas, migrations, repositories, transactions.
[-] Google, Outlook, CalDAV, Zoom, Meet, Teams, Slack, email, SMS adapters.
[-] CRM/GTM enrichment, routing forms, territory logic, spam screening.
[-] Payments, refunds, packages, credits, commissions, billing meters.
[-] Analytics dashboards, GTM/GA/PostHog/Segment integrations.
[-] AI notetaking, prep, phone agents, routing agents.
```

## September 2026 audit remediation

Progress: 22/22 findings completed.

- [x] A01: Security audit and Mint update (SP.07).
- [x] A02: Unique resource identities (SP.01/SP.02).
- [x] A03: Collective preferences preserve required participants (SP.03).
- [x] A04: Bound weekly recurrence expansion (SP.06).
- [x] A05: Reject unsupported JSCalendar recurrence fields (SP.06).
- [x] A06: Validate alternatives under request constraints (SP.02).
- [x] A07: Anchor recurrence weeks to Monday (SP.06).
- [x] A08: RFC recurrence gaps and rule validation (SP.06).
- [x] A09: Precise lead-time comparison (SP.03).
- [x] A10: Compare slot instants independently of display precision (SP.03/SP.05).
- [x] A11: Explicit missing fairness ranking (SP.04).
- [x] A12: Safe weighted arithmetic and precise assignment time (SP.04).
- [x] A13: Consistent public input validation (SP.02).
- [x] A14: Closed-day overrides suppress overnight spill (SP.03).
- [x] A15: Reject empty FREEBUSY periods (SP.06).
- [x] A16: Normalized linear interval subtraction (SP.03).
- [x] A17: Peak concurrent pool consumption (SP.01/SP.03).
- [x] A18: ExDoc and Req maintenance updates (SP.07).
- [x] A19: Update pinned checkout and cache actions (SP.07).
- [x] A20: Consolidate validation and precise public types (SP.01/SP.02).
- [x] A21: Expand behavioral properties (SP.07).
- [x] A22: Package, notebook, benchmark, and maintenance evidence (SP.07).

## Audit regression traceability

- [x] Verify each logical finding A02–A17 has a discriminating regression; extend
  public-facade and boundary coverage, record mutation evidence, and run SP.07 gates.

## Immutable timezone provider validation

The OCC-T9 addition passes the complete local `mix check --no-retry` on
2026-10-13, Elixir 1.20.4/OTP 29.0.4: 410 tests (82 doctests, 30 properties,
298 tests), 97.1% line coverage, warnings-as-errors compilation, format, strict
Credo, Dialyzer, Doctor, ExDoc and both dependency audits. Its extracted fresh
production consumer exercises the public provider and changed-context cursor
refusal; every packaged notebook setup/example still executes. Existing RRULE/
occurrence focused evidence passes 55 checks, including five properties and both
DST zones. Locks/dependencies are unchanged. Optional absent-package checks for
ex_knigge/gettext/knigge/sobelow/usage_rules remain skipped, not passed. These are
pure/software archive checks, with no consumer scheduling or publication claim.

Provider-helper refusal redaction subsequently passed the complete local gate:
411 tests (82 doctests, 30 properties, 299 tests), 97.0% coverage, all required
compiler/format/Credo/type/documentation/security/archive/notebook components.
A discriminating private-context canary failed before normalization and now
passes for both public helpers. Existing Calendar database-module errors and
all original-occurrence/availability behavior retain their contract. Optional
absent-package checks retain the same explicit skips. No dependency changed.
