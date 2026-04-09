# CLAUDE.md — Contexto del Proyecto

## ¿Qué hace este proyecto?

Este proyecto demuestra el uso de **subagentes paralelos** en Claude Code para analizar código fuente de forma eficiente. En lugar de ejecutar análisis de seguridad, rendimiento y documentación de forma secuencial, lanza tres subagentes simultáneamente y consolida sus resultados.

## Arquitectura

- **Orquestador**: `scripts/orchestrator.sh` — coordina el lanzamiento paralelo
- **Subagentes**: Tres instancias de Claude con system prompts especializados
- **Consolidador**: Un cuarto llamado a Claude que sintetiza los reportes

## Comandos importantes

```bash
# Análisis completo (paralelo)
bash scripts/orchestrator.sh <archivo_objetivo>

# Subagentes individuales (para debug)
bash scripts/subagent_security.sh <archivo>
bash scripts/subagent_performance.sh <archivo>
bash scripts/subagent_docs.sh <archivo>

# Solo consolidar reportes existentes
bash scripts/merge_reports.sh
```

## Convenciones

- Los outputs siempre van a `outputs/` con nombre descriptivo
- Los reportes usan formato Markdown con severidad clasificada
- El orquestador siempre hace `wait` antes de consolidar
- Cada subagente es idempotente (puede re-ejecutarse sin efectos secundarios)

## Variables de entorno

```bash
ANTHROPIC_API_KEY=<tu-key>   # Requerida para Claude Code
CLAUDE_MODEL=claude-sonnet-4-20250514  # Modelo usado por defecto
```

## Notas para el LLM

- Este proyecto está diseñado para ser **extendido**: puedes añadir más subagentes en `scripts/` siguiendo el patrón existente
- El archivo `sample_code/app.js` contiene código intencionalmente imperfecto para demostrar los análisis
- Los tiempos en el README son estimaciones basadas en pruebas locales con una codebase de ~200 líneas