#!/usr/bin/env bash
# =============================================================================
#  connect_tu_ollama_model_ai.sh  ·  PR3T0R1AGENT
#
#  Conecta un modelo local de Ollama (mimo, qwen, llama, el que tengas) a
#  PR3T0R1AGENT. En 3 pasos y sin tocar nada del proyecto:
#
#    1. Encuentra tu Ollama (usa la IP guardada, autodetecta o te la pregunta).
#    2. Lista tus modelos y te deja elegir uno (o escribis el nombre a mano).
#    3. Registra el provider "ollama-local" en la config GLOBAL de OpenCode,
#       que es la unica que pr3t0r1agent NO reescribe en cada arranque.
#
#  Uso:
#    ./scripts/connect_tu_ollama_model_ai.sh
#    ./scripts/connect_tu_ollama_model_ai.sh --ip 192.168.0.19
#    ./scripts/connect_tu_ollama_model_ai.sh --ip 192.168.0.19 -m qwen3:8b
#    ./scripts/connect_tu_ollama_model_ai.sh --force      # guardar aunque no responda
#    ./scripts/connect_tu_ollama_model_ai.sh --status      # solo verificar
#    ./scripts/connect_tu_ollama_model_ai.sh --auto        # silencioso (install.sh)
#
#  Despues, dentro del agente:  /models  ->  "Ollama local (Windows)"
#  O directo:  pr3t0r1agent --model ollama-local/mimo-v2.6:9b-q4_K_M
# =============================================================================
set -u

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'
RED='\033[0;31m'; BOLD='\033[1m'; DIM='\033[2m'; NC='\033[0m'

say()  { printf '%b\n' "$*"; }
ok()   { printf "${GREEN}    [\xe2\x9c\x93] %b${NC}\n" "$*"; }
warn() { printf "${YELLOW}    [!] %b${NC}\n" "$*"; }
err()  { printf "${RED}    [\xe2\x9c\x97] %b${NC}\n" "$*"; }
ask()  { printf "${CYAN}%b${NC}" "$*"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
MERGER="$SCRIPT_DIR/ollama-local.py"

DEFAULT_CTX=65536
IP=""; CLI_IP=""; MODEL=""; CTX="$DEFAULT_CTX"
MODE_AUTO=false; MODE_STATUS=false; NO_TEST=false; FORCE=false

# ---------------------------------------------------------------- argumentos
while [ $# -gt 0 ]; do
  case "$1" in
    --ip|-i)    IP="${2:-}"; CLI_IP="$IP"; shift 2 ;;
    --force)    FORCE=true; shift ;;
    --model|-m) MODEL="${2:-}"; shift 2 ;;
    --ctx)      CTX="${2:-$DEFAULT_CTX}"; shift 2 ;;
    --auto)     MODE_AUTO=true; shift ;;
    --status)   MODE_STATUS=true; shift ;;
    --no-test)  NO_TEST=true; shift ;;
    -h|--help)
      sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) warn "argumento desconocido: $1"; shift ;;
  esac
done

# ------------------------------------------------------------------- helpers
have() { command -v "$1" >/dev/null 2>&1; }

api() {  # api <ip> <path>
  curl -s -m 4 "http://$1:11434$2" 2>/dev/null
}

alive() {
  [ -n "${1:-}" ] || return 1
  curl -s -m 3 -o /dev/null -w '%{http_code}' "http://$1:11434/api/version" 2>/dev/null | grep -q '^200$'
}

# --------------------------------------------------- root / directorio destino
if [ "$(id -u)" -ne 0 ] && [ -d /root/.opencode ]; then
  if have sudo && [ -t 0 ]; then
    say "${YELLOW}    [!] pr3t0r1agent corre como root y lee /root/.config/opencode.${NC}"
    ask "    Reejecutar este script con sudo? [S/n]: "
    read -r _r || _r="s"
    case "${_r:-s}" in
      [nN]*) : ;;
      *) exec sudo bash "$0" "$@" ;;
    esac
  fi
fi

TARGET_HOME="$HOME"
if [ "$(id -u)" -eq 0 ]; then
  TARGET_HOME="/root"
  if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
    _uh="$(getent passwd "$SUDO_USER" 2>/dev/null | cut -d: -f6)"
    if [ -n "${_uh:-}" ] && [ -d "$_uh/.pr3t0r1agent" ] && [ ! -d /root/.pr3t0r1agent ]; then
      TARGET_HOME="$_uh"
    fi
  fi
fi

CFG_DIR="$TARGET_HOME/.config/opencode"
STATE_DIR="$TARGET_HOME/.config/pr3t0r1agent"
STATE="$STATE_DIR/ollama.env"

if [ -f "$CFG_DIR/opencode.jsonc" ]; then
  CFG="$CFG_DIR/opencode.jsonc"
