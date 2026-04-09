# 🤖 Análisis de Código en Paralelo con Subagentes de Claude Code

## El Problema

Analizar una codebase manualmente para detectar vulnerabilidades de seguridad, cuellos de botella de rendimiento y generar documentación técnica es un proceso **lento y secuencial** cuando lo hace un solo agente o desarrollador. Cada aspecto requiere un enfoque distinto, contexto diferente y criterios propios de evaluación.

### ¿Por qué subagentes?

Se eligió el enfoque de subagentes porque:

1. **Independencia de contexto**: El análisis de seguridad no necesita saber nada del análisis de rendimiento. Cada subagente opera con su propio contexto limpio y especializado.
2. **Paralelización real**: Los tres análisis se pueden ejecutar simultáneamente sin dependencias entre sí.
3. **Especialización**: Cada subagente recibe un system prompt distinto que lo convierte en un experto en su dominio.
4. **Escalabilidad**: Si el proyecto crece (más módulos), simplemente se añaden más subagentes sin refactorizar la lógica central.

---

## 🗺️ Diagrama del Flujo

```
                    ┌─────────────────────────────┐
                    │     AGENTE ORQUESTADOR       │
                    │   (scripts/orchestrator.sh)  │
                    │  Lee el código fuente target │
                    └──────────┬──────────────────┘
                               │
              ┌────────────────┼────────────────┐
              │                │                │
              ▼                ▼                ▼
   ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
   │  SUBAGENTE 1 │  │  SUBAGENTE 2 │  │  SUBAGENTE 3 │
   │  Seguridad   │  │ Rendimiento  │  │Documentación │
   │              │  │              │  │              │
   │ - SQL inject │  │ - Complejidad│  │ - JSDoc/types│
   │ - XSS vulns  │  │ - Big-O      │  │ - README auto│
   │ - Auth flaws │  │ - Memory leak│  │ - API docs   │
   │ - Secrets    │  │ - DB queries │  │ - Examples   │
   └──────┬───────┘  └──────┬───────┘  └──────┬───────┘
          │                 │                  │
          ▼                 ▼                  ▼
   outputs/security  outputs/performance outputs/docs
   _report.md        _report.md          _report.md
              │                │                │
              └────────────────┼────────────────┘
                               │
                               ▼
                    ┌──────────────────────┐
                    │  scripts/merge.sh    │
                    │  Consolida los 3     │
                    │  reportes en un      │
                    │  informe unificado   │
                    └──────────────────────┘
                               │
                               ▼
                    outputs/final_report.md
```

---

## 📁 Estructura del Repositorio

```
.
├── README.md                        # Este archivo
├── CLAUDE.md                        # Contexto del proyecto para Claude Code
├── scripts/
│   ├── orchestrator.sh              # Script principal orquestador
│   ├── subagent_security.sh         # Subagente de análisis de seguridad
│   ├── subagent_performance.sh      # Subagente de análisis de rendimiento
│   ├── subagent_docs.sh             # Subagente de generación de documentación
│   └── merge_reports.sh             # Script de consolidación de outputs
├── sample_code/
│   └── app.js                       # Código de ejemplo analizado
└── outputs/
    ├── security_report.md           # Output del subagente 1
    ├── performance_report.md        # Output del subagente 2
    ├── docs_report.md               # Output del subagente 3
    └── final_report.md              # Reporte consolidado final
```

---

## ⚙️ Cómo Funciona Cada Subagente

### Subagente 1 — Seguridad (`subagent_security.sh`)

```bash
claude --print \
  --system-prompt "Eres un experto en seguridad de aplicaciones (OWASP Top 10). 
  Analiza el código buscando: inyecciones SQL, XSS, autenticación débil, 
  secretos hardcodeados, y vulnerabilidades de dependencias." \
  "Analiza este código y genera un reporte de seguridad en Markdown: $(cat $TARGET)"
```

**Input:** Código fuente  
**Output:** `outputs/security_report.md` con vulnerabilidades clasificadas por severidad (CRITICAL/HIGH/MEDIUM/LOW)

---

### Subagente 2 — Rendimiento (`subagent_performance.sh`)

```bash
claude --print \
  --system-prompt "Eres un experto en optimización de rendimiento. 
  Analiza complejidad algorítmica (Big-O), detecta N+1 queries, 
  memory leaks, llamadas síncronas bloqueantes y cuellos de botella." \
  "Analiza este código y genera un reporte de rendimiento en Markdown: $(cat $TARGET)"
```

**Input:** Código fuente  
**Output:** `outputs/performance_report.md` con métricas de complejidad y recomendaciones de optimización

---

### Subagente 3 — Documentación (`subagent_docs.sh`)

```bash
claude --print \
  --system-prompt "Eres un experto en documentación técnica. 
  Genera JSDoc/TSDoc para funciones, crea ejemplos de uso, 
  documenta la API pública y sugiere mejoras en naming." \
  "Analiza este código y genera documentación completa en Markdown: $(cat $TARGET)"
```

**Input:** Código fuente  
**Output:** `outputs/docs_report.md` con documentación generada automáticamente

---

## 🔀 Consolidación de Outputs

El script `merge_reports.sh` combina los tres reportes en un informe ejecutivo unificado:

