#!/bin/bash
set -e

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; BLUE='\033[0;34m'; NC='\033[0m'

echo -e "${BLUE}"
echo "  ██████╗ ██████╗ ███████╗███╗   ██╗    ███████╗ ██████╗  ██████╗ "
echo "  ██╔══██╗██╔══██╗██╔════╝████╗  ██║    ██╔════╝██╔═══██╗██╔════╝ "
echo "  ██║   ██║██████╔╝█████╗  ██╔██╗ ██║    ███████╗██║   ██║██║      "
echo "  ██║   ██║██╔═══╝ ██╔══╝  ██║╚██╗██║    ╚════██║██║   ██║██║      "
echo "  ╚██████╔╝██║     ███████╗██║ ╚████║    ███████║╚██████╔╝╚██████╗ "
echo "   ╚═════╝ ╚═╝     ╚══════╝╚═╝  ╚═══╝    ╚══════╝ ╚═════╝  ╚═════╝ "
echo -e "${NC}"
echo -e "${CYAN}  Community Security Operations Center${NC}"
echo -e "${CYAN}  Wazuh + Suricata + TheHive + MISP + Shuffle SOAR${NC}"
echo ""

[ "$EUID" -ne 0 ] && echo -e "${RED}[✗] Run as root: sudo bash install.sh${NC}" && exit 1

# System checks
RAM=$(free -g | awk '/^Mem:/{print $2}')
DISK=$(df -BG / | awk 'NR==2{print $4}' | tr -d 'G')
echo -e "${GREEN}[✓]${NC} RAM: ${RAM}GB | Free Disk: ${DISK}GB"
[ "$RAM" -lt 8 ] && echo -e "${YELLOW}[!] Warning: ${RAM}GB RAM. Minimum 16GB recommended.${NC}"
[ "$DISK" -lt 50 ] && echo -e "${YELLOW}[!] Warning: ${DISK}GB disk free. Minimum 100GB recommended.${NC}"

# Install Docker if missing
if ! command -v docker &>/dev/null; then
  echo -e "${CYAN}[i]${NC} Installing Docker..."
  curl -fsSL https://get.docker.com | bash
  systemctl enable docker && systemctl start docker
  echo -e "${GREEN}[✓]${NC} Docker installed"
else
  echo -e "${GREEN}[✓]${NC} Docker: $(docker --version | cut -d' ' -f3 | tr -d ',')"
fi

# Kernel settings
sysctl -w vm.max_map_count=262144 >/dev/null
echo "vm.max_map_count=262144" >> /etc/sysctl.conf
swapoff -a
echo -e "${GREEN}[✓]${NC} Kernel parameters configured"

# Detect network interface
DEFAULT_IFACE=$(ip route | grep default | awk '{print $5}' | head -1)
echo ""
echo -e "${BOLD}Available network interfaces:${NC}"
ip link show | grep -E "^[0-9]" | awk '{print "  "$2}' | tr -d ':'
echo ""
read -p "$(echo -e ${CYAN})Network interface for Suricata [${DEFAULT_IFACE}]: $(echo -e ${NC})" IFACE
IFACE=${IFACE:-$DEFAULT_IFACE}
sed -i "s/-i enp4s0/-i ${IFACE}/g" docker-compose.yml
echo -e "${GREEN}[✓]${NC} Suricata interface: $IFACE"

# Shuffle database permissions
mkdir -p shuffle-database
chown -R 1000:1000 shuffle-database
echo -e "${GREEN}[✓]${NC} Shuffle database configured"

# Fix shuffle-database path in docker-compose.yml
INSTALL_DIR=$(pwd)
sed -i "s|/home/lab/opensoc/shuffle-database|${INSTALL_DIR}/shuffle-database|g" docker-compose.yml
echo -e "${GREEN}[✓]${NC} Paths configured for: $INSTALL_DIR"

# Generate Wazuh certificates
echo -e "${CYAN}[i]${NC} Generating SSL certificates..."
docker compose -f generate-indexer-certs.yml run --rm generator
echo -e "${GREEN}[✓]${NC} Certificates generated"

# Start all services
echo ""
echo -e "${CYAN}[i]${NC} Starting all SOC services..."
docker compose up -d
echo ""
echo -e "${CYAN}[i]${NC} Waiting 90 seconds for services to initialize..."
sleep 90

# Final status
echo ""
echo -e "${BOLD}${GREEN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${GREEN}║           OPEN SOC IS READY!                         ║${NC}"
echo -e "${BOLD}${GREEN}╚══════════════════════════════════════════════════════╝${NC}"
echo ""
docker compose ps --format "table {{.Name}}\t{{.Status}}"
echo ""
SERVER_IP=$(hostname -I | awk '{print $1}')
echo -e "${BOLD}Access your SOC at:${NC}"
echo -e "  ${CYAN}Wazuh SIEM:${NC}   https://${SERVER_IP}     (admin / SecretPassword)"
echo -e "  ${CYAN}TheHive:${NC}      http://${SERVER_IP}:9000  (create on first login)"
echo -e "  ${CYAN}MISP:${NC}         http://${SERVER_IP}:8080  (admin@opensoc.local / OpenSOC@2024!)"
echo -e "  ${CYAN}Shuffle SOAR:${NC} http://${SERVER_IP}:3001  (create on first login)"
echo ""
echo -e "${BOLD}Deploy agents on your systems:${NC}"
echo -e "  ${CYAN}Linux:${NC}   sudo bash agents/deploy-linux.sh"
echo -e "  ${CYAN}Windows:${NC} Run agents\\deploy-windows.ps1 as Administrator"
echo ""
echo -e "${YELLOW}[!] Default Wazuh password is 'SecretPassword' — change it after login!${NC}"
