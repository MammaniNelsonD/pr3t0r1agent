# OmniRoute AI Gateway - Integración con PR3T0R1AGENT

## ¿Qué es OmniRoute?

OmniRoute es un **gateway de AI gratuito y open source** (MIT) que conecta 351 providers de IA a través de un solo endpoint. Ofrece:

- **351 providers** conectados
- **90+ tiers gratuitos** (sin API key o con free tier)
- **~1.51B tokens/mes gratis** de providers documentados
- **19 estrategias de routing** (auto, priority, round-robin, etc.)
- **Compresión de tokens** (15-95% de ahorro con RTK + Caveman)
- **Auto-fallback** entre providers cuando uno falla
- **Dashboard web** para monitorear uso y cuotas
- **MCP/A2A** para integración con agentes

## Beneficios para PR3T0R1AGENT

| Beneficio | Descripción |
|-----------|-------------|
| **Modelos premium gratis** | Claude, GPT, Gemini, DeepSeek vía providers free |
| **Auto-routing inteligente** | Selecciona automáticamente el mejor provider disponible |
| **Fallback automático** | Si un provider falla, cambia al siguiente sin interrumpir |
| **Ahorro de tokens** | Compresión RTK+Caveman ahorra 15-95% de tokens |
| **Dashboard de monitoreo** | Visualiza uso, cuotas y providers activos |
| **Zero-config** | `auto` mode funciona sin configuración adicional |

## Providers Gratuitos Destacados

### Free Forever (sin API key o con free tier generoso)

| Provider | Modelos | Límite |
|----------|---------|--------|
| **OpenCode Zen** | DeepSeek V4, Nemotron 3 | No token cap |
| **Kilo Code** | Auto-router, Tencent Hy3 | Free forever |
| **Qoder AI** | Qwen3-Max, Kimi-K2 | Unlimited FREE |
| **Pollinations** | GPT, Llama, Claude | No key needed |
| **Cloudflare AI** | 50+ models | 10K neurons/day |
| **Cerebras** | GLM 4.7, GPT-OSS | 1M tokens/day |
| **NVIDIA NIM** | GLM, MiniMax | ~40 RPM free |
| **Z.AI GLM** | GLM-4.7, 4.5-Flash | Free forever |
| **Baidu ERNIE** | ERNIE 4.0 | Free forever |
| **Requesty** | GPT-OSS 120B, Nemotron | Free forever |
| **SiliconFlow** | DeepSeek V3.2 / R1 | Free tier |
| **OpenRouter** | :free models | +$10 → higher RPM |
| **Hugging Face** | Open models | Free tier |
| **Groq** | Llama, Mixtral | Free tier |
| **Together AI** | Open models | Free tier |
| **Fireworks AI** | Open models | Free tier |

### Modelos Premium (vía providers con free trial)

| Provider | Modelos | Free Trial |
|----------|---------|------------|
| **AgentRouter** | Claude Opus 4, GPT-5.6 | $100 free credits |
| **Kimi** | K2, K3 | 15% extra credits |
| **Cheaper Inference** | Claude, GPT, Gemini | List price |

## Configuración

### Instalación automática
```bash
# El instalador ya incluye OmniRoute
sudo ./scripts/install.sh
```

### Instalación manual
```bash
npm install -g omniroute
```

### Verificar estado
```bash
./scripts/omniroute-setup.sh status
```

### Dashboard web
```bash
# Abrir en navegador
http://localhost:20128/dashboard
```

## Uso con PR3T0R1AGENT

### Modo automático (recomendado)
Al ejecutar `pr3t0r1agent`, OmniRoute se inicia automáticamente y el modelo default es `omniroute/auto` que:
1. Evalúa todos los providers conectados
2. Selecciona el mejor según latencia, costo y disponibilidad
3. Si falla, hace fallback al siguiente provider
4. Usa compresión para ahorrar tokens

