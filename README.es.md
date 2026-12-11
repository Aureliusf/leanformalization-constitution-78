<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo-light.svg" width="360" alt="CE78: la Constitución, comprobada en Lean">
  </picture>
</p>

<p align="center">
  <a href="README.md">English</a> · <b>Español</b>
</p>

<p align="center">
  La Constitución Española de 1978, tal como está vigente en 2026, escrita como un programa de <a href="https://lean-lang.org">Lean 4</a>.<br>
  Cada apartado son reglas con demostraciones, cada cita es un teorema y a una enmienda propuesta se le dice qué rompe. Esto es lo que ha encontrado.
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/tiles-es-dark.svg">
  <img src="assets/tiles-es-light.svg" width="100%" alt="63 defectos en la letra, 19 probados en Lean; 426 de 426 apartados cubiertos; 3.400 teoremas comprobados por el núcleo de Lean; 324 invariantes que cumple el texto vigente">
</picture>

## Qué tiene mal

63 defectos en la letra, encontrados leyendo el texto entero siete veces con preguntas distintas y comprobando después cada afirmación en Lean. Las 207 citas en que se apoyan son teoremas: el núcleo de Lean busca cada frase en el apartado al que se atribuye. **Lean** significa que además el propio defecto está demostrado, sobre el texto o sobre las reglas formalizadas. **Lectura** significa que las citas están demostradas y el defecto es una lectura de ellas.

`lake exe ce78 hallazgos` lista los 63, y `lake exe ce78 hallazgos <nombre>` imprime uno con sus citas, la mejor objeción en contra y sus teoremas.

### Se contradice

| # | Dónde | Qué choca | |
| - | - | - | - |
| 1 | Art. 116.5 frente a los arts. 99.5 y 168.1 | No cabe disolver el Congreso con un estado de alarma, excepción o sitio declarado. Si los dos meses de una investidura fallida vencen durante uno, el Rey "disolverá ambas Cámaras". Una revisión aprobada durante uno exige "disolución inmediata". Ninguna conducta cumple ambos. | Lean |
| 2 | Art. 115.3 frente al art. 168.1 | No hay nueva disolución antes de un año, "salvo lo dispuesto en el artículo 99, apartado 5". La disolución inmediata del art. 168.1 no está exceptuada. | Lean, si "nueva disolución" es cualquier disolución |
| 3 | Art. 81.2 frente al art. 90.2 | Modificar una ley orgánica exige mayoría absoluta del Congreso. Aceptar las enmiendas del Senado a una exige mayoría simple: bastan 160 contra 140 en un Congreso de 350. | Lean |
| 4 | Art. 53.2 frente al art. 162.1 b) | El amparo es de "Cualquier ciudadano" en uno y de "toda persona natural o jurídica" en el otro. | Lectura |
| 5 | Art. 153 c) frente al art. 161.2 | Un reglamento autonómico lo controla la jurisdicción contencioso-administrativa en uno y se impugna ante el Tribunal Constitucional en el otro. | Lectura |
| 6 | Art. 94.1 e) frente al art. 81.2 | Un tratado autorizado por mayoría simple puede modificar una ley orgánica. | Lectura |
| 7 | Art. 19 frente al art. 139.2 | La libre circulación puede suspenderse por el art. 55.1. El art. 139.2 prohíbe cualquier medida que la obstaculice y no es suspendible. | Lectura |

La práctica resuelve casi todos dejando ganar a una de las dos reglas. El texto sigue diciendo las dos. En la fila 1 la propia formalización tuvo que elegir ganadora, en un párrafo `INTERPRETACIÓN`, y por eso ningún invariante lo detectó.

### Sus procedimientos pueden atascarse

