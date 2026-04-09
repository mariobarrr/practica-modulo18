#!/bin/bash
# =============================================================================
# orchestrator.sh — Orquestador principal de subagentes paralelos
# Uso: bash scripts/orchestrator.sh <archivo_a_analizar>
# =============================================================================

set -euo pipefail

TARGET="${1:-sample_code/app.js}"
OUTPUTS_DIR="outputs"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║     🤖 ANÁLISIS PARALELO CON SUBAGENTES DE CLAUDE CODE   ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}📁 Archivo objetivo:${NC} $TARGET"
echo -e "${BLUE}📂 Directorio outputs:${NC} $OUTPUTS_DIR"
echo -e "${BLUE}🕐 Iniciado:${NC} $(date)"
echo ""

# Verificar que el archivo existe
if [ ! -f "$TARGET" ]; then
  echo -e "${RED}❌ Error: No se encontró el archivo $TARGET${NC}"
  exit 1
fi

# Verificar que claude CLI está disponible
if ! command -v claude &> /dev/null; then
  echo -e "${RED}❌ Error: 'claude' CLI no encontrado. Instalar con: npm install -g @anthropic-ai/claude-code${NC}"
  exit 1
fi

# Crear directorio de outputs si no existe
mkdir -p "$OUTPUTS_DIR"

# =============================================================================
# FASE 1: LANZAR LOS 3 SUBAGENTES EN PARALELO
# =============================================================================
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}🚀 FASE 1: Lanzando 3 subagentes en paralelo...${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

START_TIME=$(date +%s)

# Subagente 1: Seguridad (ejecutado en background con &)
echo -e "  ${RED}🔒 Subagente 1${NC} [Seguridad]     → iniciando en background..."
bash scripts/subagent_security.sh "$TARGET" > "$OUTPUTS_DIR/security_report.md" 2>&1 &
PID_SECURITY=$!

# Subagente 2: Rendimiento (ejecutado en background con &)
echo -e "  ${GREEN}⚡ Subagente 2${NC} [Rendimiento]   → iniciando en background..."
bash scripts/subagent_performance.sh "$TARGET" > "$OUTPUTS_DIR/performance_report.md" 2>&1 &
PID_PERFORMANCE=$!

# Subagente 3: Documentación (ejecutado en background con &)
echo -e "  ${BLUE}📝 Subagente 3${NC} [Documentación] → iniciando en background..."
bash scripts/subagent_docs.sh "$TARGET" > "$OUTPUTS_DIR/docs_report.md" 2>&1 &
PID_DOCS=$!

echo ""
echo -e "  PIDs activos: ${RED}$PID_SECURITY${NC} | ${GREEN}$PID_PERFORMANCE${NC} | ${BLUE}$PID_DOCS${NC}"
echo ""

# =============================================================================
# ESPERAR A QUE TODOS LOS SUBAGENTES TERMINEN
# El 'wait' es la clave: bloquea hasta que los 3 procesos en background finalicen
# =============================================================================
echo -e "${CYAN}⏳ Esperando a que los 3 subagentes completen...${NC}"

wait $PID_SECURITY && echo -e "  ${RED}✅ Subagente 1${NC} [Seguridad]     → completado" \
  || echo -e "  ${RED}❌ Subagente 1${NC} [Seguridad]     → falló (ver log)"

wait $PID_PERFORMANCE && echo -e "  ${GREEN}✅ Subagente 2${NC} [Rendimiento]   → completado" \
  || echo -e "  ${GREEN}❌ Subagente 2${NC} [Rendimiento]   → falló (ver log)"

wait $PID_DOCS && echo -e "  ${BLUE}✅ Subagente 3${NC} [Documentación] → completado" \
  || echo -e "  ${BLUE}❌ Subagente 3${NC} [Documentación] → falló (ver log)"

END_PARALLEL_TIME=$(date +%s)
PARALLEL_DURATION=$((END_PARALLEL_TIME - START_TIME))

echo ""
echo -e "${GREEN}⏱️  Tiempo de ejecución paralela: ${PARALLEL_DURATION}s${NC}"

# =============================================================================
# FASE 2: CONSOLIDAR OUTPUTS
# =============================================================================
echo ""
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}🔀 FASE 2: Consolidando reportes con agente sintetizador...${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

bash scripts/merge_reports.sh > "$OUTPUTS_DIR/final_report.md"

END_TIME=$(date +%s)
TOTAL_DURATION=$((END_TIME - START_TIME))
ESTIMATED_SEQUENTIAL=$((PARALLEL_DURATION * 3 + 10))
SAVINGS=$(( (ESTIMATED_SEQUENTIAL - TOTAL_DURATION) * 100 / ESTIMATED_SEQUENTIAL ))

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║                    ✅ ANÁLISIS COMPLETO                  ║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║${NC}  📊 Reportes generados:                                  ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}     ${RED}🔒${NC} outputs/security_report.md                      ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}     ${GREEN}⚡${NC} outputs/performance_report.md                   ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}     ${BLUE}📝${NC} outputs/docs_report.md                          ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}     🏆 outputs/final_report.md                          ${CYAN}║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║${NC}  ⏱️  Tiempo paralelo:    ${PARALLEL_DURATION}s                              ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}  ⏱️  Tiempo total:        ${TOTAL_DURATION}s                              ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}  📈 Est. secuencial:     ~${ESTIMATED_SEQUENTIAL}s                             ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}  💚 Ahorro estimado:     ~${SAVINGS}%                             ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"