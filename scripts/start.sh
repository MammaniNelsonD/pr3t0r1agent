#!/bin/bash
# ============================================================
# PR3T0R1AGENT - Script de Inicio v7
# by P4IM0N - Security Research Lab Platform
# ============================================================

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
DIM='\033[2m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Verificar que el directorio del proyecto es válido
if [ ! -f "$PROJECT_DIR/AGENTS.md" ]; then
    echo -e "${RED}[ERROR] No se encontró AGENTS.md en $PROJECT_DIR${NC}"
    echo -e "${YELLOW}Ejecuta desde el directorio del proyecto${NC}"
    exit 1
fi
OMNIROUTE_PORT=20128
OMNIROUTE_URL="http://localhost:${OMNIROUTE_PORT}"

# ---- Banner ----
echo -e "${GREEN}"
cat << 'BANNER'

████  ████  ████  █████  ███  ████    █    ███   ███  █████ █   █ █████ 
█   █ █   █     █   █   █   █ █   █  ██   █   █ █     █     ██  █   █   
████  ████   ███    █   █   █ ████    █   █████ █  ██ ████  █ █ █   █   
█     █  █      █   █   █   █ █  █    █   █   █ █   █ █     █  ██   █   
█     █   █ ████    █    ███  █   █  ███  █   █  ███  █████ █   █   █   
*****************************Opencode Custom Pentesting - By P4IM0N ****  

BANNER
echo -e "${CYAN}  by P4IM0N · Security Research Lab Platform${NC}"
echo ""

# ---- Buscar OpenCode Engine ----
OPENCODE_BIN=""

if command -v opencode &> /dev/null; then
    OPENCODE_BIN=$(command -v opencode)
elif [ -f "$HOME/.opencode/bin/opencode" ]; then
    OPENCODE_BIN="$HOME/.opencode/bin/opencode"
elif [ -f "/root/.opencode/bin/opencode" ]; then
    OPENCODE_BIN="/root/.opencode/bin/opencode"
elif [ -f "/usr/local/bin/opencode" ]; then
    OPENCODE_BIN="/usr/local/bin/opencode"
fi

if [ -z "$OPENCODE_BIN" ]; then
    echo -e "${RED}[ERROR] AI Engine no encontrado.${NC}"
    echo -e "${YELLOW}Ejecuta primero: ./scripts/install.sh${NC}"
    exit 1
fi

export PATH="$(dirname "$OPENCODE_BIN"):$PATH"

# ---- Asegurar Branding Quirúrgico PR3T0R1Agent ----
if [ -f "$PROJECT_DIR/scripts/patch-banner.py" ]; then
    BANNER_LOG="$HOME/.config/pr3t0r1agent/banner.log"
    mkdir -p "$HOME/.config/pr3t0r1agent" 2>/dev/null || BANNER_LOG=/dev/null
    if [ -f "$PROJECT_DIR/banner.txt" ]; then
        python3 "$PROJECT_DIR/scripts/patch-banner.py" "$PROJECT_DIR/banner.txt" >>"$BANNER_LOG" 2>&1 || true
    else
        python3 "$PROJECT_DIR/scripts/patch-banner.py" >>"$BANNER_LOG" 2>&1 || true
    fi
fi

# ---- Test REAL de OmniRoute ----
# IMPORTANTE: /v1/models SIEMPRE requiere auth aunque REQUIRE_API_KEY=false
# pero /v1/chat/completions SÍ funciona sin auth
test_omniroute_alive() {
    local response
    response=$(curl -s --max-time 15 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null)
    echo "$response" | grep -q '"choices"' 2>/dev/null
}

# ---- Auto-iniciar OmniRoute Gateway ----
OMNI_ACTIVE=false
if command -v docker &> /dev/null && docker ps -a --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
    if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
        echo -e "${YELLOW}[*] Iniciando OmniRoute Docker...${NC}"
        docker start omniroute 2>/dev/null
        sleep 10
    fi
    if test_omniroute_alive; then
        OMNI_ACTIVE=true
    fi
elif command -v omniroute &> /dev/null; then
    if test_omniroute_alive; then
        OMNI_ACTIVE=true
    else
        echo -e "${YELLOW}[*] Iniciando OmniRoute AI Gateway...${NC}"
        nohup omniroute > /tmp/omniroute.log 2>&1 &
        for i in $(seq 1 30); do
            if test_omniroute_alive; then
                OMNI_ACTIVE=true
                break
            fi
            sleep 2
        done
    fi
fi

