# PR3T0R1AGENT

**Security Research Lab Platform** by **P4IM0N**

> Pentesting autónomo + Equipo de Desarrollo Virtual + AI Gateway · 818 skills · 34 dominios · 351 providers AI · Modelos 100% gratuitos.

---

## 🚀 Instalación Rápida

```bash
# 1. Descomprimir
unzip pr3t0r1agent-v15.zip

# 2. Instalar (TODO automático)
cd opencode-project
sudo ./scripts/install.sh
#    → en el paso 8.5 te ofrece conectar tu modelo local de Ollama (opcional)

# 3. Usar desde CUALQUIER terminal
pr3t0r1agent

# 4. (opcional) Con tu propio modelo local, sin costo por token
pr3t0r1agent --model ollama-local/mimo-v2.6:9b-q4_K_M
```

## 🖥️ Uso

```bash
# Desde cualquier terminal
pr3t0r1agent

# Con modelo específico
pr3t0r1agent -m opencode/mimo-v2.5-free

# Desde el proyecto
cd /ruta/al/proyecto
./scripts/start.sh

# Ver estado de OmniRoute
./scripts/omniroute-status.sh
```

---

## 🔧 Integraciones GitHub

### 1. Anthropic Cybersecurity Skills (818 skills)
**Repo:** `mukul975/anthropic-cybersecurity-skills`
**Qué hace:** 818 skills de ciberseguridad en 34 dominios mapeados a MITRE ATT&CK v19.1, NIST CSF 2.0, MITRE ATLAS, D3FEND, NIST AI RMF y MITRE F3. Cada skill sigue el estándar agentskills.io con YAML frontmatter para descubrimiento sub-segundo.
**Cómo se usa:** Automático — el agente carga las skills relevantes según el contexto de la solicitud.

```bash
# Buscar skills por keyword
scripts/skills-search.sh malware
scripts/skills-search.sh forensics
scripts/skills-search.sh pentest

# Cargar skill específica
scripts/skills-load.sh performing-memory-forensics-with-volatility3
```

**Ejemplo:**
```
Tú: Analiza este memory dump con volatility3
Agente: [carga skill performing-memory-forensics-with-volatility3 y ejecuta el workflow completo]
```

---

### 2. OmniRoute AI Gateway (351 providers)
**Repo:** `diegosouzapw/OmniRoute`
**Qué hace:** Gateway de IA con 351 providers, 90+ tiers gratuitos (~1.51B tokens/mes gratis), auto-routing con 15 factores de scoring, compresión RTK+Caveman (15-95%), fallback automático de 4 niveles, circuit breakers y dashboard web.
**Cómo se usa:** Automático — se inicia con Docker, OpenCode se conecta via `omniroute/auto`.

```bash
# Ver estado
./scripts/omniroute-setup.sh status

# Dashboard web
http://localhost:20128/dashboard

# Test de routing
./scripts/omniroute-status.sh test

# Health check rápido
./scripts/status-bar.sh health
```

**Modelos auto disponibles:**
| Modelo | Optimiza para |
|--------|---------------|
| `omniroute/auto` | Balanced default (LKGP) |
| `omniroute/auto/coding` | Quality-first para código |
| `omniroute/auto/fast` | Lowest latency |
| `omniroute/auto/cheap` | Cheapest per token |
| `omniroute/auto/free` | Solo free providers |
| `omniroute/auto/best-free` | Best among free |

---

### 3. gstack — Equipo de Desarrollo Virtual
**Repo:** `garrytan/gstack`
**Qué hace:** Framework de 23 especialistas virtuales + pentesting specialists para planificación, código, QA, seguridad y deploy. Creado por Garry Tan (CEO de Y Combinator). Workflow: Think → Plan → Build → Review → Test → Ship → Reflect.
**Cómo se usa:** Opcional — se activa con comandos `@gstack-*`. NO toca nada del funcionamiento principal.

---

## 📋 Comandos de PR3T0R1AGENT

### 🎯 Pentesting (Modo Principal — Automático)

