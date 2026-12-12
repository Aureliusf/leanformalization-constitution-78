import CE78.Comun

/-!
# Disposiciones adicionales, transitorias, derogatoria y final

Las disposiciones transitorias se conservan como reglas históricas ejecutables.
El modelo no finge que sus plazos iniciales siguen abiertos en la actualidad.
-/

namespace CE78

/-- Fecha civil usada por la disposición transitoria octava. -/
structure Fecha where
  anio : Nat
  mes : Nat
  dia : Nat
  deriving Repr, DecidableEq

/-- Normas derogadas nominalmente por la disposición derogatoria 1-2. -/
inductive NormaDerogada where
  | reformaPolitica1977
  | principiosMovimiento1958
  | fueroEspanoles1945
  | fueroTrabajo1938
  | leyConstitutivaCortes1942
  | leySucesion1947
  | leyOrganicaEstado1967
  | leyReferendum1945
  | ley1839
  | ley1876
  deriving Repr, DecidableEq

/-- Parámetros de las disposiciones finales del texto constitucional. -/
structure ReglasDisposiciones where
  /-- Disposición adicional primera. -/
  amparaDerechosForales : Bool
  /-- Disposición adicional primera: actualización dentro de Constitución y
  Estatutos de Autonomía. -/
  actualizacionForalEnMarcoConstitucional : Bool
  /-- Disposición adicional segunda. -/
  mayoriaEdadRespetaDerechosForalesPrivados : Bool
  /-- Disposición adicional tercera. -/
  informePrevioCanarias : Bool
  /-- Disposición adicional cuarta. -/
  permiteVariasAudienciasTerritoriales : Bool
  /-- Disposición adicional cuarta: distribución conforme a la ley orgánica del
  Poder Judicial y bajo unidad e independencia judiciales. -/
  audienciasExigenLOPJYUnidad : Bool
  /-- Disposiciones transitorias primera, segunda y quinta. -/
  mayoriaAcuerdosPreautonomicos : Nat × Nat
  /-- Disposición transitoria segunda. -/
  autonomiaPreviaPlebiscitoVia148 : Bool
  /-- Disposición transitoria segunda. -/
  comunicaAcuerdoPreautonomicoAlGobierno : Bool
  /-- Disposición transitoria tercera. -/
  iniciativaLocalDiferidaPrimerasElecciones : Bool
  plazoEjercicioDT1Anios : Nat
  esperaNuevaIniciativaForalMandatos : Nat
  /-- Disposición transitoria quinta. -/
  ceutaMelillaPuedenSerAutonomias : Bool
  /-- Disposición transitoria sexta. -/
  estatutosPorOrdenDeEntrada : Bool
  /-- Disposición transitoria sexta. -/
  plazo151TrasEstudioAnterior : Bool
  plazoMandatoConstituyente : Fecha
  plazoInvestiduraTransitoriaDias : Nat
  /-- Disposición transitoria octava.2. -/
  promulgacionEsSupuestoInvestidura : Bool
  /-- Disposición transitoria octava.3. -/
  excepcionesElectoralesTransitorias : Bool
  plazoPrimerSorteoTCAnios : Nat
  miembrosGrupoSalienteTC : Nat
  /-- Disposición transitoria novena: Gobierno y CGPJ forman un solo origen
  electivo para este sorteo. -/
  sorteoAgrupaGobiernoYCGPJ : Bool
  normasDerogadas : List NormaDerogada
  derogaNormasContrarias : Bool
  entradaEnVigorConPublicacion : Bool
  publicacionEnDemasLenguas : Bool
  deriving Repr, DecidableEq

