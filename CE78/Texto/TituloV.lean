-- Generado por scripts/generar desde scripts/texto. No editar.
import CE78.Modelo

namespace CE78.Texto.TituloV

/-- Art. 108 [a108, BOE-A-1978-31229]

El Gobierno responde solidariamente en su gestión política ante el Congreso de los Diputados. -/
def a108 : Apartado := ⟨"108", "108", .formalizado [``CE78.Cortes.titular]⟩

/-- Art. 109 [a109, BOE-A-1978-31229]

Las Cámaras y sus Comisiones podrán recabar, a través de los Presidentes de aquéllas, la información y ayuda que precisen del Gobierno y de sus Departamentos y de cualesquiera autoridades del Estado y de las Comunidades Autónomas. -/
def a109 : Apartado := ⟨"109", "109", .formalizado [``CE78.Cortes.controlParlamentario]⟩

/-- Art. 110.1 [a110, BOE-A-1978-31229]

1. Las Cámaras y sus Comisiones pueden reclamar la presencia de los miembros del Gobierno. -/
def a110_1 : Apartado := ⟨"110", "110.1", .formalizado [``CE78.Cortes.controlParlamentario]⟩

/-- Art. 110.2 [a110, BOE-A-1978-31229]

2. Los miembros del Gobierno tienen acceso a las sesiones de las Cámaras y a sus Comisiones y la facultad de hacerse oír en ellas, y podrán solicitar que informen ante las mismas funcionarios de sus Departamentos. -/
def a110_2 : Apartado := ⟨"110", "110.2", .formalizado [``CE78.Cortes.intervencionGobierno]⟩

/-- Art. 111.1 [a111, BOE-A-1978-31229]

1. El Gobierno y cada uno de sus miembros están sometidos a las interpelaciones y preguntas que se le formulen en las Cámaras. Para esta clase de debate los Reglamentos establecerán un tiempo mínimo semanal. -/
def a111_1 : Apartado := ⟨"111", "111.1", .formalizado [``CE78.Cortes.debateControl]⟩

/-- Art. 111.2 [a111, BOE-A-1978-31229]

2. Toda interpelación podrá dar lugar a una moción en la que la Cámara manifieste su posición. -/
def a111_2 : Apartado := ⟨"111", "111.2", .formalizado [``CE78.Cortes.debateControl]⟩

/-- Art. 112 [a112, BOE-A-1978-31229]

El Presidente del Gobierno, previa deliberación del Consejo de Ministros, puede plantear ante el Congreso de los Diputados la cuestión de confianza sobre su programa o sobre una declaración de política general. La confianza se entenderá otorgada cuando vote a favor de la misma la mayoría simple de los Diputados. -/
def a112 : Apartado := ⟨"112", "112", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.cuestionConfianza]⟩

/-- Art. 113.1 [a113, BOE-A-1978-31229]

1. El Congreso de los Diputados puede exigir la responsabilidad política del Gobierno mediante la adopción por mayoría absoluta de la moción de censura. -/
def a113_1 : Apartado := ⟨"113", "113.1", .formalizado [``CE78.Cortes.censura]⟩

/-- Art. 113.2 [a113, BOE-A-1978-31229]

2. La moción de censura deberá ser propuesta al menos por la décima parte de los Diputados, y habrá de incluir un candidato a la Presidencia del Gobierno. -/
def a113_2 : Apartado := ⟨"113", "113.2", .formalizado [``CE78.Cortes.censura]⟩

/-- Art. 113.3 [a113, BOE-A-1978-31229]

3. La moción de censura no podrá ser votada hasta que transcurran cinco días desde su presentación. En los dos primeros días de dicho plazo podrán presentarse mociones alternativas. -/
def a113_3 : Apartado := ⟨"113", "113.3", .formalizado [``CE78.Cortes.censura, ``CE78.Cortes.cabeAlternativa]⟩

/-- Art. 113.4 [a113, BOE-A-1978-31229]

4. Si la moción de censura no fuere aprobada por el Congreso, sus signatarios no podrán presentar otra durante el mismo período de sesiones. -/
def a113_4 : Apartado := ⟨"113", "113.4", .formalizado [``CE78.Cortes.censura]⟩

/-- Art. 114.1 [a114, BOE-A-1978-31229]

1. Si el Congreso niega su confianza al Gobierno, éste presentará su dimisión al Rey, procediéndose a continuación a la designación de Presidente del Gobierno, según lo dispuesto en el artículo 99. -/
def a114_1 : Apartado := ⟨"114", "114.1", .formalizado [``CE78.Cortes.cuestionConfianza]⟩

/-- Art. 114.2 [a114, BOE-A-1978-31229]

2. Si el Congreso adopta una moción de censura, el Gobierno presentará su dimisión al Rey y el candidato incluido en aquélla se entenderá investido de la confianza de la Cámara a los efectos previstos en el artículo 99. El Rey le nombrará Presidente del Gobierno. -/
def a114_2 : Apartado := ⟨"114", "114.2", .formalizado [``CE78.Cortes.censura, ``CE78.Cortes.titular]⟩

