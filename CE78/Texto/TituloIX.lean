-- Generado por scripts/generar desde scripts/texto. No editar.
import CE78.Modelo

namespace CE78.Texto.TituloIX

/-- Art. 159.1 [a159, BOE-A-1978-31229]

1. El Tribunal Constitucional se compone de 12 miembros nombrados por el Rey; de ellos, cuatro a propuesta del Congreso por mayoría de tres quintos de sus miembros; cuatro a propuesta del Senado, con idéntica mayoría; dos a propuesta del Gobierno, y dos a propuesta del Consejo General del Poder Judicial. -/
def a159_1 : Apartado := ⟨"159", "159.1", .formalizado [``CE78.Justicia.Reglas.tribunal, ``CE78.Justicia.propuesta, ``CE78.Justicia.completa, ``CE78.Justicia.composicionValida]⟩

/-- Art. 159.2 [a159, BOE-A-1978-31229]

2. Los miembros del Tribunal Constitucional deberán ser nombrados entre Magistrados y Fiscales, Profesores de Universidad, funcionarios públicos y Abogados, todos ellos juristas de reconocida competencia con más de quince años de ejercicio profesional. -/
def a159_2 : Apartado := ⟨"159", "159.2", .formalizado [``CE78.Justicia.elegibleTC]⟩

/-- Art. 159.3 [a159, BOE-A-1978-31229]

3. Los miembros del Tribunal Constitucional serán designados por un período de nueve años y se renovarán por terceras partes cada tres. -/
def a159_3 : Apartado := ⟨"159", "159.3", .formalizado [``CE78.Justicia.renovacion]⟩

/-- Art. 159.4 [a159, BOE-A-1978-31229]

4. La condición de miembro del Tribunal Constitucional es incompatible: con todo mandato representativo; con los cargos políticos o administrativos; con el desempeño de funciones directivas en un partido político o en un sindicato y con el empleo al servicio de los mismos; con el ejercicio de las carreras judicial y fiscal, y con cualquier actividad profesional o mercantil.
En lo demás los miembros del Tribunal Constitucional tendrán las incompatibilidades propias de los miembros del poder judicial. -/
def a159_4 : Apartado := ⟨"159", "159.4", .formalizado [``CE78.Justicia.incompatibleTC]⟩

/-- Art. 159.5 [a159, BOE-A-1978-31229]

5. Los miembros del Tribunal Constitucional serán independientes e inamovibles en el ejercicio de su mandato. -/
def a159_5 : Apartado := ⟨"159", "159.5", .formalizado [``CE78.Justicia.Reglas.estatutoTC]⟩

/-- Art. 160 [a160, BOE-A-1978-31229]

El Presidente del Tribunal Constitucional será nombrado entre sus miembros por el Rey, a propuesta del mismo Tribunal en pleno y por un período de tres años. -/
def a160 : Apartado := ⟨"160", "160", .formalizado [``CE78.Justicia.nombramiento, ``CE78.Justicia.Reglas.presidenciaTC]⟩

/-- Art. 161.1 [a161, BOE-A-1978-31229]

1. El Tribunal Constitucional tiene jurisdicción en todo el territorio español y es competente para conocer: -/
def a161_1 : Apartado := ⟨"161", "161.1", .formalizado [``CE78.Justicia.competencia, ``CE78.Justicia.admite]⟩

/-- Art. 161.1.a [a161, BOE-A-1978-31229]

a) Del recurso de inconstitucionalidad contra leyes y disposiciones normativas con fuerza de ley. La declaración de inconstitucionalidad de una norma jurídica con rango de ley, interpretada por la jurisprudencia, afectará a ésta, si bien la sentencia o sentencias recaídas no perderán el valor de cosa juzgada. -/
def a161_1_a : Apartado := ⟨"161", "161.1.a", .formalizado [``CE78.Justicia.competencia, ``CE78.Justicia.efectosSentencia]⟩

/-- Art. 161.1.b [a161, BOE-A-1978-31229]

b) Del recurso de amparo por violación de los derechos y libertades referidos en el artículo 53, 2, de esta Constitución, en los casos y formas que la ley establezca. -/
def a161_1_b : Apartado := ⟨"161", "161.1.b", .formalizado [``CE78.Justicia.competencia, ``CE78.Justicia.admite]⟩

/-- Art. 161.1.c [a161, BOE-A-1978-31229]

c) De los conflictos de competencia entre el Estado y las Comunidades Autónomas o de los de éstas entre sí. -/
def a161_1_c : Apartado := ⟨"161", "161.1.c", .formalizado [``CE78.Justicia.competencia, ``CE78.Justicia.admite]⟩