/-- Texto vigente de las disposiciones adicionales, transitorias, derogatoria y
final. Una mayoría `(1,2)` aquí significa estrictamente más de la mitad. -/
def vigenteDisposiciones : ReglasDisposiciones where
  amparaDerechosForales := true
  actualizacionForalEnMarcoConstitucional := true
  mayoriaEdadRespetaDerechosForalesPrivados := true
  informePrevioCanarias := true
  permiteVariasAudienciasTerritoriales := true
  audienciasExigenLOPJYUnidad := true
  mayoriaAcuerdosPreautonomicos := (1, 2)
  autonomiaPreviaPlebiscitoVia148 := true
  comunicaAcuerdoPreautonomicoAlGobierno := true
  iniciativaLocalDiferidaPrimerasElecciones := true
  plazoEjercicioDT1Anios := 3
  esperaNuevaIniciativaForalMandatos := 1
  ceutaMelillaPuedenSerAutonomias := true
  estatutosPorOrdenDeEntrada := true
  plazo151TrasEstudioAnterior := true
  plazoMandatoConstituyente := ⟨1981, 6, 15⟩
  plazoInvestiduraTransitoriaDias := 30
  promulgacionEsSupuestoInvestidura := true
  excepcionesElectoralesTransitorias := true
  plazoPrimerSorteoTCAnios := 3
  miembrosGrupoSalienteTC := 4
  sorteoAgrupaGobiernoYCGPJ := true
  normasDerogadas := [.reformaPolitica1977, .principiosMovimiento1958,
    .fueroEspanoles1945, .fueroTrabajo1938, .leyConstitutivaCortes1942,
    .leySucesion1947, .leyOrganicaEstado1967, .leyReferendum1945, .ley1839, .ley1876]
  derogaNormasContrarias := true
  entradaEnVigorConPublicacion := true
  publicacionEnDemasLenguas := true

namespace Disposiciones

/-- Disposición adicional tercera: la modificación económica o fiscal canaria
requiere el informe previo cuando el interruptor vigente así lo dispone. -/
def informeCanariasSuficiente (r : ReglasDisposiciones) (informePrevio : Bool) : Bool :=
  informePrevio || !r.informePrevioCanarias

/-- Disposición adicional cuarta: mantener varias Audiencias Territoriales
exige la reserva y las garantías judiciales expresas. -/
def puedenMantenerAudiencias (r : ReglasDisposiciones)
    (conformeLOPJ unidadIndependenciaJudicial : Bool) : Bool :=
  r.permiteVariasAudienciasTerritoriales &&
    (!r.audienciasExigenLOPJYUnidad || (conformeLOPJ && unidadIndependenciaJudicial))

/-- Disposiciones transitorias primera, segunda y quinta: acuerdo por mayoría
absoluta del órgano colegiado. -/
abbrev acuerdoPreautonomicoValido (r : ReglasDisposiciones) (v : Votacion) : Prop :=
  r.mayoriaAcuerdosPreautonomicos.2 * v.aFavor >
    r.mayoriaAcuerdosPreautonomicos.1 * v.miembros

instance (r : ReglasDisposiciones) (v : Votacion) :
    Decidable (acuerdoPreautonomicoValido r v) := by
  unfold acuerdoPreautonomicoValido; infer_instance

/-- Disposición transitoria quinta: el ayuntamiento decide por mayoría absoluta
y las Cortes autorizan mediante ley orgánica. -/
def autonomiaCeutaMelillaValida (r : ReglasDisposiciones)
    (ayuntamiento : Votacion) (tipoAutorizacion : TipoLey) : Prop :=
  r.ceutaMelillaPuedenSerAutonomias = true ∧
    acuerdoPreautonomicoValido r ayuntamiento ∧ tipoAutorizacion = .organica

instance (r : ReglasDisposiciones) (v : Votacion) (t : TipoLey) :
    Decidable (autonomiaCeutaMelillaValida r v t) := by
  unfold autonomiaCeutaMelillaValida; infer_instance

/-- Disposición transitoria cuarta.1: mayoría de los miembros del Órgano Foral
y mayoría de los votos válidos emitidos en referéndum.

