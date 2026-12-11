import CE78

open CE78

def uso : String :=
"ce78: comprobador de la Constitución Española de 1978

  ce78 comprobar <enmienda>   contrasta una enmienda con el texto vigente
  ce78 comprobar --todas      contrasta todas las enmiendas registradas
  ce78 enmiendas              lista las enmiendas registradas
  ce78 invariantes            evalúa los invariantes sobre el texto vigente
  ce78 cobertura              apartados formalizados y declarativos
  ce78 texto <n> [apartado]   texto vigente de un artículo
  ce78 hallazgos              defectos de la letra, con sus citas demostradas
  ce78 hallazgos <nombre>     un hallazgo completo
"

def cmdComprobar (nombre : String) : IO UInt32 := do
  if nombre == "--todas" then
    for e in Enmiendas.todas do
      IO.println (comprobar vigente e)
    return 0
  match Enmiendas.todas.find? (·.nombre == nombre) with
  | none =>
    IO.eprintln s!"no hay enmienda '{nombre}'; prueba `ce78 enmiendas`"
    return 1
  | some e =>
    IO.println e.descripcion
    IO.print (comprobar vigente e)
    return 0

def cmdInvariantes : IO UInt32 := do
  let mut fallos := 0
  for i in invariantes do
    let ok := i.vale vigente
    if !ok then fallos := fallos + 1
    IO.println s!"{if ok then "ok   " else "FALLA"} {i.nombre}: {i.descripcion}"
  IO.println s!"{invariantes.length} invariantes, {fallos} fallos"
  return if fallos == 0 then 0 else 1

def cmdCobertura : IO UInt32 := do
  let total := texto.length
  let form := (cobertura.filter (·.estado.esFormalizado)).length
  let decl := cobertura.length - form
  let pend := pendientes (fun _ => true) cobertura
  IO.println s!"apartados: {total}"
  IO.println s!"formalizados: {form}"
  IO.println s!"declarativos: {decl}"
  IO.println s!"pendientes: {pend.length}"
  for r in pend do IO.println s!"  {r}"
  return if pend.isEmpty then 0 else 1

def cmdTexto (n : Nat) (ap : Option Nat) : IO UInt32 := do
  let sel := texto.filter fun a =>
    a.ref.precepto == .art n && (ap.isNone || ap == some a.ref.apartado)
  if sel.isEmpty then
    IO.eprintln "no existe"
    return 1
  for a in sel do IO.println s!"{a.ref}  {a.texto}"
  return 0

def cmdHallazgos : IO UInt32 := do
  let hs := Hallazgos.hallazgos
  for h in hs do
    IO.println s!"[{h.clase}, {h.prueba}] {h.nombre}: {h.titulo}"
  let lean := (hs.filter (·.prueba == .lean)).length
  IO.println s!"{hs.length} hallazgos, {lean} probados en Lean, {hs.length - lean} lecturas"
  IO.println s!"{(hs.map (·.citas.length)).sum} citas, todas demostradas"
  return if hs.all (·.citado) then 0 else 1

def cmdHallazgo (nombre : String) : IO UInt32 := do
  match Hallazgos.hallazgos.find? (·.nombre == nombre) with
  | none =>
    IO.eprintln s!"no hay hallazgo '{nombre}'; prueba `ce78 hallazgos`"
    return 1
  | some h =>
    IO.println s!"{h.titulo}\n"
    IO.println s!"Clase: {h.clase}"
    IO.println s!"Prueba: {h.prueba}"
    IO.println s!"Defecto: {h.defecto}"
    IO.println s!"Objeción: {h.objecion}"
    IO.println "Citas:"
    for (r, q) in h.citas do IO.println s!"  {r}: «{q}»"
    if !h.teoremas.isEmpty then
      IO.println s!"Teoremas: {", ".intercalate (h.teoremas.map toString)}"
    return 0

def main (args : List String) : IO UInt32 :=
  match args with
  | ["comprobar", nombre] => cmdComprobar nombre
  | ["enmiendas"] => do
    for e in Enmiendas.todas do IO.println s!"{e.nombre}: {e.descripcion}"
    return 0
  | ["invariantes"] => cmdInvariantes
  | ["cobertura"] => cmdCobertura
  | ["hallazgos"] => cmdHallazgos
  | ["hallazgos", nombre] => cmdHallazgo nombre
  | ["texto", n] => cmdTexto n.toNat! none
  | ["texto", n, a] => cmdTexto n.toNat! (some a.toNat!)
  | _ => do IO.print uso; return (if args.isEmpty then 0 else 1)