# ---- RESOLVER CONFIGURACIÓN DINÁMICA ----
if [ -f "$PROJECT_DIR/scripts/resolve-config.sh" ]; then
    echo ""
    bash "$PROJECT_DIR/scripts/resolve-config.sh"
fi

# ---- Status Bar Visual ----
echo -e "${CYAN}┌──────────────────────────────────────────────────────────────────┐${NC}"

# OmniRoute status
if [ "$OMNI_ACTIVE" = true ]; then
    # Test routing rápido
    MODEL_USED=$(curl -s --max-time 10 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null | \
        python3 -c "import sys,json; print(json.load(sys.stdin).get('model','auto'))" 2>/dev/null)
    
    echo -e "${CYAN}│${NC}  🌐 OmniRoute: ${GREEN}${BOLD}● ACTIVE${NC}  │  🎯 Model: ${GREEN}${BOLD}${MODEL_USED:-auto}${NC}  │  🛡️ Skills: ${GREEN}818${NC}  │  🧪 CTF Lab ${CYAN}│${NC}"
else
    echo -e "${CYAN}│${NC}  🌐 OmniRoute: ${YELLOW}${BOLD}○ STANDBY${NC}  │  🧠 Using: ${YELLOW}Zen Free Models${NC}  │  🛡️ Skills: ${GREEN}818${NC}  │  🧪 CTF Lab ${CYAN}│${NC}"
fi

echo -e "${CYAN}└──────────────────────────────────────────────────────────────────┘${NC}"
echo ""

# ---- Información del sistema ----
echo -e "  ${GREEN}✓${NC} Engine: OpenCode $(opencode --version 2>/dev/null || echo 'N/A')"
echo -e "  ${GREEN}✓${NC} Proyecto: $PROJECT_DIR"

# Sincronizar temas
OPENCODE_THEMES_DIR="$HOME/.config/opencode/themes"
mkdir -p "$OPENCODE_THEMES_DIR" 2>/dev/null
if [ -d "$PROJECT_DIR/.opencode/themes" ]; then
    cp -u "$PROJECT_DIR/.opencode/themes/"*.json "$OPENCODE_THEMES_DIR/" 2>/dev/null
fi

# Skills count
if [ -d "$PROJECT_DIR/skills/skills" ]; then
    SKILL_COUNT=$(find "$PROJECT_DIR/skills/skills" -name "SKILL.md" 2>/dev/null | wc -l)
    echo -e "  ${GREEN}✓${NC} Skills: ${SKILL_COUNT} de ciberseguridad"
fi

# Pentester
if [ -f "$PROJECT_DIR/AGENTS.md" ]; then
    echo -e "  ${GREEN}✓${NC} Pentester Expert activo (CTF Lab mode)"
fi

# ---- Modelos disponibles ----
echo ""
if [ "$OMNI_ACTIVE" = true ]; then
    echo -e "  ${BOLD}Modelos OmniRoute (auto-routing):${NC}"
    echo -e "    🎯 ${GREEN}auto${NC}          → Smart routing (default)"
    echo -e "    💻 auto/coding  → Quality-first for code"
    echo -e "    ⚡ auto/fast    → Lowest latency"
    echo -e "    💰 auto/cheap   → Cheapest per token"
    echo -e "    🆓 auto/free    → Only free providers"
    echo -e "    ⭐ auto/best-free → Best among free"
    echo -e "    🧠 auto/reasoning → Deep thinking"
    echo -e "    👁️ auto/vision  → Image + text"
    echo ""
    echo -e "  ${DIM}Cambiar modelo: /model <modelo>${NC}"
else
    echo -e "  ${BOLD}Modelos Zen Free (sin OmniRoute):${NC}"
    echo -e "    🧠 MiMo-V2.5 Free · Big Pickle · Hy3 Free"
    echo -e "    🧠 Nemotron Ultra · Nemotron Lightning · GLM-5"
fi
echo ""

# ---- Launch ----
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  Iniciando PR3T0R1AGENT...${NC}"
if [ "$OMNI_ACTIVE" = true ]; then
    echo -e "${GREEN}  OmniRoute: ACTIVE → modelo auto (smart routing habilitado)${NC}"
else
    echo -e "${YELLOW}  OmniRoute: STANDBY → usando Zen Free models directamente${NC}"
fi
echo -e "${CYAN}  Comandos: /models · /theme · @pentester · @forense · @hunt${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo ""

cd "$PROJECT_DIR"

if [ $# -gt 0 ]; then
    exec opencode run "$@"
else
    exec opencode
fi
