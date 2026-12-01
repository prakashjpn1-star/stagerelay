# Acceptance execution report

Documentation baseline only. No application, checker, race test, recovery experiment or benchmark was executed. Hand-derived examples are expectations, not evidence.

| Check | Required outcome | Status | Evidence |
| --- | --- | --- | --- |
| SR-A01 | Import scripts, rename and reorder cues, and verify stable identity. Reject missing departments and cyclic cue dependencies with useful diagnostics. | NOT RUN | None |
| SR-A02 | Compare revisions containing unchanged passages, repeated text, splits and deleted blocks. Required ambiguous/orphaned anchors block publication until explicitly mapped. | NOT RUN | None |
| SR-A03 | Exercise all allowed and forbidden run, occurrence and department transitions against an independently written transition table. | NOT RUN | None |
| SR-A04 | Race two caller acquisitions and then issue commands from both epochs. Exactly one owner is accepted; the stale owner cannot issue GO after handover. | NOT RUN | None |
| SR-A05 | Race HOLD, readiness withdrawal and GO in controlled write orders. Each history must match its committed sequence, with no GO accepted against a preceding unmet condition. | NOT RUN | None |
| SR-A06 | Retry GO, acknowledge and complete commands after deliberately dropped responses. Each produces one domain effect; conflicting command reuse is rejected. | NOT RUN | None |
| SR-A07 | Reconnect an operator after missing at least 100 events. Its snapshot plus event stream equals a fresh authoritative read and does not repeat instructions. | NOT RUN | None |
| SR-A08 | Restart after GO commit and before response delivery. Restore on HOLD with the accepted occurrence intact, and reject commands from the previous caller epoch. | NOT RUN | None |
| SR-A09 | Use a controlled monotonic clock to verify due advisories, multiple holds and resume. Browser wall-clock changes cannot alter ordering or cause automatic GO. | NOT RUN | None |
| SR-A10 | Adopt a package with a renamed issued cue, an added unissued cue and a changed prerequisite. Preserve original issued definitions and require explicit review of broken links. | NOT RUN | None |
| SR-A11 | Repeat a cue in rehearsal. Its new occurrence ID cannot accept acknowledgements for the old occurrence, and downstream dependency impacts must be reviewed. | NOT RUN | None |
| SR-A12 | Run the complete walkthrough with caller, projection and stage windows. Verify keyboard repeat suppression, pending-command visibility and stale connection display. | NOT RUN | None |
| SR-A13 | Independently reconstruct the final run state and report from committed events. Match all cue outcomes, active elapsed time and ownership changes after restart. | NOT RUN | None |
| SR-A14 | Finish with every cue resolved or skipped, and abort a separate run with unresolved issues. The reports must distinguish the two outcomes and retain the real unresolved records. | NOT RUN | None |

When implemented, record PASSED, FAILED or NOT RUN per check with actual commands, environment, input/build digests and evidence paths. Preserve failures and timing outliers.
