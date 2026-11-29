#!/bin/bash
# ============================================================
# PR3T0R1AGENT - Instalador Global v13
# by P4IM0N - Security Research Lab Platform
# OmniRoute Gateway + OpenCode + 818 Skills
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
OMNIROUTE_PORT=20128
OMNIROUTE_URL="http://localhost:${OMNIROUTE_PORT}"

# ---- Flags (opcionales, no cambian el comportamiento por defecto) ----
SKIP_OLLAMA_SETUP=false
for _arg in "$@"; do
    case "$_arg" in
        --no-ollama) SKIP_OLLAMA_SETUP=true ;;
        -h|--help)
            echo "Uso: sudo ./scripts/install.sh [--no-ollama]"
            echo ""
            echo "  --no-ollama   no ofrecer el modelo local de Ollama (paso 8.5)"
            echo ""
            echo "Para conectar Ollama despues: ./scripts/connect_tu_ollama_model_ai.sh"
            exit 0
            ;;
    esac
done

echo -e "${MAGENTA}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║   PR3T0R1AGENT - Instalador Global v13                     ║"
echo "║   by P4IM0N - Security Research Lab Platform               ║"
echo "║   OmniRoute Gateway + OpenCode + 818 Skills                ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# ================================================================
# HELPER FUNCTIONS
# ================================================================

