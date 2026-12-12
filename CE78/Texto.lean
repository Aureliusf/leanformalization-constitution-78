import CE78.Texto.TituloPreliminar
import CE78.Texto.TituloI
import CE78.Texto.TituloII
import CE78.Texto.TituloIII
import CE78.Texto.TituloIV
import CE78.Texto.TituloV
import CE78.Texto.TituloVI
import CE78.Texto.TituloVII
import CE78.Texto.TituloVIII
import CE78.Texto.TituloIX
import CE78.Texto.TituloX
import CE78.Texto.Preambulo
import CE78.Texto.Disposiciones

/-!
# Catálogo completo del texto constitucional en vigor

Generado por `scripts/generar.py`. No editar a mano.
-/
namespace CE78.Texto

def todos : List Apartado := TituloPreliminar.apartados ++ TituloI.apartados ++ TituloII.apartados ++ TituloIII.apartados ++ TituloIV.apartados ++ TituloV.apartados ++ TituloVI.apartados ++ TituloVII.apartados ++ TituloVIII.apartados ++ TituloIX.apartados ++ TituloX.apartados ++ Preambulo.apartados ++ Disposiciones.apartados

def ids : List Nat := todos.map (·.id)

def refs : List String := todos.map (·.ref)

end CE78.Texto
