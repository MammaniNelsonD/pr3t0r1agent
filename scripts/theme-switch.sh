#!/bin/bash
# ============================================================
# OpenCode - Theme Switcher
# Cambia entre temas disponibles
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$PROJECT_DIR/opencode.json"

echo -e "${CYAN}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           OpenCode Theme Switcher - Kali Cyberpunk         ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${YELLOW}Temas disponibles:${NC}"
echo ""
echo -e "  ${GREEN}1) kali-cyberpunk${NC}       ← Green on Black (Kali style) - ACTUAL"
echo -e "  ${MAGENTA}2) opencode${NC}             ← Purple/Pink (default)"
echo -e "  ${CYAN}3) dracula${NC}              ← Purple/Cyan (classic)"
echo -e "  ${YELLOW}4) nord${NC}                 ← Blue/Frost (arctic)"
echo -e "  ${GREEN}5) catppuccin${NC}           ← Pastel (modern)"
echo -e "  ${MAGENTA}6) ayu${NC}                  ← Warm (minimal)"
echo -e "  ${CYAN}7) tokyo-night${NC}          ← Blue/Purple (neon)"
echo -e "  ${YELLOW}8) gruvbox${NC}              ← Retro (warm)"
echo ""
echo -e "  ${RED}9) Cancelar${NC}"
echo ""

read -p "Selecciona un tema [1-9]: " choice

case $choice in
    1) THEME="kali-cyberpunk" ;;
    2) THEME="opencode" ;;
    3) THEME="dracula" ;;
    4) THEME="nord" ;;
    5) THEME="catppuccin" ;;
    6) THEME="ayu" ;;
    7) THEME="tokyo-night" ;;
    8) THEME="gruvbox" ;;
    9) echo -e "${YELLOW}Cancelado.${NC}"; exit 0 ;;
    *) echo -e "${RED}Opción inválida.${NC}"; exit 1 ;;
esac

# Actualizar opencode.json
if command -v jq &> /dev/null; then
    jq --arg theme "$THEME" '.theme = $theme' "$CONFIG" > "${CONFIG}.tmp" && mv "${CONFIG}.tmp" "$CONFIG"
else
    sed -i "s/\"theme\": \"[^\"]*\"/\"theme\": \"$THEME\"/" "$CONFIG"
fi

echo ""
echo -e "${GREEN}[✓] Tema cambiado a: $THEME${NC}"
echo -e "${CYAN}Reinicia OpenCode para ver los cambios.${NC}"
echo ""
