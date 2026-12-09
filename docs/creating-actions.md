# Creating an action

1. Define one stable action in `actions/actions.json` and validate it against `schemas/actions.schema.json`.
2. Document applicability, risk, consent, elevation, restart, backup, verification, rollback, and evidence.
3. Implement reviewed internal handlers; add the apply handler to the fixed allowlist. Never execute strings from JSON.
4. Save backup metadata before mutation, use literal paths, reject reparse points, verify the result, and make rollback idempotent.
5. Add `-WhatIf`, simulated failure, idempotency, verification, and rollback tests. No test may change actual Windows settings.
