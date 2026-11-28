#!/bin/bash
# ============================================================
# PR3T0R1AGENT - Status Bar (shown before OpenCode launch)
# Compact one-line status indicators
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
DIM='\033[2m'
NC='\033[0m'
BOLD='\033[1m'

OMNIROUTE_PORT=20128
OMNIROUTE_URL="http://localhost:${OMNIROUTE_PORT}"

# ---- Status indicators ----
show_status_bar() {
    local omni_status="${RED}OFFLINE${NC}"
    local omni_icon="✗"
    local model_info="${DIM}N/A${NC}"
    
    # Check OmniRoute (use /v1/chat/completions, NOT /v1/models which requires auth)
    local omni_response
    omni_response=$(curl -s --max-time 10 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null)
    
    if echo "$omni_response" | grep -q '"choices"'; then
        omni_status="${GREEN}ACTIVE${NC}"
        omni_icon="✓"
        
        # Get default model info
        local response=$omni_response
            -H "Content-Type: application/json" \
            -d '{"model":"auto","messages":[{"role":"user","content":"status"}],"max_tokens":3}' 2>/dev/null)
        
        if echo "$response" | grep -q "choices"; then
            model_info=$(echo "$response" | python3 -c "import sys,json; print(json.load(sys.stdin).get('model','auto'))" 2>/dev/null)
        fi
    fi
    
    # Print status bar
    echo -e "${CYAN}┌──────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${NC}  🌐 OmniRoute: [${omni_status}]  │  🎯 Model: ${BOLD}${model_info}${NC}  │  🛡️ Skills: ${GREEN}818${NC}  │  🧪 Mode: ${GREEN}CTF Lab${NC}  ${CYAN}│${NC}"
    echo -e "${CYAN}└──────────────────────────────────────────────────────────────┘${NC}"
}

# ---- Quick health check ----
quick_health() {
    local issues=0
    
    echo -e "${BOLD}  ⚡ Quick Health Check${NC}"
    
    # OpenCode
    if command -v opencode &> /dev/null || [ -f "$HOME/.opencode/bin/opencode" ]; then
        echo -e "  ${GREEN}✓${NC} OpenCode Engine"
    else
        echo -e "  ${RED}✗${NC} OpenCode Engine ${RED}NOT FOUND${NC}"
        issues=$((issues + 1))
    fi
    
    # OmniRoute (use /v1/chat/completions for real check)
    local omni_health
    omni_health=$(curl -s --max-time 10 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null)
    if echo "$omni_health" | grep -q '"choices"'; then
        echo -e "  ${GREEN}✓${NC} OmniRoute Gateway"
    else
        echo -e "  ${RED}✗${NC} OmniRoute Gateway ${RED}OFFLINE${NC}"
        issues=$((issues + 1))
    fi
    
    # Skills
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
    if [ -d "$PROJECT_DIR/skills/skills" ]; then
        local count=$(find "$PROJECT_DIR/skills/skills" -name "SKILL.md" 2>/dev/null | wc -l)
        echo -e "  ${GREEN}✓${NC} Skills: ${count}"
    else
        echo -e "  ${RED}✗${NC} Skills ${RED}NOT FOUND${NC}"
        issues=$((issues + 1))
    fi
    
    # Theme
    if [ -f "$HOME/.config/opencode/themes/kali-cyberpunk.json" ]; then
        echo -e "  ${GREEN}✓${NC} Theme: kali-cyberpunk"
    else
        echo -e "  ${YELLOW}~${NC} Theme: ${YELLOW}not installed${NC}"
    fi
    
    # AGENTS.md
    if [ -f "$PROJECT_DIR/AGENTS.md" ]; then
        echo -e "  ${GREEN}✓${NC} Pentester Expert (CTF Lab)"
    else
        echo -e "  ${RED}✗${NC} AGENTS.md ${RED}NOT FOUND${NC}"
        issues=$((issues + 1))
    fi
    
    echo ""
    if [ $issues -eq 0 ]; then
        echo -e "  ${GREEN}${BOLD}All systems operational ✅${NC}"
    else
        echo -e "  ${YELLOW}⚠ ${issues} issue(s) detected${NC}"
    fi
}

# ---- Main ----
case "${1:-}" in
    health|check)
        quick_health
        ;;
    bar|status)
        show_status_bar
        ;;
    *)
        show_status_bar
        ;;
esac
