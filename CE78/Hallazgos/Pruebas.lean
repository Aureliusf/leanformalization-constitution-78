import CE78.Cita
import CE78.Constitucion

/-!
# Pruebas de los hallazgos

Los teoremas que respaldan los hallazgos de `CE78/Hallazgos/` más allá de sus
citas. Son de tres tipos: hechos sobre la letra (una frase está, o no está en
ningún apartado), hechos sobre las reglas formalizadas, y pequeños modelos
deónticos que muestran que dos mandatos no admiten una conducta que cumpla
ambos.

Un mandato se lee aquí tal como está escrito. Que la práctica o la doctrina
resuelvan el choque dando preferencia a uno de los dos no lo quita de la
letra.
-/

namespace CE78.Hallazgos

/-! ## Mandatos y prohibiciones de disolver -/

/-- Lo que importa de un instante para los mandatos de disolución. -/
structure Momento where
  /-- Art. 99.5: han pasado los dos meses desde la primera votación de
  investidura sin que ningún candidato obtenga la confianza. -/
  plazoInvestiduraVencido : Bool
  /-- Art. 168.1: las dos Cámaras acaban de aprobar el principio de la
  revisión por dos tercios. -/
  principioAprobado : Bool
  /-- Art. 116.5: está declarado alguno de los estados del art. 116. -/
  estadoDeclarado : Bool
  /-- Art. 115.3: ha pasado menos de un año desde la disolución anterior. -/
  disolucionReciente : Bool
  deriving DecidableEq, Repr

/-- Art. 99.5: "el Rey disolverá ambas Cámaras". -/
def manda995 (m : Momento) : Bool := m.plazoInvestiduraVencido

/-- Art. 168.1: "se procederá [...] a la disolución inmediata de las Cortes". -/
def manda1681 (m : Momento) : Bool := m.principioAprobado

/-- Art. 116.5: "No podrá procederse a la disolución del Congreso mientras
estén declarados algunos de los estados comprendidos en el presente artículo". -/
def veda1165 (m : Momento) : Bool := m.estadoDeclarado

/-- Art. 115.3: "No procederá nueva disolución antes de que transcurra un año
desde la anterior, salvo lo dispuesto en el artículo 99, apartado 5".

INTERPRETACIÓN: "nueva disolución" es cualquier disolución, y la única
salvedad es la que el apartado escribe. Es la lectura que da sentido a la
salvedad: la disolución del art. 99.5 no la propone el Presidente, de modo que
si el apartado solo limitara la disolución del art. 115.1 no habría nada que
salvar. Se rechaza aquí, y se anota como objeción del hallazgo, la lectura
que limita el apartado a la disolución que propone el Presidente. -/
def veda1153 (m : Momento) : Bool := m.disolucionReciente && !m.plazoInvestiduraVencido

/-- Una conducta (disolver o no) cumple un mandato de disolver. -/
def cumpleMandato (manda : Bool) (disuelve : Bool) : Bool := !manda || disuelve

/-- Una conducta cumple una prohibición de disolver. -/
def cumpleVeda (veda : Bool) (disuelve : Bool) : Bool := !veda || !disuelve

/-- Arts. 99.5 y 116.5: vencido el plazo de investidura con un estado
declarado, ninguna conducta cumple los dos apartados. -/
theorem disolucion_995_mandada_y_vedada :
    ∃ m : Momento, ∀ disuelve : Bool,
      (cumpleMandato (manda995 m) disuelve && cumpleVeda (veda1165 m) disuelve) = false := by
  refine ⟨⟨true, false, true, false⟩, ?_⟩
  decide

/-- Arts. 168.1 y 116.5: aprobado el principio de la revisión con un estado
declarado, ninguna conducta cumple los dos apartados. -/
theorem disolucion_1681_mandada_y_vedada :
    ∃ m : Momento, ∀ disuelve : Bool,
      (cumpleMandato (manda1681 m) disuelve && cumpleVeda (veda1165 m) disuelve) = false := by
  refine ⟨⟨false, true, true, false⟩, ?_⟩
  decide

