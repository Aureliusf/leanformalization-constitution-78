import CE78.Invariantes
import CE78.Reglas.Derechos
import CE78.Reglas.Cortes
import CE78.Reglas.Reforma

/-!
# Consistencia entre artículos

Chequeos cruzados que no pertenecen a un solo Título: que la tabla de derechos
case con los arts. 53, 55 y 81, que las composiciones sumen, que las mayorías
guarden su orden y que las partes protegidas del art. 168 sean las que el
texto enumera. Cada chequeo es un `Bool`; la lista entera se prueba con
`decide`, así que el informe del checker no depende de leer el código.
-/

namespace CE78.Consistencia

open CE78 CE78.Reglas CE78.Reforma

/-- Un chequeo cruzado entre artículos. -/
structure Chequeo where
  /-- Nombre corto. -/
  nombre : String
  /-- Qué artículos contrasta. -/
  descripcion : String
  /-- Resultado. -/
  pasa : Bool

/-- Artículos en los que el art. 55.1 permite suspender algún derecho. -/
def articulosSuspendibles (e : EstadoExcepcional) : List Nat :=
  (Derechos.suspendibles e).map (·.articulo)

/-- Artículos que el art. 55.1 enumera expresamente. -/
def articulosDel55 : List Nat := [17, 18, 19, 20, 21, 28, 37]

/-- Art. 55.1: solo esos artículos pueden suspenderse. -/
def suspensionLimitadaA55 (e : EstadoExcepcional) : Bool :=
  (articulosSuspendibles e).all (fun n => articulosDel55.contains n)

/-- Arts. 15 a 29: todos los derechos de la Sección 1.ª tienen amparo. -/
def seccionPrimeraConAmparo : Bool :=
  (List.range 15).all (fun k => (Derechos.porArticulo (15 + k)).all (fun d => d.amparo))

/-- Arts. 39 a 52: ningún principio rector abre amparo. -/
def principiosSinAmparo : Bool :=
  Derechos.derechos.all (fun d => d.nivel != .principio || !d.amparo)

/-- Art. 53.2: el amparo solo alcanza a los fundamentales y a la objeción de
conciencia del art. 30. -/
def amparoSoloFundamentales : Bool :=
  Derechos.derechos.all (fun d =>
    !d.amparo || d.nivel == .fundamental || d.articulo == 30)

/-- Art. 81.1: la reserva de ley orgánica coincide con los fundamentales. -/
def reservaCoincideConFundamentales : Bool :=
  Derechos.derechos.all (fun d => d.reservaLeyOrganica == (d.nivel == .fundamental))

/-- Art. 168.1: Título preliminar (1–9), Sección 1.ª (15–29) y Título II
(56–65), y nada más. -/
def proteccion168Exacta : Bool :=
  (List.range 169).all (fun k =>
    let n := k + 1
    vigente.protegido n ==
      ((1 ≤ n && n ≤ 9) || (15 ≤ n && n ≤ 29) || (56 ≤ n && n ≤ 65)))

/-- Art. 12 y 68.5: la misma edad. -/
def edadesCoherentes : Bool :=
  vigente.corona.mayoriaEdad == vigente.cortes.edadVoto

/-- Art. 159.1: 4 + 4 + 2 + 2 = 12. -/
def tcCompone : Bool :=
  vigente.constitucional.porCongreso + vigente.constitucional.porSenado +
    vigente.constitucional.porGobierno + vigente.constitucional.porCGPJ ==
  vigente.constitucional.miembros

/-- Art. 122.3: 12 + 4 + 4 = 20 vocales. -/
def cgpjCompone : Bool :=
  vigente.justicia.cgpjJudiciales + vigente.justicia.cgpjCongreso +
    vigente.justicia.cgpjSenado == vigente.justicia.cgpjVocales

/-- Arts. 167 y 168: el agravado no es más débil que el ordinario. -/
def mayoriasEnOrden : Bool :=
  vigente.reforma.mayoriaOrdinaria.fuerza ≤ vigente.reforma.mayoriaAgravada.fuerza

/-- Art. 99.3: la segunda votación no exige más que la primera. -/
def investiduraEnOrden : Bool :=
  vigente.gobierno.mayoriaInvestiduraSegunda.fuerza ≤
    vigente.gobierno.mayoriaInvestidura.fuerza

/-- Art. 116.3: la prórroga de la excepción iguala el plazo inicial. -/
def prorrogaExcepcionIgual : Bool :=
  vigente.gobierno.excepcionProrrogaDias == vigente.gobierno.excepcionDias

/-- Art. 69.4: Ceuta y Melilla eligen dos Senadores cada una. -/
def senadoCeutaMelillaCuatro : Bool :=
  Cortes.senadoresCeutaMelilla == 4

/-- Art. 112 frente al 113.1: la censura exige más que la confianza. -/
def censuraMasQueConfianza : Bool :=
  vigente.cortes.mayoriaConfianza.fuerza ≤ vigente.cortes.mayoriaCensura.fuerza

/-- Art. 81.2: la ley orgánica exige mayoría absoluta del Congreso. -/
def leyOrganicaAbsoluta : Bool :=
  vigente.cortes.mayoriaLeyOrganica == .absoluta

/-- Art. 90.2: el veto del Senado exige mayoría absoluta. -/
def vetoSenadoAbsoluto : Bool :=
  vigente.cortes.mayoriaVetoSenado == .absoluta

/-- Art. 72.1: los Reglamentos se aprueban por mayoría absoluta. -/
def reglamentosAbsoluta : Bool :=
  vigente.cortes.mayoriaReglamentos == .absoluta

/-- Arts. 167.1 y 168.1: tres quintos y dos tercios en el texto en vigor. -/
def mayoriasReformaTexto : Bool :=
  vigente.reforma.mayoriaOrdinaria == .tresQuintos &&
  vigente.reforma.mayoriaAgravada == .dosTercios

