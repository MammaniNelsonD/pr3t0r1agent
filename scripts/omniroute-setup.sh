#!/bin/bash
# ============================================================
# PR3T0R1AGENT - OmniRoute Setup & Manager
# by P4IM0N - Security Research Lab Platform
# Integrates OmniRoute AI Gateway (351 providers, 90+ free)
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
OMNIROUTE_PORT=20128
OMNIROUTE_URL="http://localhost:${OMNIROUTE_PORT}"

# ============================================================
# REAL health check: /v1/chat/completions (NOT /v1/models!)
# /v1/models ALWAYS requires auth even with REQUIRE_API_KEY=false
# /v1/chat/completions works without auth when REQUIRE_API_KEY=false
# ============================================================
check_omniroute_alive() {
    local response
    response=$(curl -s --max-time 15 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null)
    echo "$response" | grep -q '"choices"' 2>/dev/null
}

get_active_model() {
    local response
    response=$(curl -s --max-time 15 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null)
    echo "$response" | python3 -c "import sys,json; print(json.load(sys.stdin).get('model','auto'))" 2>/dev/null || echo "auto"
}

# Wait for OmniRoute to be ready
wait_for_omniroute() {
    local max_wait=${1:-90}
    local elapsed=0
    local interval=3
    echo -e "    ${CYAN}Waiting for OmniRoute to respond (max ${max_wait}s)...${NC}"
    while [ "$elapsed" -lt "$max_wait" ]; do
        if check_omniroute_alive; then
            local model
            model=$(get_active_model)
            echo -e "    ${GREEN}    [✓] OmniRoute responded in ${elapsed}s (model: ${model})${NC}"
            return 0
        fi
        sleep "$interval"
        elapsed=$((elapsed + interval))
        echo -ne "    ${CYAN}    ... ${elapsed}s${NC}\r"
    done
    echo -e "    ${RED}    [✗] OmniRoute did not respond in ${max_wait}s${NC}"
    return 1
}

# ---- Install OmniRoute ----
install_omniroute() {
    echo -e "${YELLOW}[*] Installing OmniRoute AI Gateway...${NC}"

    # Method 1: Docker (preferred)
    if command -v docker &> /dev/null; then
        # Ensure Docker daemon is running
        if ! docker info &> /dev/null 2>&1; then
            echo -e "    ${YELLOW}Docker daemon not running, starting it...${NC}"
            if command -v systemctl &> /dev/null; then
                systemctl start docker 2>/dev/null || sudo systemctl start docker 2>/dev/null
            elif command -v service &> /dev/null; then
                service docker start 2>/dev/null || sudo service docker start 2>/dev/null
            fi
            sleep 5
        fi
        
        if docker info &> /dev/null 2>&1; then
            if docker ps -a --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
                echo -e "${GREEN}[✓] OmniRoute Docker container already exists${NC}"
                if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
                    docker start omniroute 2>/dev/null
                    sleep 10
                fi
                if check_omniroute_alive; then
                    echo -e "${GREEN}[✓] OmniRoute Docker is ACTIVE${NC}"
                    return 0
                else
                    echo -e "${YELLOW}    Container exists but not responding, restarting...${NC}"
                    docker restart omniroute 2>/dev/null
                    wait_for_omniroute 60 && return 0
                fi
            fi

            echo -e "${YELLOW}    Downloading OmniRoute Docker image (~600MB)...${NC}"
            local pull_ok=false
            for attempt in 1 2 3; do
                echo -e "    ${CYAN}    Attempt ${attempt}/3...${NC}"
                if docker pull diegosouzapw/omniroute:latest 2>&1 | tail -2; then
                    pull_ok=true
                    break
                fi
                echo -e "    ${YELLOW}    [!] Pull failed, retrying in 5s...${NC}"
                sleep 5
            done

            if [ "$pull_ok" = true ]; then
                echo -e "    ${CYAN}    Creating OmniRoute container...${NC}"
                docker run -d --name omniroute --restart unless-stopped --stop-timeout 40 \
                    -p 127.0.0.1:20128:20128 \
                    -v omniroute-data:/app/data \
                    -e OMNIROUTE_MEMORY_MB=2048 \
                    -e REQUIRE_API_KEY=false \
                    diegosouzapw/omniroute:latest 2>&1 | tail -3

                wait_for_omniroute 90
                return $?
            else
                echo -e "    ${YELLOW}[!] Docker pull failed 3 times, trying npm...${NC}"
            fi
        else
            echo -e "    ${YELLOW}[!] Could not start Docker daemon${NC}"
        fi
    fi

    # Method 2: npm global (fallback)
    echo -e "    ${CYAN}Installing OmniRoute via npm...${NC}"
    if command -v npm &> /dev/null; then
        npm install -g omniroute 2>&1 | tail -5
        if command -v omniroute &> /dev/null; then
            echo -e "${GREEN}[✓] OmniRoute npm installed: $(omniroute --version 2>/dev/null || echo 'N/A')${NC}"
            echo -e "    ${CYAN}    Starting OmniRoute...${NC}"
            nohup omniroute > /tmp/omniroute.log 2>&1 &
            wait_for_omniroute 60
            return $?
        fi
    fi

    echo -e "${RED}[✗] Could not install OmniRoute${NC}"
    echo -e "${YELLOW}    Install Docker or run: npm install -g omniroute${NC}"
    return 1
}

