# Acceptance and independent checks

Every item below comes from the source catalogue. Acceptance requires independent evidence from an implemented system; static examples alone cannot pass it.

## SR-A01

Import scripts, rename and reorder cues, and verify stable identity. Reject missing departments and cyclic cue dependencies with useful diagnostics.

## SR-A02

Compare revisions containing unchanged passages, repeated text, splits and deleted blocks. Required ambiguous/orphaned anchors block publication until explicitly mapped.

## SR-A03

Exercise all allowed and forbidden run, occurrence and department transitions against an independently written transition table.

## SR-A04

Race two caller acquisitions and then issue commands from both epochs. Exactly one owner is accepted; the stale owner cannot issue GO after handover.

## SR-A05

Race HOLD, readiness withdrawal and GO in controlled write orders. Each history must match its committed sequence, with no GO accepted against a preceding unmet condition.

## SR-A06

Retry GO, acknowledge and complete commands after deliberately dropped responses. Each produces one domain effect; conflicting command reuse is rejected.

## SR-A07

Reconnect an operator after missing at least 100 events. Its snapshot plus event stream equals a fresh authoritative read and does not repeat instructions.

## SR-A08

Restart after GO commit and before response delivery. Restore on HOLD with the accepted occurrence intact, and reject commands from the previous caller epoch.

## SR-A09

Use a controlled monotonic clock to verify due advisories, multiple holds and resume. Browser wall-clock changes cannot alter ordering or cause automatic GO.

## SR-A10

Adopt a package with a renamed issued cue, an added unissued cue and a changed prerequisite. Preserve original issued definitions and require explicit review of broken links.

## SR-A11

Repeat a cue in rehearsal. Its new occurrence ID cannot accept acknowledgements for the old occurrence, and downstream dependency impacts must be reviewed.

## SR-A12

Run the complete walkthrough with caller, projection and stage windows. Verify keyboard repeat suppression, pending-command visibility and stale connection display.

## SR-A13

Independently reconstruct the final run state and report from committed events. Match all cue outcomes, active elapsed time and ownership changes after restart.

## SR-A14

Finish with every cue resolved or skipped, and abort a separate run with unresolved issues. The reports must distinguish the two outcomes and retain the real unresolved records.

## Independent method

Write a transition-table oracle and an independent event reducer that never invokes the production command handlers. Use controlled monotonic time, explicit writer-order barriers for HOLD/readiness/GO, dropped HTTP responses and event retention gaps. Compare snapshots plus replay against fresh authoritative reads after at least 100 missed events.

At each accepted command commit boundary, terminate and restart a subprocess. Compare complete domain state and receipt identity; do not accept a screenshot as transaction evidence. Use separate caller/department or technician/reviewer browser sessions for the full workflow. Record input digests, database/package version, seed, exact commit, command IDs and actual failures. Performance uses the source workload and five measured runs.