/-- Arts. 168.1 y 115.3: aprobado el principio de la revisión antes de un año
desde la disolución anterior, ninguna conducta cumple los dos apartados. -/
theorem disolucion_1681_antes_del_anio :
    ∃ m : Momento, ∀ disuelve : Bool,
      (cumpleMandato (manda1681 m) disuelve && cumpleVeda (veda1153 m) disuelve) = false := by
  refine ⟨⟨false, true, false, true⟩, ?_⟩
  decide

/-- La salvedad del art. 115.3 sí resuelve su caso: la disolución del
art. 99.5 antes del año no choca con el art. 115.3. El texto sabía escribir
la excepción. -/
theorem salvedad_1153_resuelve_995 (m : Momento) :
    ∃ disuelve : Bool,
      (cumpleMandato (manda995 m) disuelve && cumpleVeda (veda1153 m) disuelve) = true := by
  refine ⟨m.plazoInvestiduraVencido, ?_⟩
  rcases m with ⟨p, a, e, d⟩
  cases p <;> cases d <;> rfl

/-- Los momentos del choque existen en las reglas formalizadas: hay una
investidura con el plazo del art. 99.5 vencido y, a la vez, un estado político
en que el art. 116.5 veda disolver las Cortes. -/
theorem choque_995_1165_alcanzable :
    ∃ (e : TituloIV.Investidura) (hora : Nat) (s : TituloV.EstadoPolitico),
      TituloIV.vigente.vencido e hora = true ∧
      TituloV.vigente.vedaPorEstados s .cortesGenerales = true :=
  ⟨⟨.sinCandidato, some 0⟩, 24 * 61, ⟨false, none, [.alarma]⟩, by decide, by decide⟩

/-- El art. 169 veda iniciar la reforma durante un estado del art. 116, y nada
más: no habla de aprobarla ni de tramitarla. Una revisión iniciada antes
puede llegar a la votación del art. 168.1 con el estado declarado. -/
theorem art169_solo_veda_iniciar :
    dice (art 169) "No podrá iniciarse la reforma constitucional" = true ∧
    dice (art 169) "aprob" = false ∧ dice (art 169) "tramit" = false ∧
    dice (art 169) "continu" = false := by decide +kernel

/-- Ni el art. 99.5 ni el art. 168.1 nombran el art. 116, ni el art. 116.5 los
nombra a ellos; el art. 115.3 no nombra el art. 168. -/
theorem disoluciones_sin_remision :
    dice (art 99 5) "116" = false ∧ dice (art 168 1) "116" = false ∧
    dice (art 116 5) "99" = false ∧ dice (art 116 5) "168" = false ∧
    dice (art 115 3) "168" = false ∧ dice (art 168 1) "115" = false := by decide +kernel

/-- Solo dos apartados de toda la Constitución escriben una salvedad con
"salvo lo dispuesto en el artículo": el refrendo (art. 56.3) y el año entre
disoluciones (art. 115.3). -/
theorem salvedades_expresas :
    quienesDicen "salvo lo dispuesto en el artículo" = [art 56 3, art 115 3] := by
  decide +kernel

/-! ## La investidura sin reloj -/

/-- Art. 99.5: el plazo se cuenta "a partir de la primera votación de
investidura" y de ningún otro hecho. -/
theorem plazo_995_desde_la_votacion :
    dice (art 99 5) "a partir de la primera votación de investidura" = true ∧
    quienesDicen "primera votación de investidura" = [art 99 5] := by decide +kernel

/-- Art. 99: mientras no haya una votación, pase el tiempo que pase y haya las
propuestas que haya, no hay disolución ni ejecutada ni pendiente. Es
`TituloIV.sin_votacion_no_hay_disolucion`, que vale para cualesquiera reglas. -/
theorem investidura_sin_reloj (evs : List TituloIV.Evento)
    (hv : ∀ ev ∈ evs, ∀ cam v, ev.accion ≠ .votacion cam v) :
    (TituloIV.vigente.ejecuta (1, 2) .inicial evs).reloj = none ∧
    (TituloIV.vigente.ejecuta (1, 2) .inicial evs).fase ≠ .disuelto ∧
    (TituloIV.vigente.ejecuta (1, 2) .inicial evs).fase ≠ .disolucionPendiente :=
  TituloIV.sin_votacion_no_hay_disolucion TituloIV.vigente (1, 2) evs hv