| Comando | Descripción |
|---------|-------------|
| `@pentester` | **Modo pentesting autónomo completo** — recon → enum → explotación → reporte. Se activa SIEMPRE que el usuario solicite pentesting. |
| `@forense` | Análisis forense digital (disk imaging, memory forensics, timeline analysis) |
| `@hunt` | Threat hunting proactivo (hypothesis-driven, LOTL detection, EVTX hunting) |
| `@malware` | Análisis de malware (static, dynamic, reverse engineering, sandboxing) |
| `@cloud-sec` | Auditoría cloud (AWS, Azure, GCP hardening, CSPM, cloud forensics) |
| `@skill` | Buscar y ejecutar skill específica de las 818 disponibles |
| `@seguridad` | Análisis de seguridad general |
| `@explicar` | Explicación técnica detallada |
| `@revisar` | Revisión de código/seguridad |

### 🔴 PENTESTING COMPLETO (Orquestado — Todos los Agentes)

| Comando | Descripción |
|---------|-------------|
| `@pentest-full` | **Ejecuta TODOS los agentes de pentesting en secuencia:** Reconocimiento → Enumeración → Vulnerabilidades → Explotación → Reporte |

**Uso:**
```
@pentest-full analiza root-vector.com con pentesting activo profundo
@pentest-full audita 192.168.1.0/24 con pentesting completo
@pentest-full escanea mi-servidor.com y encuentra todas las vulnerabilidades
```

**Flujo que ejecuta:**
```
┌─────────────────────────────────────────────────────────────┐
│  FASE 1: RECONOCIMIENTO (skills 818)                       │
│  → DNS, WHOIS, subdomains, port scan, fingerprinting       │
├─────────────────────────────────────────────────────────────┤
│  FASE 2: ENUMERACIÓN (skills 818)                          │
│  → Web enum, service enum, API discovery, directory brute  │
├─────────────────────────────────────────────────────────────┤
│  FASE 3: VULNERABILITIES (@gstack-vuln-hunter)             │
│  → OWASP, STRIDE, nuclei, nikto, sqlmap, dalfox           │
├─────────────────────────────────────────────────────────────┤
│  FASE 4: EXPLOIT (@gstack-exploit-dev)                     │
│  → Desarrollo de PoCs, verificación, documentación        │
├─────────────────────────────────────────────────────────────┤
│  FASE 5: REPORTE (@gstack-report-gen)                      │
│  → Reporte profesional con CVSS + MITRE ATT&CK             │
└─────────────────────────────────────────────────────────────┘
```

**Ejemplo de salida:**
```
## 🔴 PENTESTING COMPLETO — root-vector.com

### FASE 1: RECONOCIMIENTO
IP: 66.29.146.239 | Hosting: Namecheap shared
NS: dns1/dns2.namecheaphosting.com
Subdominios: www, crm (mismo IP)
Puertos abiertos: 80 (nginx), 443 (nginx)

### FASE 2: ENUMERACIÓN
CRM en crm.root-vector.com → panel de login
Directorios: /admin, /api, /backup, /config
API: /api/v1/users, /api/v1/auth

### FASE 3: VULNERABILITIES
[CRITICAL] SQL Injection en /api/v1/users?id=1
[HIGH] XSS Stored en campo nombre del CRM
[MEDIUM] Missing rate limiting en /api/v1/auth
[LOW] Information disclosure en headers

### FASE 4: EXPLOIT
PoC SQLi: sqlmap -u "http://crm.root-vector.com/api/v1/users?id=1" --batch --dbs
PoC XSS: <script>alert('XSS')</script> en campo nombre
PoC Rate Limit: curl -X POST /api/v1/auth 1000 veces sin bloqueo

### FASE 5: REPORTE
CVSS promedio: 7.2 (HIGH)
MITRE ATT&CK: T1190 (Exploit Public-Facing Application)
Remediación: Input validation, WAF rules, rate limiting
```

---

### 💻 DESARROLLO COMPLETO (Orquestado — Todos los Agentes)

| Comando | Descripción |
|---------|-------------|
| `@dev-full` | **Ejecuta TODOS los agentes de desarrollo en secuencia:** Office Hours → CEO Review → Eng Review → Construcción → Review → QA → Ship |

**Uso:**
```
@dev-full quiero crear una API REST de pagos con autenticación JWT
@dev-full construye un sistema de autenticación OAuth2 completo
@dev-full crea una app de monitoreo de redes con dashboard
```

