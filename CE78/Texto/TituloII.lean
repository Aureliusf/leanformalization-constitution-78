import CE78.Texto.Basico

/-!
# Título II. De la Corona

Catálogo literal generado por `scripts/generar.py` a partir de
`source/BOE-A-1978-31229.xml`. No editar a mano.
-/

namespace CE78.Texto.TituloII

open CE78.Texto


/-! ## Artículo 56 -/

/-- `56.1` -/
def a56_1 : Apartado :=
  { id := 135, ref := "56.1",
    texto := "1. El Rey es el Jefe del Estado, símbolo de su unidad y permanencia, arbitra y modera el funcionamiento regular de las instituciones, asume la más alta representación del Estado español en las relaciones internacionales, especialmente con las naciones de su comunidad histórica, y ejerce las funciones que le atribuyen expresamente la Constitución y las leyes." }

/-- `56.2` -/
def a56_2 : Apartado :=
  { id := 136, ref := "56.2",
    texto := "2. Su título es el de Rey de España y podrá utilizar los demás que correspondan a la Corona." }

/-- `56.3` -/
def a56_3 : Apartado :=
  { id := 137, ref := "56.3",
    texto := "3. La persona del Rey es inviolable y no está sujeta a responsabilidad. Sus actos estarán siempre refrendados en la forma establecida en el artículo 64, careciendo de validez sin dicho refrendo, salvo lo dispuesto en el artículo 65, 2." }

/-! ## Artículo 57 -/

/-- `57.1` -/
def a57_1 : Apartado :=
  { id := 138, ref := "57.1",
    texto := "1. La Corona de España es hereditaria en los sucesores de S. M. Don Juan Carlos I de Borbón, legítimo heredero de la dinastía histórica. La sucesión en el trono seguirá el orden regular de primogenitura y representación, siendo preferida siempre la línea anterior a las posteriores; en la misma línea, el grado más próximo al más remoto; en el mismo grado, el varón a la mujer, y en el mismo sexo, la persona de más edad a la de menos." }

/-- `57.2` -/
def a57_2 : Apartado :=
  { id := 139, ref := "57.2",
    texto := "2. El Príncipe heredero, desde su nacimiento o desde que se produzca el hecho que origine el llamamiento, tendrá la dignidad de Príncipe de Asturias y los demás títulos vinculados tradicionalmente al sucesor de la Corona de España." }

/-- `57.3` -/
def a57_3 : Apartado :=
  { id := 140, ref := "57.3",
    texto := "3. Extinguidas todas las líneas llamadas en Derecho, las Cortes Generales proveerán a la sucesión en la Corona en la forma que más convenga a los intereses de España." }

/-- `57.4` -/
def a57_4 : Apartado :=
  { id := 141, ref := "57.4",
    texto := "4. Aquellas personas que teniendo derecho a la sucesión en el trono contrajeren matrimonio contra la expresa prohibición del Rey y de las Cortes Generales, quedarán excluidas en la sucesión a la Corona por sí y sus descendientes." }

/-- `57.5` -/
def a57_5 : Apartado :=
  { id := 142, ref := "57.5",
    texto := "5. Las abdicaciones y renuncias y cualquier duda de hecho o de derecho que ocurra en el orden de sucesión a la Corona se resolverán por una ley orgánica." }

/-! ## Artículo 58 -/

/-- `58` -/
def a58 : Apartado :=
  { id := 143, ref := "58",
    texto := "La Reina consorte o el consorte de la Reina no podrán asumir funciones constitucionales, salvo lo dispuesto para la Regencia." }

/-! ## Artículo 59 -/

/-- `59.1` -/
def a59_1 : Apartado :=
  { id := 144, ref := "59.1",
    texto := "1. Cuando el Rey fuere menor de edad, el padre o la madre del Rey y, en su defecto, el pariente mayor de edad más próximo a suceder en la Corona, según el orden establecido en la Constitución, entrará a ejercer inmediatamente la Regencia y la ejercerá durante el tiempo de la minoría de edad del Rey." }

/-- `59.2` -/
def a59_2 : Apartado :=
  { id := 145, ref := "59.2",
    texto := "2. Si el Rey se inhabilitare para el ejercicio de su autoridad y la imposibilidad fuere reconocida por las Cortes Generales, entrará a ejercer inmediatamente la Regencia el Príncipe heredero de la Corona, si fuere mayor de edad. Si no lo fuere, se procederá de la manera prevista en el apartado anterior, hasta que el Príncipe heredero alcance la mayoría de edad." }

/-- `59.3` -/
def a59_3 : Apartado :=
  { id := 146, ref := "59.3",
    texto := "3. Si no hubiere ninguna persona a quien corresponda la Regencia, ésta será nombrada por las Cortes Generales, y se compondrá de una, tres o cinco personas." }

/-- `59.4` -/
def a59_4 : Apartado :=
  { id := 147, ref := "59.4",
    texto := "4. Para ejercer la Regencia es preciso ser español y mayor de edad." }

/-- `59.5` -/
def a59_5 : Apartado :=
  { id := 148, ref := "59.5",
    texto := "5. La Regencia se ejercerá por mandato constitucional y siempre en nombre del Rey." }

/-! ## Artículo 60 -/

/-- `60.1` -/
def a60_1 : Apartado :=
  { id := 149, ref := "60.1",
    texto := "1. Será tutor del Rey menor la persona que en su testamento hubiese nombrado el Rey difunto, siempre que sea mayor de edad y español de nacimiento; si no lo hubiese nombrado, será tutor el padre o la madre mientras permanezcan viudos. En su defecto, lo nombrarán las Cortes Generales, pero no podrán acumularse los cargos de Regente y de tutor sino en el padre, madre o ascendientes directos del Rey." }

