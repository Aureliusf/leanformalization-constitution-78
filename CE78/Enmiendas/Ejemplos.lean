import CE78.Comprobador

/-! # Enmiendas hipotéticas para ejercitar el comprobador -/
namespace CE78.Enmiendas

/-- Arts. 14 y 168.1. Se añade el art. 14 a la lista, sin modificar su texto. -/
def proteger14 : Enmienda where
  nombre := "proteger14"
  alcance := .parcial [168]
  aplicar c := { c with reforma := { c.reforma with protegidos := 14 :: c.reforma.protegidos } }

/-- Arts. 1 y 168.1. Primer paso de una posible doble reforma. -/
def dobleReforma : Enmienda where
  nombre := "dobleReforma"
  alcance := .parcial [168]
  aplicar c := { c with reforma := { c.reforma with protegidos := c.reforma.protegidos.erase 1 } }

/-- Art. 168.1. La calificación depende del alcance total declarado.
Como texto de reemplazo se usa el consolidado para aislar ese efecto. -/
def total : Enmienda := ⟨"total", .total, fun _ => vigente⟩

/-- Arts. 68.1, 78.1 y 162.1.a. Congreso que no admite los mínimos requeridos. -/
def congresoReducido : Enmienda where
  nombre := "congresoReducido"
  alcance := .parcial [68]
  aplicar c := { c with cortes := { c.cortes with minDiputados := 10, maxDiputados := 20 } }

/-- Art. 69.3. Supresión de una circunscripción de la tabla insular. -/
def sinFormentera : Enmienda where
  nombre := "sinFormentera"
  alcance := .parcial [69]
  aplicar c := { c with cortes := { c.cortes with menores := c.cortes.menores.erase .formentera } }

/-- Arts. 148.1 y 149.1.5ª. Conflicto con una competencia estatal. -/
def justiciaAutonomica : Enmienda where
  nombre := "justiciaAutonomica"
  alcance := .parcial [148]
  aplicar c :=
    let t := c.territorio
    { c with territorio := { t with competencias :=
      { t.competencias with asumibles := .justicia :: t.competencias.asumibles } } }

/-- Art. 167.1. Mayoría superior a la unanimidad. -/
def umbralImposible : Enmienda where
  nombre := "umbralImposible"
  alcance := .parcial [167]
  aplicar c := { c with reforma := { c.reforma with conjunta := ⟨6, 5, false⟩ } }

/-- Arts. 159.1 y 159.3. Cambio del total sin adaptar las propuestas ni los turnos. -/
def tribunalIncompleto : Enmienda where
  nombre := "tribunalIncompleto"
  alcance := .parcial [159]
  aplicar c := { c with justicia := { c.justicia with tribunal := { c.justicia.tribunal with total := 13 } } }

/-- Catálogo de propuestas disponibles desde la línea de órdenes. -/
def catalogo : List Enmienda :=
  [proteger14, dobleReforma, total, congresoReducido, sinFormentera, justiciaAutonomica,
   umbralImposible, tribunalIncompleto]

theorem proteccion_nueva :
    (comprobar vigente proteger14).procedimiento = .ordinario ∧
    Reforma.via (proteger14.aplicar vigente).reforma (.parcial [14]) = .agravado := by decide

theorem doble_reforma_posible :
    (comprobar vigente dobleReforma).modifica168Por167 = true ∧
    (comprobar vigente dobleReforma).desprotegidos = [1] ∧
    Reforma.via vigente.reforma (.parcial [1]) = .agravado ∧
    Reforma.via (dobleReforma.aplicar vigente).reforma (.parcial [1]) = .ordinario := by decide

theorem total_agravada : (comprobar vigente total).procedimiento = .agravado := by decide

/-- Arts. 167.1 a 167.3. Acuerdo de ambas Cámaras sin comisión. -/
private def acuerdo : Reforma.Expediente := .ordinario ⟨⟨300, 180⟩, ⟨250, 150⟩⟩ none

example : tramitar vigente proteger14 .gobierno false none acuerdo { dias := 16 } = .ratificada := by decide
example : tramitar vigente proteger14 .gobierno false none acuerdo
    { dias := 15, senado := some ⟨15, 25⟩ } = .esperaReferendum := by decide
example : tramitar vigente proteger14 .gobierno false (some .alarma) acuerdo
    { dias := 16 } = .inicioProhibido := by decide
example : tramitar vigente total .gobierno false none acuerdo { dias := 16 } = .tramiteIncorrecto := by decide

/-- Art. 168.1 a 168.3. Dos legislaturas y referéndum obligatorio. -/
private def revision : Reforma.Expediente := .agravado {
  principio := ⟨⟨300, 200⟩, ⟨240, 160⟩⟩, disolucionInmediata := true, estado116AlDisolver := false,
  nuevasCamaras := true, ratificaCongreso := true, ratificaSenado := true, estudiado := true,
  texto := ⟨⟨303, 202⟩, ⟨243, 162⟩⟩ }

example : tramitar vigente total .senado false none revision { dias := 16 } = .esperaReferendum := by decide
example : tramitar vigente total .senado false none revision
    { dias := 16, referendum := some false } = .rechazada := by decide

example : amparo vigente Derechos.objecion .defensor true = true ∧
    amparo vigente (Derechos.articulo 30) .defensor true = false := by decide

example : tramitar vigente proteger14 .gobierno false none
    (.ordinario ⟨⟨3, 2⟩, ⟨250, 150⟩⟩ none) { dias := 16 } = .tramiteIncorrecto := by decide

example : tramitar vigente proteger14 .gobierno false none
    (.ordinario ⟨⟨300, 180⟩, ⟨1, 1⟩⟩ none) { dias := 16 } = .tramiteIncorrecto := by decide

example : tramitar vigente total .gobierno false none (.agravado {
    principio := ⟨⟨300, 200⟩, ⟨240, 160⟩⟩, disolucionInmediata := true, estado116AlDisolver := false,
    nuevasCamaras := true, ratificaCongreso := true, ratificaSenado := true, estudiado := true,
    texto := ⟨⟨401, 401⟩, ⟨240, 160⟩⟩ }) { dias := 16, referendum := some true } =
    .tramiteIncorrecto := by decide

end CE78.Enmiendas
