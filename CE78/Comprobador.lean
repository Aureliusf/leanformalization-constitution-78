import CE78.Texto

/-! # Contraste de enmiendas y coherencia entre títulos -/

namespace CE78

/-- Arts. 1 a 169 y disposiciones de cierre. Índice generado y reglas vigentes. -/
def vigente : Constitucion :=
  ⟨Texto.vigente, Derechos.vigente, Cortes.vigente, Justicia.vigente,
   Territorio.vigente, Reforma.vigente⟩

/-- Criterio de cobertura. Toda entrada tiene un vínculo con el modelo o
una razón explícita para tratarla como declaración. -/
def clasificado (a : Apartado) : Bool :=
  match a.estado with
  | .formalizado nombres => !nombres.isEmpty
  | .declarativo motivo => !motivo.isEmpty
  | .pendiente => false

set_option maxRecDepth 8192 in
set_option maxHeartbeats 800000 in
theorem cobertura_completa : vigente.indice.all clasificado = true := by
  simp only [vigente, Texto.vigente, List.all_append]
  decide

/-- Propiedad ejecutable, con su localización para el informe. -/
structure Invariante where
  nombre : String
  referencias : String
  cumple : Constitucion → Bool

/-- Traslada una familia de predicados locales a la Constitución entera. -/
def elevar {α : Type} (proyeccion : Constitucion → α)
    (locales : List (String × String × (α → Bool))) : List Invariante :=
  locales.map fun (nombre, citas, p) => ⟨nombre, citas, p ∘ proyeccion⟩

/-- Arts. 1 a 169 y disposiciones. Las propiedades descriptivas se distinguen
de las incompatibilidades internas. Cambiar una propiedad puede ser deliberado. -/
def invariantes : List Invariante :=
  elevar Constitucion.derechos Derechos.controles ++
  elevar Constitucion.cortes Cortes.controles ++
  elevar Constitucion.justicia Justicia.controles ++
  elevar Constitucion.territorio Territorio.controles ++
  elevar Constitucion.reforma Reforma.controles

/-- Arts. 159.1 y 159.3 y DT 9ª. Los grupos del primer sorteo deben coincidir
con las procedencias electivas y el tamaño de los turnos de renovación. -/
def sorteoCompatible (c : Constitucion) : Bool :=
  let d := c.territorio.disposiciones
  let t := c.justicia.tribunal
  t.congreso == d.grupoCamara && t.senado == d.grupoCamara &&
  t.gobierno == d.grupoOrgano && t.consejo == d.grupoOrgano &&
  c.justicia.intervalo == d.periodoSorteo && c.justicia.fracciones == 3 &&
  Justicia.renovacion c.justicia == some d.grupoCamara

/-- Arts. 62.d, 64.1 y 99.1 a 99.5. Se coteja la atribución de cada acto
y la autoridad a la que corresponde refrendarlo. -/
def investiduraCoherente (c : Constitucion) : Bool :=
  let corona := c.derechos.corona
  c.cortes.atribucion .proponerCandidato == .rey &&
  c.cortes.atribucion .nombrarPresidente == .rey &&
  c.cortes.atribucion .refrendarDisolucion99 == .presidenteCamara .congreso &&
  [Derechos.Acto.propuestaPresidente, .nombramientoPresidente, .disolucion99].all
    (fun a => corona.atribuciones.contains a &&
      Derechos.refrendoValido corona a (some .presidenteCongreso))

/-- Arts. 53.2, 161.1.b y 162.1.b. Se comprueba el acceso del Defensor
para todos los derechos con amparo general o especial. -/
def amparoCoherente (c : Constitucion) : Bool :=
  let g := c.derechos.derechos
  (g.preferentes.map Derechos.articulo ++ g.amparosEspeciales).all
    (fun d => amparo c d .defensor true)