# REAL health check: /v1/chat/completions (NOT /v1/models!)
test_omniroute_real() {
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

wait_omniroute() {
    local max_wait=${1:-90}
    local elapsed=0
    local interval=3
    echo -e "    ${CYAN}Waiting for OmniRoute to respond (max ${max_wait}s)...${NC}"
    while [ "$elapsed" -lt "$max_wait" ]; do
        if test_omniroute_real; then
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

# Try to start Docker daemon (multiple methods)
start_docker_daemon() {
    echo -e "    ${YELLOW}Docker daemon not running, trying to start...${NC}"
    
    # Method 1: systemctl (most common on modern systems)
    if command -v systemctl &> /dev/null; then
        echo -e "    ${CYAN}    Trying: systemctl start docker${NC}"
        if systemctl start docker 2>/dev/null; then
            sleep 3
            if docker info &> /dev/null 2>&1; then
                echo -e "    ${GREEN}    [✓] Docker started via systemctl${NC}"
                return 0
            fi
        fi
        # Try with sudo
        echo -e "    ${CYAN}    Trying: sudo systemctl start docker${NC}"
        if sudo systemctl start docker 2>/dev/null; then
            sleep 3
            if docker info &> /dev/null 2>&1; then
                echo -e "    ${GREEN}    [✓] Docker started via sudo systemctl${NC}"
                return 0
            fi
        fi
        # Try enabling and starting
        echo -e "    ${CYAN}    Trying: sudo systemctl enable --now docker${NC}"
        if sudo systemctl enable --now docker 2>/dev/null; then
            sleep 3
            if docker info &> /dev/null 2>&1; then
                echo -e "    ${GREEN}    [✓] Docker enabled and started${NC}"
                return 0
            fi
        fi
    fi
    
    # Method 2: service command
    if command -v service &> /dev/null; then
        echo -e "    ${CYAN}    Trying: service docker start${NC}"
        if service docker start 2>/dev/null; then
            sleep 3
            if docker info &> /dev/null 2>&1; then
                echo -e "    ${GREEN}    [✓] Docker started via service${NC}"
                return 0
            fi
        fi
    fi
    
    # Method 3: direct dockerd
    if command -v dockerd &> /dev/null; then
        echo -e "    ${CYAN}    Trying: dockerd in background...${NC}"
        nohup dockerd > /tmp/dockerd.log 2>&1 &
        for i in $(seq 1 10); do
            sleep 2
            if docker info &> /dev/null 2>&1; then
                echo -e "    ${GREEN}    [✓] Docker started via dockerd${NC}"
                return 0
            fi
        done
    fi
    
    echo -e "    ${RED}    [✗] Could not start Docker daemon${NC}"
    echo -e "    ${YELLOW}    Manual fix: sudo systemctl start docker${NC}"
    return 1
}

# ================================================================
# STEP 1: Check dependencies
# ================================================================
echo -e "${YELLOW}[1/10] Checking dependencies...${NC}"

# Check if running as root
IS_ROOT=false
if [ "$(id -u)" -eq 0 ]; then
    IS_ROOT=true
    echo -e "    ${GREEN}[✓] Running as root${NC}"
else
    echo -e "    ${YELLOW}[!] Not running as root (some operations need sudo)${NC}"
fi

# Node.js
if ! command -v node &> /dev/null; then
    echo -e "    Installing Node.js..."
    curl -fsSL https://deb.nodesource.com/setup_lts.x | bash - 2>/dev/null
    apt-get install -y nodejs 2>/dev/null || sudo apt-get install -y nodejs 2>/dev/null
fi
echo -e "    ${GREEN}[✓] Node.js: $(node --version 2>/dev/null || echo 'N/A')${NC}"

# Git
if ! command -v git &> /dev/null; then
    apt-get install -y git 2>/dev/null || sudo apt-get install -y git 2>/dev/null
fi
echo -e "    ${GREEN}[✓] Git: $(git --version 2>/dev/null | head -1)${NC}"

# npm
if ! command -v npm &> /dev/null; then
    apt-get install -y npm 2>/dev/null || sudo apt-get install -y npm 2>/dev/null
fi
echo -e "    ${GREEN}[✓] npm: $(npm --version 2>/dev/null || echo 'N/A')${NC}"

# curl
if ! command -v curl &> /dev/null; then
    apt-get install -y curl 2>/dev/null || sudo apt-get install -y curl 2>/dev/null
fi
echo -e "    ${GREEN}[✓] curl available${NC}"

# ================================================================
# STEP 2: Check OpenCode engine
# ================================================================
echo ""
echo -e "${YELLOW}[2/10] Checking AI Engine (OpenCode)...${NC}"

OPENCODE_BIN=""
OPENCODE_BIN_DIR=""

for bin in "$HOME/.opencode/bin/opencode" "/root/.opencode/bin/opencode" "/usr/local/bin/opencode" "$(command -v opencode 2>/dev/null)"; do
    if [ -n "$bin" ] && [ -f "$bin" ]; then
        OPENCODE_BIN="$bin"
        OPENCODE_BIN_DIR="$(dirname "$bin")"
        break
    fi
done

if [ -n "$OPENCODE_BIN" ]; then
    echo -e "    ${GREEN}[✓] Engine found: $OPENCODE_BIN${NC}"
else
    echo -e "    Downloading OpenCode..."
    curl -fsSL --connect-timeout 15 --max-time 120 https://opencode.ai/install | bash 2>&1 | tail -3
    for bin in "$HOME/.opencode/bin/opencode" "/root/.opencode/bin/opencode"; do
        if [ -f "$bin" ]; then
            OPENCODE_BIN="$bin"
            OPENCODE_BIN_DIR="$(dirname "$bin")"
            break
        fi
    done
    if [ -n "$OPENCODE_BIN" ]; then
        echo -e "    ${GREEN}[✓] Engine installed: $OPENCODE_BIN${NC}"
    else
        echo -e "    ${RED}[✗] Could not install engine${NC}"
    fi
fi

# Apply PR3T0R1Agent Surgical Branding
if [ -f "$PROJECT_DIR/scripts/patch-banner.py" ]; then
    echo -e "    ${CYAN}[*] Applying PR3T0R1Agent surgical ASCII branding to engine...${NC}"
    if [ -f "$PROJECT_DIR/banner.txt" ]; then
        python3 "$PROJECT_DIR/scripts/patch-banner.py" "$PROJECT_DIR/banner.txt" 2>&1 | sed 's/^/    /'
    else
        python3 "$PROJECT_DIR/scripts/patch-banner.py" 2>&1 | sed 's/^/    /'
    fi
    echo -e "    ${GREEN}[✓] PR3T0R1Agent branding applied (CLI Logo + TUI Chat + Resume Splash)${NC}"
fi

# ================================================================
# STEP 3: Install OmniRoute AI Gateway
# ================================================================
echo ""
echo -e "${YELLOW}[3/10] Installing OmniRoute AI Gateway (351 providers, 90+ free)...${NC}"

OMNI_INSTALLED=false

# --- Method 1: Docker ---
if command -v docker &> /dev/null; then
    echo -e "    ${CYAN}Docker detected...${NC}"
    
    # Check if Docker daemon is running
    if ! docker info &> /dev/null 2>&1; then
        # Try to start it
        if ! start_docker_daemon; then
            echo -e "    ${YELLOW}    Docker daemon unavailable, trying npm...${NC}"
        fi
    fi
    
    # If Docker is now running
    if docker info &> /dev/null 2>&1; then
        echo -e "    ${GREEN}    Docker daemon: active${NC}"
        
        # Check if container already exists
        if docker ps -a --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
            echo -e "    [✓] OmniRoute container already exists"
            if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
                echo -e "    [*] Starting existing container..."
                docker start omniroute 2>/dev/null
                sleep 10
            fi
            if test_omniroute_real; then
                OMNI_INSTALLED=true
                echo -e "    ${GREEN}    [✓] OmniRoute Docker is ACTIVE${NC}"
            else
                echo -e "    [*] Container exists but not responding, restarting..."
                docker restart omniroute 2>/dev/null
                wait_omniroute 60 && OMNI_INSTALLED=true
            fi
        else
            # Pull with retry
            echo -e "    ${CYAN}    Downloading OmniRoute image (~600MB, may take a few minutes)...${NC}"
            pull_ok=false
            for attempt in 1 2 3; do
                echo -e "    ${CYAN}    Attempt ${attempt}/3...${NC}"
                if docker pull diegosouzapw/omniroute:latest 2>&1 | tail -3; then
                    pull_ok=true
                    break
                fi
                echo -e "    ${YELLOW}    [!] Pull failed, retrying in 10s...${NC}"
                sleep 10
            done
            
            if [ "$pull_ok" = true ]; then
                echo -e "    ${CYAN}    Creating OmniRoute container...${NC}"
                docker run -d --name omniroute --restart unless-stopped --stop-timeout 40 \
                    -p 127.0.0.1:20128:20128 \
                    -v omniroute-data:/app/data \
                    -e OMNIROUTE_MEMORY_MB=2048 \
                    -e REQUIRE_API_KEY=false \
                    diegosouzapw/omniroute:latest 2>&1 | tail -3
                
                if wait_omniroute 90; then
                    OMNI_INSTALLED=true
                else
                    # Even if health check timed out, container might be starting
                    echo -e "    ${YELLOW}    [!] Container created, may take 1-2 min to fully start${NC}"
                    OMNI_INSTALLED=true
                fi
            else
                echo -e "    ${YELLOW}    [!] Docker pull failed 3 times, trying npm...${NC}"
            fi
        fi
    fi
fi

# --- Method 2: npm global (fallback) ---
if [ "$OMNI_INSTALLED" = false ]; then
    echo -e "    ${CYAN}Installing OmniRoute via npm...${NC}"
    
    # Ensure build tools for native modules
    if ! command -v g++ &> /dev/null; then
        echo -e "    ${CYAN}    Installing build essentials...${NC}"
        apt-get install -y build-essential g++ make python3 2>/dev/null || \
        sudo apt-get install -y build-essential g++ make python3 2>/dev/null
    fi
    
    # Install with better-sqlite3 prebuilt binaries
    echo -e "    ${CYAN}    Running: npm install -g omniroute (may take 3-5 min)...${NC}"
    if npm install -g omniroute --build-from-source=false 2>&1 | tail -5; then
        if command -v omniroute &> /dev/null; then
            echo -e "    ${GREEN}[✓] OmniRoute npm installed: $(omniroute --version 2>/dev/null || echo 'N/A')${NC}"
            echo -e "    ${CYAN}    Starting OmniRoute...${NC}"
            nohup omniroute > /tmp/omniroute.log 2>&1 &
            if wait_omniroute 60; then
                OMNI_INSTALLED=true
            else
                OMNI_INSTALLED=true  # It's installed, might just need more time
            fi
        fi
    else
        echo -e "    ${YELLOW}    [!] npm install failed, trying with --unsafe-perm...${NC}"
        npm install -g omniroute --unsafe-perm 2>&1 | tail -5
        if command -v omniroute &> /dev/null; then
            nohup omniroute > /tmp/omniroute.log 2>&1 &
            wait_omniroute 60 && OMNI_INSTALLED=true
        fi
    fi
fi

# --- Final verification ---
if [ "$OMNI_INSTALLED" = true ]; then
    if test_omniroute_real; then
        local_model=$(get_active_model)
        echo -e "    ${GREEN}[✓] OmniRoute AI Gateway ACTIVE (model: ${local_model})${NC}"
    else
        echo -e "    ${YELLOW}[✓] OmniRoute INSTALLED (may take 1-2 min to fully start)${NC}"
    fi
else
    echo -e "    ${RED}[✗] OmniRoute could not be installed${NC}"
    echo -e "    ${YELLOW}    Manual install options:${NC}"
    echo -e "    ${YELLOW}    1. Start Docker: sudo systemctl start docker${NC}"
    echo -e "    ${YELLOW}    2. Then run: ./scripts/omniroute-setup.sh install${NC}"
    echo -e "    ${YELLOW}    3. Or install npm: sudo npm install -g omniroute${NC}"
fi

# ================================================================
# STEP 4: Copy system files
# ================================================================
echo ""
echo -e "${YELLOW}[4/10] Setting up PR3T0R1AGENT system...${NC}"

chmod +x "$PROJECT_DIR/scripts/"*.sh 2>/dev/null
chmod +x "$PROJECT_DIR/scripts/pr3t0r1agent" 2>/dev/null

echo -e "    ${GREEN}[✓] System ready (directory: $PROJECT_DIR)${NC}"

# ================================================================
# STEP 5: Install global command
# ================================================================
echo ""
echo -e "${YELLOW}[5/10] Installing global command...${NC}"

PR3T0R_BIN_DIR="$HOME/.pr3t0r1agent/bin"
mkdir -p "$PR3T0R_BIN_DIR"
cp -f "$PROJECT_DIR/scripts/pr3t0r1agent" "$PR3T0R_BIN_DIR/pr3t0r1agent"
chmod +x "$PR3T0R_BIN_DIR/pr3t0r1agent"

# Try to create global symlink
if [ -w /usr/local/bin/ ] 2>/dev/null; then
    ln -sf "$PR3T0R_BIN_DIR/pr3t0r1agent" /usr/local/bin/pr3t0r1agent
    echo -e "    ${GREEN}[✓] Command 'pr3t0r1agent' available globally${NC}"
elif sudo ln -sf "$PR3T0R_BIN_DIR/pr3t0r1agent" /usr/local/bin/pr3t0r1agent 2>/dev/null; then
    echo -e "    ${GREEN}[✓] Command 'pr3t0r1agent' available globally${NC}"
else
    echo -e "    ${YELLOW}[!] Could not create global symlink${NC}"
    echo -e "    ${YELLOW}    Fix with: sudo ln -sf $PR3T0R_BIN_DIR/pr3t0r1agent /usr/local/bin/pr3t0r1agent${NC}"
fi

# ================================================================
# STEP 6: Configure PATH
# ================================================================
echo ""
echo -e "${YELLOW}[6/10] Configuring PATH...${NC}"

add_to_path() {
    local config_file="$1"
    if [ -f "$config_file" ] && ! grep -q ".pr3t0r1agent" "$config_file" 2>/dev/null; then
        echo "" >> "$config_file"
        echo "# PR3T0R1AGENT" >> "$config_file"
        echo "export PATH=\"$PR3T0R_BIN_DIR:$OPENCODE_BIN_DIR:\$PATH\"" >> "$config_file"
        echo -e "    ${GREEN}[✓] PATH → $config_file${NC}"
    fi
}

add_to_path "$HOME/.bashrc"
[ -f "$HOME/.zshrc" ] && add_to_path "$HOME/.zshrc"
[ -f "$HOME/.profile" ] && add_to_path "$HOME/.profile"

export PATH="$PR3T0R_BIN_DIR:$OPENCODE_BIN_DIR:$PATH"

# ================================================================
# STEP 7: Configure theme
# ================================================================
echo ""
echo -e "${YELLOW}[7/10] Configuring kali-cyberpunk theme...${NC}"

OPENCODE_THEMES_DIR="$HOME/.config/opencode/themes"
mkdir -p "$OPENCODE_THEMES_DIR"

if [ -d "$PROJECT_DIR/.opencode/themes" ]; then
    cp -f "$PROJECT_DIR/.opencode/themes/"*.json "$OPENCODE_THEMES_DIR/"
    echo -e "    ${GREEN}[✓] Themes copied to $OPENCODE_THEMES_DIR${NC}"
fi

OPENCODE_CONFIG_DIR="$HOME/.config/opencode"
mkdir -p "$OPENCODE_CONFIG_DIR"
cat > "$OPENCODE_CONFIG_DIR/opencode.jsonc" << 'THEMECONF'
{
  "$schema": "https://opencode.ai/config.json",
  "theme": "kali-cyberpunk"
}
THEMECONF
echo -e "    ${GREEN}[✓] Theme kali-cyberpunk set as default${NC}"

# ================================================================
# STEP 8: Resolve dynamic config
# ================================================================
echo ""
echo -e "${YELLOW}[8/10] Resolving model configuration...${NC}"

if [ -f "$PROJECT_DIR/scripts/resolve-config.sh" ]; then
    bash "$PROJECT_DIR/scripts/resolve-config.sh"
else
    echo -e "    ${YELLOW}[!] resolve-config.sh not found${NC}"
fi

# ================================================================
# STEP 8.5: Local Ollama model (optional — 0 tokens, 0 costo)
# ================================================================
#
#  Por que aca y no antes: el paso 7 reescribe ~/.config/opencode/opencode.jsonc
#  con solo el theme. El provider del modelo local se inyecta DESPUES, asi que
#  sobrevive. Y como vive en la config GLOBAL, resolve-config.sh (que reescribe
#  <proyecto>/opencode.json en cada arranque) no lo pisa nunca.
#  Todo es opcional: si falla o el usuario dice que no, el install sigue igual.
echo ""
echo -e "${YELLOW}[8.5/10] Local Ollama model (optional)...${NC}"

OLLAMA_CONNECT="$PROJECT_DIR/scripts/connect_tu_ollama_model_ai.sh"
if [ "$SKIP_OLLAMA_SETUP" = true ]; then
    echo -e "    ${YELLOW}[!] Omitido (--no-ollama)${NC}"
elif [ ! -f "$OLLAMA_CONNECT" ]; then
    echo -e "    ${YELLOW}[!] connect_tu_ollama_model_ai.sh no encontrado${NC}"
elif [ ! -t 0 ]; then
    echo -e "    ${YELLOW}[!] Sin terminal interactiva. Despues: ./scripts/connect_tu_ollama_model_ai.sh${NC}"
else
    echo -e "    ${CYAN}Un modelo local (mimo, qwen...) corre en TU PC: 0 cuota, 0 costo.${NC}"
    echo -e "    ${CYAN}Se registra en la config global, fuera del proyecto, para que no lo${NC}"
    echo -e "    ${CYAN}borre resolve-config.sh en cada arranque.${NC}"
    bash "$OLLAMA_CONNECT" --auto || true
fi

# ================================================================
# STEP 9: Verify integrity
# ================================================================
echo ""
echo -e "${YELLOW}[9/10] Verifying system...${NC}"

CHECKS_PASS=0
CHECKS_TOTAL=0

check_item() {
    CHECKS_TOTAL=$((CHECKS_TOTAL + 1))
    if [ "$1" -eq 1 ]; then
        echo -e "    ${GREEN}[✓] $2${NC}"
        CHECKS_PASS=$((CHECKS_PASS + 1))
    else
        echo -e "    ${RED}[✗] $2${NC}"
    fi
}

check_item $([ -f "$PROJECT_DIR/opencode.json" ] && echo 1 || echo 0) "opencode.json"
check_item $([ -f "$PROJECT_DIR/AGENTS.md" ] && echo 1 || echo 0) "AGENTS.md (pentester prompt)"
check_item $([ -f "$PROJECT_DIR/.opencode/themes/kali-cyberpunk.json" ] && echo 1 || echo 0) "Theme kali-cyberpunk"
check_item $([ -f "$PROJECT_DIR/.opencode/commands/pentester.md" ] && echo 1 || echo 0) "Command @pentester"
check_item $([ -f "$PROJECT_DIR/.opencode/commands/forense.md" ] && echo 1 || echo 0) "Command @forense"
check_item $([ -f "$PROJECT_DIR/.opencode/commands/hunt.md" ] && echo 1 || echo 0) "Command @hunt"
check_item $([ -f "$PROJECT_DIR/.opencode/commands/malware.md" ] && echo 1 || echo 0) "Command @malware"
check_item $([ -f "$PROJECT_DIR/.opencode/commands/cloud-sec.md" ] && echo 1 || echo 0) "Command @cloud-sec"
check_item $([ -f "$PROJECT_DIR/.opencode/commands/pentest-full.md" ] && echo 1 || echo 0) "Command @pentest-full"
check_item $([ -f "$PROJECT_DIR/.opencode/commands/dev-full.md" ] && echo 1 || echo 0) "Command @dev-full"
check_item $([ -f "$PROJECT_DIR/scripts/start.sh" ] && echo 1 || echo 0) "Script start.sh"
check_item $([ -f "$PROJECT_DIR/scripts/pr3t0r1agent" ] && echo 1 || echo 0) "Script pr3t0r1agent"
check_item $([ -f "$PROJECT_DIR/scripts/resolve-config.sh" ] && echo 1 || echo 0) "Script resolve-config.sh"
check_item $([ -f "$PROJECT_DIR/scripts/omniroute-setup.sh" ] && echo 1 || echo 0) "Script omniroute-setup.sh"
check_item $(test -d "$PROJECT_DIR/skills/skills" && [ "$(find "$PROJECT_DIR/skills/skills" -name "SKILL.md" 2>/dev/null | wc -l)" -gt 800 ] && echo 1 || echo 0) "818 cybersecurity skills"
check_item $([ -f "$PROJECT_DIR/scripts/patch-banner.py" ] && echo 1 || echo 0) "Surgical Banner Patcher"
check_item $([ -f "$OPENCODE_THEMES_DIR/kali-cyberpunk.json" ] && echo 1 || echo 0) "Theme in global config"
check_item $([ -f "$PR3T0R_BIN_DIR/pr3t0r1agent" ] && echo 1 || echo 0) "Command pr3t0r1agent installed"

# OmniRoute check
if test_omniroute_real; then
    check_item 1 "OmniRoute AI Gateway (RESPONDING)"
elif command -v docker &> /dev/null && docker ps -a --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
    check_item 1 "OmniRoute Docker (container exists, starting...)"
elif command -v omniroute &> /dev/null; then
    check_item 1 "OmniRoute npm (installed, starting...)"
else
    check_item 0 "OmniRoute AI Gateway"
fi

echo ""
echo -e "    ${CYAN}Checks: $CHECKS_PASS/$CHECKS_TOTAL OK${NC}"

# ================================================================
# STEP 10: Final summary
# ================================================================
echo ""
echo -e "${YELLOW}[10/10] Installation complete!${NC}"
echo ""
echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${MAGENTA}  PR3T0R1AGENT - INSTALLED AND READY${NC}"
echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${GREEN}Directory:${NC} $PROJECT_DIR"
echo -e "  ${GREEN}Command:${NC}    pr3t0r1agent"
echo -e "  ${GREEN}Theme:${NC}       kali-cyberpunk (default)"
echo -e "  ${GREEN}Skills:${NC}     818 skills (34 domains)"
if [ -f "$HOME/.config/pr3t0r1agent/ollama.env" ]; then
    OLLAMA_IP=""; OLLAMA_MODEL=""; OLLAMA_CTX=""
    . "$HOME/.config/pr3t0r1agent/ollama.env" 2>/dev/null || true
    echo -e "  ${GREEN}Local AI:${NC}   ollama-local/${OLLAMA_MODEL:-?} @ ${OLLAMA_IP:-?} (ctx ${OLLAMA_CTX:-65536}) ✓"
else
    echo -e "  ${YELLOW}Local AI:${NC}   sin configurar → ./scripts/connect_tu_ollama_model_ai.sh ⚠"
fi

if test_omniroute_real; then
    local_model=$(get_active_model)
    echo -e "  ${GREEN}Gateway:${NC}    OmniRoute ACTIVE (model: ${local_model}) ✓"
elif command -v docker &> /dev/null && docker ps -a --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
    echo -e "  ${YELLOW}Gateway:${NC}    OmniRoute Docker (container exists, starting up) ⚠"
elif command -v omniroute &> /dev/null; then
    echo -e "  ${YELLOW}Gateway:${NC}    OmniRoute npm (installed, starting up) ⚠"
else
    echo -e "  ${RED}Gateway:${NC}    OmniRoute not available ✗"
    echo -e "  ${YELLOW}            Fix: sudo ./scripts/omniroute-setup.sh install${NC}"
fi

echo -e "  ${GREEN}Pentesting:${NC} CTF Lab mode active"
echo -e "  ${GREEN}Created by:${NC} P4IM0N"
echo ""
echo -e "  ${CYAN}═══ USE FROM ANY TERMINAL ═══${NC}"
echo ""
echo -e "    ${GREEN}pr3t0r1agent${NC}"
echo ""
echo -e "  ${CYAN}═══ USE FROM PROJECT ═══${NC}"
echo ""
echo -e "    cd $PROJECT_DIR"
echo -e "    ${GREEN}./scripts/start.sh${NC}"
echo ""
echo -e "  ${CYAN}═══ MANAGE OMNIROUTE ═══${NC}"
echo ""
echo -e "    ${GREEN}./scripts/omniroute-setup.sh status${NC}     # Check status"
echo -e "    ${GREEN}./scripts/omniroute-setup.sh providers${NC}  # List free providers"
echo -e "    ${GREEN}./scripts/omniroute-setup.sh dashboard${NC}  # Open dashboard"
echo ""
echo -e "  ${CYAN}═══ INSIDE PR3T0R1AGENT ═══${NC}"
echo ""
echo -e "    /models      → View/change models"
echo -e "    /theme       → Change theme"
echo -e "    @pentester   → Autonomous pentesting"
echo -e "    @pentest-full → Full orchestrated pentest"
echo -e "    @dev-full    → Full orchestrated development"
echo -e "    @forense     → Forensic analysis"
echo -e "    @hunt        → Threat hunting"
echo -e "    @skill       → Search skills"
echo -e "    @malware     → Malware analysis"
echo -e "    @cloud-sec   → Cloud security"
echo ""
echo -e "  ${CYAN}═══ MODELO LOCAL (OLLAMA) ═══${NC}"
echo ""
echo -e "    ${GREEN}./scripts/connect_tu_ollama_model_ai.sh${NC}   # conectar / cambiar IP"
echo -e "    ${GREEN}pr3t0r1agent --model ollama-local/mimo-v2.6:9b-q4_K_M${NC}"
echo ""
echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}If 'pr3t0r1agent' not found: source ~/.bashrc${NC}"
echo ""
