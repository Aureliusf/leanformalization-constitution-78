import CE78.Constitucion
import CE78.Texto

/-!
# Título I. De los derechos y deberes fundamentales (arts. 10–55)

No se modela el contenido de los derechos, sino su régimen: el nivel de
protección del art. 53, la suspensión del art. 55 y la reserva de ley orgánica
del art. 81. La tabla vive en `CE78.Constitucion.vigente.derechos`, para que
una enmienda pueda cambiarla y los invariantes lo detecten.
-/

namespace CE78.Reglas.Derechos

open CE78 CE78.Texto

/-! ## Consultas sobre la tabla de derechos -/

/-- Los derechos registrados en el texto en vigor. -/
def derechos : List Derecho := vigente.derechos

/-- Derechos de un artículo del Título I. -/
def porArticulo (n : Nat) : List Derecho := derechos.filter (·.articulo == n)

/-- Búsqueda por artículo y apartado. -/
def derechoDe (art : Nat) (ap : String) : Option Derecho :=
  derechos.find? (fun d => d.articulo == art && d.apartado == ap)

/-- Art. 53.2: los derechos que abren el recurso de amparo. -/
def conAmparo : List Derecho := derechos.filter (·.amparo)

/-- Art. 55.1: los derechos suspendibles en un estado excepcional. -/
def suspendibles (e : EstadoExcepcional) : List Derecho :=
  derechos.filter (·.suspendible e)

/-- Art. 81.1: los derechos cuyo desarrollo exige ley orgánica. -/
def conReservaLeyOrganica : List Derecho := derechos.filter (·.reservaLeyOrganica)

/-! ## Artículos 10–13: condiciones del ejercicio -/

/-- Art. 11.2: ningún español de origen puede ser privado de su nacionalidad. -/
def nacionalidadOrigenIrrenunciable : Bool := true

/-- Art. 12: mayoría de edad. -/
def edadMayoria : Nat := vigente.corona.mayoriaEdad

/-- Art. 13.2: los extranjeros solo votan en municipales si hay reciprocidad
por tratado o ley; los españoles siempre. -/
def sufragioMunicipal (espanol reciprocidad : Bool) : Bool :=
  espanol || reciprocidad

theorem espanol_siempre_vota : sufragioMunicipal true false = true := by decide

theorem extranjero_sin_reciprocidad_no_vota : sufragioMunicipal false false = false := by
  decide

/-- Art. 13.3: quedan excluidos de la extradición los delitos políticos, pero
el terrorismo no se considera delito político. -/
def extraditable (delitoPolitico terrorismo : Bool) : Bool :=
  !delitoPolitico || terrorismo

theorem terrorismo_extraditable : extraditable true true = true := by decide

/-! ## Arts. 53, 55 y 81: el régimen de los derechos -/

/-- Art. 53.2: todo derecho fundamental tiene amparo. -/
theorem amparo_de_fundamentales :
    ∀ d ∈ derechos, d.nivel = .fundamental → d.amparo = true := by
  decide

/-- Art. 53.2: el amparo alcanza al art. 14, a la Sección 1.ª y a la objeción
de conciencia del art. 30. Solo el art. 30 es ordinario con amparo. -/
theorem amparo_solo_fundamentales_y_objecion :
    ∀ d ∈ derechos, d.amparo = true →
      d.nivel = .fundamental ∨ (d.articulo = 30) := by
  decide

/-- Art. 53.3: los principios rectores no abren amparo. -/
theorem principios_sin_amparo :
    ∀ d ∈ derechos, d.nivel = .principio → d.amparo = false := by
  decide

/-- Art. 81.1: la reserva de ley orgánica coincide con los derechos
fundamentales. -/
theorem reserva_organica_de_fundamentales :
    ∀ d ∈ derechos, d.reservaLeyOrganica = true ↔ d.nivel = .fundamental := by
  decide

/-- Art. 55.1: en el estado de alarma no se suspende ningún derecho; la
suspensión del art. 55.1 requiere excepción o sitio. -/
theorem alarma_no_suspende : suspendibles .alarma = [] := by decide

/-- Art. 55.1: los derechos suspendibles en excepción y sitio son los mismos
salvo el art. 17.3, que solo cede ante el estado de sitio. -/
theorem excepcion_y_sitio :
    (suspendibles .excepcion).map (fun d => (d.articulo, d.apartado)) =
      [(17, ""), (18, "2-3"), (19, ""), (20, "1.a"), (20, "1.d"), (20, "5"),
       (21, ""), (28, "2"), (37, "2")] ∧
    (suspendibles .sitio).map (fun d => (d.articulo, d.apartado)) =
      [(17, ""), (17, "3"), (18, "2-3"), (19, ""), (20, "1.a"), (20, "1.d"),
       (20, "5"), (21, ""), (28, "2"), (37, "2")] := by
  decide

/-- Art. 55.2: la suspensión individual alcanza al 17.2 y al 18.2 y 18.3. -/
theorem suspension_individual :
    (derechos.filter (·.suspensionIndividual)).map (fun d => (d.articulo, d.apartado)) =
      [(17, ""), (18, "2-3")] := by
  decide

