---
description: Análisis de seguridad del código
agent: plan
---

Realiza un análisis de seguridad del siguiente código/archivo:

$ARGUMENTS

Enfócate en:
1. **Vulnerabilidades OWASP Top 10**
2. **Secretos expuestos** (API keys, passwords, tokens hardcodeados)
3. **Inyección de código** (SQL, XSS, Command injection)
4. **Autenticación/Autorización** (bypasses, permisos incorrectos)
5. **Dependencias vulnerables** (outdated packages)
6. **Configuración insegura** (debug mode, CORS, headers)

Para cada hallazgo reporta:
- 📍 Ubicación exacta
- 🔴 Severidad (Crítica/Alta/Media/Baja)
- 📝 Descripción del problema
- ✅ Cómo corregirlo con código de ejemplo
