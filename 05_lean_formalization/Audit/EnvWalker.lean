import Lean

/-!
# Environment walker (BLK-3036 M1)

`lake exe resnova-audit <Module> --out-census <path> [--out-decls <path>]`

Imports `<Module>` from the Lake search path and walks only the constants
that belong to that module. A theorem whose collected axioms include `sorryAx`
is `SORRY_DETECTED`. An axiom outside `{propext, Classical.choice, Quot.sound}`
is `FORBIDDEN_AXIOM`. Exit status is 0 only when neither is present.

`True` and `Unit` theorem types are marked vacuous. A proof whose head is
`Eq.refl` or `rfl` is marked trivial. Counts are from this walk, not from the
production-spec template tokens.
-/

open Lean System

private def budget (n : Name) : Bool :=
  n == ``propext || n == ``Classical.choice || n == ``Quot.sound

private def isRflHead (e : Expr) : Bool :=
  match e.getAppFn with
  | .const ``Eq.refl _ => true
  | .const ``rfl _ => true
  | _ => false

private def kindOf (ci : ConstantInfo) : String :=
  match ci with
  | .axiomInfo _ => "axiom"
  | .defnInfo _ => "definition"
  | .thmInfo _ => "theorem"
  | .opaqueInfo _ => "opaque"
  | .quotInfo _ => "quot"
  | .ctorInfo _ => "constructor"
  | .recInfo _ => "recursor"
  | .inductInfo _ => "inductive"

private def declIsVacuous (ci : ConstantInfo) : Bool :=
  match ci with
  | .thmInfo v => v.type.isConstOf ``True || v.type.isConstOf ``Unit || v.type.isConstOf ``PUnit
  | _ => false

private def declIsTrivial (ci : ConstantInfo) : Bool :=
  match ci with
  | .thmInfo v => isRflHead v.value
  | .defnInfo v => isRflHead v.value
  | _ => false

private structure DeclRow where
  name : String
  kind : String
  axioms : Array String
  usesSorry : Bool
  forbidden : Array String
  vacuous : Bool
  trivial : Bool
  deriving ToJson

private structure Census where
  modName : String
  declarationCount : Nat
  theoremCount : Nat
  definitionCount : Nat
  sorryCount : Nat
  forbiddenAxiomCount : Nat
  vacuousCount : Nat
  trivialCount : Nat
  status : String
  elapsedMs : Nat
  deriving ToJson

private def parseArgs (args : List String) : IO (Name × Option FilePath × Option FilePath) := do
  let mut rest := args
  let mut census : Option FilePath := none
  let mut decls : Option FilePath := none
  let mut mod : Option String := none
  while !rest.isEmpty do
    match rest with
    | "--out-census" :: path :: tail =>
      census := some path
      rest := tail
    | "--out-decls" :: path :: tail =>
      decls := some path
      rest := tail
    | flag :: tail =>
      if flag.startsWith "--" then
        throw <| IO.userError s!"unknown flag {flag}"
      if mod.isSome then
        throw <| IO.userError s!"unexpected argument {flag}"
      mod := some flag
      rest := tail
    | [] =>
      break
  let some m := mod
    | throw <| IO.userError "usage: resnova-audit <Module> --out-census <path> [--out-decls <path>]"
  return (m.toName, census, decls)

private def writeJson (path : FilePath) (value : Json) : IO Unit := do
  if let some parent := path.parent then
    IO.FS.createDirAll parent
  IO.FS.writeFile path (value.pretty ++ "\n")

unsafe def main (args : List String) : IO UInt32 := do
  enableInitializersExecution
  initSearchPath (← findSysroot)
  let (target, censusPath, declsPath) ← parseArgs args
  let started ← IO.monoMsNow
  let env ← importModules #[{ module := target }] {} 0 (loadExts := true) (leakEnv := true)
  let ctx : Core.Context := { fileName := "<resnova-audit>", fileMap := FileMap.ofString "" }
  let mut rows : Array DeclRow := #[]
  let mut sorryCount := 0
  let mut forbiddenCount := 0
  let mut theoremCount := 0
  let mut definitionCount := 0
  let mut vacuousCount := 0
  let mut trivialCount := 0
  let names := env.header.moduleNames
  let some idx := names.findIdx? (· == target)
    | throw <| IO.userError s!"imported environment has no module {target}"
  let data := env.header.moduleData[idx]!
  let mut consts : Array (Name × ConstantInfo) := #[]
  for j in [:data.constNames.size] do
    consts := consts.push (data.constNames[j]!, data.constants[j]!)
  for (decl, ci) in consts do
    let act : CoreM (Array Name) := collectAxioms decl
    let ran ← (act.run ctx { env }).toBaseIO
    let (collected, _) ← match ran with
      | .ok pair => pure pair
      | .error _ => throw <| IO.userError s!"collectAxioms failed for {decl}"
    let usesSorry := collected.any (· == ``sorryAx)
    let forbidden := collected.filter fun n => !budget n && n != ``sorryAx
    let vacuous := declIsVacuous ci
    let trivial := declIsTrivial ci
    let kind := kindOf ci
    if kind == "theorem" then theoremCount := theoremCount + 1
    if kind == "definition" then definitionCount := definitionCount + 1
    if usesSorry then sorryCount := sorryCount + 1
    if forbidden.size > 0 then forbiddenCount := forbiddenCount + 1
    if vacuous then vacuousCount := vacuousCount + 1
    if trivial then trivialCount := trivialCount + 1
    rows := rows.push {
      name := decl.toString
      kind
      axioms := collected.map (·.toString)
      usesSorry
      forbidden := forbidden.map (·.toString)
      vacuous
      trivial
    }
  let elapsed := (← IO.monoMsNow) - started
  let status :=
    if sorryCount > 0 then "SORRY_DETECTED"
    else if forbiddenCount > 0 then "FORBIDDEN_AXIOM"
    else "OK"
  let census : Census := {
    modName := target.toString
    declarationCount := rows.size
    theoremCount
    definitionCount
    sorryCount
    forbiddenAxiomCount := forbiddenCount
    vacuousCount
    trivialCount
    status
    elapsedMs := elapsed
  }
  IO.println status
  IO.eprintln s!"resnova-audit {target}: decls={rows.size} sorry={sorryCount} forbidden={forbiddenCount} vacuous={vacuousCount} trivial={trivialCount} ms={elapsed}"
  if let some path := censusPath then
    writeJson path (toJson census)
  if let some path := declsPath then
    writeJson path (toJson rows)
  if status == "OK" then return 0 else return 1
