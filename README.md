# StageRelay

Prepare a cue plan, call a rehearsal or live run, and preserve every accepted GO, acknowledgement and issue when a desk disconnects or the plan changes.

The worked setting is an original fictional two-act Pune theatre production called The Last Trunk, using stage, projection and props desks. All organisations, actors, scripts and operational records are fictional. The writing uses clear Indian English; canonical UTC time, identifiers and domain rules stay precise.

```mermaid
flowchart LR
    Script["Original script blocks"] --> Anchor["Revision and anchor review"] --> Package["Validated immutable show package"] --> Run["Pinned run and caller epoch"] --> Standby["Standby and GO eligibility"] --> GO["Committed GO occurrence"] --> Desks["Department outcomes"] --> Review["Run reconstruction and rehearsal notes"]
```

The caller sees which cue is eligible, department operators act on one exact occurrence, and a reviewer can reconstruct what happened without replaying commands.

Start with the [documentation guide](docs/README.md), [requirements](docs/requirements.md), [high-level design](docs/high-level-design.md), [low-level component designs](docs/design/README.md), [schemas](schemas/README.md) and [worked examples](examples/README.md).

**Delivery stage:** documentation and static fixtures, 1 December 2026. Runtime implementation, a working browser application and measured acceptance results are not included. All execution evidence is marked NOT RUN. This is a separate public repository under the [MIT licence](LICENSE).
