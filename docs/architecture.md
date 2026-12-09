# Architecture

```text
Public commands -> evidence/recommendation -> declarative action catalog
                                             |
                                             v
                                      internal allowlist
                                             |
                   consent -> session -> backup -> apply -> verify -> rollback
                                             |
                                             v
                                  local JSON audit trail
```

The module under `src/WindowsGamingOptimizer` is the canonical API. Public files contain the eight user commands; private files contain localization, safety checks, transaction persistence, and the only executable handlers. `actions/actions.json` contains identifiers and handler names, never script text. JSON Schemas define actions, diagnostics, sessions, benchmarks, and games.

Providers report detection and recommendations without assuming vendor software. Fortnite is the only game integration in this alpha. Its handler rejects a running game, accepts only known keys, preserves unknown lines, creates a unique session backup, verifies values, and supports restoration.

Reports and sessions exclude unnecessary account, network, serial, and personal-path data. Local state belongs in ignored `reports/`, `backups/`, `logs/`, or the user-local session root.