### Cambiar modelo manualmente
Dentro de PR3T0R1AGENT:
```
/models                          # Ver todos los modelos disponibles
/model omniroute/auto/coding     # Cambiar a auto-coding
/model omniroute/auto/fast       # Cambiar a auto-fast
/model opencode/mimo-v2.5-free   # Usar Zen Free directamente
```

### Conectar providers gratuitos
1. Abre el dashboard: `http://localhost:20128/dashboard`
2. Ve a **Providers**
3. Conecta providers (OpenCode Zen, Kiro AI, etc.)
4. El modelo `auto` usará automáticamente los providers conectados

## Estrategias de Routing

| Estrategia | Descripción |
|------------|-------------|
| `auto` | 15-factores de scoring live (default) |
| `auto/coding` | Quality-first para código |
| `auto/fast` | Lowest latency first |
| `auto/cheap` | Cheapest per token first |
| `auto/offline` | Most quota/rate-limit headroom |
| `auto/smart` | Quality + 10% exploration |
| `priority` | Drain each provider before next |
| `round-robin` | Cycle through providers |
| `cost-optimized` | Minimize $ per request |

## Gestión

### Comandos del script
```bash
./scripts/omniroute-setup.sh install     # Instalar OmniRoute
./scripts/omniroute-setup.sh start       # Iniciar gateway
./scripts/omniroute-setup.sh stop        # Detener gateway
./scripts/omniroute-setup.sh status      # Ver estado
./scripts/omniroute-setup.sh dashboard   # Abrir dashboard
./scripts/omniroute-setup.sh providers   # Listar providers free
./scripts/omniroute-setup.sh configure   # Configurar OpenCode
```

### Comandos de OmniRoute directos
```bash
omniroute                    # Servidor + dashboard
omniroute chat               # TUI chat interactivo
omniroute setup-opencode     # Configurar OpenCode
omniroute providers list     # Listar providers
omniroute health             # Verificar salud
omniroute --mcp              # Modo MCP server
```

## Troubleshooting

### OmniRoute no inicia
```bash
# Ver logs
cat /tmp/omniroute.log

# Reinstalar
npm install -g omniroute

# Verificar puerto
lsof -i :20128
```

### Modelos no aparecen en /models
```bash
# Verificar que OmniRoute está corriendo
curl http://localhost:20128/v1/models

# Reiniciar OmniRoute
pkill -f omniroute
omniroute &
```

### Auto-routing no funciona
```bash
# Verificar providers conectados en dashboard
# http://localhost:20128/dashboard/providers

# Test directo
curl http://localhost:20128/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer sk_omniroute" \
  -d '{"model":"auto","messages":[{"role":"user","content":"Hello"}]}'
```

## Arquitectura

```
PR3T0R1AGENT (OpenCode)
    │
    ▼
http://localhost:20128/v1  (OmniRoute Gateway)
    │
    ├──→ OpenCode Zen (DeepSeek V4, Nemotron 3)
    ├──→ Kilo Code (Tencent Hy3)
    ├──→ Qoder AI (Qwen3-Max, Kimi-K2)
    ├──→ Cloudflare AI (50+ models)
    ├──→ Cerebras (GLM 4.7)
    ├──→ NVIDIA NIM (GLM, MiniMax)
    ├──→ Pollinations (GPT, Llama, Claude)
    ├──→ OpenRouter (:free models)
    └──→ 340+ providers más...
```

## Referencias

- [OmniRoute GitHub](https://github.com/diegosouzapw/OmniRoute)
- [OmniRoute Wiki](https://github.com/diegosouzapw/OmniRoute/wiki)
- [Free Tiers Documentation](https://github.com/diegosouzapw/OmniRoute/blob/main/docs/reference/FREE_TIERS.md)
- [CLI Tools Reference](https://github.com/diegosouzapw/OmniRoute/blob/main/docs/reference/CLI-TOOLS.md)
- [Dashboard Free Tiers](http://localhost:20128/dashboard/free-tiers)
