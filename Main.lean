import CE78

open CE78

private def uso := "Uso: lake exe ce78 (comprobar [enmienda ...] | tensiones | lista | cobertura [referencia] | procedimiento artículo ...)"

private def errorUso (mensaje : String) : IO UInt32 := do
  IO.eprintln mensaje
  IO.eprintln uso
  return 2

private def descripcion : Reforma.Procedimiento → String
  | .ordinario => "ordinario (art. 167)"
  | .agravado => "agravado (art. 168)"

private def balance : Cambio → String
  | .conserva => "Conserva"
  | .pierde => "Pierde"
  | .gana => "Gana"
  | .sigueIncumplida => "Sigue incumplida"

private def mostrar (nombre : String) (i : Informe) : IO Unit := do
  IO.println s!"{nombre} · procedimiento {descripcion i.procedimiento}"
  if i.modifica168Por167 then
    IO.println "Aviso de doble reforma. El art. 168 puede modificarse por el art. 167."
  if !i.desprotegidos.isEmpty then
    IO.println s!"Pasan al procedimiento ordinario en una segunda reforma {i.desprotegidos}"
  for p in i.propiedades do
    IO.println s!"{balance p.resultado} {p.nombre} ({p.referencias})"
  IO.println s!"Contradicciones detectadas {i.contradicciones.length}"
  for p in i.contradicciones do
    IO.println s!"  {p.referencias} · {p.nombre}"

private def propuestas (nombres : List String) : IO UInt32 := do
  let mut c := vigente
  for nombre in nombres do
    let some e := Enmiendas.catalogo.find? (·.nombre == nombre)
      | return ← errorUso s!"Enmienda desconocida «{nombre}». Consulte «lista»."
    mostrar nombre (comprobar c e)
    c := e.aplicar c
  return 0

private def cobertura (ref : Option String) : IO UInt32 := do
  let filas := vigente.indice.filter (fun a =>
    ref.all fun r => a.referencia == r || a.referencia.startsWith (r ++ "."))
  if filas.isEmpty then return ← errorUso "Referencia desconocida."
  let mut f := 0
  let mut d := 0
  for a in filas do
    match a.estado with
    | .formalizado nombres =>
      f := f + 1
      if ref.isSome then IO.println s!"{a.referencia} · {String.intercalate ", " (nombres.map toString)}"
    | .declarativo motivo =>
      d := d + 1
      if ref.isSome then IO.println s!"{a.referencia} · Declarativo. {motivo}"
    | .pendiente => IO.println s!"{a.referencia} · Pendiente"
  IO.println s!"{filas.length} entradas · {f} formalizadas · {d} declarativas · {filas.length - f - d} pendientes"
  return if f + d == filas.length then 0 else 1

private def verificar : IO UInt32 := do
  let mut errores := 0
  for i in invariantes ++ coherencia do
    if !i.cumple vigente then
      IO.eprintln s!"Falla {i.nombre} ({i.referencias})"
      errores := errores + 1
  IO.println s!"Texto vigente · {invariantes.length} invariantes · {coherencia.length} controles de coherencia · {errores} fallos"
  let estado ← cobertura none
  return if errores > 0 then 1 else estado

private def categoria : Tensiones.Tipo → String
  | .conflicto => "Conflicto condicionado"
  | .plazo => "Plazo"
  | .umbral => "Bloqueo"
  | .interpretacion => "Interpretación"
  | .proteccion => "Protección"

private def tensiones : IO UInt32 := do
  IO.println "Resultados sobre el texto vigente bajo las hipótesis indicadas"
  for h in Tensiones.hallazgos do
    IO.println s!"{categoria h.tipo} · Arts. {h.citas}"
    IO.println s!"  {h.resumen}"
    IO.println s!"  {h.teorema}"
  IO.println s!"Disolución inmediata del art. 168.1 · {Tensiones.bloqueos168.length} de {Tensiones.escenarios.length} combinaciones sin salida"
  IO.println "Se cruzan cuatro situaciones, tres intervalos y dos lecturas del art. 115.3. El recuento no expresa probabilidades."
  return 0

def main (args : List String) : IO UInt32 := do
  match args with
  | ["lista"] =>
    for e in Enmiendas.catalogo do IO.println e.nombre
    return 0
  | ["tensiones"] => tensiones
  | ["comprobar"] => verificar
  | "comprobar" :: nombres => propuestas nombres
  | ["cobertura"] => cobertura none
  | ["cobertura", ref] => cobertura (some ref)
  | "procedimiento" :: arts@(_ :: _) =>
    let some numeros := arts.mapM String.toNat?
      | return ← errorUso "Se esperan números de artículo."
    if numeros.any (fun n => n == 0 || n > 169) then
      return ← errorUso "Artículo fuera del intervalo 1 a 169."
    IO.println (descripcion (Reforma.via vigente.reforma (.parcial numeros)))
    return 0
  | ["--help"] => IO.println uso; return 0
  | _ => errorUso "Orden o argumentos no válidos."