/-! ## El Senado sin plazos -/

/-- Art. 68.6 fija para el Congreso el plazo de las elecciones y el de su
convocatoria. Ningún apartado habla de un "Senado electo", y el art. 69.6, que
regula el mandato del Senado, no contiene ningún plazo en días. -/
theorem senado_sin_plazos :
    dice (art 68 6) "entre los treinta días y sesenta días desde la terminación del mandato" = true ∧
    quienesDicen "Congreso electo" = [art 68 6] ∧
    nadieDice "Senado electo" = true ∧
    dice (art 69 6) "días" = false ∧
    dice (art 115 1) "la disolución del Congreso, del Senado o de las Cortes Generales" = true := by
  decide +kernel

/-! ## Regencia y leyes orgánicas -/

/-- Art. 59.1: con padre y madre españoles y mayores de edad, las reglas
formalizadas no dan un Regente sino dos candidatos: el texto dice "el padre o
la madre" y no ordena entre ellos. -/
theorem regencia_dos_progenitores :
    let padre : TituloII.Persona := { id := 1, sexo := .varon, nacimiento := 1968 }
    let madre : TituloII.Persona := { id := 2, sexo := .mujer, nacimiento := 1972 }
    TituloII.vigente.regencia { rey := .menor, padre := some padre, madre := some madre } =
      .concurrencia [(padre, .padre), (madre, .madre)] := by decide

/-- Arts. 81.2 y 90.2: hay votaciones del Congreso que aceptan una enmienda
del Senado (mayoría simple) sin alcanzar la mayoría absoluta que el art. 81.2
pide para modificar una ley orgánica. Con 350 Diputados: 160 a favor y 140 en
contra. -/
theorem enmienda_organica_sin_absoluta :
    ∃ v : Votacion, v.coherente ∧
      TituloIII.Leyes.vigente.mayoriaEnmiendas.alcanzada v = true ∧
      TituloIII.Leyes.vigente.mayoriaOrganica.alcanzada v = false :=
  ⟨⟨350, 300, 160, 140⟩, by decide, by decide, by decide⟩

/-- Art. 78.2: la Diputación Permanente recibe las facultades de los arts. 86
y 116, y el apartado no nombra el art. 155, cuya aprobación es del Senado. -/
theorem diputacion_sin_155 :
    dice (art 78 2) "de acuerdo con los artículos 86 y 116" = true ∧
    dice (art 78 2) "155" = false ∧
    dice (art 155 1) "con la aprobación por mayoría absoluta del Senado" = true := by
  decide +kernel

/-! ## Cuentas -/

/-- Arts. 69.2 y 69.3: los Senadores de las islas son 17, y 17 no es cuatro
por provincia para ningún número de provincias. La regla de "cuatro Senadores"
"en cada provincia" no puede valer en las provincias insulares. -/
theorem islas_no_son_cuatro_por_provincia (provincias : Nat) :
    provincias * TituloIII.Camaras.vigente.senadoresPorProvincia ≠
      TituloIII.Camaras.vigente.senadoresInsulares := by
  have h : TituloIII.Camaras.vigente.senadoresInsulares = 17 := by decide
  have h4 : TituloIII.Camaras.vigente.senadoresPorProvincia = 4 := by decide
  rw [h, h4]; omega

/-- Art. 69.2 no exceptúa las islas: dice "En cada provincia". -/
theorem art692_sin_excepcion :
    dice (art 69 2) "En cada provincia se elegirán cuatro Senadores" = true ∧
    dice (art 69 2) "salvo" = false ∧ dice (art 69 2) "insular" = false ∧
    dice (art 69 3) "En las provincias insulares" = true := by decide +kernel

/-- Art. 159.1: el Tribunal Constitucional tiene un número par de miembros, y
la Constitución no contiene las palabras "empate" ni "voto de calidad". -/
theorem tribunal_par_sin_desempate :
    TituloIX.vigente.miembros % 2 = 0 ∧
    nadieDice "empate" = true ∧ nadieDice "voto de calidad" = true := by
  refine ⟨by decide, ?_⟩
  decide +kernel

end CE78.Hallazgos