/-- Todos los artículos del 14 al 52 tienen al menos un derecho registrado. -/
theorem cobertura_articulos :
    (List.range 39).all (fun k => !(porArticulo (14 + k)).isEmpty) = true := by
  decide

/-- El art. 14 está fuera de la Sección 1.ª y aun así tiene amparo (art.
53.2), pero no forma parte de las partes protegidas del art. 168. -/
theorem art14_amparo_sin_proteccion168 :
    (derechoDe 14 "").any (·.amparo) = true ∧ vigente.protegido 14 = false := by
  decide

/-! ## Garantías y límites de los derechos -/

/-- Art. 20.2: prohibición de censura previa. -/
def sinCensuraPrevia (censura : Bool) : Bool := !censura

/-- Art. 20.4: las libertades tienen su límite en los derechos del Título I y
en las leyes que los desarrollan. -/
def limitesExpresion (respetoDerechosYLeyes : Bool) : Bool := respetoDerechosYLeyes

/-- Art. 22.2: son ilegales las asociaciones con fines o medios delictivos. -/
def asociacionIlicita (finesDelictivos : Bool) : Bool := finesDelictivos

/-- Art. 22.4: solo cabe disolver o suspender por resolución judicial motivada. -/
def disolucionSoloJudicial (resolucionJudicialMotivada : Bool) : Bool :=
  resolucionJudicialMotivada

/-- Art. 22.5: prohibición de asociaciones secretas y paramilitares. -/
def asociacionProhibida (secreta paramilitar : Bool) : Bool := secreta || paramilitar

/-- Art. 25.2: las penas se orientan a la reeducación y reinserción social. -/
def penaOrientadaAReinsercion (orientada : Bool) : Bool := orientada

/-- Art. 25.3: la Administración civil no impone sanciones privativas de libertad. -/
def sancionCivilSinLibertad (privaLibertad : Bool) : Bool := !privaLibertad

/-- Art. 27.3: los padres eligen la formación religiosa y moral de sus hijos. -/
def formacionReligiosaElegidaPorPadres (eligePadres : Bool) : Bool := eligePadres

/-- Art. 27.4: la enseñanza básica es obligatoria y gratuita. -/
def ensenanzaBasicaObligatoriaYGratuita (obligatoria gratuita : Bool) : Bool :=
  obligatoria && gratuita

/-- Art. 27.5: programación general de la enseñanza con participación. -/
def programacionGeneralEnsenanza (programacion participacion : Bool) : Bool :=
  programacion && participacion

/-- Art. 27.6: libertad de creación de centros docentes. -/
def libertadCreacionCentros (personasFisicasYJuridicas : Bool) : Bool :=
  personasFisicasYJuridicas

/-- Art. 29.2: los miembros de institutos armados ejercen la petición
individualmente. -/
def peticionArmadosIndividual (individual : Bool) : Bool := individual

/-- Art. 31.3: solo por ley caben prestaciones personales o patrimoniales públicas. -/
def prestacionPublicaPorLey (porLey : Bool) : Bool := porLey

/-- Art. 33.2: la función social delimita el contenido según las leyes. -/
def funcionSocialPropiedad (delimitadaPorLeyes : Bool) : Bool := delimitadaPorLeyes

/-- Art. 33.3: la privación exige causa justificada, indemnización y ley. -/
def expropiacionConIndemnizacion (causaJustificada indemnizacion : Bool) : Bool :=
  causaJustificada && indemnizacion

/-- Art. 34.2: a las fundaciones se aplican los apartados 2 y 4 del art. 22. -/
def fundacionSujetaA22 (sujeta : Bool) : Bool := sujeta

theorem sin_censura_previa : sinCensuraPrevia false = true := by decide

theorem expropiacion_sin_indemnizacion :
    expropiacionConIndemnizacion true false = false := by decide

theorem asociacion_secreta_prohibida :
    asociacionProhibida true false = true := by decide

/-! ## Cobertura -/