/-- Art. 161.1.d [a161, BOE-A-1978-31229]

d) De las demás materias que le atribuyan la Constitución o las leyes orgánicas. -/
def a161_1_d : Apartado := ⟨"161", "161.1.d", .formalizado [``CE78.Justicia.competencia, ``CE78.Justicia.admite]⟩

/-- Art. 161.2 [a161, BOE-A-1978-31229]

2. El Gobierno podrá impugnar ante el Tribunal Constitucional las disposiciones y resoluciones adoptadas por los órganos de las Comunidades Autónomas. La impugnación producirá la suspensión de la disposición o resolución recurrida, pero el Tribunal, en su caso, deberá ratificarla o levantarla en un plazo no superior a cinco meses. -/
def a161_2 : Apartado := ⟨"161", "161.2", .formalizado [``CE78.Justicia.efecto, ``CE78.Justicia.Reglas.plazoSuspension]⟩

/-- Art. 162.1 [a162, BOE-A-1978-31229]

1. Están legitimados: -/
def a162_1 : Apartado := ⟨"162", "162.1", .formalizado [``CE78.Justicia.legitimado, ``CE78.Justicia.admite]⟩

/-- Art. 162.1.a [a162, BOE-A-1978-31229]

a) Para interponer el recurso de inconstitucionalidad, el Presidente del Gobierno, el Defensor del Pueblo, 50 Diputados, 50 Senadores, los órganos colegiados ejecutivos de las Comunidades Autónomas y, en su caso, las Asambleas de las mismas. -/
def a162_1_a : Apartado := ⟨"162", "162.1.a", .formalizado [``CE78.Justicia.legitimado, ``CE78.Justicia.admite]⟩

/-- Art. 162.1.b [a162, BOE-A-1978-31229]

b) Para interponer el recurso de amparo, toda persona natural o jurídica que invoque un interés legítimo, así como el Defensor del Pueblo y el Ministerio Fiscal. -/
def a162_1_b : Apartado := ⟨"162", "162.1.b", .formalizado [``CE78.Justicia.legitimado, ``CE78.Justicia.admite]⟩

/-- Art. 162.2 [a162, BOE-A-1978-31229]

2. En los demás casos, la ley orgánica determinará las personas y órganos legitimados. -/
def a162_2 : Apartado := ⟨"162", "162.2", .formalizado [``CE78.Justicia.reserva, ``CE78.Justicia.legitimado]⟩

/-- Art. 163 [a163, BOE-A-1978-31229]

Cuando un órgano judicial considere, en algún proceso, que una norma con rango de ley, aplicable al caso, de cuya validez dependa el fallo, pueda ser contraria a la Constitución, planteará la cuestión ante el Tribunal Constitucional en los supuestos, en la forma y con los efectos que establezca la ley, que en ningún caso serán suspensivos. -/
def a163 : Apartado := ⟨"163", "163", .formalizado [``CE78.Justicia.efecto, ``CE78.Justicia.reserva]⟩

/-- Art. 164.1 [a164, BOE-A-1978-31229]

1. Las sentencias del Tribunal Constitucional se publicarán en el boletín oficial del Estado con los votos particulares, si los hubiere. Tienen el valor de cosa juzgada a partir del día siguiente de su publicación y no cabe recurso alguno contra ellas. Las que declaren la inconstitucionalidad de una ley o de una norma con fuerza de ley y todas las que no se limiten a la estimación subjetiva de un derecho, tienen plenos efectos frente a todos. -/
def a164_1 : Apartado := ⟨"164", "164.1", .formalizado [``CE78.Justicia.efectosSentencia]⟩

/-- Art. 164.2 [a164, BOE-A-1978-31229]

2. Salvo que en el fallo se disponga otra cosa, subsistirá la vigencia de la ley en la parte no afectada por la inconstitucionalidad. -/
def a164_2 : Apartado := ⟨"164", "164.2", .formalizado [``CE78.Justicia.efectosSentencia]⟩

/-- Art. 165 [a165, BOE-A-1978-31229]

Una ley orgánica regulará el funcionamiento del Tribunal Constitucional, el estatuto de sus miembros, el procedimiento ante el mismo y las condiciones para el ejercicio de las acciones. -/
def a165 : Apartado := ⟨"165", "165", .formalizado [``CE78.Justicia.reserva]⟩

def apartados : List Apartado :=
  [a159_1, a159_2, a159_3, a159_4, a159_5, a160, a161_1, a161_1_a, a161_1_b,
   a161_1_c, a161_1_d, a161_2, a162_1, a162_1_a, a162_1_b, a162_2, a163, a164_1,
   a164_2, a165]

end CE78.Texto.TituloIX
