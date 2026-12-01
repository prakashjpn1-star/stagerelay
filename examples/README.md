# Fictional worked examples

These are original static inputs and hand-derived expected outcomes. They are not executed acceptance evidence. Each scenario states its preconditions; files are not a script that can blindly be posted in filename order.

| Example | Schema | Meaning |
| --- | --- | --- |
| [last-trunk-package.json](last-trunk-package.json) | [show-package](../schemas/show-package.schema.json) | Original short two-act text. P1 completion is required before S1; stage and props must both complete S1. No audio or equipment action is performed. |
| [ambiguous-anchor.json](ambiguous-anchor.json) | [anchor-comparison](../schemas/anchor-comparison.schema.json) | Both quote/context matches are valid. An explicit planner decision is needed; publication cannot select the first. |
| [go-p1.json](go-p1.json) | [go-command](../schemas/go-command.schema.json) | Assumes P1 is STANDBY at revision 2 and current ownership/readiness are as shown. The identical ID/payload is reused after a lost response. |
| [projection-complete.json](projection-complete.json) | [department-command](../schemas/department-command.schema.json) | A department can complete its accepted P1 instruction while the run is on HOLD. Its outcome revision is checked separately from the occurrence revision. |
| [hold.json](hold.json) | [run-control-command](../schemas/run-control-command.schema.json) | Freeze show time and block new GO, without blocking outstanding outcomes. |
| [hold-oracle.json](hold-oracle.json) | [run-expectation](../schemas/run-expectation.schema.json) | Hand-derived state, not a measured event/receipt sequence. |
| [restart-oracle.json](restart-oracle.json) | [run-expectation](../schemas/run-expectation.schema.json) | Separate scenario, immediately after GO and before any department acknowledgement. |

A caller/projection/stage-and-props walkthrough publishes the package, sets readiness, stands by P1, issues GO once, acknowledges, HOLDs, completes P1 during HOLD, resumes and completes S1 after both desks respond. An explicit TIMED_ADVISORY extension uses due milliseconds but follows the identical GO checks.

No fixture contains a made-up checksum, real private data or a claim that a race/restart experiment has passed. The [acceptance plan](../docs/acceptance-plan.md) defines generators and evidence still required for implementation.
