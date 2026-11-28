# OpenCode Project - Guía de Configuración
## Kali Linux Custom Edition - Modelos 100% Gratuitos

---

## 📦 Modelos Gratuitos Disponibles

### 1. OpenCode Zen Free (SIN LÍMITE)
Modelos gratuitos proporcionados por el equipo de OpenCode:
| Modelo | Descripción | Precio |
|--------|-------------|--------|
| `mimo-v2.5-free` | MiMo V2.5 (principal) | **GRATIS** |
| `big-pickle` | Modelo secreto de prueba | **GRATIS** |
| `hy3-free` | Hy3 gratuito | **GRATIS** |
| `nemotron-3-ultra-free` | NVIDIA Nemotron Ultra | **GRATIS** |
| `nemotron-3.5-lightning-free` | NVIDIA Nemotron rápido | **GRATIS** |
| `muse-spark-1.2-contributor-free` | Muse Spark contribuidor | **GRATIS** |

**Cómo obtener:**
1. Ejecuta `/connect` dentro de OpenCode
2. Selecciona "OpenCode"
3. Visita `opencode.ai/auth`
4. Copia y pega tu API key

### 2. Google Gemini Flash (~1,500 req/día GRATIS)
- Obtén key gratis en `aistudio.google.com`
- Sin tarjeta de crédito
- Rate limit por minuto (no spam)
- **Modelos:** gemini-2.5-flash, gemini-2.0-flash

### 3. GitHub Copilot (50 premium req/mes GRATIS)
- Usa tu cuenta de GitHub existente
- Incluye: GPT-4o, Claude 3.5 Sonnet, Gemini 2.5 Flash
- **Cómo activar:**
  1. `/connect` → Selecciona "GitHub Copilot"
  2. Abre `github.com/login/device`
  3. Ingresa el código mostrado

### 4. OpenRouter Free (28+ modelos :free)
- Marketplace de modelos de múltiples proveedores
- 50 requests/día por defecto
- **$10 carga única → 1,000 requests/día permanente**
- **Modelos gratuitos incluyen:**
  - Meta Llama 3.3 70B
  - Mistral Small
  - Qwen 2.5 72B
  - DeepSeek R1
  - Y muchos más (busca los que terminan en `:free`)

### 5. Ollama Local (SIN LÍMITE, SIN INTERNET)
- Corre modelos en tu máquina
- 100% privado
- **Modelos recomendados:**
  - `qwen2.5-coder:7b` (código)
  - `codellama:7b` (código)
  - `llama3.2:3b` (general)
- **Configurar:** ver sección Ollama abajo

---

## 🚀 Inicio Rápido

```bash
# Ir al directorio del proyecto
cd /home/kali/opencode-project

# Ejecutar OpenCode
./scripts/start.sh

# O directamente:
opencode
```

---

## ⚙️ Configuración de API Keys

### Método 1: Desde OpenCode (Recomendado)
```bash
opencode
# Dentro del TUI:
/connect    # Configurar proveedores
/models     # Ver/cambiar modelos
```

### Método 2: Archivo de autenticación
Las keys se guardan en `~/.local/share/opencode/auth.json`

### Método 3: Variables de entorno
```bash
export GEMINI_API_KEY="tu-key-de-gemini"
export GITHUB_TOKEN="tu-token-de-github"
export OPENROUTER_API_KEY="tu-key-de-openrouter"
```

---

## 🔧 Configurar Ollama (Local, Sin Límite)

### Instalar Ollama
```bash
curl -fsSL https://ollama.ai/install.sh | sh
```

### Descargar modelo
```bash
ollama pull qwen2.5-coder:7b
```

### Ya está preconfigurado en opencode.json
El proyecto viene con Ollama configurado apuntando a `localhost:11434`.

---

## 📋 Comandos Útiles dentro de OpenCode

| Comando | Descripción |
|---------|-------------|
| `/connect` | Configurar API keys |
| `/models` | Ver/cambiar modelo activo |
| `/compact` | Comprimir conversación (ahorra tokens) |
| `/init` | Analizar proyecto y crear AGENTS.md |
| `/undo` | Deshacer cambios del agente |
| `/redo` | Rehacer cambios |
| `/share` | Compartir conversación |
| `/new` | Nueva sesión limpia |
| `Tab` | Cambiar entre Plan y Build mode |
| `Ctrl+K` | Abrir diálogo de comandos |
| `Ctrl+N` | Nueva sesión |
| `Ctrl+A` | Cambiar de sesión |
| `Esc` | Interrumpir / cerrar overlay |

---

## 🎯 Consejos para Maximizar Uso Gratuito

1. **Usa Plan mode (Tab) antes de Build mode** - Revisa el plan antes de ejecutar
2. **Ejecuta `/compact` entre tareas** - Libera espacio del contexto
3. **Configura small_model** - Usa un modelo barato para tareas internas
4. **Usa subagentes** - Mantén la investigación separada de la conversación principal
5. **Esc interrumpe** - Si el modelo va mal, interrumpe inmediatamente
6. **/new por tarea** - Empieza limpia por cada tarea diferente
7. **Modelos rotativos** - Los modelos free de Zen rotan mensualmente

---

## 📁 Estructura del Proyecto

```
opencode-project/
├── opencode.json              # Configuración principal
├── AGENTS.md                  # Reglas del agente
├── README.md                  # Este archivo
├── .opencode/
│   ├── commands/              # Comandos personalizados
│   └── agents/                # Agentes personalizados
├── scripts/
│   ├── start.sh               # Script de inicio
│   └── install.sh             # Script de instalación
└── docs/
    └── SETUP.md               # Esta documentación
```

---

## 🔐 Seguridad

- Las API keys se guardan en `~/.local/share/opencode/auth.json`
- **NUNCA** subas este archivo a repositorios públicos
- El .gitignore ya excluye archivos sensibles
- Los modelos Zen free pueden usar tus prompts para entrenamiento
- Para código sensible, usa Ollama local

---

## 🐛 Solución de Problemas

### "OpenCode no se encuentra"
```bash
export PATH="$HOME/.opencode/bin:$PATH"
```

### "No hay modelos disponibles"
- Ejecuta `/connect` y configura al menos un proveedor
- Empieza con OpenCode Zen (solo necesitas una cuenta)

### "Rate limit exceeded"
- Cambia a otro modelo con `/models`
- Usa `/compact` para reducir tokens
- Espera 1-2 minutos

### "Context window exceeded"
- Ejecuta `/compact` inmediatamente
- Inicia nueva sesión con `/new`
