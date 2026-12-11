import CE78.Enmiendas.Base

/-!
# Enmiendas de prueba

Casos que ejercita el comprobador: cambio de una parte protegida, revisión
total, reforma del propio Título X, cambio de composición del Senado, datos
incoherentes y cambios en los arts. 53 y 55.
-/

namespace CE78

/-- Art. 168.1: añade el art. 14 a las partes protegidas. -/
def enmienda14 : Enmienda :=
  ⟨"Añadir el art. 14 a las partes protegidas del art. 168", [.anadirProtegido 14]⟩

/-- Revisión total de la Constitución. -/
def revisionTotal : Enmienda := ⟨"Revisión total", [.revisionTotal]⟩

/-- Reforma del propio art. 168: el texto final exigiría tres quintos. -/
def enmienda168 : Enmienda :=
  ⟨"Reformar el art. 168 (doble reforma)", [.mayoria168Texto .tresQuintos]⟩

/-- Art. 69: eleva a cinco los Senadores por provincia. -/
def enmiendaSenado : Enmienda :=
  ⟨"Elevar a cinco los Senadores por provincia", [.senadoPorProvincia 5]⟩

/-- Art. 68: mínimo mayor que el máximo, para comprobar la coherencia. -/
def enmiendaCongresoIncoherente : Enmienda :=
  ⟨"Congreso de 500 a 100", [.congresoMinimo 500, .congresoMaximo 100]⟩

/-- Art. 53.2: retira el amparo a la Sección 1.ª. -/
def enmienda53 : Enmienda :=
  ⟨"Retirar el amparo a la Sección 1.ª", [.amparoSeccion1 []]⟩

/-- Art. 55.1: añade el art. 18.1 a los suspendibles por estado. -/
def enmienda55 : Enmienda :=
  ⟨"Añadir el art. 18.1 a los suspendibles",
    [.suspendiblesEstado ((18, 1, 0) :: vigente.derechos.suspendiblesEstado)]⟩

/-- Art. 57.1: primogenitura absoluta, sin preferencia del varón. -/
def enmiendaPrimogenitura : Enmienda :=
  ⟨"Primogenitura absoluta (sin preferencia del varón)", [.varonPreferido false]⟩

/-- Art. 159: trece miembros sin cambiar las propuestas. -/
def enmiendaTC : Enmienda :=
  ⟨"Tribunal Constitucional de trece miembros", [.tribunalConstitucionalTotal 13]⟩

/-- Enmiendas de prueba que acompañan al comprobador. -/
def enmiendas : List Enmienda :=
  [enmienda14, revisionTotal, enmienda168, enmiendaSenado,
   enmiendaCongresoIncoherente, enmienda53, enmienda55, enmiendaTC,
   enmiendaPrimogenitura]

/-! ## Comprobaciones -/

/-- Bajo el texto actual, reformar el art. 14 va por el procedimiento
ordinario. -/
theorem enmienda14_actual : enmienda14.procedimientoActual = .ordinario := rfl

/-- Tras añadir el art. 14 a las partes protegidas, una futura reforma del
art. 14 iría por el agravado. -/
theorem enmienda14_efecto : enmienda14.efectoSobre [14] = .agravado := rfl

/-- Añadir el art. 14 a la lista del art. 168 es reformar el Título X por la
vía ordinaria: doble reforma. -/
theorem enmienda14_es_doble : enmienda14.dobleReforma = true := rfl

/-- La reforma del propio art. 168 por el art. 167 sí es doble reforma. -/
theorem enmienda168_doble : enmienda168.dobleReforma = true := rfl

/-- La revisión total es de alcance total. -/
theorem revisionTotal_alcance : revisionTotal.alcance = .total := rfl

/-- La revisión total va por el art. 168. -/
theorem revisionTotal_agravada : revisionTotal.procedimientoActual = .agravado := rfl

/-- El Congreso de 500 a 100 rompe la coherencia mínimo ≤ máximo. -/
theorem congreso_incoherente_rompe :
    congresoRango.propiedad (enmiendaCongresoIncoherente.aplicar vigente) = false := rfl

/-- Retirar el amparo de la Sección 1.ª deja al art. 15 sin amparo. -/
theorem enmienda53_rompe :
    amparoArt15.propiedad (enmienda53.aplicar vigente) = false := rfl

/-- Añadir el art. 18.1 a los suspendibles rompe la prohibición del art. 55.1. -/
theorem enmienda55_rompe :
    art18_1NoSuspendible.propiedad (enmienda55.aplicar vigente) = false := rfl

/-- La enmienda de primogenitura absoluta toca el art. 57. -/
theorem primogenitura_articulos : enmiendaPrimogenitura.articulos = [57] := rfl

/-- Sin preferencia del varón, una mujer mayor se prefiere a un varón más joven
del mismo grado y línea. -/
theorem primogenitura_efecto :
    Corona.prefiere (enmiendaPrimogenitura.aplicar vigente).corona.varonPreferido
      ⟨0, 0, 1, 30⟩ ⟨0, 0, 0, 20⟩ = true := rfl

/-- Un Tribunal Constitucional de trece miembros no cuadra con la suma de
propuestas. -/
theorem enmiendaTC_rompe :
    tcComposicionSuma.propiedad (enmiendaTC.aplicar vigente) = false := rfl

end CE78
