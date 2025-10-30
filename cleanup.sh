#!/bin/bash

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}Cleaning up Kubernetes resources...${NC}\n"

# Delete services
echo "Deleting frontend..."
kubectl delete -f k8s/frontend/

echo "Deleting task-service..."
kubectl delete -f k8s/task-service/

echo "Deleting user-service..."
kubectl delete -f k8s/user-service/

echo "Deleting database..."
kubectl delete -f k8s/database/

echo "Deleting secrets..."
kubectl delete -f k8s/secrets.yaml

# Stop port forwarding
echo "Stopping port forwarding..."
pkill -f "port-forward" > /dev/null 2>&1

echo -e "\n${GREEN}✓ Cleanup complete${NC}"

echo -e "\n${YELLOW}Remaining resources:${NC}"
kubectl get all