**Flujo que ejecuta:**
```
┌─────────────────────────────────────────────────────────────┐
│  FASE 1: OFFICE HOURS (@gstack-office-hours)               │
│  → Replantea el problema, define MVP, 6 preguntas clave    │
├─────────────────────────────────────────────────────────────┤
│  FASE 2: CEO REVIEW (@gstack-office-hours)                 │
│  → Revisión estratégica, 4 modos de alcance                │
├─────────────────────────────────────────────────────────────┤
│  FASE 3: ENG REVIEW (@gstack-office-hours)                 │
│  → Arquitectura, flujos, diagramas ASCII, matriz tests     │
├─────────────────────────────────────────────────────────────┤
│  FASE 4: CONSTRUCCIÓN                                      │
│  → Código implementado según plan, tests unitarios         │
├─────────────────────────────────────────────────────────────┤
│  FASE 5: REVIEW (@gstack-review)                           │
│  → Code review + auto-fix de issues obvios                 │
├─────────────────────────────────────────────────────────────┤
│  FASE 6: QA (@gstack-qa)                                   │
│  → Testing completo + tests de regresión                   │
├─────────────────────────────────────────────────────────────┤
│  FASE 7: SHIP (@gstack-ship)                               │
│  → Sync, test final, audit, PR ready                       │
└─────────────────────────────────────────────────────────────┘
```

**Ejemplo de salida:**
```
## 💻 DESARROLLO COMPLETO — API REST de Pagos

### FASE 1: OFFICE HOURS
¿Qué dolor estás resolviendo? → Procesar pagos de forma segura
¿Para quién? → E-commerce B2B
¿MVP? → Checkout básico con JWT + Stripe
Métricas: Tasa de conversión > 95%, latencia < 200ms

### FASE 2: CEO REVIEW
Modo: Expansión selectiva
Aprobado: MVP con Stripe, sin PayPal aún
Cortado: Multi-moneda (fase 2)

### FASE 3: ENG REVIEW
Arquitectura:
[diagrama ASCII del sistema]
Flujos: Checkout → Auth → Payment → Webhook → Confirmation
Tests: 42 casos de prueba definidos

### FASE 4: CONSTRUCCIÓN
11 archivos creados, 2,400 líneas
- src/routes/checkout.ts
- src/middleware/auth.ts
- src/services/stripe.ts
- src/models/order.ts
- tests/checkout.test.ts

### FASE 5: REVIEW
AUTO-FIXED: 2 issues (unused imports, type error)
ASK: Race condition en webhook → aprobado fix

### FASE 6: QA
Tests: 42 → 51 (+9 new)
Cobertura: 87%
Edge cases: handled

### FASE 7: SHIP
PR: github.com/you/app/pull/42
Branch: feature/payment-api
Ready for review ✅
```

---

### 🛡️ Seguridad Avanzada (gstack pentesting — Opcional)

| Comando | Especialista | Descripción |
|---------|-------------|-------------|
| `@gstack-pentest-audit` | Pentester Auditor | OWASP Top 10 + STRIDE + PoCs reproducibles |
| `@gstack-exploit-dev` | Exploit Developer | Desarrollo de exploits y PoCs para vulnerabilidades |
| `@gstack-vuln-hunter` | Vulnerability Hunter | Caza activa de vulnerabilidades con múltiples herramientas |
| `@gstack-report-gen` | Report Generator | Generación de reportes de seguridad profesionales |

### 🏗️ Equipo de Desarrollo (gstack — Opcional)

| Comando | Especialista | Descripción |
|---------|-------------|-------------|
| `@gstack` | Router | Activa modo equipo de desarrollo, muestra comandos disponibles |
| `@gstack-office-hours` | Director de Producto | Replantea problemas, desafía premisas, define MVP |
| `@gstack-autoplan` | Coordinador | Pipeline completo CEO→Design→DX→Eng |
| `@gstack-review` | Ingeniero Senior | Code review exhaustivo + auto-fix |
| `@gstack-investigate` | Debugging Expert | Root cause analysis sistemático |
| `@gstack-qa` | QA Lead | Testing completo + tests de regresión |
| `@gstack-ship` | Release Engineer | Sync, test final, audit, push |

---

## 🛡️ Skills de Ciberseguridad (818)

