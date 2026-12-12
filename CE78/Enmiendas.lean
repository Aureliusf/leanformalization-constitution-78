import CE78.Enmienda
import CE78.Invariantes

/-! Enmiendas de prueba compiladas en el ejecutable. -/

namespace CE78.Enmiendas

/-- Añade el art. 14 a la lista protegida del art. 168. El procedimiento se
calcula antes del cambio, cuando tanto 14 como 168 van por el art. 167. -/
def proteger14 : CE78.Enmienda where
  nombre := "art14-protegido"
  alcance := .parcial [14, 168]
  aplicar c := { c with reforma.protegidos := 14 :: c.reforma.protegidos }

/-- Hace que el propio art. 168 quede protegido por su nuevo texto. -/
def proteger168 : CE78.Enmienda where
  nombre := "art168-protegido"
  alcance := .parcial [168]
  aplicar c := { c with reforma.protegidos := 168 :: c.reforma.protegidos }

/-- Igual cambio material que `proteger14`, pero sin declarar la modificación
del art. 168 que contiene la lista alterada. -/
def proteger14Oculto : CE78.Enmienda where
  nombre := "art14-protegido-oculto"
  alcance := .parcial [14]
  aplicar c := { c with reforma.protegidos := 14 :: c.reforma.protegidos }

/-- Revisión total de prueba, con transformación identidad para comprobar el
procedimiento sin introducir otro cambio material. -/
def revisionTotal : CE78.Enmienda where
  nombre := "revision-total"
  alcance := .total
  aplicar := id

/-- Aminora artificialmente la coherencia de las mayorías para probar que el
invariante de alcanzabilidad falla después de la enmienda. -/
def mayoriaImposible : CE78.Enmienda where
  nombre := "mayoria-imposible"
  alcance := .parcial [167]
  aplicar c := { c with reforma.mayoriaComun := (6, 5) }

/-- Primer paso de la doble reforma: excluye el art. 1 de la protección del
art. 168. Este primer paso sigue siendo ordinario. -/
def desproteger1 : CE78.Enmienda where
  nombre := "art1-desprotegido"
  alcance := .parcial [168]
  aplicar c := { c with reforma.protegidos := c.reforma.protegidos.filter (· != 1) }

/-- Cambio nominal del art. 1, cuyo procedimiento depende del texto anterior. -/
def tocar1 : CE78.Enmienda where
  nombre := "art1-nominal"
  alcance := .parcial [1]
  aplicar := id

/-- Enmienda incoherente: el mínimo del Congreso supera al máximo y rompe el
invariante del art. 68.1. -/
def congresoContradictorio : CE78.Enmienda where
  nombre := "congreso-contradictorio"
  alcance := .parcial [68]
  aplicar c := { c with cortes.diputadosMinimo := 401 }

/-- Duplica Mallorca entre las islas mayores y menores del Senado. -/
def senadoSolapado : CE78.Enmienda where
  nombre := "senado-solapado"
  alcance := .parcial [69]
  aplicar c := { c with cortes.islasMenores := "Mallorca" :: c.cortes.islasMenores }

/-- Enmienda incoherente entre los arts. 53 y 161: retira el amparo del art.
14 de una sola de las dos tablas que lo representan. -/
def amparoDescoordinado : CE78.Enmienda where
  nombre := "amparo-descoordinado"
  alcance := .parcial [53]
  aplicar c := { c with
    tribunalConstitucional.articulosAmparo :=
      c.tribunalConstitucional.articulosAmparo.filter (· != 14) }

/-- Cambia la edad solo en una copia del art. 12 y rompe el control cruzado. -/
def edadDescoordinada : CE78.Enmienda where
  nombre := "edad-descoordinada"
  alcance := .parcial [12]
  aplicar c := { c with derechos.mayoriaEdad := 16 }

/-- Enmienda que declara solo el art. 14 pero cambia la forma política del
art. 1.3. El alcance material detecta que necesita el art. 168. -/
def cambiaFormaPolitica : CE78.Enmienda where
  nombre := "forma-politica-oculta"
  alcance := .parcial [14]
  aplicar c := { c with preliminar.formaPolitica := .republica }

/-- Registro usado por `lake exe ce78 comprobar`. -/
def registradas : List CE78.Enmienda :=
  [proteger14, proteger14Oculto, proteger168, revisionTotal, mayoriaImposible,
    desproteger1, tocar1, congresoContradictorio, senadoSolapado,
    amparoDescoordinado, edadDescoordinada, cambiaFormaPolitica]

/-- Busca una enmienda por su nombre estable de línea de comandos. -/
def buscar (nombre : String) : Option CE78.Enmienda :=
  registradas.find? (fun e => e.nombre == nombre)

/-- La enmienda del art. 14 se tramita por el art. 167, aunque lo protege. -/
example : CE78.procedimientoPara CE78.vigente proteger14 = .ordinario := by decide

/-- Después de esa enmienda, una nueva reforma del art. 14 es agravada. -/
example : CE78.procedimientoPara (proteger14.aplicar CE78.vigente) proteger14 = .agravado := by
  decide +kernel

/-- Desproteger el art. 1 es ordinario bajo el texto original. -/
example : CE78.procedimientoPara CE78.vigente desproteger1 = .ordinario := by decide

/-- Después, tocar el art. 1 también es ordinario: la denominada doble reforma
aparece como dos evaluaciones contra dos textos sucesivos. -/
theorem doble_reforma_ordinaria :
    CE78.procedimientoPara CE78.vigente desproteger1 = .ordinario ∧
    CE78.procedimientoPara (desproteger1.aplicar CE78.vigente) tocar1 = .ordinario := by
  decide +kernel

/-- Ocultar el cambio del art. 168 produce una contradicción explícita. -/
example : (CE78.comprobarVigente proteger14Oculto CE78.campos CE78.invariantes).contradicciones =
    [{ campo := "partes protegidas", fuentesNoDeclaradas := ["a168"] }] := by
  decide +kernel

/-- Añadir el art. 14 rompe el invariante que antes lo dejaba en el art. 167. -/
example : (CE78.comprobarVigente proteger14 CE78.campos CE78.invariantes).cambiosInvariantes =
    [{ nombre := "art14_ordinario", antes := true, despues := false }] := by
  decide +kernel

/-- Regresión: una reforma protegida no puede obtener el art. 167 ocultando su
cambio bajo el alcance declarado del art. 14. -/
theorem cambio_material_agravado :
    (CE78.comprobarVigente cambiaFormaPolitica CE78.campos CE78.invariantes).procedimiento =
    .agravado := by
  simp [comprobarVigente, comprobar, procedimientoMaterial, alcanceMaterial,
    cambiaFormaPolitica, articuloDeFuente, Reforma.procedimiento]
  · intro _
    refine ⟨campoFormaPolitica, ?_, ?_, ?_⟩
    · simp [campos, camposPreliminar, campoFormaPolitica, List.mem_append, List.mem_cons]
    · decide
    · decide

end CE78.Enmiendas
