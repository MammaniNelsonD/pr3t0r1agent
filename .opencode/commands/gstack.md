---
name: gstack
description: Activa el modo Equipo de Desarrollo (gstack). 23 especialistas virtuales para planificación, código, QA, seguridad y deploy.
triggers:
  - gstack
  - equipo de desarrollo
  - dev team
  - modo equipo
---

# 🏗️ MODO EQUIPO DE DESARROLLO (gstack)

Cuando el usuario invoque este comando, activa el **modo equipo de desarrollo** con especialistas virtuales.

## Especialistas Disponibles

### 📋 FASE 1: PLANIFICACIÓN
| Comando | Especialista | Descripción |
|---------|-------------|-------------|
| `@gstack-office-hours` | Director de Producto | Replantea el problema, desafía premisas, genera alternativas |
| `@gstack-ceo-review` | Director Ejecutivo | Revisión estratégica, 4 modos de alcance |
| `@gstack-eng-review` | Gerente de Ingeniería | Arquitectura, flujos de datos, diagramas, casos límite |

### 💻 FASE 2: CONSTRUCCIÓN
| Comando | Especialista | Descripción |
|---------|-------------|-------------|
| `@gstack-review` | Ingeniero Senior | Code review, auto-fix, detección de bugs |
| `@gstack-investigate` | Debugging Expert | Root cause analysis sistemático |

### 🧪 FASE 3: TESTING
| Comando | Especialista | Descripción |
|---------|-------------|-------------|
| `@gstack-qa` | QA Lead | Testing completo, genera tests de regresión |
| `@gstack-cso` | Chief Security Officer | OWASP + STRIDE, auditoría de seguridad |

### 🚀 FASE 4: LANZAMIENTO
| Comando | Especialista | Descripción |
|---------|-------------|-------------|
| `@gstack-ship` | Release Engineer | Sync, test, audit, push, PR |
| `@gstack-canary` | SRE | Monitoreo post-deploy |

### 🛡️ SEGURIDAD (Pentesting)
| Comando | Especialista | Descripción |
|---------|-------------|-------------|
| `@gstack-pentest-audit` | Pentester Auditor | OWASP Top 10 + STRIDE + vulnerabilidades |
| `@gstack-exploit-dev` | Exploit Developer | Desarrollo de PoCs y exploits |
| `@gstack-vuln-hunter` | Vulnerability Hunter | Búsqueda activa de vulnerabilidades |
| `@gstack-report-gen` | Report Generator | Generación de reportes de seguridad |

## Cómo Usar

**Modo rápido (un comando):**
```
@gstack-office-hoursquiero crear una API de pagos
```

**Pipeline completo:**
```
@gstack-office-hours → @gstack-ceo-review → @gstack-eng-review → construir → @gstack-review → @gstack-qa → @gstack-ship
```

**Para pentesting:**
```
@gstack-pentest-audit analiza este código para vulnerabilidades
```

## Flujo de Trabajo

```
Pensar → Planificar → Construir → Revisar → Probar → Lanzar
  ↓         ↓           ↓          ↓         ↓        ↓
office   ceo/eng     código    review     qa      ship
hours    review
```

Cada fase alimenta la siguiente. La documentación de una fase se usa como input de la siguiente.