| Dónde | Qué falta | |
| - | - | - |
| Art. 99.5 | Los dos meses cuentan "a partir de la primera votación de investidura". Sin primera votación el reloj no arranca y el Gobierno en funciones sigue. | Lean |
| Art. 59.1 | "el padre o la madre del Rey" son llamados a una Regencia de una sola persona, sin orden entre ellos. | Lean |
| Arts. 78.2 y 155.1 | La Diputación Permanente recibe las facultades de los arts. 86 y 116. Disuelto el Senado, nadie puede aprobar las medidas del art. 155. | Lean |
| Arts. 68.6 y 69 | El Congreso tiene un intervalo para su elección y un plazo para ser convocado. El Senado, que puede disolverse solo, no tiene ninguno. | Lean |
| Arts. 69.2 y 69.3 | "En cada provincia se elegirán cuatro Senadores", sin excepción. Las islas eligen 17, que no es cuatro por provincia para ningún número de provincias. | Lean |
| Art. 161.2 | El Tribunal debe ratificar o levantar la suspensión en cinco meses. Nada dice qué pasa si no hace ni lo uno ni lo otro. | Lectura |
| Art. 148.2 y D.T. 7.ª c) | Cinco años y tres años, contados desde nada. | Lectura |
| Art. 159 | Doce miembros, número par. Las palabras "empate" y "voto de calidad" no aparecen en la Constitución. | Lean los hechos, lectura la laguna |
| Arts. 122.3 y 159.3 | Ni el Consejo General del Poder Judicial ni el Tribunal siguen "en funciones" si falla su renovación. La expresión solo existe para el Gobierno. | Lectura |
| Art. 60.1 | El progenitor es tutor "mientras permanezcan viudos". Tras una abdicación ningún progenitor es viudo, así que ninguno es tutor. | Lectura |

<details>
<summary><b>7 remisiones que no encuentran lo que citan</b></summary>

Todas las remisiones numéricas se resuelven: una pasada con un script sobre las 99 citas internas no encontró ningún artículo, apartado o letra que falte (comprobado con script, no en Lean). Estas siete apuntan a algo que existe y no contiene lo que la frase necesita.

| Dónde | Qué falla | |
| - | - | - |
| Art. 45.3 | Sanciona a "quienes violen lo dispuesto en el apartado anterior". Ese apartado solo obliga a los poderes públicos; el deber de todos está en el 45.1. | Lectura |
| D.T. 3.ª | Habla de la iniciativa "de las Corporaciones locales o de sus miembros, prevista en el apartado 2 del artículo 143". El art. 143.2 no da nada a los miembros. | Lectura |
| D.T. 2.ª | Remite a territorios sin Estatuto a "la forma que se prevé en el apartado 2 del artículo 148", que es reformar su Estatuto. | Lectura |
| D.T. 8.ª.3 | Aplica "lo dispuesto en la misma respecto a la edad para el voto". Ningún otro apartado menciona una edad para votar. | Lectura |
| Art. 157.3 | Cita "las competencias financieras enumeradas en el precedente apartado 1", que enumera recursos. | Lectura |
| Art. 59.2 | Toma prestado el art. 59.1 para un Rey inhabilitado, de modo que "el padre o la madre del Rey" son los del Rey adulto y no los del heredero. | Lectura |
| Art. 153 b) | Controla "funciones delegadas". El art. 150.2 dice "transferir o delegar". | Lectura |

</details>

<details>
<summary><b>18 deslices en el texto oficial</b></summary>

| Dónde | Texto | |
| - | - | - |
| Art. 136.1 | "gestión económica de Estado" | Lean |
| Art. 116.6 | "La declaración [...] no modificarán" | Lean |
| Art. 37.2 | "La ley que regule [...] las limitaciones que puedan establecer" | Lean |
| Art. 111.1 | "están sometidos [...] que se le formulen" | Lean |
| Art. 151 | Llama a sus propias divisiones "apartado", "número" y "párrafo", con los nombres cruzados: "el apartado 2 de este número" | Lean |
| Art. 168.2 | "dos tercios de ambas Cámaras" donde los arts. 167.1 y 168.1 dicen "de cada" | Lean |
| Art. 116.5 frente al art. 169 | "algunos de los estados" frente a "alguno de los estados" | Lean |
| Art. 144 a) | El único "comunidad autónoma" en minúscula del texto | Lean |
| Arts. 81.1 y 86.1 | "régimen electoral general" y "Derecho electoral general" | Lean |
| Art. 74.2 | Enumera tres casos y sigue "En ambos casos" | Lectura |

Los otros ocho están en `ce78 hallazgos`.

</details>

### Casi nada está muerto

A diferencia de su homóloga chilena, el texto arrastra poco derecho agotado. Cuatro apartados están agotados por su propia letra (D.T. 3.ª, 8.ª.1, 8.ª.2 y 9.ª): 321 de 16.889 palabras, menos del 2 %, ambas cifras demostradas en Lean. La D.T. 8.ª.1 sigue dando a las Cámaras constituyentes un mandato "sin que en ningún caso [...] se extienda más allá del 15 de junio de 1981".

