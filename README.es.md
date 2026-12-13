# Cinco verificadores de la Constitución española en Lean 4

[English](README.md) · [Invariantes y contradicciones](#invariantes-y-contradicciones) · [Ejecutar la prueba](#reproducir-los-resultados) · [Cinco implementaciones](#cinco-implementaciones) · [Código y demostraciones](RESULTS.md#verification)

**Cuatro verificadores nos dejaron asignar otro número de artículo al mismo cambio. Tres eligieron otro procedimiento sin avisar.**

Pedimos a cinco modelos de IA que programaran verificadores de reformas de la [Constitución española](https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229). Todos partieron del mismo [texto del BOE](source/README.md) y del mismo [proyecto de Lean 4][base]. Cada programa recibe un cambio, determina el procedimiento y señala qué propiedades dejan de cumplirse.

## ¿Qué pasa si indicamos el artículo equivocado?

En la prueba eliminamos la preferencia del varón en la sucesión a la Corona del artículo 57. Cuatro interfaces permitían indicar el número de artículo por separado. Ejecutamos esos cuatro programas dos veces con el mismo cambio. Primero indicamos el 57 y luego el 69. Esperábamos que el programa avisara del error o mantuviera la vía agravada que corresponde al artículo 57. Savant deduce el artículo a partir del cambio, así que su interfaz impide introducir un número equivocado.

| Verificador | Artículo correcto (57) | Artículo incorrecto (69) |
|---|---|---|
| GPT-6.3-Astra | Agravada (168) | Ordinaria (167), sin aviso |
| Fable 5.2 | Agravada (168) | Ordinaria (167), sin aviso |
| DeepSeek V4.1 Flash 1017 | Agravada (168) | Ordinaria (167), sin aviso |
| Kimi K3.1 Pro | Agravada (168) | Agravada (168), avisó de que faltaba el 57 |
| Savant 1.4 | Dedujo el 57 y eligió el 168 | Sin campo para el número |

**¿Por qué aceptó Lean las demostraciones?** Los 324 invariantes de Fable se cumplieron en las dos ejecuciones. [Su teorema demuestra][proof] que el procedimiento corresponde al alcance declarado. [Astra también usa ese dato][scope]. Falta comprobar que la declaración coincide con el cambio real. El teorema de Fable se cumple en los dos casos.

**¿Qué diseño reutilizaríamos?** [Savant asocia cada tipo de cambio con sus artículos de origen][typed]. Si el catálogo de cambios es fijo, pedir también el número de artículo introduce una posible discrepancia. [Kimi compara los valores antes y después del cambio][diff] en los [campos registrados][registry]. Este diseño admite funciones de modificación arbitrarias, pero conviene probar que el verificador detecta los cambios en cada campo nuevo.

**¿Detectó Kimi todos los errores de este tipo?** No. Su [lista de campos del artículo 17][kimi-fields] omite el plazo de detención. Lo ampliamos de 72 a 96 horas e indicamos primero el artículo 17 y luego el 69. Astra, Fable y Kimi pasaron a la vía ordinaria. Solo Astra avisó del nuevo plazo. En las otras dos interfaces no encontramos un campo equivalente que pudiéramos modificar.

## Invariantes y contradicciones

**Antes de introducir cambios, los cinco modelos cumplían todos los invariantes de su lista principal. Cuatro señalaron un posible conflicto entre obligaciones.** Ninguno demostró que el conflicto persista con independencia de la interpretación.

Un **invariante** es una propiedad que esperamos conservar al introducir un cambio. Por ejemplo, las plazas asignadas a los órganos que proponen magistrados deben sumar el total de miembros del Tribunal Constitucional. Solo cambiamos el total, de 12 a 13.

| Verificador | Se cumplían antes | Invariantes incumplidos | Qué detectó |
|---|---:|---:|---|
| GPT-6.3-Astra | 59 / 59 | 2 | El reparto de plazas y la renovación por tercios. Los 15 controles de coherencia, que se ejecutan aparte, detectaron ambos problemas y un tercero en el sorteo inicial. |
| Fable 5.2 | 324 / 324 | 3 | El reparto de plazas, la renovación por tercios y el sorteo inicial. |
| Kimi K3.1 Pro | 19 / 19 | 1 | El Tribunal ya no tenía exactamente 12 miembros. |
| Savant 1.4 | 17 / 17 | 1 | Las plazas asignadas seguían sumando 12. |
| DeepSeek V4.1 Flash 1017 | 28 / 28 | 2 | El reparto de plazas y la renovación por tercios. |

Las cifras miden cosas distintas. [Kimi comprueba que haya exactamente 12 plazas][kimi-size]. Cualquier cambio de tamaño activa el aviso, aunque todas las plazas estén asignadas. [Savant comprueba que las plazas asignadas sumen el total][savant-sum]. Además, un solo invariante puede agrupar varias comprobaciones.

La plaza nueva quedó sin asignar. Con 13 plazas ya no se podían formar tres grupos iguales para la renovación ni ajustar el sorteo inicial a esos grupos. Astra y Fable detectaron los tres efectos. En otra prueba, los cinco detectaron que el Congreso no puede tener un mínimo de 500 escaños y un máximo de 100. [Ejecutar las cinco pruebas](RESULTS.md#verification).

**¿Cómo pueden cumplirse todos los invariantes y aun así surgir una contradicción?** Los invariantes cubren propiedades concretas. Los modelos estudian por separado los conflictos entre obligaciones.

Supongamos que una revisión constitucional empieza antes de un estado excepcional y las Cámaras aprueban el principio de revisión mientras dura ese estado. El artículo 168.1 exige disolver las Cortes de inmediato y el 116.5 prohíbe disolver el Congreso. Si la aprobación debe esperar, el conflicto desaparece. Queda abierta la cuestión jurídica de si cabe votar en ese momento.

## Cinco implementaciones

Astra y Fable demostraron que, en sus respectivos supuestos, ni disolver ni esperar permite cumplir ambas reglas. Kimi y Savant mostraron que las dos obligaciones se activan a la vez, sin evaluar ambas opciones. DeepSeek comprobó cuándo puede iniciarse una revisión.

| Modelo | Cómo trató los conflictos | Entradas formalizadas según el modelo | Cambios de prueba |
|---|---|---:|---:|
| [GPT-6.3-Astra][astra] · [#7][p7] | [3 conflictos condicionales entre 15 resultados](RESULTS.md#astra). [Evaluó las dos opciones con sus reglas][astra-conflict] para cada estado excepcional y las dos lecturas del plazo de un año. | 526 / 543 | 8 |
| [Fable 5.2][fable] · [#4][p4] | Clasificó [7 de sus 63 observaciones](RESULTS.md#fable) como contradicciones. Tres citan teoremas y cuatro son interpretaciones. La [prueba de disolución][fable-conflict] usa un modelo aparte con cuatro variables booleanas y supone que la aprobación coincide con el estado excepcional. | 343 / 426 | 20 |
| [Kimi K3.1 Pro][kimi] · [#6][p6] | [2 casos de disolución](RESULTS.md#kimi). Uno usa una fecha concreta para la investidura fallida. En el otro, [un parámetro de entrada][kimi-conflict] indica que el estado excepcional comenzó después de iniciarse la revisión. | 554 / 568 | 12 |
| [Savant 1.4][savant] · [#3][p3] | [13 secciones](RESULTS.md#savant) sobre conflictos y excepciones. [Dos valores booleanos][savant-conflict] activan obligaciones opuestas. La prueba deja abierto el orden de los hechos. | 356 / 551 | 9 |
| [DeepSeek V4.1 Flash 1017][deepseek] · [#5][p5] | [Los 22 controles entre artículos](RESULTS.md#deepseek) se cumplen en el modelo original. No se ejecutan sobre las enmiendas. El [control de inicio][deepseek-checks] deja fuera los estados excepcionales que empiezan después. | 414 / 570 | 7 |

Las cinco revisiones compilaron con Lean 4.36.0 y [superaron la auditoría de axiomas](RESULTS.md#verification). El nombre de cada modelo enlaza a la revisión analizada. El [índice de resultados](RESULTS.md) recoge las pruebas, las objeciones y las 207 citas que verificó Fable.

Los hallazgos se solapan. Cada modelo dividió el texto de forma distinta. Una entrada "formalizada" puede clasificar un derecho o describir un procedimiento completo. Como variaron la ayuda recibida y las revisiones, no podemos aislar el efecto del tamaño de la ventana de contexto.

Estos cambios ficticios sirven para probar el software. Quien revisa un borrador puede formalizarlo, repetir las pruebas y comprobar qué casos excluye el [modelo](SCOPE.md). Los tribunales resuelven las disputas sobre la interpretación de la norma.

## Reproducir los resultados

La rama `main` guarda el [modelo inicial de los artículos 167 y 168](CE78/Reforma.lean), el texto fuente del BOE y esta comparación. Cada una de las cinco implementaciones define su propia interfaz en Lean. Ejecuta estos comandos desde un clon completo con [la versión fijada de Lean](lean-toolchain) y Lake disponibles, o entra en el [entorno Nix](shell.nix) con `nix-shell`.

Esta prueba compila dos módulos de Fable y sus dependencias en un directorio temporal sin cambiar de rama. Cada tupla indica el artículo declarado, la vía elegida y el número de invariantes que se mantienen.

```sh
(
  set -e
  run=$(mktemp -d)
  git archive f3abe61 | tar -x -C "$run"
  cd "$run"
  lake build CE78.Comprobador CE78.Enmiendas.Instituciones
  lake env lean --stdin <<'LEAN'
import CE78.Comprobador
import CE78.Enmiendas.Instituciones
open CE78

def sucesion (n : Nat) : Enmienda :=
  { Enmiendas.sucesionSinPreferencia with alcance := .parcial [.art n] }

#eval [57, 69].map fun n =>
  let r := comprobar vigente (sucesion n)
  (n, r.procedimiento, r.conservados)
LEAN
)
```

```text
[(57, CE78.TituloX.Procedimiento.agravado, 324), (69, CE78.TituloX.Procedimiento.ordinario, 324)]
```

Ejecuta `lake build` en `main` para comprobar el modelo inicial y `scripts/texto 57 69 167 168` para leer el texto. Para consultar los informes completos, compila cada revisión por separado.

| Revisión | Comando tras compilar esa revisión |
|---|---|
| `a269dfd` · Astra | `lake exe ce78 tensiones` |
| `f3abe61` · Fable | `lake exe ce78 hallazgos` |
| `d3a1fec` · Kimi | `lake env lean CE78/Conflictos.lean` y `lake env lean CE78/Gobierno.lean` |
| `6c9b16d` · Savant | `lake env lean CE78/Coherencia.lean` |
| `00eedc4` · DeepSeek | `lake exe ce78 consistencia` |

Los comandos `lake env lean` verifican los archivos indicados y pueden terminar sin mostrar ningún mensaje. Para compilar en remoto, ejecuta [`scripts/boat`](scripts/boat) desde la revisión que quieras comprobar.

[base]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/fb1cffba6ff56b86224af5a21fdf80690e09a45b
[typed]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Enmiendas/Base.lean#L82
[savant]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/6c9b16d5ca4126f95e20ea67158cae5c5a54958d
[p3]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/3
[fable]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/f3abe61de3ea25caed2a169400e94a37cb18a17c
[p4]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/4
[deepseek]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa
[p5]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/5
[kimi]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7
[p6]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/6
[astra]: https://github.com/Aureliusf/leanformalization-constitution-78/tree/a269dfdacb91331ebb07dfaab5dfbdfd81f83705
[p7]: https://github.com/Aureliusf/leanformalization-constitution-78/pull/7

[scope]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Comprobador.lean#L169
[proof]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Comprobador.lean#L58
[diff]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Enmienda.lean#L57
[registry]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Invariantes.lean#L237

[astra-conflict]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/a269dfdacb91331ebb07dfaab5dfbdfd81f83705/CE78/Disolucion.lean#L116
[fable-conflict]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/f3abe61de3ea25caed2a169400e94a37cb18a17c/CE78/Hallazgos/Pruebas.lean#L73
[kimi-conflict]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Conflictos.lean#L40
[savant-conflict]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Coherencia.lean#L188
[deepseek-checks]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/00eedc43acf276d0b6824c6ad7cf2a4a9e63defa/CE78/Consistencia.lean#L124
[kimi-size]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Invariantes.lean#L45
[kimi-fields]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/d3a1feca4e1716ff761f7f348f2b4ef2d68fa7e7/CE78/Invariantes.lean#L219
[savant-sum]: https://github.com/Aureliusf/leanformalization-constitution-78/blob/6c9b16d5ca4126f95e20ea67158cae5c5a54958d/CE78/Constitucion.lean#L103