/-- Art. 99.3: absoluta en primera votación y simple en la segunda. -/
def mayoriasInvestiduraTexto : Bool :=
  vigente.gobierno.mayoriaInvestidura == .absoluta &&
  vigente.gobierno.mayoriaInvestiduraSegunda == .simple

/-- Art. 169: la reforma no puede iniciarse con un estado excepcional. -/
def reformaBloqueadaPorEstados : Bool :=
  puedeIniciarse false (some .excepcion) == false &&
  puedeIniciarse false none == true

/-- Todos los chequeos, para el informe del checker. -/
def chequeos : List Chequeo :=
  [ { nombre := "suspension_55_excepcion"
      descripcion := "Art. 55.1: en excepción solo se suspenden los artículos enumerados."
      pasa := suspensionLimitadaA55 .excepcion }
  , { nombre := "suspension_55_sitio"
      descripcion := "Art. 55.1: en sitio solo se suspenden los artículos enumerados."
      pasa := suspensionLimitadaA55 .sitio }
  , { nombre := "suspension_55_alarma"
      descripcion := "Art. 55.1: la alarma no suspende ningún derecho."
      pasa := (articulosSuspendibles .alarma).isEmpty }
  , { nombre := "seccion_primera_amparo"
      descripcion := "Arts. 15–29 y 53.2: todos los derechos de la Sección 1.ª tienen amparo."
      pasa := seccionPrimeraConAmparo }
  , { nombre := "principios_sin_amparo"
      descripcion := "Arts. 39–52 y 53.3: los principios rectores no abren amparo."
      pasa := principiosSinAmparo }
  , { nombre := "amparo_solo_fundamentales"
      descripcion := "Art. 53.2: el amparo se limita a los fundamentales y al art. 30."
      pasa := amparoSoloFundamentales }
  , { nombre := "reserva_organica"
      descripcion := "Art. 81.1: la reserva de ley orgánica coincide con los fundamentales."
      pasa := reservaCoincideConFundamentales }
  , { nombre := "proteccion_168"
      descripcion := "Art. 168.1: las partes protegidas son exactamente 1–9, 15–29 y 56–65."
      pasa := proteccion168Exacta }
  , { nombre := "edades"
      descripcion := "Arts. 12 y 68.5: mayoría de edad y edad de voto coinciden."
      pasa := edadesCoherentes }
  , { nombre := "tc_compone"
      descripcion := "Art. 159.1: los cupos del Tribunal Constitucional suman sus miembros."
      pasa := tcCompone }
  , { nombre := "cgpj_compone"
      descripcion := "Art. 122.3: los cupos del CGPJ suman sus vocales."
      pasa := cgpjCompone }
  , { nombre := "mayorias_en_orden"
      descripcion := "Arts. 167 y 168: el procedimiento agravado no es más débil."
      pasa := mayoriasEnOrden }
  , { nombre := "investidura_en_orden"
      descripcion := "Art. 99.3: la segunda votación no exige más que la primera."
      pasa := investiduraEnOrden }
  , { nombre := "prorroga_excepcion"
      descripcion := "Art. 116.3: la prórroga de la excepción es de igual plazo."
      pasa := prorrogaExcepcionIgual }
  , { nombre := "senado_ceuta_melilla"
      descripcion := "Art. 69.4: Ceuta y Melilla eligen cuatro Senadores en total."
      pasa := senadoCeutaMelillaCuatro }
  , { nombre := "confianza_y_censura"
      descripcion := "Arts. 112 y 113.1: la censura exige más que la confianza."
      pasa := censuraMasQueConfianza }
  , { nombre := "ley_organica"
      descripcion := "Art. 81.2: la ley orgánica exige mayoría absoluta del Congreso."
      pasa := leyOrganicaAbsoluta }
  , { nombre := "veto_senado"
      descripcion := "Art. 90.2: el veto del Senado exige mayoría absoluta."
      pasa := vetoSenadoAbsoluto }
  , { nombre := "reglamentos"
      descripcion := "Art. 72.1: los Reglamentos se aprueban por mayoría absoluta."
      pasa := reglamentosAbsoluta }
  , { nombre := "mayorias_reforma_texto"
      descripcion := "Arts. 167.1 y 168.1: tres quintos y dos tercios."
      pasa := mayoriasReformaTexto }
  , { nombre := "mayorias_investidura_texto"
      descripcion := "Art. 99.3: absoluta en primera votación y simple en la segunda."
      pasa := mayoriasInvestiduraTexto }
  , { nombre := "reforma_y_estados"
      descripcion := "Art. 169: la reforma se bloquea con un estado excepcional."
      pasa := reformaBloqueadaPorEstados } ]

/-- Art. 99.3: si la primera votación alcanza la mayoría absoluta, la segunda
mayoría simple también se cumple. -/
theorem investidura_segunda_de_primera {v : Votacion} (hm : 0 < v.miembros)
    (hcons : v.Consistente) (h : vigente.gobierno.mayoriaInvestidura.cumple v) :
    vigente.gobierno.mayoriaInvestiduraSegunda.cumple v := by
  exact Mayoria.cumple_of_implica hm hcons h (by decide) (by decide)

/-- Todos los chequeos cruzados pasan sobre el texto en vigor. -/
theorem todos_los_chequeos :
    chequeos.all (·.pasa) = true := by
  decide

/-- Nombres de los chequeos que fallan. -/
def fallos : List String :=
  (chequeos.filter (fun c => !c.pasa)).map (·.nombre)

/-- Resumen legible. -/
def resumen : String :=
  s!"{chequeos.length} chequeos cruzados, {fallos.length} fallos"

end CE78.Consistencia
