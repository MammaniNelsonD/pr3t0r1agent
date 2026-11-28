#!/bin/bash
# ============================================================
# PR3T0R1AGENT - Resolvedor de Configuración Dinámico
# Detecta si OmniRoute está activo y genera la config correcta
# by P4IM0N
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

OMNIROUTE_PORT=20128
OMNIROUTE_URL="http://localhost:${OMNIROUTE_PORT}"

# Directorios
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
CONFIG_FILE="$PROJECT_DIR/opencode.json"

# Detectar si OmniRoute está activo usando /v1/chat/completions
# IMPORTANTE: /v1/models SIEMPRE requiere auth incluso con REQUIRE_API_KEY=false
# pero /v1/chat/completions SÍ funciona sin auth
check_omniroute() {
    # Primero verificar que el contenedor/proceso existe
    local container_running=false
    
    # Docker
    if command -v docker &> /dev/null && docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^omniroute$'; then
        container_running=true
    fi
    
    # npm
    if command -v omniroute &> /dev/null && pgrep -f "omniroute" > /dev/null 2>&1; then
        container_running=true
    fi
    
    if [ "$container_running" = false ]; then
        return 1
    fi
    
    # Test REAL: hacer un chat completions ping (esto SÍ funciona sin auth)
    local response
    response=$(curl -s --max-time 15 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null)
    
    # Verificar que la respuesta contiene un modelo válido (no error)
    if echo "$response" | grep -q '"choices"'; then
        return 0
    fi
    
    return 1
}

# Obtener nombre del modelo activo
get_active_model() {
    local response
    response=$(curl -s --max-time 15 "${OMNIROUTE_URL}/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -d '{"model":"auto","messages":[{"role":"user","content":"ping"}],"max_tokens":3}' 2>/dev/null)
    
    echo "$response" | python3 -c "import sys,json; print(json.load(sys.stdin).get('model','auto'))" 2>/dev/null || echo "auto"
}

# Generar opencode.json para OmniRoute
generate_omniroute_config() {
    cat > "$CONFIG_FILE" << 'CONFIG'
{
  "$schema": "https://opencode.ai/config.json",
  "model": "omniroute/auto",
  "small_model": "opencode/mimo-v2.5-free",
  "autoCompact": true,
  "shell": "/bin/bash",
  "provider": {
    "omniroute": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "OmniRoute Gateway",
      "options": {
        "baseURL": "http://localhost:20128/v1",
        "apiKey": ""
      },
      "models": {
        "auto": {
          "name": "Auto-Combo Smart Router (351 providers, 90+ free)"
        },
        "auto/coding": {
          "name": "Auto-Combo Coding (quality-first for code)"
        },
        "auto/fast": {
          "name": "Auto-Combo Fast (lowest latency)"
        },
        "auto/cheap": {
          "name": "Auto-Combo Cheap (cheapest per token)"
        },
        "auto/smart": {
          "name": "Auto-Combo Smart (quality + exploration)"
        },
        "auto/free": {
          "name": "Auto-Combo Free (only free providers)"
        },
        "auto/best-free": {
          "name": "Auto-Combo Best Free (best among free)"
        },
        "auto/offline": {
          "name": "Auto-Combo Offline (most quota headroom)"
        }
      }
    }
  }
}
CONFIG
}

# Generar opencode.json para Zen Free (fallback directo)
generate_direct_config() {
    cat > "$CONFIG_FILE" << 'CONFIG'
{
  "$schema": "https://opencode.ai/config.json",
  "model": "opencode/mimo-v2.5-free",
  "small_model": "opencode/mimo-v2.5-free",
  "autoCompact": true,
  "shell": "/bin/bash",
  "provider": {
    "omniroute": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "OmniRoute Gateway (standby)",
      "options": {
        "baseURL": "http://localhost:20128/v1",
        "apiKey": ""
      },
      "models": {
        "auto": {
          "name": "Auto-Combo Smart Router (351 providers, 90+ free)"
        },
        "auto/coding": {
          "name": "Auto-Combo Coding (quality-first for code)"
        },
        "auto/fast": {
          "name": "Auto-Combo Fast (lowest latency)"
        },
        "auto/cheap": {
          "name": "Auto-Combo Cheap (cheapest per token)"
        },
        "auto/smart": {
          "name": "Auto-Combo Smart (quality + exploration)"
        },
        "auto/free": {
          "name": "Auto-Combo Free (only free providers)"
        },
        "auto/best-free": {
          "name": "Auto-Combo Best Free (best among free)"
        },
        "auto/offline": {
          "name": "Auto-Combo Offline (most quota headroom)"
        }
      }
    }
  }
}
CONFIG
}

# Main
if check_omniroute; then
    ACTIVE_MODEL=$(get_active_model)
    generate_omniroute_config
    echo -e "${GREEN}[✓] OmniRoute ACTIVO → Config: omniroute/auto (model: ${ACTIVE_MODEL})${NC}"
    exit 0
else
    generate_direct_config
    echo -e "${YELLOW}[!] OmniRoute OFFLINE → Config: opencode/mimo-v2.5-free (Zen Free)${NC}"
    exit 0
fi