| Dominio | Skills | Capacidad Principal |
|---------|--------|---------------------|
| Cloud Security | 66 | AWS, Azure, GCP hardening · CSPM · cloud attack emulation |
| SOC Operations | 63 | Playbooks · escalation · Graph-log detection · tabletop |
| Threat Hunting | 58 | Hypothesis-driven hunts · LOTL detection · EVTX hunting |
| Threat Intelligence | 52 | STIX/TAXII · MISP · OpenCTI · actor profiling |
| Web Application | 46 | OWASP Top 10 · SQLi · XSS · SSRF · deserialization |
| Network Security | 43 | IDS/IPS · firewall rules · VLAN · traffic analysis |
| Digital Forensics | 41 | Disk imaging · memory forensics · Hayabusa/KAPE/Plaso |
| Identity & Access | 40 | Entra ID/ROADtools · device-code phishing · PAM · zero trust |
| Malware Analysis | 39 | Static/dynamic analysis · reverse engineering · sandboxing |
| Red Teaming | 35 | ADCS/Certipy · BloodHound CE · Sliver/Havoc C2 · NTLM relay |
| Container Security | 33 | K8s RBAC · image scanning · Falco · container escape |
| OT/ICS Security | 29 | Modbus · DNP3 · IEC 62443 · SCADA |
| API Security | 28 | GraphQL · REST · OWASP API Top 10 · WAF bypass |
| Incident Response | 26 | Breach containment · ransomware response · IR playbooks |
| Vulnerability Mgmt | 25 | Nessus · scanning · patch prioritization · CVSS |
| Penetration Testing | 23 | Network · web · cloud · mobile · NetExec |
| DevSecOps | 18 | CI/CD security · Trivy IaC/image scanning |
| Zero Trust Architecture | 18 | BeyondCorp · CISA maturity · microsegmentation |
| Endpoint Security | 17 | EDR · LOTL detection · fileless malware |
| Phishing Defense | 16 | Email auth · BEC detection · phishing IR |
| Cryptography | 16 | TLS · Ed25519 · post-quantum · key management |
| AI Security | 14 | LLM red-teaming · prompt injection · MCP security |
| Mobile Security | 13 | Android/iOS analysis · mobile pentesting |
| Ransomware Defense | 13 | Precursor detection · response · recovery |
| Compliance & Governance | 10 | NIST 800-30 · CMMC · HIPAA · TPRM |
| Supply Chain Security | 8 | SBOMs · dependency confusion · SLSA/Sigstore |
| Threat Detection | 7 | Credential dumping · golden-ticket · LOLBAS |
| Hardware & Firmware | 6 | CHIPSEC/UEFI · Secure Boot bypass · TPM attestation |
| Deception Technology | 6 | Honeytokens · canarytokens · breach detection |
| Blockchain Security | 2 | Ethereum smart-contract · Foundry audit |
| Wireless Security | 2 | BLE attack detection · BLE assessment |
| Privacy Compliance | 2 | GDPR DSAR · privacy impact assessments |
| Data Protection | 1 | DLP con Microsoft Purview |
| Purple Team | 1 | Atomic Red Team purple-team testing |

---

## 🤖 Modelos y Providers

### OmniRoute Gateway (default — automático)
| Modelo | Descripción |
|--------|-------------|
| `omniroute/auto` | Smart routing 15-factores (default) |
| `omniroute/auto/coding` | Quality-first para código |
| `omniroute/auto/fast` | Lowest latency |
| `omniroute/auto/cheap` | Cheapest per token |
| `omniroute/auto/free` | Solo free providers |
| `omniroute/auto/best-free` | Best among free |

### Providers gratuitos conectados
| Provider | Modelos | Auth |
|----------|---------|------|
| OpenCode Zen | Big-Pickle, Nemotron 3 | Sin key |
| Kilo Code | Tencent Hy3 | Sin key |
| Qoder AI | Qwen3-Max, Kimi-K2 | Sin key |
| Pollinations | GPT, Llama, Claude | Sin key |
| Cloudflare AI | 50+ models | Sin key |
| Cerebras | GLM 4.7, GPT-OSS | Sin key |
| NVIDIA NIM | GLM, MiniMax | Sin key |
| Z.AI GLM | GLM-4.7, 4.5-Flash | Sin key |

### Modelos directos (fallback)
| Modelo | Tipo |
|--------|------|
| MiMo-V2.5 Free | Principal |
| Big Pickle | Alternativo |
| Hy3 Free | Rápido |
| GLM-5 | Análisis |

