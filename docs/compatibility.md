# Compatibility matrix

| Target | Intended | Locally verified for 0.2.0-alpha |
|---|---:|---:|
| Windows 10 | Yes | No; CI syntax/tests only |
| Windows 11 | Yes | Yes, build 26300 |
| Windows PowerShell 5.1 | Yes | Not available as a separate local host; CI configured |
| PowerShell 7 | Yes | Yes, 7.6.9 |
| en-US / pt-BR UI resources | Yes | Resource-key parity tested |
| Paths with spaces and Unicode | Yes | Fortnite transaction test |
| Standard user | Yes for documented actions | Tests do not require elevation |
| PresentMon absent | Yes | CSV import remains available |
| AMD / Intel / NVIDIA | Detection without vendor tools | Physical matrix not locally available |

Compatibility is intended, not claimed as universal. CIM and registry availability differs by edition, driver, policy, and permissions.