/-- `60.2` -/
def a60_2 : Apartado :=
  { id := 150, ref := "60.2",
    texto := "2. El ejercicio de la tutela es también incompatible con el de todo cargo o representación política." }

/-! ## Artículo 61 -/

/-- `61.1` -/
def a61_1 : Apartado :=
  { id := 151, ref := "61.1",
    texto := "1. El Rey, al ser proclamado ante las Cortes Generales, prestará juramento de desempeñar fielmente sus funciones, guardar y hacer guardar la Constitución y las leyes y respetar los derechos de los ciudadanos y de las Comunidades Autónomas." }

/-- `61.2` -/
def a61_2 : Apartado :=
  { id := 152, ref := "61.2",
    texto := "2. El Príncipe heredero, al alcanzar la mayoría de edad, y el Regente o Regentes al hacerse cargo de sus funciones, prestarán el mismo juramento, así como el de fidelidad al Rey." }

/-! ## Artículo 62 -/

/-- `62` -/
def a62 : Apartado :=
  { id := 153, ref := "62",
    texto := "Corresponde al Rey:" }

/-- `62.a)` -/
def a62_a : Apartado :=
  { id := 154, ref := "62.a)",
    texto := "a) Sancionar y promulgar las leyes." }

/-- `62.b)` -/
def a62_b : Apartado :=
  { id := 155, ref := "62.b)",
    texto := "b) Convocar y disolver las Cortes Generales y convocar elecciones en los términos previstos en la Constitución." }

/-- `62.c)` -/
def a62_c : Apartado :=
  { id := 156, ref := "62.c)",
    texto := "c) Convocar a referéndum en los casos previstos en la Constitución." }

/-- `62.d)` -/
def a62_d : Apartado :=
  { id := 157, ref := "62.d)",
    texto := "d) Proponer el candidato a Presidente del Gobierno y, en su caso, nombrarlo, así como poner fin a sus funciones en los términos previstos en la Constitución." }

/-- `62.e)` -/
def a62_e : Apartado :=
  { id := 158, ref := "62.e)",
    texto := "e) Nombrar y separar a los miembros del Gobierno, a propuesta de su Presidente." }

/-- `62.f)` -/
def a62_f : Apartado :=
  { id := 159, ref := "62.f)",
    texto := "f) Expedir los decretos acordados en el Consejo de Ministros, conferir los empleos civiles y militares y conceder honores y distinciones con arreglo a las leyes." }

/-- `62.g)` -/
def a62_g : Apartado :=
  { id := 160, ref := "62.g)",
    texto := "g) Ser informado de los asuntos de Estado y presidir, a estos efectos, las sesiones del Consejo de Ministros, cuando lo estime oportuno, a petición del Presidente del Gobierno." }

/-- `62.h)` -/
def a62_h : Apartado :=
  { id := 161, ref := "62.h)",
    texto := "h) El mando supremo de las Fuerzas Armadas." }

/-- `62.i)` -/
def a62_i : Apartado :=
  { id := 162, ref := "62.i)",
    texto := "i) Ejercer el derecho de gracia con arreglo a la ley, que no podrá autorizar indultos generales." }

/-- `62.j)` -/
def a62_j : Apartado :=
  { id := 163, ref := "62.j)",
    texto := "j) El Alto Patronazgo de las Reales Academias." }

/-! ## Artículo 63 -/

/-- `63.1` -/
def a63_1 : Apartado :=
  { id := 164, ref := "63.1",
    texto := "1. El Rey acredita a los embajadores y otros representantes diplomáticos. Los representantes extranjeros en España están acreditados ante él." }

/-- `63.2` -/
def a63_2 : Apartado :=
  { id := 165, ref := "63.2",
    texto := "2. Al Rey corresponde manifestar el consentimiento del Estado para obligarse internacionalmente por medio de tratados, de conformidad con la Constitución y las leyes." }

/-- `63.3` -/
def a63_3 : Apartado :=
  { id := 166, ref := "63.3",
    texto := "3. Al Rey corresponde, previa autorización de las Cortes Generales, declarar la guerra y hacer la paz." }

/-! ## Artículo 64 -/

/-- `64.1` -/
def a64_1 : Apartado :=
  { id := 167, ref := "64.1",
    texto := "1. Los actos del Rey serán refrendados por el Presidente del Gobierno y, en su caso, por los Ministros competentes. La propuesta y el nombramiento del Presidente del Gobierno, y la disolución prevista en el artículo 99, serán refrendados por el Presidente del Congreso." }

/-- `64.2` -/
def a64_2 : Apartado :=
  { id := 168, ref := "64.2",
    texto := "2. De los actos del Rey serán responsables las personas que los refrenden." }

/-! ## Artículo 65 -/

/-- `65.1` -/
def a65_1 : Apartado :=
  { id := 169, ref := "65.1",
    texto := "1. El Rey recibe de los Presupuestos del Estado una cantidad global para el sostenimiento de su Familia y Casa, y distribuye libremente la misma." }

/-- `65.2` -/
def a65_2 : Apartado :=
  { id := 170, ref := "65.2",
    texto := "2. El Rey nombra y releva libremente a los miembros civiles y militares de su Casa." }

/-- Todos los apartados de este módulo. -/
def apartados : List Apartado := [
  a56_1, a56_2, a56_3, a57_1, a57_2, a57_3, a57_4, a57_5, a58, a59_1, a59_2, a59_3, a59_4, a59_5, a60_1, a60_2, a61_1, a61_2, a62, a62_a, a62_b, a62_c, a62_d, a62_e, a62_f, a62_g, a62_h, a62_i, a62_j, a63_1, a63_2, a63_3, a64_1, a64_2, a65_1, a65_2
]

end CE78.Texto.TituloII
