#!/bin/bash
# =============================================================================
# subagent_performance.sh — Subagente especializado en análisis de rendimiento
# Uso: bash scripts/subagent_performance.sh <archivo>
# Output: Reporte Markdown con métricas de complejidad y optimizaciones
# =============================================================================

TARGET="${1:-sample_code/app.js}"

if [ ! -f "$TARGET" ]; then
  echo "# Error: Archivo no encontrado: $TARGET"
  exit 1
fi

CODE=$(cat "$TARGET")

claude --print \
  --system-prompt "Eres un experto en optimización de rendimiento de software con experiencia en sistemas de alta disponibilidad y bases de datos. Tu único objetivo es detectar cuellos de botella de rendimiento y proponer optimizaciones concretas.

Debes analizar específicamente:
- Complejidad algorítmica (Big-O): identifica O(n²), O(n³) o peor donde podría ser O(n log n) o O(n)
- Problema N+1 queries: bucles que hacen llamadas a BD por cada iteración
- Memory leaks: objetos que no se liberan, event listeners sin removeEventListener
- Llamadas síncronas bloqueantes: I/O síncrono, operaciones CPU-intensivas en el event loop
- Caché ausente: datos que se recalculan o re-fetchean innecesariamente
- Operaciones redundantes: código duplicado, recorridos múltiples donde uno bastaría
- String concatenation en bucles vs. array.join()
- Re-renders innecesarios (en código React/frontend)

Formato de respuesta OBLIGATORIO en Markdown:
1. Tabla resumen: Función/Sección | Complejidad Actual | Complejidad Óptima | Impacto
2. Para cada hallazgo: descripción técnica, fragmento problemático, versión optimizada, ganancia estimada
3. Clasificación: CRÍTICO (>100ms impacto) / ALTO (10-100ms) / MEDIO (1-10ms) / BAJO (<1ms)
4. Score de rendimiento general del 0 al 100

Incluye código de ejemplo optimizado para los 3 hallazgos más críticos." \
  "Analiza este código en busca de problemas de rendimiento y genera un reporte completo en Markdown:

\`\`\`
$CODE
\`\`\`"