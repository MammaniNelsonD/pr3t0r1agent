#!/bin/bash
# ============================================================
# PR3T0R1AGENT - OmniRoute Ensure (standalone fixer)
# Run this if OmniRoute is not working after installation
# by P4IM0N
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m'

OMNIROUTE_PORT=20128
OMNIROUTE_URL="http://localhost:${OMNIROUTE_PORT}"

echo -e "${CYAN}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║   PR3T0R1AGENT - OmniRoute Ensure & Fix                    ║"
echo "║   Ensures OmniRoute gateway is running correctly           ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# ============================================================
# Health check using /v1/chat/completions (NOT /v1/models!)
# ============================================================
health_check() {
    local response
    response=$(curl -s --max-time 15 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null)
    echo "$response" | grep -q '"choices"' 2>/dev/null
}

get_model() {
    local response
    response=$(curl -s --max-time 15 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null)
    echo "$response" | python3 -c "import sys,json; print(json.load(sys.stdin).get('model','auto'))" 2>/dev/null || echo "unknown"
}

wait_for_omniroute() {
    local max_wait=${1:-60}
    local elapsed=0
    echo -e "    ${CYAN}Waiting (max ${max_wait}s)...${NC}"
    while [ "$elapsed" -lt "$max_wait" ]; do
        if health_check; then
            echo -e "    ${GREEN}[✓] OmniRoute is responding!${NC}"
            return 0
        fi
        sleep 3
        elapsed=$((elapsed + 3))
        echo -ne "    ${CYAN}    ${elapsed}s...${NC}\r"
    done
    echo -e "    ${RED}    [✗] Still not responding after ${max_wait}s${NC}"
    return 1
}

# ============================================================
# Step 1: Check if already working
# ============================================================
echo -e "${YELLOW}[1/4] Checking current status...${NC}"

if health_check; then
    model=$(get_model)
    echo -e "    ${GREEN}[✓] OmniRoute is ALREADY working! (model: ${model})${NC}"
    echo -e "    ${GREEN}[✓] No fixes needed.${NC}"
    exit 0
fi
echo -e "    ${YELLOW}[!] OmniRoute is NOT responding. Fixing...${NC}"

# ============================================================
# Step 2: Try to start Docker daemon
# ============================================================
echo ""
echo -e "${YELLOW}[2/4] Ensuring Docker is running...${NC}"

docker_ok=false

if command -v docker &> /dev/null; then
    if docker info &> /dev/null 2>&1; then
        echo -e "    ${GREEN}[✓] Docker daemon is running${NC}"
        docker_ok=true
    else
        echo -e "    ${YELLOW}    Docker daemon not running, trying to start...${NC}"
        
        # Try multiple methods
        sudo systemctl start docker 2>/dev/null && sleep 3
        sudo systemctl enable docker 2>/dev/null 2>/dev/null
        
        if ! docker info &> /dev/null 2>&1; then
            sudo service docker start 2>/dev/null && sleep 3
        fi
        
        if ! docker info &> /dev/null 2>&1; then
            nohup sudo dockerd > /tmp/dockerd.log 2>&1 &
            sleep 5
        fi
        
        if docker info &> /dev/null 2>&1; then
            echo -e "    ${GREEN}[✓] Docker daemon started${NC}"
            docker_ok=true
        else
            echo -e "    ${RED}[✗] Could not start Docker daemon${NC}"
            echo -e "    ${YELLOW}    Try manually: sudo systemctl start docker${NC}"
        fi
    fi
else
    echo -e "    ${YELLOW}[!] Docker not installed${NC}"
fi

# ============================================================
# Step 3: Start/fix OmniRoute container
# ============================================================
echo ""
echo -e "${YELLOW}[3/4] Starting OmniRoute...${NC}"

if [ "$docker_ok" = true ]; then
    # Docker method
    if docker ps -a --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
        echo -e "    [✓] OmniRoute container exists"
        
        if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
            echo -e "    [*] Starting container..."
            docker start omniroute 2>/dev/null
            sleep 10
        fi
        
        if ! health_check; then
            echo -e "    [*] Container not responding, restarting..."
            docker restart omniroute 2>/dev/null
            wait_for_omniroute 45
        fi
    else
        echo -e "    [*] Pulling OmniRoute image..."
        docker pull diegosouzapw/omniroute:latest 2>&1 | tail -2
        
        echo -e "    [*] Creating container..."
        docker run -d --name omniroute --restart unless-stopped --stop-timeout 40 \
            -p 127.0.0.1:20128:20128 \
            -v omniroute-data:/app/data \
            -e OMNIROUTE_MEMORY_MB=2048 \
            -e REQUIRE_API_KEY=false \
            diegosouzapw/omniroute:latest 2>&1 | tail -2
        
        wait_for_omniroute 90
    fi
else
    # npm method
    echo -e "    [*] Trying npm..."
    if command -v omniroute &> /dev/null; then
        echo -e "    [✓] OmniRoute npm installed"
        if ! health_check; then
            nohup omniroute > /tmp/omniroute.log 2>&1 &
            wait_for_omniroute 60
        fi
    else
        echo -e "    [*] Installing OmniRoute via npm..."
        npm install -g omniroute 2>&1 | tail -3
        if command -v omniroute &> /dev/null; then
            nohup omniroute > /tmp/omniroute.log 2>&1 &
            wait_for_omniroute 60
        else
            echo -e "    ${RED}[✗] Could not install OmniRoute via npm${NC}"
            echo -e "    ${YELLOW}    Install build tools: sudo apt install build-essential${NC}"
            echo -e "    ${YELLOW}    Then retry: sudo npm install -g omniroute${NC}"
        fi
    fi
fi

# ============================================================
# Step 4: Final status
# ============================================================
echo ""
echo -e "${YELLOW}[4/4] Final verification...${NC}"

if health_check; then
    model=$(get_model)
    echo ""
    echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}  ✅ OmniRoute is WORKING!${NC}"
    echo -e "${GREEN}  Model: ${model}${NC}"
    echo -e "${GREEN}  URL: ${OMNIROUTE_URL}${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "  ${CYAN}Config: opencode.json should use 'omniroute/auto'${NC}"
    echo -e "  ${CYAN}Run: ./scripts/resolve-config.sh${NC}"
else
    echo ""
    echo -e "${RED}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${RED}  ✗ OmniRoute is NOT responding yet${NC}"
    echo -e "${RED}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "  ${YELLOW}Possible causes:${NC}"
    echo -e "  ${YELLOW}  1. Docker daemon needs manual start: sudo systemctl start docker${NC}"
    echo -e "  ${YELLOW}  2. Container needs time to start (wait 2-3 min)${NC}"
    echo -e "  ${YELLOW}  3. Check logs: docker logs omniroute${NC}"
    echo -e "  ${YELLOW}  4. Check port: ss -tlnp | grep 20128${NC}"
    echo ""
    echo -e "  ${CYAN}While OmniRoute starts, OpenCode uses Zen Free models automatically.${NC}"
fi

echo ""