else
  CFG="$CFG_DIR/opencode.json"
fi

saved_ip=""; saved_model=""; saved_ctx=""
if [ -f "$STATE" ]; then
  # shellcheck disable=SC1090
  . "$STATE" 2>/dev/null || true
  saved_ip="${OLLAMA_IP:-}"; saved_model="${OLLAMA_MODEL:-}"; saved_ctx="${OLLAMA_CTX:-}"
fi
[ -z "$IP" ] && IP="$saved_ip"
[ -z "$MODEL" ] && MODEL="$saved_model"
[ -n "$saved_ctx" ] && [ "$CTX" = "$DEFAULT_CTX" ] && CTX="$saved_ctx"

find_opencode() {
  if have opencode; then command -v opencode; return 0; fi
  for b in "$TARGET_HOME/.opencode/bin/opencode" /root/.opencode/bin/opencode /usr/local/bin/opencode; do
    [ -x "$b" ] && { echo "$b"; return 0; }
  done
  return 1
}
OPC="$(find_opencode || true)"

models_of() {  # models_of <ip>
  local raw; raw="$(api "$1" /api/tags)"
  [ -z "$raw" ] && return 1
  if have python3; then
    printf '%s' "$raw" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for m in d.get('models', []):
    n = m.get('name') or m.get('model') or ''
    if n:
        print(n)
" 2>/dev/null
  else
    printf '%s' "$raw" | grep -o '"name":"[^"]*"' | cut -d'"' -f4
  fi
}

local_subnet() {
  local ipaddr
  ipaddr="$(ip -4 addr show scope global 2>/dev/null | awk '/inet /{print $2; exit}' | cut -d/ -f1)"
  [ -z "$ipaddr" ] && return 1
  echo "${ipaddr%.*}"
}

scan_lan() {  # scan_lan <a.b.c>
  local base="$1" tmp i
  [ -z "$base" ] && return 1
  say "    ${DIM}Escaneando ${base}.0/24 en busca del puerto 11434 (~5s)...${NC}"
  tmp="$(mktemp)"
  for i in $(seq 1 254); do
    ( curl -s -m 1 -o /dev/null "http://${base}.$i:11434/api/version" 2>/dev/null && echo "${base}.$i" >> "$tmp" ) &
  done
  wait 2>/dev/null
  head -n1 "$tmp" 2>/dev/null
  rm -f "$tmp"
}

# ------------------------------------------------------------------- --status
if [ "$MODE_STATUS" = true ]; then
  say ""
  say "${BOLD}  PR3T0R1AGENT · estado del modelo local${NC}"
  say "  ${DIM}config: $CFG${NC}"
  if [ -n "$saved_ip" ]; then
    if alive "$saved_ip"; then
      ok "Ollama responde en $saved_ip:11434  ($(api "$saved_ip" /api/version))"
    else
      err "Ollama NO responde en $saved_ip:11434 (¿cambió la IP o está apagado?)"
    fi
    say "  ${DIM}modelo: ${saved_model:-?}   ctx: ${saved_ctx:-?}${NC}"
  else
    warn "todavía no hay nada guardado. Corré este script sin argumentos."
  fi
  if [ -n "$OPC" ]; then
    say ""
    say "  ${BOLD}Registrados en OpenCode:${NC}"
    "$OPC" models 2>/dev/null | grep '^ollama-local/' | sed 's/^/    /' || warn "ninguno (corré el script sin argumentos)"
  fi
  say ""
  exit 0
fi

# ------------------------------------------------------------- banner + intro
say ""
say "${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
say "${CYAN}║${NC}  ${BOLD}🦙  Conectar tu modelo local de Ollama${NC}                       ${CYAN}║${NC}"
say "${CYAN}║${NC}  ${DIM}PR3T0R1AGENT · 0 tokens, 0 costo, 0 nube${NC}                     ${CYAN}║${NC}"
say "${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
say ""

if ! have curl; then
  err "falta curl. Instalalo: sudo apt install -y curl"
  exit 1
fi
if ! have python3; then
  err "falta python3 (lo usa el instalador para leer la config)."
  say "    sudo apt install -y python3"
  exit 1
fi

# ------------------------------------------------- 1) LOCALIZAR EL OLLAMA
ASK=false
[ -t 0 ] && [ "$MODE_AUTO" = false ] && ASK=true

if [ "$MODE_AUTO" = true ] && [ -n "$saved_ip" ] && ! alive "$saved_ip"; then
  warn "la IP guardada ($saved_ip) no responde: se reconfigura cuando quieras con"
  say "    ${GREEN}./scripts/connect_tu_ollama_model_ai.sh${NC}"
  exit 0
fi

