# Data model and persistence

StageRelay separates immutable evidence from mutable workflow state. A revision, sequence and digest answer different questions: which edit was accepted, in what recorded order, and which exact bytes were used.

```mermaid
erDiagram
    SCRIPT_REVISION ||--o{ SCRIPT_BLOCK : contains
    SHOW_PACKAGE ||--o{ PACKAGE_CUE : freezes
    PACKAGE_CUE ||--o{ CUE_DEPENDENCY : guards
    RUN_SESSION }o--|| SHOW_PACKAGE : pins
    RUN_SESSION ||--o{ CUE_OCCURRENCE : contains
    CUE_OCCURRENCE ||--o{ DEPARTMENT_OUTCOME : aggregates
    RUN_SESSION ||--|| CALLER_OWNERSHIP : fences
    RUN_SESSION ||--o{ RUN_EVENT : orders
    COMMAND_RECEIPT ||--o{ RUN_EVENT : commits
    REHEARSAL_NOTE }o--|| CUE_OCCURRENCE : describes
```

The [SQLite DDL](../database/schema.sql) defines records, foreign keys and final uniqueness constraints. Application transactions enforce state, temporal and clock invariants described in [component designs](design/README.md); these cannot be proved by field types alone.

Stable IDs are ASCII. Recorded sequences and mutable revisions increase within their documented scope. Time/counter fields that can exceed JavaScript precision use canonical decimal strings over JSON. Store source attachment/package bytes under their SHA-256; paths are controlled by the service, never supplied as unrestricted filesystem targets by a browser.

Report payloads are immutable database records. A separate export manifest lists normalised relative file paths, byte lengths and digests. Atomic file selection preserves the previous complete export on cancellation or failure. There is no distributed transaction between SQLite and the filesystem.
