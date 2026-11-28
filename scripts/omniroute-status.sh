#!/bin/bash
# ============================================================
# PR3T0R1AGENT - OmniRoute Status Monitor
# by P4IM0N - Real-time model routing indicator
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
DIM='\033[2m'
BLINK='\033[5m'
NC='\033[0m'
BOLD='\033[1m'

OMNIROUTE_PORT=20128
OMNIROUTE_URL="http://localhost:${OMNIROUTE_PORT}"

# ---- Colores por estado ----
status_color() {
    case "$1" in
        "active") echo -e "${GREEN}●${NC}" ;;
        "inactive") echo -e "${RED}●${NC}" ;;
        "starting") echo -e "${YELLOW}●${NC}" ;;
        *) echo -e "${DIM}○${NC}" ;;
    esac
}

# ---- Verificar estado de OmniRoute ----
# IMPORTANTE: /v1/models SIEMPRE requiere auth aunque REQUIRE_API_KEY=false
# pero /v1/chat/completions SÍ funciona sin auth
check_omniroute() {
    local response
    response=$(curl -s --max-time 10 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null)
    echo "$response" | grep -q '"choices"' 2>/dev/null
}

# ---- Obtener modelos disponibles ----
get_models() {
    curl -s --max-time 5 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    models = d.get('data', [])
    auto = [m['id'] for m in models if m['id'].startswith('auto/')]
    free = [m['id'] for m in models if 'free' in m['id'].lower() or m['id'].startswith('oc/')]
    print(f'AUTO:{len(auto)}')
    for m in auto[:8]:
        print(f'  {m}')
    if len(auto) > 8:
        print(f'  +{len(auto)-8} más')
    print(f'FREE:{len(free)}')
    for m in free[:5]:
        print(f'  {m}')
    print(f'TOTAL:{len(models)}')
except:
    print('ERROR:0')
" 2>/dev/null
}

# ---- Test routing con un prompt corto ----
test_routing() {
    local model="${1:-auto}"
    local start_time=$(date +%s%N)
    
    RESPONSE=$(curl -s --max-time 15 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d "{\"model\":\"${model}\",\"messages\":[{\"role\":\"user\",\"content\":\"ping\"}],\"max_tokens\":5}" 2>/dev/null)
    
    local end_time=$(date +%s%N)
    local latency=$(( (end_time - start_time) / 1000000 ))
    
    if echo "$RESPONSE" | grep -q "choices"; then
        local used_model=$(echo "$RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('model','?'))" 2>/dev/null)
        echo -e "${GREEN}✅${NC} ${BOLD}${used_model}${NC} ${DIM}(${latency}ms)${NC}"
        return 0
    else
        echo -e "${RED}❌${NC} Error de routing"
        return 1
    fi
}

