import CE78.Constitucion
import CE78.Texto

/-!
# Título IV. Del Gobierno y de la Administración (arts. 97–107)

Composición del Gobierno, investidura del Presidente (art. 99), cese,
responsabilidad criminal, principios de la Administración y Consejo de Estado.
Los plazos y mayorías salen de `vigente.gobierno`.
-/

namespace CE78.Reglas.Gobierno

open CE78 CE78.Texto

def reglas : Constitucion := vigente

/-! ## Composición (arts. 97, 98, 100) -/

/-- Art. 98.1: el Gobierno se compone del Presidente, de los Vicepresidentes en
su caso, de los Ministros y de los demás miembros que establezca la ley. -/
structure Gobierno where
  /-- Hay Presidente. -/
  presidente : Bool
  /-- Número de Vicepresidentes (puede ser cero). -/
  vicepresidentes : Nat
  /-- Número de Ministros. -/
  ministros : Nat

/-- Art. 98.1: la composición mínima exige Presidente y al menos un Ministro;
los Vicepresidentes son potestativos. -/
def Gobierno.valido (g : Gobierno) : Bool :=
  g.presidente && 0 < g.ministros

theorem gobierno_sin_presidente_invalido :
    (Gobierno.valido { presidente := false, vicepresidentes := 0, ministros := 3 }) = false := by
  decide

theorem gobierno_con_un_ministro_valido :
    (Gobierno.valido { presidente := true, vicepresidentes := 0, ministros := 1 }) = true := by
  decide

/-- Art. 98.3: los miembros del Gobierno no pueden ejercer otras funciones
representativas, públicas ni actividades profesionales o mercantiles. -/
def Gobierno.incompatible (otraFuncion : Bool) : Bool := !otraFuncion

/-- Art. 100: los demás miembros son nombrados y separados por el Rey a
propuesta del Presidente. -/
def Gobierno.nombramientoValido (aPropuestaPresidente : Bool) : Bool := aPropuestaPresidente

/-! ## Investidura (art. 99) -/

/-- Art. 99.3: dos votaciones separadas por 48 horas; la primera exige mayoría
absoluta y la segunda mayoría simple. -/
structure Investidura where
  /-- Votación primera. -/
  primera : Votacion
  /-- Votación segunda. -/
  segunda : Votacion
  /-- Horas transcurridas entre ambas. -/
  horasEntre : Horas

/-- Art. 99.3: hay investidura si la primera votación alcanza la mayoría
exigida o, respetando las 48 horas, la segunda alcanza la suya. -/
def Investidura.otorgada (c : Constitucion) (i : Investidura) : Bool :=
  decide (c.gobierno.mayoriaInvestidura.cumple i.primera) ||
  (decide (c.gobierno.investiduraEsperaHoras ≤ i.horasEntre) &&
    decide (c.gobierno.mayoriaInvestiduraSegunda.cumple i.segunda))

theorem investidura_primera_vuelta :
    (Investidura.otorgada reglas
      { primera := ⟨350, 350, 200⟩, segunda := ⟨350, 350, 0⟩, horasEntre := 48 }) = true := by
  decide

theorem investidura_segunda_sin_48_horas :
    (Investidura.otorgada reglas
      { primera := ⟨350, 350, 100⟩, segunda := ⟨350, 350, 180⟩, horasEntre := 47 }) = false := by
  decide

theorem investidura_segunda_con_48_horas :
    (Investidura.otorgada reglas
      { primera := ⟨350, 350, 100⟩, segunda := ⟨350, 350, 180⟩, horasEntre := 48 }) = true := by
  decide

/-- Art. 99.5: transcurridos dos meses desde la primera votación sin
investidura, el Rey disuelve y convoca elecciones. -/
def Investidura.plazoAgotado (c : Constitucion) (diasDesdePrimera : Nat) : Bool :=
  c.gobierno.investiduraPlazoMeses * mes ≤ diasDesdePrimera

theorem dos_meses_agotan : Investidura.plazoAgotado reglas 60 = true := by decide
theorem un_mes_no_agota : Investidura.plazoAgotado reglas 30 = false := by decide

/-! ## Cese y responsabilidad (arts. 101, 102) -/

/-- Art. 101.1: causas del cese del Gobierno. -/
inductive Cese where
  | eleccionesGenerales
  | perdidaDeConfianza
  | dimisionDelPresidente
  | fallecimientoDelPresidente
  deriving Repr, DecidableEq

/-- Art. 101.2: el Gobierno cesante continúa en funciones hasta la toma de
posesión del nuevo. -/
def Gobierno.enFunciones (hastaTomaPosesion : Bool) : Bool := hastaTomaPosesion

/-- Art. 102.2: la acusación por traición o delito contra la seguridad del
Estado exige iniciativa de la cuarta parte del Congreso y mayoría absoluta. -/
def acusacionValida (iniciativa aprobacion : Votacion) : Bool :=
  decide (4 * iniciativa.aFavor ≥ iniciativa.miembros) &&
  decide (aprobacion.mayoriaAbsoluta)

