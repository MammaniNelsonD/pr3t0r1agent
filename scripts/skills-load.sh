#!/bin/bash
# ============================================================
# OpenCode - Load Cybersecurity Skill
# Carga y muestra el contenido completo de una skill
# ============================================================

SKILLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../skills/skills" && pwd)"

SKILL_NAME="${1:-}"
if [ -z "$SKILL_NAME" ]; then
    echo "Uso: $0 <nombre-skill>"
    echo ""
    echo "Busca skills con: scripts/skills-search.sh <término>"
    exit 0
fi

SKILL_FILE="$SKILLS_DIR/$SKILL_NAME/SKILL.md"

if [ ! -f "$SKILL_FILE" ]; then
    # Buscar por nombre parcial
    MATCH=$(ls "$SKILLS_DIR" | grep -i "$SKILL_NAME" | head -1)
    if [ -n "$MATCH" ]; then
        SKILL_FILE="$SKILLS_DIR/$MATCH/SKILL.md"
        SKILL_NAME="$MATCH"
    else
        echo "ERROR: Skill '$SKILL_NAME' no encontrada"
        echo "Busca con: scripts/skills-search.sh $SKILL_NAME"
        exit 1
    fi
fi

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  SKILL: $SKILL_NAME"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Mostrar frontmatter
echo "=== METADATA ==="
sed -n '/^---$/,/^---$/p' "$SKILL_FILE"
echo ""

# Mostrar cuerpo del skill
echo "=== CONTENIDO ==="
sed -n '/^---$/,$ p' "$SKILL_FILE" | tail -n +2
echo ""

# Verificar si hay scripts adicionales
SKILL_DIR=$(dirname "$SKILL_FILE")
if [ -d "$SKILL_DIR/scripts" ]; then
    echo "=== SCRIPTS ADICIONALES ==="
    ls "$SKILL_DIR/scripts/"
    echo ""
fi

if [ -d "$SKILL_DIR/references" ]; then
    echo "=== REFERENCIAS ==="
    ls "$SKILL_DIR/references/"
    echo ""
fi
