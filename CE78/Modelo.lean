import CE78.Derechos
import CE78.Cortes
import CE78.Justicia
import CE78.Territorio
import CE78.Reforma

/-! # Modelo de la Constitución y remisiones entre títulos -/

namespace CE78

/-- Cada referencia formalizada contiene nombres que Lean resuelve al compilar.
Las declarativas especifican el motivo de la clasificación. -/
inductive Estado where
  | formalizado (declaraciones : List Lean.Name)
  | declarativo (motivo : String)
  | pendiente
  deriving Repr

/-- Localización en el texto consolidado. Las letras y ordinales de una lista
tienen identificador propio, por ejemplo 20.1.a o 149.1.32. -/
structure Apartado where
  precepto : String
  referencia : String
  estado : Estado
  deriving Repr

/-- Arts. 1 a 169 y disposiciones de cierre. El índice documenta qué se
formaliza y las reglas permiten sustituir los datos de cada título. -/
structure Constitucion where
  indice : List Apartado
  derechos : Derechos.Reglas
  cortes : Cortes.Reglas
  justicia : Justicia.Reglas
  territorio : Territorio.Reglas
  reforma : Reforma.Reglas

/-- Arts. 167 y 168. La lista de preceptos afectados se declara junto con
la transformación. Es responsabilidad del autor incluir todas las afecciones. -/
structure Enmienda where
  nombre : String
  alcance : Reforma.Alcance
  aplicar : Constitucion → Constitucion

/-- Arts. 87.1 a 87.2 y 166. La remisión no alcanza la iniciativa popular. -/
def iniciativaReforma (c : Constitucion) (i : Cortes.Iniciativa) : Bool :=
  match i with
  | .popular _ => c.reforma.remiteIniciativaPopular && Cortes.iniciativaLegislativa c.cortes [.reforma] i
  | otra => c.reforma.remiteIniciativaInstitucional && Cortes.iniciativaInstitucional c.cortes otra

/-- Arts. 68.1, 69.2 a 69.5 y 78.1. Límites necesarios de los censos.
Sin padrón ni número de provincias, las islas, Ceuta y Melilla sólo dan
una cota inferior para el Senado. El quórum del art. 79 se presupone
en los recuentos abreviados del Título X. -/
def camarasPosibles (r : Cortes.Reglas) (v : Reforma.Votos) : Bool :=
  Cortes.congresoValido r v.congreso.miembros &&
  r.minPermanente ≤ v.congreso.miembros && r.minPermanente ≤ v.senado.miembros &&
  Cortes.senado r 0 [] ≤ v.senado.miembros

/-- Arts. 68.1, 69, 78.1, 167.1 a 167.2 y 168.1 a 168.2.
En la vía ordinaria se controla también la última votación del Congreso.
En la agravada las Cámaras elegidas pueden tener censos distintos. -/
def censosPosibles (r : Cortes.Reglas) : Reforma.Expediente → Bool
  | .ordinario inicial comision =>
    camarasPosibles r inicial && comision.all fun m =>
      camarasPosibles r m.texto && m.ultimaVotacion.all fun v =>
        Cortes.congresoValido r v.miembros && r.minPermanente ≤ v.miembros
  | .agravado rev => camarasPosibles r rev.principio && camarasPosibles r rev.texto

/-- Arts. 166 a 169. Se aplica el régimen de reforma vigente antes del cambio. -/
def tramitar (c : Constitucion) (e : Enmienda) (i : Cortes.Iniciativa)
    (guerra : Bool) (estado : Option Cortes.Estado) (exp : Reforma.Expediente)
    (a : Reforma.Ratificacion) : Reforma.Resultado :=
  if !iniciativaReforma c i || !Reforma.permiteInicio c.reforma guerra estado.isSome then .inicioProhibido
  else if !censosPosibles c.cortes exp then .tramiteIncorrecto
  else Reforma.evaluar c.reforma e.alcance guerra estado.isSome exp a

theorem ratificacion_exige_censos (c : Constitucion) (e : Enmienda) (i : Cortes.Iniciativa)
    (g : Bool) (s : Option Cortes.Estado) (exp : Reforma.Expediente) (a : Reforma.Ratificacion)
    (h : tramitar c e i g s exp a = .ratificada) : censosPosibles c.cortes exp = true := by
  unfold tramitar at h
  split at h
  · contradiction
  split at h
  · contradiction
  · rename_i ok
    simpa using ok

theorem congreso_ordinario_valido (c : Constitucion) (e : Enmienda) (i : Cortes.Iniciativa)
    (g : Bool) (s : Option Cortes.Estado) (v : Reforma.Votos) (m : Option Reforma.Comision)
    (a : Reforma.Ratificacion) (h : tramitar c e i g s (.ordinario v m) a = .ratificada) :
    Cortes.congresoValido c.cortes v.congreso.miembros = true := by
  have hv := ratificacion_exige_censos _ _ _ _ _ _ _ h
  simp only [censosPosibles, camarasPosibles, Bool.and_eq_true] at hv
  exact hv.1.1.1.1

/-- Arts. 53.2, 161.1.b y 162.1.b. El solicitante debe estar legitimado y el
derecho amparado. Los requisitos de forma se suministran por separado. -/
def amparo (c : Constitucion) (d : Derechos.Referencia) (s : Justicia.Solicitante)
    (formaLegal : Bool) : Bool :=
  Justicia.admite c.justicia (.amparo (Derechos.regimen c.derechos.derechos d).amparo formaLegal) s

/-- Arts. 55.1 y 116. Sólo la declaración del estado correspondiente abre
la posibilidad de suspensión general. -/
def cabeSuspension (c : Constitucion) (d : Derechos.Referencia)
    (declaracion : Cortes.Declaracion) : Bool :=
  Cortes.declaracionValida c.cortes declaracion &&
  Derechos.suspensionGeneral c.derechos.derechos
    (match declaracion.estado with
     | .alarma => .alarma
     | .excepcion => .excepcion
     | .sitio => .sitio) d

theorem iniciativa_popular_excluida (c : Constitucion) (n : Nat)
    (h : c.reforma.remiteIniciativaPopular = false) :
    iniciativaReforma c (.popular n) = false := by
  simp [iniciativaReforma, h]

theorem suspension_exige_declaracion (c : Constitucion) (d : Derechos.Referencia)
    (e : Cortes.Declaracion) (h : cabeSuspension c d e = true) :
    Cortes.declaracionValida c.cortes e = true :=
  (Bool.and_eq_true _ _ |>.mp h).1

end CE78