if [ "$MODE_AUTO" = true ] && [ -z "$saved_ip" ] && [ -z "$IP" ]; then
  if [ -t 0 ]; then
    say "    ${CYAN}¿Configurar ahora un modelo local de Ollama? (mimo, qwen... )${NC}"
    say "    ${DIM}Corre en tu PC: 0 costo por token y va casi tan rápido como la nube.${NC}"
    ask "    Configurar ahora? [S/n]: "
    read -r _yn || _yn="s"
    case "${_yn:-s}" in
      [nN]*) say ""; warn "salteado. Cuando quieras: ./scripts/connect_tu_ollama_model_ai.sh"; say ""; exit 0 ;;
    esac
  else
    exit 0
  fi
fi

while :; do
  if [ -n "$IP" ] && alive "$IP"; then
    ok "Ollama responde en ${IP}:11434"
    if [ "$ASK" = true ]; then
      ask "    Uso esta IP? [S/n] (n = escribir otra): "
      read -r _c || _c="s"
      case "${_c:-s}" in
        [nN]*) IP="" ; continue ;;
      esac
    fi
    break
  fi

  if [ -n "$IP" ]; then
    if [ "$FORCE" = true ] || [ -n "$CLI_IP" ]; then
      warn "http://$IP:11434 no responde ahora; guardo la config igual (la indicaste a mano)."
      warn "cuando levantes Ollama, ya va a estar todo listo."
      break
    fi
    warn "la IP guardada $IP no responde (¿Ollama apagado o IP nueva?)"
    IP=""
  fi

  if [ "$ASK" = true ]; then
    _auto="$(scan_lan "$(local_subnet || echo '')" || true)"
    if [ -n "${_auto:-}" ]; then
      ok "encontré Ollama en ${_auto}"
      IP="$_auto"
      break
    fi

    say "    ${DIM}No lo encontré solo. Necesito la IP de la PC donde corre Ollama:${NC}"
    say "    ${DIM}· En Windows: abrí cmd y escribí  ipconfig  → IPv4 (ej. 192.168.0.19)${NC}"
    say "    ${DIM}· Ollama tiene que escuchar en 0.0.0.0 (ver README, sección 🦙)${NC}"
    ask "    IP de tu PC con Ollama: "
    read -r _ip || _ip=""
    _ip="$(printf '%s' "${_ip:-}" | tr -d '[:space:]')"
    if [ -z "$_ip" ]; then
      warn "sin IP no puedo seguir."
      continue
    fi
    IP="$_ip"
    if ! alive "$IP"; then
      err "http://$IP:11434 no responde."
      say "    ${DIM}Checklist:${NC}"
      say "    ${DIM} 1) En Windows: ollama serve   (o que esté corriendo la app)${NC}"
      say "    ${DIM} 2) OLLAMA_HOST=0.0.0.0:11434 (por defecto escucha solo en localhost)${NC}"
      say "    ${DIM} 3) Firewall de Windows: permitir TCP 11434${NC}"
      say "    ${DIM} 4) Probar desde la misma PC: curl http://localhost:11434/api/version${NC}"
      ask "    Probar otra IP? [S/n]: "
      read -r _again || _again="s"
      case "${_again:-s}" in
        [nN]*) exit 1 ;;
      esac
      IP=""
      continue
    fi
    break
  else
    warn "sin terminal interactiva no puedo preguntar. Corré esto a mano:"
    say "    ${GREEN}./scripts/connect_tu_ollama_model_ai.sh --ip <IP-del-Windows>${NC}"
    exit 0
  fi
done

VER="$(api "$IP" /api/version)"
ok "versión de Ollama: ${VER:-desconocida}"

# --------------------------------------------------- 2) ELEGIR EL MODELO
AVAILABLE="$(models_of "$IP" || true)"
if [ -z "$AVAILABLE" ]; then
  warn "Ollama no devolvió modelos. ¿Bajaste alguno?  ollama pull mimo-v2.6:9b-q4_K_M"
  say "    ${DIM}Sin filtros (abliterated) para pentest: ollama pull maternion/mimo-v2.6-heretic:9b${NC}"
  say "    ${DIM}Mejor redacción de informes: ollama pull huihui_ai/gemma-4-abliterated:12b${NC}"
fi

if [ -z "$MODEL" ]; then
  if [ -n "$AVAILABLE" ] && [ -t 0 ]; then
    say ""
    say "  ${BOLD}Modelos instalados en tu Ollama:${NC}"
    n=0
    while IFS= read -r m; do
      [ -z "$m" ] && continue
      n=$((n + 1))
      if [ "$n" -le 20 ]; then
        printf "    %2d) %s\n" "$n" "$m"
      fi
    done <<EOF
