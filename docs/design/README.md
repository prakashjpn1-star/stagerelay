# Low-level component designs

Each component owns an explicit boundary. The following files give its input/output contract, algorithm, Mermaid flow, failure behaviour and requirement/check mapping.

- [Script identity cue planning and anchors](planning.md)
- [Rehearsal notes and revision carry-forward](notes.md)
- [Show package publication and reviewed adoption](packages.md)
- [Caller lease handover and epoch fencing](ownership.md)
- [Eligibility and exactly-once GO acceptance](go.md)
- [Readiness acknowledgements and aggregate outcomes](departments.md)
- [Run holds advisory time and rehearsal reset](run-control.md)
- [Ordered event polling snapshots and browser recovery](sync.md)
- [Restart clock checkpoints and consistent restore](recovery.md)
- [Run reconstruction review and immutable reports](reporting.md)

SQLite structure is in [database](../../database/README.md); transition rules are in [state and time](../state-and-time.md). The browser is an adapter over these services, not another implementation of domain rules.