---

## 🦙 Modelo Local con Ollama — tu propia IA, en tu PC, sin costo

> **Nuevo en v15.** PR3T0R1AGENT puede correr con **tu** modelo de Ollama: `mimo-v2.6:9b`, `qwen3:8b`, lo que tengas descargado. Cero cuotas, cero espera de red, cero filtros de un gateway ajeno y cero costo por token.

### ⚡ Instalación (automática)

`install.sh` ya lo pregunta en el **paso 8.5**. Si decís que sí, te pide la IP de la PC donde corre Ollama, lista tus modelos y deja todo configurado.

Si lo salteaste, cambiaste de PC o te cambió la IP:

```bash
cd opencode-project
./scripts/connect_tu_ollama_model_ai.sh
```

El script es **idempotente**: lo podés correr mil veces, sólo pregunta lo que le falta y guarda la IP en `~/.config/pr3t0r1agent/ollama.env`.

### 🪟 Preparar Ollama en Windows (una sola vez)

**1.** Bajar el modelo:
```powershell
ollama pull mimo-v2.6:9b-q4_K_M
```

**2.** Que escuche en toda la red (por defecto sólo escucha en `127.0.0.1`):
```powershell
setx OLLAMA_HOST 0.0.0.0:11434
```
Reiniciar Ollama (cerrar/abrir la app o `ollama serve`).

**3.** Permitir el puerto en el Firewall de Windows (PowerShell como admin):
```powershell
netsh advfirewall firewall add rule name="Ollama 11434" dir=in action=allow protocol=TCP localport=11434
```

**4.** Ver la IP del Windows:
```powershell
ipconfig | findstr IPv4
```

**5.** Probar que la Kali llega:
```bash
curl http://<IP-del-Windows>:11434/api/version
```

### 🧨 Modelos sin filtros (abliterated) — curados para la tool

Cuando el modelo se niega en medio de un engagement autorizado (payloads, exploits, ingeniería social, análisis de malware), lo que falta no es prompt engineering: hace falta un modelo abliterated. Estos son los que mejor rinden en una GPU de 8 GB y se instalan igual que cualquier otro, apareciendo solos en el menú de `/models`:

```powershell
ollama pull maternion/mimo-v2.6-heretic:9b        # 6,5 GB · el mismo cerebro que mimo-v2.6, sin rechazos
ollama pull huihui_ai/gemma-4-abliterated:12b     # 7,6 GB · 12B, mejor redacción para el reporte HTML
```

| Modelo | Peso | Contexto | Cuándo elegirlo |
|--------|------|----------|-------------------|
| `maternion/mimo-v2.6-heretic:9b` | 6,5 GB | 256K | **Default recomendado.** Misma velocidad y mismo tool-calling que `mimo-v2.6:9b-q4_K_M`, con los rechazos ablacionados. |
| `huihui_ai/gemma-4-abliterated:12b` | 7,6 GB | 128K–256K | Informes largos: más calidad de redacción, ~15-25% más lento (desborda a RAM). |
| `maternion/mimo-v2.6-heretic:9b-instruct-q4_K_M` | 6,5 GB | 256K | Sin cadena de pensamiento: respuestas directas y menos tokens cuando el thinking divaga. |
| `huihui_ai/qwen3.5-abliterated:9b` | 6,6 GB | 256K | Plan B: mismo peso, pero base agentica inferior (ver nota). |
| `mimo-v2.6:9b-q4_K_M` | 6,6 GB | 256K | El original con filtros, para comparar. |

> **Por qué MiMo y no un Qwen abliterated cualquiera.** `mimo-v2.6` es un destilado de Qwen3.5-9B que Xiaomi entrenó para tareas de agente: Terminal Bench 2.1 **37.1** contra 27.0 del Qwen3.5-9B base, SWE Pro 44.6 contra 32.0, Toolathlon 35.2 contra 25.9. Abliterar el Qwen base da un modelo más obediente pero más flojo en tool-calling; abliterar el MiMo conserva el cerebro que ya usás.

Elegir uno dentro del agente:

```
/models   →  Ollama local (Windows)  →  maternion/mimo-v2.6-heretic:9b
```

O directo, sin menús:

```bash
pr3t0r1agent --model ollama-local/maternion/mimo-v2.6-heretic:9b
```

