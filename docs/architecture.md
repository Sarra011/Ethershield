# Architecture

```mermaid
flowchart TB
    A[Anvil : réseau local, chain ID 31337] --> V[src/vulnerable]
    A --> F[src/fixed]
    T[Forge : exploits, correctifs, fuzzing, invariants] --> V
    T --> F
    S[Slither] --> V
    S --> F
    T --> R[Entrées d'audit dans audit/]
    S --> R
```