/-- Art. 115.1 [a115, BOE-A-1978-31229]

1. El Presidente del Gobierno, previa deliberación del Consejo de Ministros, y bajo su exclusiva responsabilidad, podrá proponer la disolución del Congreso, del Senado o de las Cortes Generales, que será decretada por el Rey. El decreto de disolución fijará la fecha de las elecciones. -/
def a115_1 : Apartado := ⟨"115", "115.1", .formalizado [``CE78.Cortes.titular, ``CE78.Cortes.puedeDisolver]⟩

/-- Art. 115.2 [a115, BOE-A-1978-31229]

2. La propuesta de disolución no podrá presentarse cuando esté en trámite una moción de censura. -/
def a115_2 : Apartado := ⟨"115", "115.2", .formalizado [``CE78.Cortes.puedeDisolver]⟩

/-- Art. 115.3 [a115, BOE-A-1978-31229]

3. No procederá nueva disolución antes de que transcurra un año desde la anterior, salvo lo dispuesto en el artículo 99, apartado 5. -/
def a115_3 : Apartado := ⟨"115", "115.3", .formalizado [``CE78.Cortes.puedeDisolver]⟩

/-- Art. 116.1 [a116, BOE-A-1978-31229]

1. Una ley orgánica regulará los estados de alarma, de excepción y de sitio, y las competencias y limitaciones correspondientes. -/
def a116_1 : Apartado := ⟨"116", "116.1", .formalizado [``CE78.Cortes.Reglas.reserva]⟩

/-- Art. 116.2 [a116, BOE-A-1978-31229]

2. El estado de alarma será declarado por el Gobierno mediante decreto acordado en Consejo de Ministros por un plazo máximo de quince días, dando cuenta al Congreso de los Diputados, reunido inmediatamente al efecto y sin cuya autorización no podrá ser prorrogado dicho plazo. El decreto determinará el ámbito territorial a que se extienden los efectos de la declaración. -/
def a116_2 : Apartado := ⟨"116", "116.2", .formalizado [``CE78.Cortes.declaracionValida, ``CE78.Cortes.prorroga, ``CE78.Cortes.titular]⟩

/-- Art. 116.3 [a116, BOE-A-1978-31229]

3. El estado de excepción será declarado por el Gobierno mediante decreto acordado en Consejo de Ministros, previa autorización del Congreso de los Diputados. La autorización y proclamación del estado de excepción deberá determinar expresamente los efectos del mismo, el ámbito territorial a que se extiende y su duración, que no podrá exceder de treinta días, prorrogables por otro plazo igual, con los mismos requisitos. -/
def a116_3 : Apartado := ⟨"116", "116.3", .formalizado [``CE78.Cortes.declaracionValida, ``CE78.Cortes.prorroga, ``CE78.Cortes.titular]⟩

/-- Art. 116.4 [a116, BOE-A-1978-31229]

4. El estado de sitio será declarado por la mayoría absoluta del Congreso de los Diputados, a propuesta exclusiva del Gobierno. El Congreso determinará su ámbito territorial, duración y condiciones. -/
def a116_4 : Apartado := ⟨"116", "116.4", .formalizado [``CE78.Cortes.declaracionValida, ``CE78.Cortes.titular]⟩

/-- Art. 116.5 [a116, BOE-A-1978-31229]

5. No podrá procederse a la disolución del Congreso mientras estén declarados algunos de los estados comprendidos en el presente artículo, quedando automáticamente convocadas las Cámaras si no estuvieren en período de sesiones. Su funcionamiento, así como el de los demás poderes constitucionales del Estado, no podrán interrumpirse durante la vigencia de estos estados.
Disuelto el Congreso o expirado su mandato, si se produjere alguna de las situaciones que dan lugar a cualquiera de dichos estados, las competencias del Congreso serán asumidas por su Diputación Permanente. -/
def a116_5 : Apartado := ⟨"116", "116.5", .formalizado [``CE78.Cortes.sustitucion, ``CE78.Cortes.puedeDisolver, ``CE78.Cortes.continuidadEstado]⟩

/-- Art. 116.6 [a116, BOE-A-1978-31229]

6. La declaración de los estados de alarma, de excepción y de sitio no modificarán el principio de responsabilidad del Gobierno y de sus agentes reconocidos en la Constitución y en las leyes. -/
def a116_6 : Apartado := ⟨"116", "116.6", .formalizado [``CE78.Cortes.continuidadEstado]⟩

def apartados : List Apartado :=
  [a108, a109, a110_1, a110_2, a111_1, a111_2, a112, a113_1, a113_2,
   a113_3, a113_4, a114_1, a114_2, a115_1, a115_2, a115_3, a116_1, a116_2,
   a116_3, a116_4, a116_5, a116_6]

end CE78.Texto.TituloV
