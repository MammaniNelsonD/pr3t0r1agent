#!/bin/bash
# ============================================================
# OpenCode - Cybersecurity Skills Searcher
# Busca y carga skills de ciberseguridad
# ============================================================

SKILLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../skills/skills" && pwd)"

if [ ! -d "$SKILLS_DIR" ]; then
    echo "ERROR: Directorio de skills no encontrado en $SKILLS_DIR"
    exit 1
fi

QUERY="${1:-}"
if [ -z "$QUERY" ]; then
    echo "Uso: $0 <término de búsqueda>"
    echo ""
    echo "Ejemplos:"
    echo "  $0 malware"
    echo "  $0 forensic"
    echo "  $0 penetration"
    echo "  $0 cloud"
    echo "  $0 phishing"
    echo "  $0 kubernetes"
    echo "  $0 Active Directory"
    echo ""
    echo "Dominios disponibles:"
    ls "$SKILLS_DIR" | sed 's/-/ /g' | head -30
    echo "... ($(ls "$SKILLS_DIR" | wc -l) skills totales)"
    exit 0
fi

echo "=== Buscando skills: $QUERY ==="
echo ""

# Buscar por nombre/descripción
RESULTS=$(grep -ril "$QUERY" "$SKILLS_DIR"/*/SKILL.md 2>/dev/null | head -20)

if [ -z "$RESULTS" ]; then
    echo "No se encontraron skills para: $QUERY"
    echo "Intenta con otros términos: malware, forensic, pentest, cloud, network, phishing"
    exit 0
fi

COUNT=0
for SKILL_FILE in $RESULTS; do
    SKILL_DIR=$(dirname "$SKILL_FILE")
    SKILL_NAME=$(basename "$SKILL_DIR")
    DESCRIPTION=$(grep -A2 "^description:" "$SKILL_FILE" | head -3 | tr '\n' ' ' | sed 's/description: *//' | head -c 120)
    DOMAIN=$(grep "^subdomain:" "$SKILL_FILE" | sed 's/subdomain: *//')
    TAGS=$(grep -A5 "^tags:" "$SKILL_FILE" | grep "^-" | sed 's/^- *//' | tr '\n' ', ' | head -c 80)
    
    COUNT=$((COUNT + 1))
    echo "[$COUNT] $SKILL_NAME"
    echo "    Dominio: $DOMAIN"
    echo "    Tags: $TAGS"
    echo "    Descripción: ${DESCRIPTION}..."
    echo "    Ruta: $SKILL_FILE"
    echo ""
done

echo "=== $COUNT skills encontradas ==="
echo ""
echo "Para ver una skill completa:"
echo "  cat <ruta_del_skill>"