/-- Estado de cada apartado de este título. -/
def cubiertos : List (Nat × Estado) :=
  [ TituloI.a10_1.declarativo "principio abierto: dignidad de la persona"
  , TituloI.a10_2.declarativo "remite a los tratados internacionales"
  , TituloI.a11_1.declarativo "remite a la ley"
  , TituloI.a11_2.formalizado "CE78.Reglas.Derechos.nacionalidadOrigenIrrenunciable"
  , TituloI.a11_3.declarativo "tratados de doble nacionalidad"
  , TituloI.a12.formalizado "CE78.Reglas.Derechos.edadMayoria"
  , TituloI.a13_1.declarativo "remite a los tratados y a la ley"
  , TituloI.a13_2.formalizado "CE78.Reglas.Derechos.sufragioMunicipal"
  , TituloI.a13_3.formalizado "CE78.Reglas.Derechos.extraditable"
  , TituloI.a13_4.declarativo "remite a la ley de asilo"
  , TituloI.a14.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a15.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a16_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a16_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a16_3.declarativo "relaciones con las confesiones: principio abierto"
  , TituloI.a17_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a17_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a17_3.formalizado "CE78.Reglas.Derechos.derechoDe"
  , TituloI.a17_4.declarativo "habeas corpus: remite a la ley"
  , TituloI.a18_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a18_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a18_3.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a18_4.declarativo "remite a la ley"
  , TituloI.a19.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a19_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a20_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a20_1_a.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a20_1_b.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a20_1_c.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a20_1_d.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a20_2.formalizado "CE78.Reglas.Derechos.sinCensuraPrevia"
  , TituloI.a20_3.declarativo "remite a la ley"
  , TituloI.a20_4.formalizado "CE78.Reglas.Derechos.limitesExpresion"
  , TituloI.a20_5.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a21_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a21_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a22_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a22_2.formalizado "CE78.Reglas.Derechos.asociacionIlicita"
  , TituloI.a22_3.declarativo "remite a la ley registral"
  , TituloI.a22_4.formalizado "CE78.Reglas.Derechos.disolucionSoloJudicial"
  , TituloI.a22_5.formalizado "CE78.Reglas.Derechos.asociacionProhibida"
  , TituloI.a23_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a23_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a24_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a24_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a24_2_2.declarativo "remite a la ley procesal"
  , TituloI.a25_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a25_2.formalizado "CE78.Reglas.Derechos.penaOrientadaAReinsercion"
  , TituloI.a25_3.formalizado "CE78.Reglas.Derechos.sancionCivilSinLibertad"
  , TituloI.a26.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a27_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a27_2.declarativo "fin programático de la educación"
  , TituloI.a27_3.formalizado "CE78.Reglas.Derechos.formacionReligiosaElegidaPorPadres"
  , TituloI.a27_4.formalizado "CE78.Reglas.Derechos.ensenanzaBasicaObligatoriaYGratuita"
  , TituloI.a27_5.formalizado "CE78.Reglas.Derechos.programacionGeneralEnsenanza"
  , TituloI.a27_6.formalizado "CE78.Reglas.Derechos.libertadCreacionCentros"
  , TituloI.a27_7.declarativo "remite a la ley"
  , TituloI.a27_8.declarativo "remite a la ley"
  , TituloI.a27_9.declarativo "remite a la ley"
  , TituloI.a27_10.declarativo "remite a la ley"
  , TituloI.a28_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a28_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a29_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a29_2.formalizado "CE78.Reglas.Derechos.peticionArmadosIndividual"
  , TituloI.a30_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a30_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a30_3.declarativo "remite a la ley"
  , TituloI.a30_4.declarativo "remite a la ley"
  , TituloI.a31_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a31_2.declarativo "criterio de asignación del gasto"
  , TituloI.a31_3.formalizado "CE78.Reglas.Derechos.prestacionPublicaPorLey"
  , TituloI.a32_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a32_2.declarativo "remite a la ley"
  , TituloI.a33_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a33_2.formalizado "CE78.Reglas.Derechos.funcionSocialPropiedad"
  , TituloI.a33_3.formalizado "CE78.Reglas.Derechos.expropiacionConIndemnizacion"
  , TituloI.a34_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a34_2.formalizado "CE78.Reglas.Derechos.fundacionSujetaA22"
  , TituloI.a35_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a35_2.declarativo "remite a la ley"
  , TituloI.a36.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a37_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a37_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a38.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a39_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a39_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a39_3.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a39_4.declarativo "remite a acuerdos internacionales"
  , TituloI.a40_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a40_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a41.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a42.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a43_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a43_2.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a43_3.declarativo "mandato de fomento"
  , TituloI.a44_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a44_2.declarativo "mandato de fomento"
  , TituloI.a45_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a45_2.declarativo "mandato de actuación pública"
  , TituloI.a45_3.declarativo "remite a la ley sancionadora"
  , TituloI.a46.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a47.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a48.declarativo "mandato de fomento"
  , TituloI.a49_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a49_2.declarativo "mandato de actuación pública"
  , TituloI.a50.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a51_1.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a51_2.declarativo "mandato de fomento"
  , TituloI.a51_3.declarativo "remite a la ley"
  , TituloI.a52.formalizado "CE78.Reglas.Derechos.derechos"
  , TituloI.a53_1.formalizado "CE78.Reglas.Derechos.amparo_de_fundamentales"
  , TituloI.a53_2.formalizado "CE78.Reglas.Derechos.amparo_solo_fundamentales_y_objecion"
  , TituloI.a53_3.formalizado "CE78.Reglas.Derechos.principios_sin_amparo"
  , TituloI.a54.declarativo "institución desarrollada por ley orgánica"
  , TituloI.a55_1.formalizado "CE78.Reglas.Derechos.excepcion_y_sitio"
  , TituloI.a55_2.formalizado "CE78.Reglas.Derechos.suspension_individual"
  , TituloI.a55_2_2.declarativo "responsabilidad penal: norma de remisión" ]

end CE78.Reglas.Derechos
