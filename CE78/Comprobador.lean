import CE78.Enmienda
import CE78.Invariantes

/-!
# Comprobador

`comprobar c e` contrasta la enmienda `e` con el texto `c`: qué procedimiento
de reforma exige según el texto actual (también cuando la enmienda toca los
arts. 167 y 168), qué invariantes rompe, cuáles pasa a cumplir y qué apartados
contradice.
-/

namespace CE78

/-- Resultado de contrastar una enmienda con un texto. -/
structure Informe where
  enmienda : String
  /-- Arts. 167 y 168, según el texto anterior a la enmienda. -/
  procedimiento : TituloX.Procedimiento
  /-- Arts. 167.3 y 168.3: referéndum obligatorio (si no, solo a solicitud). -/
  referendumObligatorio : Bool
  /-- Art. 167.3: fracción de una Cámara que puede pedir el referéndum, según
  el texto anterior a la enmienda. -/
  fraccionReferendum : Nat × Nat
  /-- Invariantes que valían antes y no valen después. -/
  rotos : List (Invariante Constitucion)
  /-- Invariantes que no valían antes y valen después. -/
  ganados : List (Invariante Constitucion)
  /-- Invariantes que valen antes y después. -/
  conservados : Nat
  /-- Apartados que citan los invariantes rotos. -/
  contradichos : List Ref

/-- Contrasta `e` con `c` frente a la lista de invariantes `invs`. -/
def comprobarCon (invs : List (Invariante Constitucion)) (c : Constitucion)
    (e : Enmienda) : Informe :=
  let c' := e.aplica c
  let proc := c.tituloX.procedimiento e.alcance
  let rotos := invs.filter fun i => i.vale c && !i.vale c'
  { enmienda := e.nombre
    procedimiento := proc
    referendumObligatorio := c.tituloX.hayReferendum proc []
    fraccionReferendum := c.tituloX.fraccionReferendum
    rotos := rotos
    ganados := invs.filter fun i => !i.vale c && i.vale c'
    conservados := (invs.filter fun i => i.vale c && i.vale c').length
    contradichos := (rotos.flatMap (·.articulos)).eraseDups }

/-- Contrasta `e` con `c` frente a todos los invariantes del proyecto. -/
def comprobar (c : Constitucion) (e : Enmienda) : Informe :=
  comprobarCon invariantes c e

/-- La enmienda es coherente con el texto: no rompe ningún invariante. -/
def Informe.coherente (i : Informe) : Bool := i.rotos.isEmpty

/-- El procedimiento se decide con el texto anterior a la enmienda, no con el
que ella propone: una enmienda no puede rebajar su propio procedimiento. -/
theorem comprobar_procedimiento (c : Constitucion) (e : Enmienda) :
    (comprobar c e).procedimiento = c.tituloX.procedimiento e.alcance := rfl

/-- La enmienda identidad no rompe ni gana nada, con cualquier texto y
cualquier lista de invariantes. -/
theorem identidad_coherente (invs : List (Invariante Constitucion)) (c : Constitucion) :
    (comprobarCon invs c Enmienda.identidad).rotos = [] ∧
    (comprobarCon invs c Enmienda.identidad).ganados = [] := by
  simp [comprobarCon, Enmienda.identidad]

/-- Un invariante roto valía antes de la enmienda y no vale después. -/
theorem roto_iff (invs : List (Invariante Constitucion)) (c : Constitucion)
    (e : Enmienda) (i : Invariante Constitucion) :
    i ∈ (comprobarCon invs c e).rotos ↔
      i ∈ invs ∧ i.vale c = true ∧ i.vale (e.aplica c) = false := by
  simp [comprobarCon, List.mem_filter]

/-- Si el informe es coherente, todo invariante que valía sigue valiendo. -/
theorem coherente_conserva (invs : List (Invariante Constitucion)) (c : Constitucion)
    (e : Enmienda) (h : (comprobarCon invs c e).coherente = true)
    (i : Invariante Constitucion) (hi : i ∈ invs) (hv : i.vale c = true) :
    i.vale (e.aplica c) = true := by
  cases hv' : i.vale (e.aplica c) with
  | true => rfl
  | false =>
    have : i ∈ (comprobarCon invs c e).rotos := (roto_iff invs c e i).2 ⟨hi, hv, hv'⟩
    simp [Informe.coherente, List.isEmpty_iff] at h
    rw [h] at this; cases this

/-- Una revisión total exige siempre el procedimiento agravado y referéndum
con el texto vigente, sea cual sea su contenido. -/
theorem revision_total_agravada (aplica : Constitucion → Constitucion) (n d : String) :
    let i := comprobar vigente ⟨n, d, .total, aplica⟩
    i.procedimiento = .agravado ∧ i.referendumObligatorio = true := by
  exact ⟨rfl, rfl⟩

/-! ## Presentación -/

def Informe.toString (i : Informe) : String :=
  let proc := match i.procedimiento with
    | .ordinario => "ordinario (art. 167)"
    | .agravado => "agravado (art. 168)"
  let ref := match i.procedimiento, i.referendumObligatorio with
    | .agravado, true => "obligatorio (art. 168.3)"
    | .ordinario, true => "obligatorio"
    | .ordinario, false =>
      s!"solo si lo pide {i.fraccionReferendum.1}/{i.fraccionReferendum.2} de los miembros de una Cámara (art. 167.3)"
    | .agravado, false => "no previsto para el procedimiento agravado"
  let lista (titulo : String) (l : List (Invariante Constitucion)) : String :=
    if l.isEmpty then s!"{titulo}: ninguno\n"
    else s!"{titulo}:\n" ++ String.join (l.map fun inv =>
      s!"  - {inv.nombre}: {inv.descripcion} [{", ".intercalate (inv.articulos.map ToString.toString)}]\n")
  s!"Enmienda: {i.enmienda}\n" ++
  s!"Procedimiento: {proc}\n" ++
  s!"Referéndum: {ref}\n" ++
  lista "Invariantes que rompe" i.rotos ++
  lista "Invariantes que pasa a cumplir" i.ganados ++
  s!"Invariantes que conserva: {i.conservados}\n" ++
  (if i.contradichos.isEmpty then "Apartados que contradice: ninguno\n"
   else s!"Apartados que contradice: {", ".intercalate (i.contradichos.map ToString.toString)}\n")

instance : ToString Informe := ⟨Informe.toString⟩

end CE78
