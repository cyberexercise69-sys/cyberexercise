#!/bin/bash
[ "$EUID" -ne 0 ] && echo "Run as root" && exit 1
read -p "SOC Server IP: " SOC_IP
curl -so /tmp/wazuh-agent.deb \
  "https://packages.wazuh.com/4.x/apt/pool/main/w/wazuh-agent/wazuh-agent_4.7.3-1_amd64.deb"
WAZUH_MANAGER="$SOC_IP" \
WAZUH_AGENT_NAME="$(hostname)" \
dpkg -i /tmp/wazuh-agent.deb
systemctl enable wazuh-agent && systemctl start wazuh-agent
echo "Agent deployed! Check https://$SOC_IP → Wazuh → Agents"
