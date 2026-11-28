# ⚡ Referencia Rápida - PR3T0R1AGENT

## Inicio
```bash
# Desde cualquier terminal
pr3t0r1agent

# Desde el proyecto
cd ~/opencode-project && ./scripts/start.sh
```

## OmniRoute Gateway (351 providers, 90+ free)
```
omniroute/auto              ← Smart routing automático (default)
omniroute/auto/coding       ← Quality-first para código
omniroute/auto/fast         ← Lowest latency
omniroute/auto/cheap        ← Cheapest per token
omniroute/auto/smart        ← Quality + exploration
omniroute/auto/offline      ← Most quota headroom
```

**Providers free:** OpenCode Zen, Kilo Code, Qoder AI, Pollinations, Cloudflare AI, Cerebras, NVIDIA NIM, Z.AI GLM, Baidu ERNIE, Requesty, SiliconFlow, OpenRouter, Hugging Face, Groq, Together AI, Fireworks AI

## Zen Free Models (sin API key, fallback)
```
opencode/mimo-v2.5-free          ← Principal
opencode/big-pickle              ← Alternativo
opencode/hy3-free                ← Rápido
opencode/nemotron-3-ultra-free   ← NVIDIA Ultra
opencode/nemotron-3.5-lightning-free ← NVIDIA Rápido
opencode/muse-spark-1.2-contributor-free ← Muse
opencode/x-preview-f-free       ← Preview
```

## Modelos que SÍ necesitan key (pero son gratis)
- **Google Gemini**: ~1500 req/día → aistudio.google.com
- **GitHub Copilot**: 50 req/mes → github.com
- **OpenRouter Free**: 50 req/día → openrouter.ai

## Comandos TUI
| Tecla | Acción |
|-------|--------|
| `Tab` | Plan ↔ Build mode |
| `Ctrl+K` | Buscar comandos |
| `Ctrl+N` | Nueva sesión |
| `Ctrl+A` | Cambiar sesión |
| `Esc` | Cancelar/cerrar |
| `i` | Modo escritura |

## Comandos Slash
| Comando | Acción |
|---------|--------|
| `/connect` | Configurar API keys |
| `/models` | Cambiar modelo |
| `/compact` | Comprimir tokens |
| `/init` | Analizar proyecto |
| `/new` | Nueva sesión |
| `/undo` | Deshacer |
| `/redo` | Rehacer |
| `/share` | Compartir chat |

## Comandos Personalizados
| Comando | Acción |
|---------|--------|
| `@pentester` | Pentesting autónomo CTF Lab |
| `@forense` | Análisis forense digital |
| `@hunt` | Threat hunting proactivo |
| `@malware` | Análisis de malware |
| `@cloud-sec` | Auditoría cloud |
| `@revisar` | Code review exhaustivo |
| `@explicar` | Explicar código en español |
| `@skill` | Buscar skill de ciberseguridad |

## Gestión de OmniRoute
```bash
./scripts/omniroute-setup.sh status      # Ver estado
./scripts/omniroute-setup.sh providers   # Ver providers free
./scripts/omniroute-setup.sh dashboard   # Abrir dashboard web
./scripts/omniroute-setup.sh start       # Iniciar gateway
./scripts/omniroute-setup.sh stop        # Detener gateway
```

## Dashboard Web
```
http://localhost:20128/dashboard           # Dashboard principal
http://localhost:20128/dashboard/free-tiers # Providers gratuitos
http://localhost:20128/dashboard/providers  # Providers conectados
```

## Modo Rápido (sin TUI)
```bash
pr3t0r1agent run "tu mensaje aquí"
opencode run "explica utils.ts" -q
```

## Skills de Ciberseguridad
```bash
# Buscar skills
scripts/skills-search.sh malware
scripts/skills-search.sh forensics
scripts/skills-search.sh pentest

# Cargar skill
scripts/skills-load.sh performing-memory-forensics-with-volatility3
```

## Solución de Problemas
```bash
# PATH no encontrado
export PATH="$HOME/.opencode/bin:$PATH"

# Verificar versión
opencode --version

# Verificar OmniRoute
curl http://localhost:20128/v1/models

# Ver logs de OmniRoute
cat /tmp/omniroute.log

# Reiniciar OmniRoute
pkill -f omniroute && omniroute &
```
