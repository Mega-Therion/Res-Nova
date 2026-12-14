/-!
# Canary module — planted `sorry` (BLK-3036 M2).

This module intentionally contains a `sorry` to verify that the canary
target detects unsolved goals. Canary modules stay out of the production gate
(`ResNovaGate`); they are built under the separate `ResNovaCanary` target.

`-/

theorem planted_sorry_should_fail : False := by sorry