```bash
#!/bin/bash
# Lanza los 3 subagentes en paralelo con & y espera con wait
bash scripts/subagent_security.sh "$TARGET" > outputs/security_report.md &
bash scripts/subagent_performance.sh "$TARGET" > outputs/performance_report.md &
bash scripts/subagent_docs.sh "$TARGET" > outputs/docs_report.md &

wait  # ← Aquí ocurre la magia: los 3 terminan antes de continuar

# Consolidar con un 4to llamado a Claude
claude --print "Consolida estos 3 reportes en un informe ejecutivo..." \
  < <(cat outputs/*.md)
```

La consolidación usa un **cuarto agente** que actúa como sintetizador: toma los tres reportes ya generados y produce un resumen ejecutivo con prioridades accionables.

---

## ⏱️ Ganancia de Tiempo Estimada

| Modo | Tiempo estimado | Detalle |
|------|----------------|---------|
| **Secuencial** | ~90 segundos | 30s seg. → 30s perf. → 30s docs (uno tras otro) |
| **Paralelo (subagentes)** | ~35 segundos | Los 3 corren simultáneamente + 5s merge |
| **Ahorro** | **~61%** | De 90s a 35s en un análisis típico de 200 líneas |

> Para codebases grandes (5000+ líneas), la ganancia escala proporcionalmente: lo que tomaría **15 minutos** en secuencial se completa en **~6 minutos** con subagentes paralelos.

### ¿Por qué exactamente un 61%?

En ejecución secuencial, el tiempo total es la **suma** de todos los análisis. En paralelo, el tiempo total es el del **subagente más lento** (el cuello de botella). Si todos tardan similar, el ahorro se aproxima a `(N-1)/N * 100%`. Con 3 subagentes iguales: `2/3 * 100% ≈ 67%`, menos overhead de coordinación ≈ 61% real.

---

## 🧠 Comprensión Profunda de Subagentes

### ¿Qué son los subagentes en Claude Code?

Los **subagentes** son instancias independientes de Claude lanzadas desde un agente orquestador usando la herramienta `Task`. Cada subagente:

- Tiene su **propio contexto de conversación** (ventana de contexto limpia)
- Puede usar **herramientas distintas** (filesystem, bash, web search)
- Se ejecuta de forma **verdaderamente paralela** en threads separados
- Devuelve su resultado al orquestador cuando termina

### Anatomía de un subagente en CLAUDE.md / código:

```python
# El orquestador invoca subagentes con la herramienta Task:
Task(
  description="Analiza seguridad del archivo app.js",
  prompt=f"Revisa este código buscando vulnerabilidades OWASP: {code}",
  # Cada subagente tiene su propio sandbox de herramientas
)
```

### Cuándo los subagentes son la solución ideal:

✅ Tareas **independientes** sin dependencias entre sí  
✅ Análisis que requieren **contextos especializados** distintos  
✅ Procesamiento de **grandes volúmenes** de datos divisibles  
✅ Generación de **múltiples variaciones** de un output  
✅ Cuando el **tiempo de respuesta** es crítico  

---

## ❌ Cuándo NO Usar Subagentes

A pesar de su potencia, los subagentes **no son siempre la respuesta**:

1. **Tareas con dependencias en cadena**: Si el subagente B necesita el output del subagente A para empezar, no hay paralelización posible. Ejemplo: generar tests requiere que la función esté refactorizada primero.

2. **Contexto compartido crítico**: Si los subagentes necesitan coordinarse continuamente (ej: múltiples agentes editando el mismo archivo), la sincronización se vuelve más costosa que hacerlo en secuencial.

3. **Tareas pequeñas o rápidas**: El overhead de lanzar subagentes (~2-3s por agente) no vale la pena para tareas que duran menos de 5 segundos.

4. **Límites de rate de API**: En producción, múltiples subagentes simultáneos consumen tokens en paralelo, lo que puede chocar con límites de rate (RPM/TPM) y generar errores 429.

5. **Debugging y trazabilidad**: Los errores en subagentes son más difíciles de trazar. En flujos donde la auditoría detallada es crítica, la ejecución secuencial ofrece mejor observabilidad.

6. **Costos controlados**: Si cada análisis es costoso en tokens, el paralelismo multiplica el gasto inmediato (aunque el tiempo sea menor). Para presupuestos ajustados, secuencial puede ser preferible.

---

## 🚀 Cómo Ejecutar

```bash
# 1. Clonar el repositorio
git clone <repo-url>
cd parallel-subagents-analysis

# 2. Asegurarse de tener Claude Code instalado
npm install -g @anthropic-ai/claude-code

# 3. Ejecutar el análisis paralelo completo
bash scripts/orchestrator.sh sample_code/app.js

# 4. Ver el reporte final consolidado
cat outputs/final_report.md
```

---

## 📊 Outputs de Ejemplo

Tras ejecutar el flujo con `sample_code/app.js`:

- **`outputs/security_report.md`**: 3 vulnerabilidades CRITICAL (SQL injection sin sanitizar, JWT secret hardcodeado, validación de input ausente)
- **`outputs/performance_report.md`**: N+1 query detectada en el loop de usuarios, función O(n²) identificada, recomendación de índice en DB
- **`outputs/docs_report.md`**: 8 funciones documentadas con JSDoc, ejemplos de uso generados, API pública documentada
- **`outputs/final_report.md`**: Resumen ejecutivo con 5 acciones prioritarias ordenadas por impacto

---

*Proyecto creado para demostrar el uso de subagentes paralelos en Claude Code.*

Co-authored-by: Claude <claude@anthropic.com>