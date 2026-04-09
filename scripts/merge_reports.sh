#!/bin/bash
# =============================================================================
# merge_reports.sh — Consolida los outputs de los 3 subagentes
# Usa un 4to llamado a Claude como agente sintetizador
# =============================================================================

OUTPUTS_DIR="outputs"

# Verificar que los 3 reportes existen
for report in security_report performance_report docs_report; do
  if [ ! -f "$OUTPUTS_DIR/${report}.md" ]; then
    echo "# Error: Falta $OUTPUTS_DIR/${report}.md — ejecutar orchestrator.sh primero"
    exit 1
  fi
done

SECURITY=$(cat "$OUTPUTS_DIR/security_report.md")
PERFORMANCE=$(cat "$OUTPUTS_DIR/performance_report.md")
DOCS=$(cat "$OUTPUTS_DIR/docs_report.md")

claude --print \
  --system-prompt "Eres un Tech Lead senior con experiencia en arquitectura de software. Se te proporcionan 3 reportes de análisis generados por subagentes especializados. Tu tarea es consolidarlos en un informe ejecutivo único, coherente y accionable.

El informe final debe:
- Eliminar redundancias entre reportes
- Priorizar las acciones por impacto real en el negocio/producto
- Identificar problemas que aparecen en múltiples dimensiones (ej: un bug que es a la vez seguridad y rendimiento)
- Ser legible tanto por desarrolladores como por product managers
- Incluir una estimación de esfuerzo para cada acción

Estructura OBLIGATORIA:
1. Executive Summary (3-5 bullets, máximo)
2. Top 5 Acciones Prioritarias (con impacto, esfuerzo y propietario sugerido)
3. Resumen por dimensión (Seguridad / Rendimiento / Documentación)
4. Roadmap sugerido de 2 semanas
5. Métricas de salud del código (tabla con scores)" \
  "Consolida estos 3 reportes de análisis de código en un informe ejecutivo final:

---
# REPORTE DE SEGURIDAD

$SECURITY

---
# REPORTE DE RENDIMIENTO

$PERFORMANCE

---
# REPORTE DE DOCUMENTACIÓN

$DOCS
---"