$AVAILABLE
EOF
    say ""
    ask "    Elegí un número, o escribí el nombre del modelo [1]: "
    read -r _sel || _sel="1"
    _sel="${_sel:-1}"
    case "$_sel" in
      ''|*[!0-9]*) MODEL="$_sel" ;;
      *)
        MODEL="$(printf '%s\n' "$AVAILABLE" | sed -n "${_sel}p")"
        [ -z "$MODEL" ] && MODEL="$(printf '%s\n' "$AVAILABLE" | head -n1)"
        ;;
    esac
  else
    MODEL="${saved_model:-mimo-v2.6:9b-q4_K_M}"
  fi
fi

if [ -n "$AVAILABLE" ]; then
  # El modelo puede venir como lista: mimo,heretic,gemma (se registran todos)
  printf '%s\n' "$MODEL" | tr ',' '\n' | while IFS= read -r _m; do
    [ -z "$_m" ] && continue
    if ! printf '%s\n' "$AVAILABLE" | grep -qx "$_m"; then
      warn "«$_m» no aparece en /api/tags de ese Ollama (¿nombre exacto?)."
      warn "la config se guarda igual: si después lo bajás, ya queda listo."
    fi
  done
fi

ok "modelo elegido: $MODEL"

# ------------------------------------------------------- 3) ESCRIBIR CONFIG
mkdir -p "$CFG_DIR" 2>/dev/null
if [ ! -f "$CFG" ]; then
  cat > "$CFG" <<'MINCONF'
{
  "$schema": "https://opencode.ai/config.json",
  "theme": "kali-cyberpunk"
}
MINCONF
  warn "no existía $CFG: lo creé con el theme kali-cyberpunk."
  warn "si el theme no aparece, corré ./scripts/install.sh una vez."
fi

cp -f "$CFG" "${CFG}.bak.$(date +%Y%m%d-%H%M%S)" 2>/dev/null || true

if ! python3 "$MERGER" "$CFG" "$IP" "$MODEL" "$CTX"; then
  err "no pude escribir la config en $CFG"
  exit 1
fi

mkdir -p "$STATE_DIR" 2>/dev/null
cat > "$STATE" <<EOF
# Generado por connect_tu_ollama_model_ai.sh — no hace falta editarlo a mano.
OLLAMA_IP=$IP
OLLAMA_MODEL=$MODEL
OLLAMA_CTX=$CTX
EOF

if [ "$(id -u)" -eq 0 ] && [ "$TARGET_HOME" != "/root" ]; then
  _u="$(basename "$TARGET_HOME")"
  chown -R "$_u":"$_u" "$CFG_DIR" "$STATE_DIR" 2>/dev/null || true
fi

ok "provider «ollama-local» registrado en $CFG"
ok "IP/modelo guardados en $STATE"

# ----------------------------------------------------------- 4) VERIFICACION
if [ -n "$OPC" ]; then
  _listed="$("$OPC" models 2>/dev/null | grep '^ollama-local/' | head -5)"
  if [ -n "$_listed" ]; then
    say ""
    say "  ${BOLD}OpenCode ya lo ve:${NC}"
    printf '%s\n' "$_listed" | sed 's/^/    \xe2\x9c\x93 /'
  else
    warn "no pude listarlo con opencode models (probá de nuevo en una terminal nueva)."
  fi
fi

if [ "$NO_TEST" = false ] && [ "$MODE_AUTO" = false ] && [ -n "$OPC" ] && [ -t 0 ]; then
  say ""
  ask "    ¿Probar una inferencia real ahora? (30-60s, usa CPU/GPU de tu PC) [s/N]: "
  read -r _t || _t="n"
  case "${_t:-n}" in
    [sS][iI]?|[sS]|[yY]*)
      say "    ${DIM}Enviando «Responde solo: OK» a ollama-local/$MODEL ...${NC}"
      ( cd "$PROJECT_DIR" 2>/dev/null || cd "$HOME"; \
        timeout 180 "$OPC" run -m "ollama-local/$MODEL" "Responde solo: OK" 2>&1 | tail -4 ) || \
        warn "no respondió a tiempo. Revisá «ollama serve» en la PC del modelo."
      ;;
  esac
fi

say ""
say "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
say "  ${GREEN}${BOLD}LISTO${NC} · tu modelo local ya está dentro de PR3T0R1AGENT"
say "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
say ""
say "  ${BOLD}Dentro del agente:${NC}"
say "    /models    →  ${GREEN}Ollama local (Windows)${NC}  →  $MODEL"
say ""
say "  ${BOLD}Directo desde la terminal:${NC}"
say "    ${GREEN}pr3t0r1agent --model ollama-local/$MODEL${NC}"
say ""
say "  ${DIM}Si un día cambia la IP de tu PC: volvé a correr este script${NC}"
say "  ${DIM}(te va a ofrecer la IP vieja; decile que no y te la pregunta de nuevo).${NC}"
say "  ${DIM}Estado rápido: ./scripts/connect_tu_ollama_model_ai.sh --status${NC}"
say ""