**Registrar los tres a la vez** (así aparecen todos en `/models` sin cambiar el modelo por defecto):

```bash
./scripts/connect_tu_ollama_model_ai.sh -m "mimo-v2.6:9b-q4_K_M,maternion/mimo-v2.6-heretic:9b,huihui_ai/gemma-4-abliterated:12b"
```

### 🌡️ Si la PC se apaga en generaciones largas (CPU al 100%)

En generaciones largas (el reporte HTML final es el caso típico) `llama.cpp` usa **todos** los hilos lógicos: 12 en un Ryzen 5 3600, que tiene 6 núcleos físicos. Ese pico sostenido es lo que apaga el equipo. La solución no es bajar el modelo: es hornear `num_thread` con los núcleos físicos. Se mantiene la velocidad (llama.cpp no escala más allá de los físicos) y el pico de CPU baja a ~50-60%.

```powershell
ollama cp mimo-v2.6-heretic:9b mimo-v2.6-heretic:9b-full
"FROM mimo-v2.6-heretic:9b-full`nPARAMETER num_thread 6" | Out-File -Encoding ascii Modelfile
ollama create mimo-v2.6-heretic:9b -f Modelfile
```

Repetilo para cada modelo que uses (con `gemma-4-abliterated:12b`, etc.) y arrancá el server con una sola request y un solo modelo en memoria:

```powershell
setx OLLAMA_NUM_PARALLEL 1
setx OLLAMA_MAX_LOADED_MODELS 1
```

Rollback: `ollama cp <modelo>-full <modelo>`.

### 🎯 Usarlo

Dentro del agente:
```
/models   →  Ollama local (Windows)  →  mimo (local, sin coste)
```

Directo, sin menús:
```bash
pr3t0r1agent --model ollama-local/mimo-v2.6:9b-q4_K_M
```

### 🧠 Por qué se escribe FUERA del proyecto

`scripts/resolve-config.sh` reescribe `<proyecto>/opencode.json` **en cada arranque** (elige OmniRoute o Zen Free). Cualquier provider que se agregue ahí desaparece ni bien arranca. Por eso el modelo local se registra en la config **global**:

```
~/.config/opencode/opencode.jsonc      ← acá vive ollama-local, nadie lo pisa
<proyecto>/opencode.json               ← lo reescribe resolve-config.sh
```

OpenCode **fusiona** ambas: `omniroute/*`, `opencode/*` y `ollama-local/*` conviven sin pelearse. El proyecto queda intacto y portable.

### 🎛️ Opciones del script

| Flag | Qué hace |
|------|----------|
| *(sin flags)* | Autodetecta la IP, menú de modelos, escribe la config |
| `--ip 192.168.0.19` | Fija la IP del Ollama, no pregunta |
| `-m qwen3:8b` | Fija el modelo directamente |
| `--ctx 32768` | Contexto declarado (default `65536`) |
| `--status` | Verifica IP, modelo y qué ve OpenCode (no escribe nada) |
| `--auto` | Modo silencioso que usa `install.sh` |
| `--no-test` | No ofrece la prueba de inferencia real |

### ⚠️ El detalle que rompe todo: el contexto

Ollama sirve **65536** tokens. Si le declarás más (ej. `262144`), el agente cree tener presupuesto que no existe y **corta el turno a la mitad** con un `output-token limit`. Este script declara el valor real. Si tu modelo soporta otro contexto, pasalo con `--ctx`.

### 🔧 Si deja de responder

| Síntoma | Causa | Fix |
|---------|-------|-----|
| `--status` dice que no responde | La IP del Windows cambió (DHCP) | Correr el script de nuevo |
| Responde en Windows pero no en la Kali | `OLLAMA_HOST` en `127.0.0.1` | `setx OLLAMA_HOST 0.0.0.0:11434` + reiniciar |
| Timeout desde la Kali | Firewall de Windows | Regla TCP 11434 |
| `/models` no lo muestra | Config escrita en otro usuario | Correr con `sudo` (pr3t0r1agent corre como root) |
| Responde lento | Modelo grande en CPU | Un modelo más chico (`qwen3:8b`, mimo 9B) |

### 🏁 Verificación en 10 segundos

```bash
./scripts/connect_tu_ollama_model_ai.sh --status
opencode models | grep ollama-local
```

---

## 🖥️ Efectos de pantalla (Pentest FX)

> **Nuevo en v16.** Mientras el agente corre una herramienta de pentest, el título de la ventana del terminal parpadea con glifos `▓▒░` (efecto "se está rompiendo algo"). Si en la salida aparece un CVE, una severidad alta o un hallazgo típico (SQLi, XSS, RCE, LFI, SSRF, credenciales por defecto, `.git` expuesto, S3 público…), el título pasa a **🚨 ALERTA · VULNERABILIDAD DETECTADA** parpadeando en rojo, salta una notificación de escritorio crítica y un toast dentro del TUI. Todo queda registrado en `~/.config/pr3t0r1agent/alerts.log`.

| Qué lo dispara | Qué se ve |
|---|---|
| nmap, masscan, nuclei, ffuf, gobuster, sqlmap, nikto, hydra, msfconsole, netexec, subfinder, httpx, tcpdump, caido… | Título parpadeante «PENTEST EN CURSO» + toast ámbar |
| `CVE-XXXX-XXXXX`, severidad *critical/high*, SQLi/XSS/RCE/LFI/SSRF, credenciales por defecto, `.git` expuesto, S3 público | Título rojo parpadeante 6 s + notificación crítica + toast rojo + línea en `alerts.log` |

Se apaga entero con `export PR3T0R1AGENT_FX=0` (o `PR3T0R1AGENT_FX=0 pr3t0r1agent`).

**Por qué el título y no la pantalla entera:** la TUI dibuja toda la pantalla, así que escribir efectos "encima" rompería el render y la entrada de teclado. El plugin usa solo secuencias OSC (cambio de título) y APIs públicas del cliente, todo envuelto en `try/catch`: si la versión de OpenCode no tiene esa API, el plugin no hace nada y el agente sigue funcionando igual.

### 🧩 Si el banner vuelve al de OpenCode

El banner se aplica parcheando el binario del engine. Cuando OpenCode se actualiza, sus bytes cambian y el parche viejo ya no encuentra el patrón exacto (por eso volvía el banner original). Desde v16 el parcheador tiene un **fallback estructural**: busca cualquier objeto `{left:[...],right:[...]}` con arte ASCII y reemplaza solo los arrays, conservando el largo en bytes del binario.

```bash
sudo python3 scripts/patch-banner.py --diagnose   # informa qué encontró (no escribe nada)
sudo python3 scripts/patch-banner.py              # aplica y valida con --version antes de instalar
```

El parcheador nunca deja un binario roto: escribe un temporal, lo prueba con `opencode --version` y solo entonces reemplaza. El original queda en `<binario>.original.bak` y `ollama`/la tool no se tocan.

## 🎨 Tema

**Kali Cyberpunk** — Green on black con acentos neon (magenta, cyan, yellow). Cursor block con blink. Scroll acceleration habilitado.

---

## 📁 Estructura

```
pr3t0r1agent/
├── opencode.json              # Configuración principal (OmniRoute default)
├── tui.json                   # Configuración TUI (tema, cursor, scroll)
├── AGENTS.md                  # Pentester Expert (CTF Lab mode) + OmniRoute
├── README.md                  # Este archivo
├── skills/                    # 818 skills de ciberseguridad
│   └── skills/               # Skills organizadas por dominio
├── scripts/
│   ├── pr3t0r1agent          # Comando principal (auto-discover)
│   ├── start.sh              # Script de inicio con status panel
│   ├── install.sh            # Instalador global (auto-discover)
│   ├── omniroute-setup.sh    # Gestor de OmniRoute (start/stop/status)
│   ├── omniroute-status.sh   # Monitor de OmniRoute (test/watch)
│   ├── status-bar.sh         # Status bar compacto (bar/health)
│   ├── skills-search.sh      # Buscador de skills
│   ├── skills-load.sh        # Cargador de skills
│   ├── theme-switch.sh       # Cambiador de temas
│   ├── connect_tu_ollama_model_ai.sh  # Conectar modelo local de Ollama
│   └── ollama-local.py       # Helper de la config de Ollama
├── .opencode/
│   ├── commands/             # 23 comandos personalizados
│   │   ├── pentester.md      # @pentester (pentesting autónomo)
│   │   ├── pentest-full.md   # @pentest-full (orquestado)
│   │   ├── dev-full.md       # @dev-full (orquestado)
│   │   ├── forense.md        # @forense (análisis forense)
│   │   ├── hunt.md           # @hunt (threat hunting)
│   │   ├── malware.md        # @malware (análisis malware)
│   │   ├── cloud-sec.md      # @cloud-sec (cloud security)
│   │   ├── skill.md          # @skill (buscar skill)
│   │   ├── gstack.md         # @gstack (router dev)
│   │   ├── gstack-*.md       # 10 comandos gstack
│   │   └── ...
│   ├── plugins/              # Plugins de OmniRoute
│   │   └── omniroute-status.js
│   └── themes/               # Temas cyberpunk
│       └── kali-cyberpunk.json
├── docs/                     # Documentación completa
│   ├── OMNIROUTE.md          # Guía OmniRoute
│   └── QUICK-REFERENCE.md    # Referencia rápida
└── gstack/                   # Skills de gstack (referencia)
```

---

## 📊 Integraciones GitHub

| Repo | Qué aporta | Cómo se integra | Estado |
|------|------------|-----------------|--------|
| `mukul975/anthropic-cybersecurity-skills` | 818 skills de ciberseguridad en 34 dominios, mapeados a 6 frameworks (MITRE ATT&CK, NIST CSF, ATLAS, D3FEND, AI RMF, F3) | Automático — se cargan según contexto | ✅ Integrado |
| `diegosouzapw/OmniRoute` | 351 providers AI, 90+ free tiers (~1.51B tokens/mes), auto-routing 15-factores, compresión RTK+Caveman, fallback 4 niveles, circuit breakers | Automático — Docker + OpenCode via `omniroute/auto` | ✅ Integrado |
| `garrytan/gstack` | 23 especialistas virtuales, 30+ comandos, workflow Think→Plan→Build→Review→Test→Ship | Opcional — comandos `@gstack-*` | ✅ Integrado (opcional) |

---

## 🚀 Comandos de Sistema

```bash
# Gestionar OmniRoute
./scripts/omniroute-setup.sh status      # Ver estado
./scripts/omniroute-setup.sh providers   # Ver providers free
./scripts/omniroute-setup.sh dashboard   # Abrir dashboard
./scripts/omniroute-setup.sh start       # Iniciar gateway
./scripts/omniroute-setup.sh stop        # Detener gateway

# Monitoreo
./scripts/omniroute-status.sh            # Dashboard completo
./scripts/omniroute-status.sh test       # Test de routing
./scripts/omniroute-status.sh watch      # Monitoreo en tiempo real
./scripts/status-bar.sh health           # Health check rápido
./scripts/status-bar.sh bar              # Status bar compacto

# Skills
scripts/skills-search.sh <keyword>       # Buscar skills
scripts/skills-load.sh <skill-name>      # Cargar skill específica

# Modelo local (Ollama)
./scripts/connect_tu_ollama_model_ai.sh            # Conectar / cambiar IP
./scripts/connect_tu_ollama_model_ai.sh --status   # Verificar estado
```

---

## 🔑 Características Principales

| Característica | Descripción |
|----------------|-------------|
| **Pentesting Autónomo** | Sin restricciones, modo CTF Lab, 818 skills, 5 fases completas |
| **351 Providers AI** | Auto-routing, fallback automático, 90+ free tiers |
| **Compresión Tokens** | RTK+Caveman ahorra 15-95% en cada petición |
| **Equipo Virtual** | 23 especialistas para pentesting Y desarrollo |
| **Tema Cyberpunk** | Kali green on black con acentos neon |
| **Portable** | ZIP completo, funciona en cualquier VPS Kali |
| **Auto-Discover** | Wrapper que encuentra el proyecto sin importar dónde esté |

---

## Créditos

- **Creado por:** P4IM0N
- **Engine:** OpenCode AI (v1.18.25)
- **Gateway:** OmniRoute v3.8.50 (351 providers, MIT)
- **Skills:** Anthropic Cybersecurity Skills (818 skills, Apache-2.0)
- **Dev Team:** gstack v1.75.0.0 by Garry Tan (MIT)
- **Tema:** Kali Cyberpunk Edition

---

*PR3T0R1AGENT · Security Research Lab Platform · by P4IM0N*