### Sus reglas de reforma tienen huecos

Los cuatro están demostrados en Lean.

- **El cerrojo no se cierra a sí mismo.** El art. 168 protege el Título preliminar, los arts. 15 a 29 y la Corona con dos tercios, disolución y referéndum. No protege el art. 168. Vaciar su lista es una reforma ordinaria del art. 167, y después el Título preliminar se reforma por tres quintos. [`art168_ordinario`](CE78/TituloX.lean), [`dobleReforma_abre_la_via`](CE78/Enmiendas.lean)
- **La igualdad está protegida ante los tribunales y no frente a la reforma.** El art. 14 tiene amparo por el art. 53.2. El art. 168.1 cubre la Sección 1.ª, que empieza en el art. 15, así que reformar el art. 14 es ordinario. [`art14_amparo_sin_agravado`](CE78/Invariantes.lean)
- **Salir de un tratado es más fácil que entrar.** Un tratado que cede competencias constitucionales necesita ley orgánica (art. 93). El art. 96.2 remite su denuncia solo al "artículo 94", donde basta informar después a las Cámaras. [`denuncia_asimetrica`](CE78/TituloIII/Tratados.lean)
- **La mayoría de reforma puede rebajarse a sí misma.** Bajar los tres quintos del art. 167.1 a mayoría absoluta es a su vez una reforma ordinaria y no rompe ninguno de los 324 invariantes. [`reforma167Absoluta`](CE78/Enmiendas/Reforma.lean)

### Qué rompe una enmienda

324 invariantes comparan reglas que viven en artículos distintos: una mayoría de un Título con los escaños que fija otro, una remisión con lo que dice el artículo citado. El texto vigente los cumple todos, y 20 enmiendas registradas se contrastan con ellos. El procedimiento se decide siempre con el texto anterior a la enmienda, así que una enmienda no puede rebajar su propio listón.

| Enmienda | Exige | Rompe |
| - | - | - |
| República en lugar de Monarquía en el art. 1.3 | Art. 168, referéndum | El art. 56.1 sigue haciendo al Rey Jefe del Estado |
| Suprimir la preferencia del varón del art. 57.1 | Art. 168, referéndum | Nada |
| Revisión total | Art. 168, referéndum | Nada |
| Congreso de 40 a 60 Diputados | Art. 167 | Los 50 Diputados del art. 162.1 dejan de ser una minoría |
| Un Senador por provincia | Art. 167 | Los 50 Senadores del art. 162.1 dejan de ser una minoría |
| Censura sin candidato | Art. 167 | El art. 114.2 sigue invistiendo al candidato |
| Censura por tres quintos | Art. 167 | Deja de coincidir con la investidura del art. 99.3 |
| Tribunal Constitucional de 13, mismas cuotas | Art. 167 | Las cuotas del art. 159.1 suman 12; el art. 159.3 renueva por terceras partes |
| Tribunal Constitucional de 15 (5, 5, 3, 2) | Art. 167 | La D.T. 9.ª sortea entre "los dos" del Gobierno y "los dos" del Consejo |
| Reforma permitida durante la alarma (art. 169) | Art. 167 | El art. 116.5 sigue vedando la disolución en ese estado |
| Iniciativa popular de reforma | Art. 167 | El art. 166 cita los arts. 87.1 y 87.2 y deja fuera el 87.3 |
| Art. 167 por tres cuartos | Art. 167 | El procedimiento ordinario pediría más que los dos tercios del art. 168 |
| Añadir el art. 14 al art. 168.1 | Art. 167 | Solo los invariantes que recogen el segundo hueco de arriba |
| Añadir el Título X al art. 168.1 | Art. 167 | Solo el invariante que recoge el primer hueco de arriba |

```
$ lake exe ce78 comprobar congreso-40
Enmienda: congreso-40
Procedimiento: ordinario (art. 167)
Referéndum: solo si lo pide 1/10 de los miembros de una Cámara (art. 167.3)
Invariantes que rompe:
  - recurso_de_minoria: Los Diputados y Senadores que pueden recurrir ante el Tribunal Constitucional son una minoría alcanzable de su Cámara. [Art. 162.1, Art. 68.1, Art. 69.2]
Apartados que contradice: Art. 162.1, Art. 68.1, Art. 69.2
```

## Qué cubre