theorem acusacion_cuarta_parte :
    acusacionValida ⟨350, 350, 88⟩ ⟨350, 350, 176⟩ = true := by decide

theorem acusacion_insuficiente :
    acusacionValida ⟨350, 350, 87⟩ ⟨350, 350, 176⟩ = false := by decide

/-- Art. 102.3: la prerrogativa de gracia no se aplica a estos supuestos. -/
def graciaAplicable (delitoContraSeguridad : Bool) : Bool := !delitoContraSeguridad

/-! ## Administración (arts. 103–107) -/

/-- Art. 103.1: principios de actuación de la Administración. -/
inductive PrincipioAdministracion where
  | eficacia
  | jerarquia
  | descentralizacion
  | desconcentracion
  | coordinacion
  | sometimientoALaLey
  deriving Repr, DecidableEq

def principiosAdministracion : List PrincipioAdministracion :=
  [.eficacia, .jerarquia, .descentralizacion, .desconcentracion, .coordinacion,
   .sometimientoALaLey]

theorem seis_principios : principiosAdministracion.length = 6 := by decide

/-- Art. 104.1: las Fuerzas y Cuerpos de seguridad dependen del Gobierno y
protegen derechos y libertades. -/
def seguridadDependeDelGobierno : Bool := true

/-- Art. 106.2: derecho a indemnización por lesión imputable a los servicios
públicos, salvo fuerza mayor. -/
def derechoIndemnizacion (fuerzaMayor : Bool) : Bool := !fuerzaMayor

theorem sin_indemnizacion_por_fuerza_mayor : derechoIndemnizacion true = false := by
  decide

/-- Art. 107: el Consejo de Estado es el supremo órgano consultivo. -/
def consejoDeEstado : Bool := true

/-! ## Cobertura -/

/-- Estado de cada apartado de este título. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloIV.a97.declarativo "dirección política: función de gobierno"
  , TituloIV.a98_1.formalizado "CE78.Reglas.Gobierno.Gobierno.valido"
  , TituloIV.a98_2.declarativo "dirección y coordinación: función interna"
  , TituloIV.a98_3.formalizado "CE78.Reglas.Gobierno.Gobierno.incompatible"
  , TituloIV.a98_4.declarativo "estatuto e incompatibilidades: remite a la ley"
  , TituloIV.a99_1.declarativo "consulta y propuesta del Rey: procedimiento"
  , TituloIV.a99_2.declarativo "exposición del programa: acto del candidato"
  , TituloIV.a99_3.formalizado "CE78.Reglas.Gobierno.Investidura.otorgada"
  , TituloIV.a99_4.declarativo "propuestas sucesivas: remite al art. 99.1"
  , TituloIV.a99_5.formalizado "CE78.Reglas.Gobierno.Investidura.plazoAgotado"
  , TituloIV.a100.formalizado "CE78.Reglas.Gobierno.Gobierno.nombramientoValido"
  , TituloIV.a101_1.formalizado "CE78.Reglas.Gobierno.Cese"
  , TituloIV.a101_2.formalizado "CE78.Reglas.Gobierno.Gobierno.enFunciones"
  , TituloIV.a102_1.declarativo "competencia del Tribunal Supremo: organización judicial"
  , TituloIV.a102_2.formalizado "CE78.Reglas.Gobierno.acusacionValida"
  , TituloIV.a102_3.formalizado "CE78.Reglas.Gobierno.graciaAplicable"
  , TituloIV.a103_1.formalizado "CE78.Reglas.Gobierno.principiosAdministracion"
  , TituloIV.a103_2.declarativo "creación de órganos: remite a la ley"
  , TituloIV.a103_3.declarativo "estatuto de funcionarios: remite a la ley"
  , TituloIV.a104_1.declarativo "dependencia y misión de las Fuerzas y Cuerpos de seguridad: regla institucional"
  , TituloIV.a104_2.declarativo "ley orgánica de las Fuerzas y Cuerpos de seguridad"
  , TituloIV.a105.declarativo "audiencia, archivos y procedimiento: remite a la ley"
  , TituloIV.a105_a.declarativo "audiencia de los ciudadanos: remite a la ley"
  , TituloIV.a105_b.declarativo "acceso a archivos: remite a la ley"
  , TituloIV.a105_c.declarativo "procedimiento administrativo: remite a la ley"
  , TituloIV.a106_1.declarativo "control judicial de la Administración: función jurisdiccional"
  , TituloIV.a106_2.formalizado "CE78.Reglas.Gobierno.derechoIndemnizacion"
  , TituloIV.a107.declarativo "composición y competencia del Consejo de Estado: remite a ley orgánica" ]

end CE78.Reglas.Gobierno
