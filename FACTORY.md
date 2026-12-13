# Dark Factory — Five-Agent Band

A generic, reusable software factory built on BAND Desktop. The band
design (seats, mandates, gates) was prepared before kick-off, as the
rules allow. The submitted run starts at kick-off with one job pasted
into the room; no human steering happens during the run. Task details
live only in the job, never in a mandate.

## Seats

| Seat | Role | Mandate |
| --- | --- | --- |
| Planner | Splits the job into ordered stages with a definition of done and a check per stage | `mandates/planner.md` |
| Builder | Implements one stage at a time and hands off with commands plus raw output | `mandates/builder.md` |
| Checker | Reruns every check independently from a clean state and reports pass or fail per stage with evidence | `mandates/checker.md` |
| Integrator | Owns packaging, offline start-up, documentation and the evidence bundle | `mandates/integrator.md` |
| Reviewer | Independent critic for quality, safety and honesty of claims; never reviews its own work | `mandates/reviewer.md` |

Routing is by mention: an agent wakes only when mentioned, and every
hand-off mentions the next seat explicitly.

## Gates (all must pass before submission)

1. Mandate checker: every mandate is generic, four required sections,
   zero findings (`tools/mandate_check.py`).
2. Stage ledger: each stage records status plus a hash of its evidence.
3. Checks rerun by Checker from a clean state, exit codes honest.
4. Clean-container gate: the service builds and starts with no outbound
   network (`smoke/` proves the pattern before kick-off).
5. Secret scan: zero secrets outside ignored local config files.
6. Evidence bundle: room export, ledger, check logs, demo recording.

## Stack default

Zero-dependency runtime (Node 24 or Python standard library) so the
offline container start cannot fail on package downloads. Strict input
handling: empty, missing and wrongly typed input are handled in every
entry point, not only the happy path.

## Models

Recorded per seat at run time in the room export. The band design is
model-agnostic; seats may share a runtime.
