import EffectiveFluidPacket
import Bridge001DDiracSlice

/-!
# Production gate import lock (BLK-3036).

Imports here are the modules the gate is willing to ship. Canaries stay in
`ResNovaCanary` and are not imported. `Audit.EnvWalker` is the separate
`resnova-audit` executable.

This lock currently imports two sorry-free packets that already exist in the
formalization. It is not the 302-module lock described in the production spec.
-/

/-- Every imported module elaborated. This does not count theorems. -/
theorem gate_holds : True := by trivial
