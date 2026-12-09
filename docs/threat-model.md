# Threat model

## Assets and trust boundaries

Assets are Windows state, game configuration, backups, session evidence, and user privacy. JSON manifests, CSV files, paths, and game files are untrusted input. The PowerShell module and reviewed internal handlers form the execution boundary.

## Threats and controls

| Threat | Control | Remaining risk |
|---|---|---|
| Command injection from JSON | Exact internal handler allowlist; no `Invoke-Expression` | A compromised module source can still execute code |
| Path traversal or link redirection | Full paths, literal-path APIs, leaf checks, reparse-point rejection | Parent directories can change after validation (TOCTOU) |
| Backup overwrite | Per-session GUID directory; existing Fortnite backup is rejected | Filesystem compromise can alter backups |
| Malicious CSV | Structured import, invariant numeric parsing, no formula execution | Very large files can consume memory |
| Personal data in reports | Explicit field selection; no usernames, serials, addresses, or process paths | Process names may still reveal installed software |
| Unnecessary elevation | No self-elevation; current actions do not require admin | User may launch an elevated shell independently |
| Partial apply or rollback | Save state before mutation; record errors; reverse-order rollback | Sudden power loss can interrupt a file write |
| Untrusted downloads | No automatic downloads or driver/tool installation | User-supplied PresentMon provenance remains user responsibility |

Security features, anti-cheat, executables, BIOS, firmware, drivers, overclocking, and broad service changes are out of scope.
