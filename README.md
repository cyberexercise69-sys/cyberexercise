# Open SOC — Community Security Operations Center

One-command SOC deployment for small organisations (10-15 systems).

## Quick Start
```bash
git clone https://github.com/yourorg/open-soc.git
cd open-soc
sudo bash install.sh
```

## What's Included
| Tool | Purpose | Port |
|------|---------|------|
| Wazuh SIEM | Log analysis & threat detection | 443 |
| Suricata | Network intrusion detection | - |
| TheHive | Incident response | 9000 |
| MISP | Threat intelligence | 8080 |
| Shuffle SOAR | Security automation | 3001 |

## Requirements
- Ubuntu 20.04 or 22.04 LTS
- 16GB RAM minimum (32GB recommended)
- 100GB disk space
- Docker installed

## Deploy Agents
```bash
# Linux systems
sudo bash agents/deploy-linux.sh

# Windows (PowerShell as Admin)
.\agents\deploy-windows.ps1
```
