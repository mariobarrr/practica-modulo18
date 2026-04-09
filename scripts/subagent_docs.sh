#!/bin/bash
# =============================================================================
# subagent_docs.sh — Subagente especializado en generación de documentación
# Uso: bash scripts/subagent_docs.sh <archivo>
# Output: Reporte Markdown con documentación técnica generada
# =============================================================================

TARGET="${1:-sample_code/app.js}"

if [ ! -f "$TARGET" ]; then
  echo "# Error: Archivo no encontrado: $TARGET"
  exit 1
fi

CODE=$(cat "$TARGET")

claude --print \
  --system-prompt "Eres un experto en documentación técnica de software. Tu objetivo es generar documentación clara, completa y útil para desarrolladores que van a mantener o usar este código.

Debes generar:
- JSDoc / TSDoc completo para cada función: @param, @returns, @throws, @example
- Descripción del módulo con su propósito y responsabilidades
- Documentación de la API pública (endpoints, parámetros, respuestas)
- Ejemplos de uso con casos típicos y edge cases
- Diagrama de flujo textual (usando ASCII art) de las funciones principales
- Sugerencias de mejora en naming (variables/funciones con nombres poco claros)
- Lista de dependencias y para qué se usa cada una

Formato de respuesta OBLIGATORIO en Markdown:
1. Resumen del módulo (qué hace, cuándo usarlo, dependencias)
2. Documentación de cada función/clase con JSDoc en bloque de código
3. Ejemplos de uso completos y ejecutables
4. Diagrama de flujo ASCII de la función más compleja
5. Sugerencias de naming (tabla: nombre actual → nombre sugerido → razón)
6. Score de documentabilidad del 0 al 100 (qué tan bien documentado está el código original)

Prioriza claridad sobre exhaustividad. Un ejemplo bueno vale más que tres párrafos de prosa." \
  "Analiza este código y genera documentación técnica completa en Markdown:

\`\`\`
$CODE
\`\`\`"