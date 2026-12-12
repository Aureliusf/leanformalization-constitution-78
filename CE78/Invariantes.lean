import CE78.Constitucion

/-!
# Invariantes de la Constitución

Propiedades decidibles que el texto en vigor cumple y que una enmienda puede
romper. No repiten las reglas del articulado: comprueban que el registro sigue
siendo internamente coherente (sumas de composición, orden de mayorías,
fracciones válidas, derechos sin duplicados). Una enmienda que cambia una
regla del articulado sin descuadrar el resto no rompe ningún invariante; una
que deja el Tribunal Constitucional con trece miembros, sí.
-/

namespace CE78

/-- Una propiedad decidible del registro constitucional. -/
structure Invariante where
  /-- Nombre corto, estable, para el informe. -/
  nombre : String
  /-- Qué comprueba y qué artículo lo respalda. -/
  descripcion : String
  /-- La propiedad, evaluable sobre cualquier `Constitucion`. -/
  propiedad : Constitucion → Bool

/-- ¿Se cumple este invariante en `c`? -/
def Invariante.cumple (i : Invariante) (c : Constitucion) : Bool := i.propiedad c

/-- Todos los invariantes que debe cumplir el texto en vigor. -/
def invariantes : List Invariante :=
  [ { nombre := "congreso_rango"
      descripcion := "Art. 68.1: el mínimo de Diputados no supera el máximo."
      propiedad := fun c => c.cortes.diputadosMin ≤ c.cortes.diputadosMax }
  , { nombre := "congreso_no_vacio"
      descripcion := "Art. 68.1: hay al menos un Diputado."
      propiedad := fun c => 0 < c.cortes.diputadosMin }
  , { nombre := "senado_asientos"
      descripcion := "Art. 69: cada circunscripción elige al menos un Senador."
      propiedad := fun c =>
          c.cortes.senadoresPorProvincia ≥ 1 &&
          c.cortes.senadoresIslaMayor ≥ 1 &&
          c.cortes.senadoresIslaMenor ≥ 1 &&
          c.cortes.senadoresCeutaMelilla ≥ 1 &&
          c.cortes.senadoresPorMillon ≥ 1 }
  , { nombre := "mandato_positivo"
      descripcion := "Arts. 68.4 y 69.6: el mandato dura al menos un año."
      propiedad := fun c => 0 < c.cortes.mandatoAnios }
  , { nombre := "plazos_electorales"
      descripcion := "Art. 68.6: el mínimo electoral no supera el máximo."
      propiedad := fun c => c.cortes.eleccionesMinDias ≤ c.cortes.eleccionesMaxDias }
  , { nombre := "urgencia_senado"
      descripcion := "Art. 90.3: el plazo urgente no supera el ordinario."
      propiedad := fun c => c.cortes.senadoPlazoUrgenteDias ≤ c.cortes.senadoPlazoDias }
  , { nombre := "diputacion_permanente"
      descripcion := "Art. 78.1: la Diputación Permanente tiene al menos un miembro."
      propiedad := fun c => 0 < c.cortes.diputacionPermanenteMin }
  , { nombre := "mayorias_reforma"
      descripcion := "Art. 168: el procedimiento agravado no es más débil que el ordinario."
      propiedad := fun c => c.reforma.mayoriaOrdinaria.fuerza ≤ c.reforma.mayoriaAgravada.fuerza }
  , { nombre := "rangos_protegidos"
      descripcion := "Art. 168.1: los rangos protegidos son intervalos válidos dentro del texto."
      propiedad := fun c =>
          c.reforma.rangosProtegidos.all (fun (a, b) => 1 ≤ a && a ≤ b && b ≤ 169) }
  , { nombre := "protegidos_no_vacios"
      descripcion := "Art. 168.1: hay al menos una parte protegida."
      propiedad := fun c => !c.reforma.rangosProtegidos.isEmpty }
  , { nombre := "derechos_unicos"
      descripcion := "Art. 53: cada derecho aparece una sola vez en la tabla."
      propiedad := fun c =>
          decide ((c.derechos.map (fun d => (d.articulo, d.apartado))).Nodup) }
  , { nombre := "derechos_en_rango"
      descripcion := "Título I: los derechos registrados están entre los arts. 14 y 55."
      propiedad := fun c => c.derechos.all (fun d => 14 ≤ d.articulo && d.articulo ≤ 55) }
  , { nombre := "amparo_fundamentales"
      descripcion := "Art. 53.2: todo derecho fundamental abre el amparo."
      propiedad := fun c =>
          c.derechos.all (fun d => d.nivel != .fundamental || d.amparo) }
  , { nombre := "reserva_fundamentales"
      descripcion := "Art. 81.1: el desarrollo de los derechos fundamentales exige ley orgánica."
      propiedad := fun c =>
          c.derechos.all (fun d => d.nivel != .fundamental || d.reservaLeyOrganica) }
  , { nombre := "principios_sin_amparo"
      descripcion := "Art. 53.3: los principios rectores no abren amparo."
      propiedad := fun c =>
          c.derechos.all (fun d => d.nivel != .principio || !d.amparo) }
  , { nombre := "cgpj_suma"
      descripcion := "Art. 122.3: los vocales del CGPJ suman el total."
      propiedad := fun c =>
          c.justicia.cgpjJudiciales + c.justicia.cgpjCongreso +
            c.justicia.cgpjSenado = c.justicia.cgpjVocales }
  , { nombre := "tc_suma"
      descripcion := "Art. 159.1: los miembros del TC suman el total."
      propiedad := fun c =>
          c.constitucional.porCongreso + c.constitucional.porSenado +
            c.constitucional.porGobierno + c.constitucional.porCGPJ =
          c.constitucional.miembros }
  , { nombre := "tc_tercios"
      descripcion := "Art. 159.3: la renovación por tercios divide el mandato."
      propiedad := fun c =>
          0 < c.constitucional.tercios &&
          c.constitucional.miembros % c.constitucional.tercios = 0 }
  , { nombre := "territorio_fracciones"
      descripcion := "Arts. 143.2 y 151.1: las fracciones de municipios son válidas."
      propiedad := fun c =>
          c.territorio.iniciativaMunicipiosNum ≤ c.territorio.iniciativaMunicipiosDen &&
          c.territorio.iniciativa151MunicipiosNum ≤ c.territorio.iniciativa151MunicipiosDen &&
          0 < c.territorio.iniciativaMunicipiosDen &&
          0 < c.territorio.iniciativa151MunicipiosDen }
  , { nombre := "regencia_tamanos"
      descripcion := "Art. 59.3: la Regencia se compone de una, tres o cinco personas."
      propiedad := fun c =>
          !c.corona.tamanosRegencia.isEmpty &&
          c.corona.tamanosRegencia.all (fun n => n = 1 || n = 3 || n = 5) }
  , { nombre := "estados_duracion"
      descripcion := "Art. 116.2–3: alarma y excepción tienen duración positiva."
      propiedad := fun c =>
          0 < c.gobierno.alarmaDias && 0 < c.gobierno.excepcionDias &&
          0 < c.gobierno.excepcionProrrogaDias }
  , { nombre := "investidura_espera"
      descripcion := "Art. 99.3: la segunda votación espera al menos 48 horas."
      propiedad := fun c => 48 ≤ c.gobierno.investiduraEsperaHoras }
  , { nombre := "presupuestos_antelacion"
      descripcion := "Art. 134.3: los Presupuestos se presentan con antelación positiva."
      propiedad := fun c => 0 < c.hacienda.presupuestosAntelacionMeses }
  , { nombre := "iniciativa_popular"
      descripcion := "Art. 87.3: la iniciativa popular exige firmas."
      propiedad := fun c => 0 < c.cortes.firmasIniciativaPopular }
  , { nombre := "edad_voto"
      descripcion := "Art. 12: la mayoría de edad es positiva."
      propiedad := fun c => 0 < c.cortes.edadVoto }
  , { nombre := "edades_coherentes"
      descripcion := "Arts. 12 y 68.5: mayoría de edad y edad de voto coinciden."
      propiedad := fun c => c.corona.mayoriaEdad = c.cortes.edadVoto }
  , { nombre := "investidura_mayorias"
      descripcion := "Art. 99.3: la segunda votación no exige más que la primera."
      propiedad := fun c =>
          c.gobierno.mayoriaInvestiduraSegunda.fuerza ≤
            c.gobierno.mayoriaInvestidura.fuerza }
  , { nombre := "excepcion_prorroga_igual"
      descripcion := "Art. 116.3: la prórroga del estado de excepción iguala el plazo inicial."
      propiedad := fun c => c.gobierno.excepcionProrrogaDias = c.gobierno.excepcionDias } ]

/-- Invariantes que cumple `c`. -/
def invariantesDe (c : Constitucion) : List Invariante :=
  invariantes.filter (·.cumple c)

/-- Invariantes que cumple `antes` y no `despues`. -/
def rotosPor (antes despues : Constitucion) : List Invariante :=
  invariantes.filter (fun i => i.cumple antes && !i.cumple despues)

/-- Invariantes que no cumple `antes` y sí `despues`. -/
def restauradosPor (antes despues : Constitucion) : List Invariante :=
  invariantes.filter (fun i => !i.cumple antes && i.cumple despues)

/-- El texto en vigor cumple todos los invariantes. -/
theorem vigente_cumple_invariantes :
    invariantes.all (·.cumple vigente) = true := by
  decide

/-- Lista de los invariantes que cumple el texto en vigor. -/
theorem todos_los_invariantes_vigentes :
    (invariantesDe vigente).length = invariantes.length := by
  decide

end CE78