El texto tiene 169 artículos, un preámbulo y 15 disposiciones: 426 apartados. Ninguno está pendiente.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/cobertura-es-dark.svg">
  <img src="assets/cobertura-es-light.svg" width="100%" alt="343 apartados formalizados (80,5%), 83 declarativos (19,5%)">
</picture>

Un apartado es declarativo cuando el comprobador no tiene nada que evaluar en él ("la dignidad de la persona", "los poderes públicos promoverán"). Lo que la Constitución sí fija sobre él, como su nivel de protección, su reserva de ley o su titular, queda igualmente recogido como dato.

## Cómo funciona

1. `source/BOE-A-1978-31229.xml` es el texto consolidado de la [API de datos abiertos del BOE](https://www.boe.es/datosabiertos/), con su SHA-256 en [source/README.md](source/README.md). Incluye la reforma del art. 49 de 2024 y la del art. 69 de 2026.
2. `scripts/genera` escribe la redacción vigente de cada apartado en `CE78/Texto.lean`. La CI falla si los dos dejan de coincidir.
3. Cada Título es un módulo con una estructura `Reglas`: cada número, mayoría, plazo, lista y tabla que fija el texto es un campo, con la cita de su apartado. `vigente` es el texto en vigor.
4. Las funciones evalúan las reglas y leen cada parámetro de `Reglas`, nunca de un literal. Así siguen teniendo sentido después de una enmienda.
5. Una tabla de cobertura por módulo nombra las declaraciones que hay detrás de cada apartado. `#guard coberturaCompleta` hace fallar la compilación si falta alguno.
6. Una `Enmienda` es una función de `Constitucion` en `Constitucion`. `comprobar` la aplica y compara cada invariante antes y después.
7. `scripts/genera` escribe además cada apartado como un único número (sus caracteres en base 1.114.112) en `CE78/TextoCodigo.lean`. El núcleo de Lean no despliega una cadena larga y sí hace aritmética con un número largo, así que buscar una cita en un apartado es una división y un resto que puede comprobar.

Sin Mathlib, sin `sorry`, sin `native_decide`, sin axiomas propios.

Las reglas son Lean corriente. Esto elige entre los arts. 167 y 168, seguido de un hecho que el núcleo comprueba sobre ello:

```lean
def Reglas.procedimiento (r : Reglas) : Alcance → Procedimiento
  | .total => if r.revisionTotalAgravada then .agravado else .ordinario
  | .parcial ps => if ps.any r.protege then .agravado else .ordinario

theorem art168_ordinario :
    vigente.procedimiento (.parcial [.art 168]) = .ordinario := by decide
```

Esto no compila si la frase no está en el art. 136.1, o si "empate" aparece en algún lugar de la Constitución:

```lean
theorem t : dice (art 136 1) "gestión económica de Estado" = true := by decide +kernel
theorem nadieDice_empate : nadieDice "empate" = true := by decide +kernel
```

Y esto es una enmienda entera:

```lean
def dobleReforma : Enmienda where
  nombre := "doble-reforma"
  descripcion := "Vacía la lista de partes protegidas del art. 168.1 (doble reforma)."
  alcance := .parcial [.art 168]
  aplica c := { c with tituloX.protegidas := [] }
```

## Cómo ejecutarlo

Hace falta [Nix](https://nixos.org/download), o bien [elan](https://github.com/leanprover/elan) y Python 3 por separado.

```sh
nix-shell                              # elan, lake, python3
lake build                             # comprueba todas las demostraciones
lake exe ce78 hallazgos                # los 63 defectos, con clase y prueba
lake exe ce78 hallazgos senado-sin-plazos
lake exe ce78 comprobar --todas        # todas las enmiendas registradas
lake exe ce78 comprobar republica      # una de ellas
lake exe ce78 cobertura                # apartados formalizados, declarativos, pendientes
lake exe ce78 invariantes              # todos los invariantes sobre el texto vigente
scripts/texto 168                      # la redacción vigente de cualquier precepto
scripts/comprueba                      # todo lo que ejecuta la CI
```

Para comprobar tu propia enmienda, define una `Enmienda` en `CE78/Enmiendas/` y añádela a `todas` en `CE78/Enmiendas.lean`.

El paquete de Lean se llama `CE78`. La arquitectura y las fases están en [SCOPE.md](SCOPE.md) y las convenciones en [AGENTS.md](AGENTS.md), ambos en inglés.

| Ruta | Contenido |
|---|---|
| `CE78/Base.lean` | Tipos compartidos: referencias, votaciones y mayorías, plazos, órganos, cobertura, invariantes |
| `CE78/Texto.lean`, `CE78/TextoCodigo.lean` | Generados: la redacción vigente de cada apartado, como cadenas y como números |
| `CE78/Cita.lean` | Citas que el núcleo puede demostrar: `dice`, `nadieDice`, `quienesDicen` |
| `CE78/Hallazgo.lean`, `CE78/Hallazgos/` | Los defectos, por clases, y los teoremas que los respaldan |
| `CE78/Preliminar.lean` | Título preliminar (arts. 1-9) |
| `CE78/TituloI.lean` | Derechos y deberes (arts. 10-55): su régimen según los arts. 53, 54 y 55 |
| `CE78/TituloII.lean` | La Corona (arts. 56-65): orden de sucesión, regencia, refrendo |
| `CE78/TituloIII/` | Cortes Generales: `Camaras` (66-80), `Leyes` (81-92), `Tratados` (93-96) |
| `CE78/TituloIV.lean` | Gobierno (arts. 97-107): la investidura como máquina de estados |
| `CE78/TituloV.lean` | Gobierno y Cortes (arts. 108-116): confianza, censura, disolución, estados excepcionales |
| `CE78/TituloVI.lean` | Poder Judicial (arts. 117-127) |
| `CE78/TituloVII.lean` | Economía y Hacienda (arts. 128-136) |
| `CE78/TituloVIII/` | Organización territorial: `Organizacion` (137-147), `Competencias` (148-158) |
| `CE78/TituloIX.lean` | Tribunal Constitucional (arts. 159-165) |
| `CE78/TituloX.lean` | Reforma constitucional (arts. 166-169); el módulo de referencia |
| `CE78/Disposiciones.lean` | Preámbulo y disposiciones adicionales, transitorias, derogatoria y final |
| `CE78/Constitucion.lean`, `CE78/Invariantes.lean` | El texto entero como un solo valor; invariantes entre Títulos |
| `CE78/Enmienda.lean`, `CE78/Comprobador.lean`, `CE78/Enmiendas/` | Las enmiendas y el comprobador |

## Cómo se hizo

- El texto es el oficial y se lee solo con `scripts/texto`. Ninguna cita ni ningún número sale de la memoria.
- La lectura es literal. Cada uno de los 348 lugares donde la redacción admite dos lecturas lleva un párrafo `INTERPRETACIÓN:` que nombra la lectura que rechaza. `grep -rn "INTERPRETACIÓN" CE78/` los lista.
- Lo escribieron agentes de programación de IA, uno por Título, y lo revisaron tres modelos de proveedores distintos frente al texto del BOE. Señalaron unos 80 hallazgos; dos siguen abiertos como decisiones de lectura documentadas. Ningún jurista ha revisado las lecturas.
- Los defectos los encontraron siete lectores independientes (cinco con una pregunta estrecha cada uno, dos de otros proveedores sobre el texto entero), unos 150 candidatos en bruto. Una pasada de consolidación conservó 63 y descartó 47 por ser de estilo, por depender de hechos externos o porque la lectura inocente era la natural. Cada hallazgo conservado recoge la mejor objeción en su contra.
- Los hallazgos marcados **Lean** son teoremas. Los marcados **Lectura** tienen demostradas sus citas y nada más: si se borra la frase del texto la compilación falla, pero la lectura jurídica es de una IA.
- Las imágenes de arriba las genera `scripts/readme-assets` a partir de la salida del comprobador.
- La CI ejecuta `scripts/comprueba` en [Boat](https://boat.dev).

## Límites

Esto es un modelo de la letra. No sabe nada de la jurisprudencia del Tribunal Constitucional, de las leyes orgánicas, de los Estatutos de Autonomía ni de cómo resuelve la práctica una duda. Las lecturas que más pueden cambiar un resultado están en [SCOPE.md](SCOPE.md), en Open ends. Los meses cuentan como 30 días y los años como 365 cuando se comparan plazos en unidades distintas. No es una edición oficial ni asesoramiento jurídico.

## Fuentes

Texto constitucional: Agencia Estatal Boletín Oficial del Estado, [BOE-A-1978-31229](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229), texto consolidado.
