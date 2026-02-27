#!/bin/bash
cd ~/opensoc/wazuh-docker/single-node
sudo docker compose up -d
echo "Waiting for services..."
sleep 30
sudo docker compose ps
echo ""
echo "Access your SOC:"
echo "  Wazuh:   https://localhost    (admin/SecretPassword)"
echo "  TheHive: http://localhost:9000"
echo "  MISP:    http://localhost:8080 (admin@opensoc.local/OpenSOC@2024!)"
echo "  Shuffle: http://localhost:3001 (admin/OpenSOC@2024!)"
