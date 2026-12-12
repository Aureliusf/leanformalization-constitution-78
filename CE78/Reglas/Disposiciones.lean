import CE78.Constitucion
import CE78.Texto

/-!
# Disposiciones adicionales, transitorias, derogatoria y final

Las reglas transitorias se refieren a las instituciones y a los plazos
iniciales que identifica cada disposición.
-/

namespace CE78.Reglas.Disposiciones

open CE78 CE78.Texto

/-! ## Disposiciones adicionales -/

/-- Disposición adicional primera, párrafo 1. Ámbito del amparo y respeto
constitucionales de los derechos históricos. -/
def amparoForal (territorioForal derechoHistorico : Bool) : Bool :=
  territorioForal && derechoHistorico

/-- Disposición adicional primera, párrafo 2. Marco exigido cuando se
actualiza con carácter general el régimen foral.

INTERPRETACIÓN: la actualización es eventual. Si se realiza, ha de respetar
ambos marcos y no basta la conformidad con uno de ellos. -/
def actualizacionForalConforme (respetaConstitucion respetaEstatutos : Bool) : Bool :=
  respetaConstitucion && respetaEstatutos

/-- Disposición adicional segunda y art. 12. Mayoría de edad del español y
salvaguarda de la situación privada amparada por el Derecho foral.

INTERPRETACIÓN: el segundo resultado expresa la protección frente al perjuicio
derivado de la declaración de mayoría. No fija una edad foral alternativa. -/
def mayoriaYSalvaguarda (c : Constitucion) (edad : Nat) (derechoPrivado amparoForal : Bool) :
    Bool × Bool :=
  (decide (c.corona.mayoriaEdad ≤ edad), derechoPrivado && amparoForal)

/-- Disposición adicional segunda y art. 12. Al cumplir dieciocho años
subsiste la salvaguarda de la situación privada amparada. -/
theorem mayoriaConSalvaguarda :
    mayoriaYSalvaguarda vigente 18 true true = (true, true) := by decide

/-- Disposición adicional tercera. Informe previo para modificar el régimen
económico y fiscal canario.

INTERPRETACIÓN: se exige informe del órgano que corresponda, sin admitir
indistintamente ambos informes ni exigir que el informe sea favorable. -/
def informeCanarioPrevio (regimenProvisional informeComunidad informeProvisional : Bool) : Bool :=
  if regimenProvisional then informeProvisional else informeComunidad

/-! ## Disposición transitoria octava -/

/-- Disposición transitoria octava.1 y disposición final. Fecha civil válida
aportada por el usuario, ordenada por año, mes y día. -/
structure Fecha where
  anio : Nat
  mes : Nat
  dia : Nat
  deriving Repr, DecidableEq, Ord

/-- Disposición transitoria octava.1. Último día posible del mandato de las
Cámaras que aprobaron la Constitución. -/
def limiteMandato : Fecha := ⟨1981, 6, 15⟩

/-- Disposición transitoria octava.1. Límite superior del mandato inicial.

INTERPRETACIÓN: «más allá» excluye las fechas posteriores al límite y permite
el propio día 15, sin imponer que se agote el mandato. -/
def finMandatoEnPlazo (fin : Fecha) : Bool := compare fin limiteMandato != .gt

/-- Disposición transitoria octava.1. El mandato puede acabar el 15 de junio
de 1981, pero no el día siguiente. -/
theorem limiteMandatoInclusivo :
    finMandatoEnPlazo ⟨1981, 6, 15⟩ = true ∧ finMandatoEnPlazo ⟨1981, 6, 16⟩ = false := by
  decide

/-- Disposición transitoria octava.2 y art. 99. Período de aplicación del
art. 99 abierto por la promulgación.

INTERPRETACIÓN: se cuenta el día de la promulgación como día cero del
intervalo de treinta días, en vez de empezar al día siguiente. -/
abbrev periodoArticulo99 (diasDesdePromulgacion : Plazo) : Prop :=
  diasDesdePromulgacion < 30

/-- Disposición transitoria octava.2. El período comprende exactamente los
treinta primeros días desde la promulgación. -/
theorem limitesPeriodoArticulo99 :
    periodoArticulo99 0 ∧ periodoArticulo99 29 ∧ ¬ periodoArticulo99 30 := by decide

/-! ## Disposición transitoria novena -/

/-- Disposición transitoria novena y art. 159.1. Procedencias para los dos
sorteos iniciales. Las propuestas del Gobierno y del Consejo General del
Poder Judicial forman un solo grupo a estos efectos. -/
inductive Tercio where
  | congreso
  | senado
  | gobiernoYCGPJ
  deriving Repr, DecidableEq

/-- Disposición transitoria novena y art. 159.1. Tamaño de cada grupo según
el órgano que propone a los miembros del Tribunal Constitucional. -/
def miembrosTercio (c : Constitucion) : Tercio → Nat
  | .congreso => c.constitucional.porCongreso
  | .senado => c.constitucional.porSenado
  | .gobiernoYCGPJ => c.constitucional.porGobierno + c.constitucional.porCGPJ

/-- Disposición transitoria novena. Cada grupo del sorteo tiene cuatro miembros. -/
theorem cuatroPorTercio (t : Tercio) : miembrosTercio vigente t = 4 := by
  cases t <;> decide

/-- Disposición transitoria novena y art. 159.3. Grupos que entran en el
sorteo según los años desde la primera elección y el resultado del primer
sorteo. Tras el segundo se aplica el régimen ordinario, sin más sorteos.