# ---- Start OmniRoute ----
start_omniroute() {
    echo -e "${YELLOW}[*] Starting OmniRoute Gateway...${NC}"

    # Check if already running (REAL check)
    if check_omniroute_alive; then
        local model
        model=$(get_active_model)
        echo -e "${GREEN}[✓] OmniRoute already running on ${OMNIROUTE_URL} (model: ${model})${NC}"
        return 0
    fi

    # Method 1: Docker
    if command -v docker &> /dev/null; then
        # Ensure Docker is running
        if ! docker info &> /dev/null 2>&1; then
            echo -e "    ${YELLOW}Starting Docker daemon...${NC}"
            if command -v systemctl &> /dev/null; then
                systemctl start docker 2>/dev/null || sudo systemctl start docker 2>/dev/null
            elif command -v service &> /dev/null; then
                service docker start 2>/dev/null || sudo service docker start 2>/dev/null
            fi
            sleep 5
        fi
        
        if docker info &> /dev/null 2>&1 && docker ps -a --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
            if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
                docker start omniroute 2>/dev/null
            fi
            echo -e "    ${YELLOW}Waiting for OmniRoute Docker...${NC}"
            wait_for_omniroute 90
            return $?
        fi
    fi

    # Method 2: npm
    if command -v omniroute &> /dev/null; then
        nohup omniroute > /tmp/omniroute.log 2>&1 &
        echo -e "    ${YELLOW}Waiting for OmniRoute npm...${NC}"
        wait_for_omniroute 60
        return $?
    fi

    echo -e "${RED}[✗] OmniRoute not installed. Run: $0 install${NC}"
    return 1
}

# ---- Stop OmniRoute ----
stop_omniroute() {
    echo -e "${YELLOW}[*] Stopping OmniRoute...${NC}"
    if command -v docker &> /dev/null && docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
        docker stop omniroute 2>/dev/null
        echo -e "${GREEN}[✓] OmniRoute Docker stopped${NC}"
    fi
    pkill -f "omniroute" 2>/dev/null
    echo -e "${GREEN}[✓] OmniRoute stopped${NC}"
}

# ---- Status ----
status_omniroute() {
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}  OmniRoute AI Gateway - Status${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    # Check installation
    local installed=false
    if command -v docker &> /dev/null && docker ps -a --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
        echo -e "${GREEN}[✓] OmniRoute Docker installed${NC}"
        installed=true
    fi
    if command -v omniroute &> /dev/null; then
        echo -e "${GREEN}[✓] OmniRoute npm installed: $(omniroute --version 2>/dev/null || echo 'N/A')${NC}"
        installed=true
    fi
    if [ "$installed" = false ]; then
        echo -e "${RED}[✗] OmniRoute NOT installed${NC}"
        echo -e "${YELLOW}    Install with: ./scripts/omniroute-setup.sh install${NC}"
        return 1
    fi

    # Check if running (REAL check)
    if check_omniroute_alive; then
        local model
        model=$(get_active_model)
        echo -e "${GREEN}[✓] Gateway ACTIVE on ${OMNIROUTE_URL}${NC}"
        echo -e "${GREEN}[✓] Current model: ${model}${NC}"
    else
        echo -e "${RED}[✗] Gateway NOT responding${NC}"
        echo -e "${YELLOW}    Start with: ./scripts/omniroute-setup.sh start${NC}"
    fi

    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
}

# ---- Dashboard ----
open_dashboard() {
    echo -e "${CYAN}OmniRoute Dashboard: ${OMNIROUTE_URL}/dashboard${NC}"
    echo -e "${YELLOW}To connect free providers:${NC}"
    echo "  1. Open ${OMNIROUTE_URL}/dashboard"
    echo "  2. Go to Providers"
    echo "  3. Connect free providers (OpenCode Zen, Kiro AI, etc.)"
    echo "  4. The 'auto' model will use connected providers automatically"
}

# ---- List free providers ----
list_free_providers() {
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}  OmniRoute - Free Providers (90+)${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${GREEN}FREE FOREVER providers:${NC}"
    echo ""
    echo "  🟢 OpenCode Zen     → DeepSeek V4, Nemotron 3 (no token cap)"
    echo "  🟢 Kilo Code        → Auto-router, Tencent Hy3"
    echo "  🟢 Requesty         → GPT-OSS 120B, Nemotron"
    echo "  🟢 SiliconFlow      → DeepSeek V3.2 / R1"
    echo "  🟢 Z.AI GLM         → GLM-4.7 / 4.5-Flash"
    echo "  🟢 Baidu ERNIE      → ERNIE 4.0"
    echo "  🟢 Qoder AI         → Qwen3-Max, Kimi-K2"
    echo "  🟢 Pollinations     → GPT, Llama, Claude"
    echo "  🟢 Cloudflare AI    → 50+ models"
    echo "  🟢 NVIDIA NIM       → GLM, MiniMax"
    echo "  🟢 Cerebras         → GLM 4.7, GPT-OSS"
    echo "  🟢 Groq             → Llama, Mixtral"
    echo ""
    echo -e "${YELLOW}Total: ~1.51B tokens/month FREE${NC}"
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
}

# ---- Help ----
show_help() {
    echo -e "${MAGENTA}PR3T0R1AGENT - OmniRoute Manager${NC}"
    echo ""
    echo "Usage: $0 <command>"
    echo ""
    echo "Commands:"
    echo "  install     Install OmniRoute AI Gateway"
    echo "  start       Start OmniRoute Gateway"
    echo "  stop        Stop OmniRoute Gateway"
    echo "  status      Show OmniRoute status"
    echo "  dashboard   Open web dashboard"
    echo "  providers   List free providers"
    echo "  help        Show this help"
}

# ---- Main ----
case "${1:-help}" in
    install)  install_omniroute ;;
    start)    start_omniroute ;;
    stop)     stop_omniroute ;;
    status)   status_omniroute ;;
    dashboard) open_dashboard ;;
    providers) list_free_providers ;;
    help|-h|--help) show_help ;;
    *)        echo -e "${RED}Unknown command: $1${NC}"; show_help ;;
esac