INTERPRETACIÓN: "mayoría de los votos válidos emitidos" exige más síes que la
mitad del total válido; se presupone que el recuento `votosValidos` ya excluye
nulos y blancos según corresponda jurídicamente. -/
def incorporacionNavarraValida (r : ReglasDisposiciones)
    (organo : Votacion) (votosValidos votosFavor : Nat) : Prop :=
  acuerdoPreautonomicoValido r organo ∧ 2 * votosFavor > votosValidos

instance (r : ReglasDisposiciones) (v : Votacion) (validos favor : Nat) :
    Decidable (incorporacionNavarraValida r v validos favor) := by
  unfold incorporacionNavarraValida; infer_instance

/-- Disposición transitoria cuarta.2: una iniciativa foral fallida solo se
repr produce en otro mandato y tras la espera mínima configurada. -/
def puedeRepetirIniciativaForal (r : ReglasDisposiciones)
    (mandatosTranscurridos : Nat) (otroMandato : Bool) : Bool :=
  otroMandato && decide (r.esperaNuevaIniciativaForalMandatos ≤ mandatosTranscurridos)

/-- Causas de disolución de los organismos provisionales en la disposición
transitoria séptima. -/
inductive CausaDisolucionPreautonomia where
  | organosEstatutariosConstituidos
  | iniciativaSinRequisitos143
  | derechoDT1NoEjercido
  deriving Repr, DecidableEq

/-- Disposición transitoria séptima.c: la inactividad disuelve al cumplirse el
plazo de tres años, no antes. -/
def disueltoPorInactividad (r : ReglasDisposiciones) (aniosTranscurridos : Nat) : Bool :=
  decide (r.plazoEjercicioDT1Anios ≤ aniosTranscurridos)

/-- Clave lexicográfica AAAAMMDD de una fecha civil. -/
def claveFecha (f : Fecha) : Nat := f.anio * 10000 + f.mes * 100 + f.dia

/-- Disposición transitoria octava.1: el mandato constituyente no puede
extenderse después del 15 de junio de 1981. -/
abbrev mandatoDentroDeLimite (r : ReglasDisposiciones) (fecha : Fecha) : Prop :=
  claveFecha fecha ≤ claveFecha r.plazoMandatoConstituyente

instance (r : ReglasDisposiciones) (f : Fecha) : Decidable (mandatoDentroDeLimite r f) := by
  unfold mandatoDentroDeLimite; infer_instance

/-- Disposición transitoria novena: el primer sorteo tiene lugar a los tres
años y el segundo tres años después. -/
def sorteoInicialTC (r : ReglasDisposiciones) (aniosDesdePrimeraEleccion : Nat) : Bool :=
  aniosDesdePrimeraEleccion == r.plazoPrimerSorteoTCAnios ||
    aniosDesdePrimeraEleccion == 2 * r.plazoPrimerSorteoTCAnios

/-- Disposición derogatoria 3: toda norma incompatible queda derogada. -/
def normaSubsistente (r : ReglasDisposiciones) (contradiceConstitucion : Bool) : Bool :=
  !contradiceConstitucion || !r.derogaNormasContrarias

/-- Disposición final: la entrada en vigor acompaña a la publicación oficial. -/
def entraEnVigor (r : ReglasDisposiciones) (publicada : Bool) : Bool :=
  publicada || !r.entradaEnVigorConPublicacion

/-- La disposición transitoria octava fija literalmente su fecha límite. -/
theorem fechaLimiteLiteral : vigenteDisposiciones.plazoMandatoConstituyente = ⟨1981, 6, 15⟩ := by
  rfl

/-- El 16 de junio de 1981 ya excede el mandato de la disposición octava. -/
example : ¬ mandatoDentroDeLimite vigenteDisposiciones ⟨1981, 6, 16⟩ := by decide

/-- La incorporación foral exige ambas mayorías, no solo el referéndum. -/
example : ¬ incorporacionNavarraValida vigenteDisposiciones
    { miembros := 50, aFavor := 25 } 1000 600 := by decide

/-- La disposición derogatoria no conserva una norma contradictoria. -/
example : normaSubsistente vigenteDisposiciones true = false := by decide

end Disposiciones
end CE78