INTERPRETACIÓN: se comprueba qué grupos pueden salir, sin asignar
probabilidades a los resultados del sorteo. -/
def terciosSorteables (aniosDesdeEleccion : Nat) (primerSorteado : Option Tercio) : List Tercio :=
  let grupos : List Tercio := [.congreso, .senado, .gobiernoYCGPJ]
  match aniosDesdeEleccion, primerSorteado with
  | 3, none => grupos
  | 6, some primero => grupos.erase primero
  | _, _ => []

/-- Disposición transitoria novena. A los tres años entran los tres grupos.
A los seis quedan dos y no puede repetirse el primer resultado. -/
theorem sorteosSinRepeticion (primero : Tercio) :
    primero ∈ terciosSorteables 3 none ∧
    (terciosSorteables 6 (some primero)).length = 2 ∧
    primero ∉ terciosSorteables 6 (some primero) := by
  cases primero <;> decide

/-! ## Disposición derogatoria y disposición final -/

/-- Disposición derogatoria, apartados 1 y 2. Leyes derogadas expresamente.

INTERPRETACIÓN: se enumeran las leyes mencionadas sin presuponer que todas
conservaran íntegra su vigencia. La cláusula general del apartado 3 no
proporciona una lista cerrada.

INTERPRETACIÓN: en el apartado 2 se conserva la delimitación provincial
expresa de la ley de 1839, sin extender su derogación a otros territorios. -/
def leyesDerogadas : List String :=
  [ "Ley 1/1977, de 4 de enero, para la Reforma Política"
  , "Ley de Principios del Movimiento Nacional, de 17 de mayo de 1958"
  , "Fuero de los Españoles, de 17 de julio de 1945"
  , "Fuero del Trabajo, de 9 de marzo de 1938"
  , "Ley Constitutiva de las Cortes, de 17 de julio de 1942"
  , "Ley de Sucesión en la Jefatura del Estado, de 26 de julio de 1947"
  , "Ley Orgánica del Estado, de 10 de enero de 1967"
  , "Ley de Referéndum Nacional de 22 de octubre de 1945"
  , "Ley de 25 de octubre de 1839 en lo que pudiera afectar a las provincias de Álava, Guipúzcoa y Vizcaya"
  , "Ley de 21 de julio de 1876" ]

/-- Disposición final. La entrada en vigor coincide con la publicación del
texto oficial en el BOE.

INTERPRETACIÓN: la publicación en las demás lenguas de España es obligatoria,
pero no condiciona la fecha de entrada en vigor. -/
def entradaEnVigor (publicacionOficialBOE : Fecha) : Fecha := publicacionOficialBOE

/-- Disposiciones adicionales, transitorias, derogatoria y final. Estado de
cada apartado en el orden del texto. -/
def cubiertos : List (Nat × Estado) :=
  [ Disposiciones.aprimera_1.formalizado "CE78.Reglas.Disposiciones.amparoForal"
  , Disposiciones.aprimera_2.formalizado "CE78.Reglas.Disposiciones.actualizacionForalConforme"
  , Disposiciones.asegunda.formalizado "CE78.Reglas.Disposiciones.mayoriaYSalvaguarda"
  , Disposiciones.atercera.formalizado "CE78.Reglas.Disposiciones.informeCanarioPrevio"
  , Disposiciones.acuarta.declarativo "conservación de Audiencias Territoriales sujeta al Estatuto y a la ley orgánica"
  , Disposiciones.aprimera_2_2.declarativo "sustitución de la iniciativa por órganos preautonómicos provisionales"
  , Disposiciones.asegunda_2.declarativo "vía inicial para territorios con plebiscito histórico y régimen provisional"
  , Disposiciones.atercera_2.declarativo "aplazamiento hasta las primeras elecciones locales constitucionales"
  , Disposiciones.acuarta_2_1.declarativo "procedimiento singular de incorporación de Navarra al régimen vasco"
  , Disposiciones.acuarta_2_2.declarativo "reiteración vinculada a los mandatos del órgano foral navarro"
  , Disposiciones.aquinta.declarativo "vía singular de acceso a la autonomía de Ceuta y Melilla por ley orgánica"
  , Disposiciones.asexta.declarativo "orden de despacho de los proyectos de Estatuto en la transición"
  , Disposiciones.aseptima_1.declarativo "introduce los supuestos de disolución de órganos provisionales"
  , Disposiciones.aseptima_2.declarativo "sustitución de órganos provisionales por los estatutarios"
  , Disposiciones.aseptima_3.declarativo "disolución del organismo provisional por iniciativa fallida"
  , Disposiciones.aseptima_4.declarativo "inactividad trienal de los organismos preautonómicos"
  , Disposiciones.aoctava_1.formalizado "CE78.Reglas.Disposiciones.finMandatoEnPlazo"
  , Disposiciones.aoctava_2.formalizado "CE78.Reglas.Disposiciones.periodoArticulo99"
  , Disposiciones.aoctava_3.declarativo "opción personal del Presidente en el momento de la promulgación"
  , Disposiciones.aoctava_4.declarativo "remisión al régimen electoral anterior al desarrollo de los arts. 68 y 69"
  , Disposiciones.anovena.formalizado "CE78.Reglas.Disposiciones.terciosSorteables"
  , Disposiciones.add_1.formalizado "CE78.Reglas.Disposiciones.leyesDerogadas"
  , Disposiciones.add_2.formalizado "CE78.Reglas.Disposiciones.leyesDerogadas"
  , Disposiciones.add_3.formalizado "CE78.Reglas.Disposiciones.leyesDerogadas"
  , Disposiciones.add_4.declarativo "la oposición material de otras normas exige examinar su contenido"
  , Disposiciones.adf.formalizado "CE78.Reglas.Disposiciones.entradaEnVigor" ]

end CE78.Reglas.Disposiciones