# ---- Dashboard principal ----
show_dashboard() {
    clear
    echo ""
    echo -e "${CYAN}${BOLD}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}${BOLD}║        PR3T0R1AGENT · OmniRoute Status Monitor             ║${NC}"
    echo -e "${CYAN}${BOLD}║        by P4IM0N · Real-time Model Routing                 ║${NC}"
    echo -e "${CYAN}${BOLD}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # ---- Estado del Gateway ----
    echo -e "${WHITE}${BOLD}  🌐 GATEWAY STATUS${NC}"
    echo -e "  ─────────────────────────────────────────────"
    
    if check_omniroute; then
        echo -e "  $(status_color active) ${GREEN}OmniRoute Gateway${NC}    ${DIM}→ ${OMNIROUTE_URL}${NC}"
        
        # Obtener info del contenedor Docker
        if command -v docker &> /dev/null && docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
            local uptime=$(docker ps --format '{{.Status}}' --filter "name=omniroute" 2>/dev/null | sed 's/Up //' | sed 's/ago.*//')
            echo -e "  ${DIM}   Docker: running${NC} ${DIM}(${uptime}uptime)${NC}"
        fi
    else
        echo -e "  $(status_color inactive) ${RED}OmniRoute Gateway${NC}    ${DIM}→ offline${NC}"
        echo -e "  ${YELLOW}   Usa: ./scripts/omniroute-setup.sh start${NC}"
    fi
    
    echo ""
    
    # ---- Modelos Auto-Combo ----
    echo -e "${WHITE}${BOLD}  🤖 AUTO-COMBO MODELS (Smart Routing)${NC}"
    echo -e "  ─────────────────────────────────────────────"
    
    local auto_models=(
        "auto|🎯 Default|Smart routing 15-factores"
        "auto/coding|💻 Coding|Quality-first for code"
        "auto/fast|⚡ Fast|Lowest latency"
        "auto/cheap|💰 Cheap|Cheapest per token"
        "auto/smart|🔭 Smart|Quality + exploration"
        "auto/free|🆓 Free|Only free providers"
        "auto/best-free|⭐ Best Free|Best among free"
        "auto/reasoning|🧠 Reasoning|Deep thinking"
        "auto/vision|👁️ Vision|Image + text"
        "auto/gemini|💎 Gemini|Google models"
        "auto/llama|🦙 Llama|Meta models"
        "auto/glm|🔮 GLM|Z.AI models"
    )
    
    for entry in "${auto_models[@]}"; do
        IFS='|' read -r model icon label desc <<< "$entry"
        local default_mark=""
        [ "$model" = "auto" ] && default_mark=" ${YELLOW}(default)${NC}"
        echo -e "  ${GREEN}●${NC} ${icon} ${BOLD}${model}${NC}${default_mark} ${DIM}— ${label}: ${desc}${NC}"
    done
    
    echo ""
    
    # ---- Test rápido de routing ----
    echo -e "${WHITE}${BOLD}  🧪 ROUTING TEST (último test)${NC}"
    echo -e "  ─────────────────────────────────────────────"
    
    if check_omniroute; then
        echo -ne "  "
        test_routing "auto"
    else
        echo -e "  ${RED}Gateway offline — no disponible${NC}"
    fi
    
    echo ""
    
    # ---- Modelos Zen Free (fallback) ----
    echo -e "${WHITE}${BOLD}  🧠 ZEN FREE MODELS (Fallback directo)${NC}"
    echo -e "  ─────────────────────────────────────────────"
    echo -e "  ${DIM}opencode/mimo-v2.5-free     ← General${NC}"
    echo -e "  ${DIM}opencode/big-pickle         ← Creative${NC}"
    echo -e "  ${DIM}opencode/hy3-free           ← Rápido${NC}"
    echo -e "  ${DIM}opencode/glm-5              ← Análisis${NC}"
    echo -e "  ${DIM}opencode/nemotron-3-ultra   ← Ultra${NC}"
    
    echo ""
    
    # ---- Comandos ----
    echo -e "${WHITE}${BOLD}  📋 COMANDOS RÁPIDOS${NC}"
    echo -e "  ─────────────────────────────────────────────"
    echo -e "  ${CYAN}pr3t0r1agent${NC}                    Iniciar con OmniRoute auto"
    echo -e "  ${CYAN}pr3t0r1agent -m auto/coding${NC}    Modelo específico"
    echo -e "  ${CYAN}./scripts/omniroute-status.sh${NC}   Este monitor"
    echo -e "  ${CYAN}./scripts/omniroute-status.sh test${NC}  Test routing"
    echo -e "  ${CYAN}http://localhost:20128/dashboard${NC}  Dashboard web"
    
    echo ""
    echo -e "${DIM}  Actualizado: $(date '+%H:%M:%S') · Ctrl+C para salir${NC}"
    echo ""
}

# ---- Modo test rápido ----
test_mode() {
    echo -e "${CYAN}${BOLD}  🧪 OmniRoute Routing Test${NC}"
    echo -e "  ═══════════════════════════════"
    echo ""
    
    if ! check_omniroute; then
        echo -e "  ${RED}❌ OmniRoute Gateway offline${NC}"
        exit 1
    fi
    
    echo -e "  ${GREEN}✅ Gateway activo${NC}"
    echo ""
    
    echo -e "  ${WHITE}Test 1: auto (default)${NC}"
    echo -ne "  "
    test_routing "auto"
    echo ""
    
    echo -e "  ${WHITE}Test 2: auto/coding${NC}"
    echo -ne "  "
    test_routing "auto/coding"
    echo ""
    
    echo -e "  ${WHITE}Test 3: auto/fast${NC}"
    echo -ne "  "
    test_routing "auto/fast"
    echo ""
    
    echo -e "  ${WHITE}Test 4: auto/cheap${NC}"
    echo -ne "  "
    test_routing "auto/cheap"
    echo ""
    
    echo -e "  ${WHITE}Test 5: auto/best-free${NC}"
    echo -ne "  "
    test_routing "auto/best-free"
    echo ""
    
    echo -e "${GREEN}  ✅ Todos los tests completados${NC}"
}

# ---- Modo watch (actualización continua) ----
watch_mode() {
    while true; do
        show_dashboard
        sleep 10
    done
}

# ---- Main ----
case "${1:-}" in
    test)
        test_mode
        ;;
    watch|live)
        watch_mode
        ;;
    *)
        show_dashboard
        ;;
esac
