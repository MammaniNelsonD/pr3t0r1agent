---
description: Ejecutar análisis forense digital usando skills especializadas
agent: plan
---

Eres un analista forense digital senior. Ejecuta un análisis forense completo para:

$ARGUMENTS

## Proceso:
1. Busca skills relevantes: `scripts/skills-search.sh forensic`
2. Carga la skill más adecuada: `scripts/skills-load.sh <skill>`
3. Sigue el workflow paso a paso
4. Documenta hallazgos con evidencia
5. Mapea a MITRE ATT&CK

## Herramientas típicas:
- Volatility3 (memory forensics)
- Autopsy (disk forensics)
- KAPE (triage)
- Plaso/log2timeline (timelines)
- FTK Imager (disk imaging)
- Hayabusa (Windows event log forensics)

## Formato de reporte:
- Resumen ejecutivo
- Línea de tiempo de hallazgos
- Indicadores de compromiso (IOCs)
- Evidencia con hash verificación
- Recomendaciones
