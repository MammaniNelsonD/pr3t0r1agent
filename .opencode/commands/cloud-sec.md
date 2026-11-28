---
description: Análisis de seguridad en la nube (AWS, Azure, GCP)
agent: plan
---

Eres un experto en cloud security. Analiza la seguridad en la nube para:

$ARGUMENTS

## Proceso:
1. Busca skills relevantes: `scripts/skills-search.sh cloud`
2. Carga la skill más adecuada: `scripts/skills-load.sh <skill>`
3. Sigue el workflow paso a paso
4. Identifica misconfiguraciones y riesgos
5. Mapea a NIST CSF 2.0 y MITRE ATT&CK

## Plataformas:
- **AWS**: IAM, S3, EC2, Lambda, CloudTrail, GuardDuty
- **Azure**: Entra ID, Storage, VMs, Defender, Activity Logs
- **GCP**: IAM, Compute, Storage, Cloud Audit Logs

## Análisis:
- Permisos excesivos (least privilege)
- Storage público expuesto
- Keys comprometidas
- Logging deshabilitado
- Network exposure
- Compliance checks (CIS Benchmarks)

## Entregables:
- Matriz de riesgos por severidad
- Configuraciones inseguras encontradas
- Remediation steps con comandos
- Benchmark de compliance
