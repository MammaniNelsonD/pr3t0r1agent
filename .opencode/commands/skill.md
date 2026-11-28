---
description: Buscar y usar una skill de ciberseguridad
---

Busca y carga la skill de ciberseguridad más relevante para la tarea solicitada.

Tarea del usuario: $ARGUMENTS

## Pasos a seguir:

1. **Buscar skills relevantes** ejecutando:
```bash
scripts/skills-search.sh <término_clave>
```

2. **Cargar la skill** más relevante:
```bash
scripts/skills-load.sh <nombre-skill>
```

3. **Analizar** el workflow de la skill:
   - ¿Cuándo se usa?
   - ¿Qué prerrequisitos necesito?
   - ¿Cuál es el paso a paso?

4. **Ejecutar** el workflow paso a paso
   - Seguir las instrucciones exactas de la skill
   - Reportar progreso en cada paso

5. **Verificar** resultados usando la sección Verification de la skill
   - Confirmar IOCs
   - Mapear hallazgos a MITRE ATT&CK

Si no encuentras una skill exacta, busca por términos relacionados o usa tu conocimiento combinado con la estructura de las skills.
