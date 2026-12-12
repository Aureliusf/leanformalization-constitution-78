import CE78.Modelo

/-!
# Enlaces entre procedimientos

Reglas que solo son seguras cuando el art. 116 y la investidura se han evaluado
antes. Así los módulos de derechos y disolución no reciben premisas separadas
que puedan contradecirse entre sí.
-/

namespace CE78

/-- Arts. 17.2, 55 y 116: la detención se evalúa con una declaración y todas
sus prórrogas previamente validadas. El contexto de derechos debe nombrar el
mismo estado que la vigencia aprobada. -/
def detencionConformeValidada (c : Constitucion) (ctx : ContextoEstado) (v : Vigencia)
    (derechos : Derechos.Contexto) (horas : Nat) : Prop :=
  derechos.estado = some v.declaracion.tipo ∧
    c.gobierno.vigenciaValida ctx v = true ∧
    c.derechos.detencionConforme derechos horas

/-- El art. 99.5 solo permite una disolución automática cuando la investidura,
ya evaluada cronológicamente y con votos válidos, termina en disolución. -/
def disolucionPorInvestidura (r : ReglasGobierno) (comp : ComposicionCamaras)
    (ahora : Instante) (intentos : List Intento) (ctx : ContextoDisolucion) : Bool :=
  match r.investiduraEn comp ahora intentos with
  | .admitido (.disolucion _) => r.disolucionProcede .automatica .cortes ctx
  | _ => false

end CE78
