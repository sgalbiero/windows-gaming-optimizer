# Security

## Reporting vulnerabilities

Do not publish personal data, registry backups, session files, or complete game configurations in an issue. Contact the maintainers privately with a minimal, anonymized reproduction. Do not include exploit payloads that target real users.

## Security boundaries

Scripts must support `-WhatIf`, fail safely, and preserve Defender, Firewall, UAC, Windows Update, anti-cheat, and security mitigations. Pull requests that disable them are not accepted.

This project does not replace vendor support. BIOS, firmware, overclocking, undervolting, and driver installation are not automated. See [the threat model](docs/threat-model.md).

