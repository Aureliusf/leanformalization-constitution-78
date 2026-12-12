-- Generado por scripts/generar desde scripts/texto. No editar.
import CE78.Texto.Preambulo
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
import CE78.Texto.Disposiciones

namespace CE78.Texto

def vigente : List Apartado :=
  Preambulo.apartados ++
  TituloPreliminar.apartados ++
  TituloI.apartados ++
  TituloII.apartados ++
  TituloIII.apartados ++
  TituloIV.apartados ++
  TituloV.apartados ++
  TituloVI.apartados ++
  TituloVII.apartados ++
  TituloVIII.apartados ++
  TituloIX.apartados ++
  TituloX.apartados ++
  Disposiciones.apartados

end CE78.Texto