/-- Arts. 53, 62, 64, 68, 69, 78, 81, 87, 99, 122, 148, 149, 159, 161,
162, 166 a 168 y DT 9ª. Se comprueban restricciones relacionadas, sin
tratar toda diferencia con el texto previo como una contradicción. -/
def coherencia : List Invariante := [
  ⟨"Amparo sin acceso del Defensor del Pueblo", "Arts. 53.2, 161.1.b, 162.1.b", amparoCoherente⟩,
  ⟨"Atribución o refrendo incompatible de la investidura", "Arts. 62.d, 64.1, 99", investiduraCoherente⟩,
  ⟨"El Congreso admite tamaños que impiden formar su Diputación Permanente", "Arts. 68.1, 78.1",
    fun c => c.cortes.minPermanente ≤ c.cortes.minDiputados⟩,
  ⟨"Intervalo de escaños vacío", "Art. 68.1", fun c =>
    0 < c.cortes.minDiputados && c.cortes.minDiputados ≤ c.cortes.maxDiputados⟩,
  ⟨"Reparto territorial del Senado incompleto", "Art. 69.2 a 69.5", fun c =>
    c.cortes.porProvincia > 0 && c.cortes.porCiudad > 0 && c.cortes.porComunidad > 0 &&
    c.cortes.habitantesPorSenador > 0 && Cortes.islasRepresentadas c.cortes⟩,
  ⟨"La reserva del desarrollo de derechos carece de vía orgánica", "Arts. 53.1, 81.1", fun c =>
    c.derechos.derechos.desarrolloOrganico.isEmpty ||
      c.cortes.organicas.contains .desarrolloFundamental⟩,
  ⟨"Las plazas del Consejo no suman el total de vocales", "Art. 122.3", fun c =>
    Justicia.completa c.justicia.consejo⟩,
  ⟨"Materia asumible y reservada en exclusiva", "Arts. 148.1, 149.1", fun c =>
    Territorio.repartoCoherente c.territorio⟩,
  ⟨"Las propuestas no completan el Tribunal Constitucional", "Art. 159.1", fun c =>
    Justicia.completa c.justicia.tribunal⟩,
  ⟨"Los turnos de renovación no encajan en el mandato", "Art. 159.3", fun c =>
    (Justicia.renovacion c.justicia).isSome⟩,
  ⟨"El sorteo inicial no coincide con los turnos", "Art. 159.1, 159.3 y DT 9ª", sorteoCompatible⟩,
  ⟨"Mayoría de designación inalcanzable", "Arts. 122.3, 159.1", fun c =>
    Justicia.alcanzable c.justicia.consejo && Justicia.alcanzable c.justicia.tribunal⟩,
  ⟨"El recurso exige más diputados de los posibles", "Arts. 68.1, 162.1.a", fun c =>
    c.justicia.diputados ≤ c.cortes.maxDiputados⟩,
  ⟨"Iniciativa institucional de reforma bloqueada", "Arts. 87.1, 166", fun c =>
    iniciativaReforma c .gobierno && iniciativaReforma c .congreso && iniciativaReforma c .senado⟩,
  ⟨"Umbral o plazo de reforma imposible", "Arts. 167, 168", fun c =>
    let r := c.reforma
    r.diasSolicitud > 0 && [r.conjunta, r.senadoSubsidiario, r.congresoSubsidiario,
      r.principio, r.texto, r.solicitud].all Reforma.Umbral.alcanzable⟩]

/-- El levantamiento conserva el resultado de todas las comprobaciones. -/
theorem elevar_correcto {α : Type} (f : Constitucion → α)
    (l : List (String × String × (α → Bool))) (c : Constitucion) :
    (elevar f l).all (fun i => i.cumple c) = l.all (fun t => t.2.2 (f c)) := by
  simp [elevar, List.all_map, Function.comp_def]

theorem invariantes_vigentes : invariantes.all (fun i => i.cumple vigente) = true := by
  simp only [invariantes, List.all_append, elevar_correcto, vigente,
    Derechos.controles_vigentes, Cortes.controles_vigentes, Justicia.controles_vigentes,
    Territorio.controles_vigentes, Reforma.controles_vigentes, Bool.and_self]

set_option maxRecDepth 4096 in
theorem coherencia_vigente : coherencia.all (fun i => i.cumple vigente) = true := by decide

theorem probado_en_vigente (i : Invariante) (h : i ∈ invariantes) : i.cumple vigente = true :=
  List.all_eq_true.mp invariantes_vigentes i h

/-- Balance de una propiedad entre dos textos cualesquiera. -/
inductive Cambio where
  | conserva | pierde | gana | sigueIncumplida
  deriving Repr, DecidableEq

def cambio (antes despues : Bool) : Cambio :=
  match antes, despues with
  | true, true => .conserva
  | true, false => .pierde
  | false, true => .gana
  | false, false => .sigueIncumplida

/-- Resultado del contraste de una propiedad. -/
structure Contraste where
  nombre : String
  referencias : String
  resultado : Cambio
  deriving Repr

def contrastar (antes despues : Constitucion) (i : Invariante) : Contraste :=
  ⟨i.nombre, i.referencias, cambio (i.cumple antes) (i.cumple despues)⟩

/-- Arts. 167 y 168. Se identifican también los artículos cuya reforma
podría pasar a la vía ordinaria en una segunda propuesta. -/
structure Informe where
  procedimiento : Reforma.Procedimiento
  modifica168Por167 : Bool
  desprotegidos : List Nat
  propiedades : List Contraste
  contradicciones : List Contraste
  deriving Repr

/-- Arts. 167 y 168.1. Una revisión total afecta a todos los artículos. -/
def afecta (n : Nat) : Reforma.Alcance → Bool
  | .total => true
  | .parcial arts | .conDisposiciones arts _ => arts.contains n

/-- Arts. 167 y 168.1.

INTERPRETACIÓN: se avisa de la vía de doble reforma al poder modificar
el art. 168 por el ordinario. No se prejuzga la licitud de una segunda
reforma ni se presume que la primera necesariamente reduzca la protección. -/
def comprobar (c : Constitucion) (e : Enmienda) : Informe :=
  let nueva := e.aplicar c
  let via := Reforma.via c.reforma e.alcance
  let cambios := coherencia.map (contrastar c nueva)
  ⟨via, via == .ordinario && afecta 168 e.alcance,
    c.reforma.protegidos.filter (fun n => !nueva.reforma.protegidos.contains n),
    invariantes.map (contrastar c nueva),
    cambios.filter (fun p => p.resultado == .pierde || p.resultado == .sigueIncumplida)⟩

theorem procedimiento_previo (c : Constitucion) (e : Enmienda) :
    (comprobar c e).procedimiento = Reforma.via c.reforma e.alcance := rfl

theorem perdida_desde_vigente (e : Enmienda) (i : Invariante) (h : i ∈ invariantes) :
    (contrastar vigente (e.aplicar vigente) i).resultado = .pierde ↔
      i.cumple (e.aplicar vigente) = false := by
  simp only [contrastar, probado_en_vigente i h]
  cases i.cumple (e.aplicar vigente) <;> decide

end CE78
