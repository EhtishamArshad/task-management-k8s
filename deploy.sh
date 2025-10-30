#!/bin/bash

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Task Management K8s Deployment${NC}"
echo -e "${GREEN}================================${NC}\n"

# Check if Docker Hub username is provided
if [ -z "$1" ]; then
    echo -e "${RED}Error: Docker Hub username not provided${NC}"
    echo "Usage: ./deploy.sh <your-dockerhub-username>"
    exit 1
fi

DOCKERHUB_USERNAME=$1

echo -e "${YELLOW}Step 1: Building Docker images...${NC}"

# Build User Service
echo "Building user-service..."
cd services/user-service
docker build -t ${DOCKERHUB_USERNAME}/user-service:latest .
if [ $? -ne 0 ]; then
    echo -e "${RED}Failed to build user-service${NC}"
    exit 1
fi
cd ../..

# Build Task Service
echo "Building task-service..."
cd services/task-service
docker build -t ${DOCKERHUB_USERNAME}/task-service:latest .
if [ $? -ne 0 ]; then
    echo -e "${RED}Failed to build task-service${NC}"
    exit 1
fi
cd ../..

# Build Frontend
echo "Building frontend..."
cd services/frontend
docker build -t ${DOCKERHUB_USERNAME}/frontend:latest .
if [ $? -ne 0 ]; then
    echo -e "${RED}Failed to build frontend${NC}"
    exit 1
fi
cd ../..

echo -e "${GREEN}✓ Images built successfully${NC}\n"

echo -e "${YELLOW}Step 2: Pushing images to Docker Hub...${NC}"
docker push ${DOCKERHUB_USERNAME}/user-service:latest
docker push ${DOCKERHUB_USERNAME}/task-service:latest
docker push ${DOCKERHUB_USERNAME}/frontend:latest
echo -e "${GREEN}✓ Images pushed successfully${NC}\n"

echo -e "${YELLOW}Step 3: Updating Kubernetes deployment files...${NC}"
# Update deployment files with correct Docker Hub username
sed -i "s|your-dockerhub-username|${DOCKERHUB_USERNAME}|g" k8s/user-service/deployment.yaml
sed -i "s|your-dockerhub-username|${DOCKERHUB_USERNAME}|g" k8s/task-service/deployment.yaml
sed -i "s|your-dockerhub-username|${DOCKERHUB_USERNAME}|g" k8s/frontend/deployment.yaml
echo -e "${GREEN}✓ Deployment files updated${NC}\n"

echo -e "${YELLOW}Step 4: Deploying to Kubernetes...${NC}"

# Deploy secrets
echo "Deploying secrets..."
kubectl apply -f k8s/secrets.yaml

# Deploy database
echo "Deploying database..."
kubectl apply -f k8s/database/

# Wait for postgres to be ready
echo "Waiting for postgres to be ready..."
kubectl wait --for=condition=ready pod -l app=postgres --timeout=120s

# Deploy user service
echo "Deploying user-service..."
kubectl apply -f k8s/user-service/

# Wait for user-service to be ready
echo "Waiting for user-service to be ready..."
kubectl wait --for=condition=ready pod -l app=user-service --timeout=120s

# Deploy task service
echo "Deploying task-service..."
kubectl apply -f k8s/task-service/

# Wait for task-service to be ready
echo "Waiting for task-service to be ready..."
kubectl wait --for=condition=ready pod -l app=task-service --timeout=120s

# Deploy frontend
echo "Deploying frontend..."
kubectl apply -f k8s/frontend/

# Wait for frontend to be ready
echo "Waiting for frontend to be ready..."
kubectl wait --for=condition=ready pod -l app=frontend --timeout=120s

echo -e "${GREEN}✓ All services deployed${NC}\n"

echo -e "${YELLOW}Step 5: Checking deployment status...${NC}"
kubectl get all
echo ""

echo -e "${YELLOW}Step 6: Setting up port forwarding...${NC}"

# Kill any existing port forwards
echo "Stopping any existing port forwards..."
pkill -f "port-forward" > /dev/null 2>&1

# Start port forwarding in background
echo "Starting port forward for user-service on localhost:8001..."
kubectl port-forward svc/user-service 8001:8001 > /dev/null 2>&1 &
USER_PID=$!

echo "Starting port forward for task-service on localhost:8002..."
kubectl port-forward svc/task-service 8002:8002 > /dev/null 2>&1 &
TASK_PID=$!

echo "Starting port forward for frontend on localhost:3000..."
kubectl port-forward svc/frontend 3000:3000 > /dev/null 2>&1 &
FRONTEND_PID=$!

# Wait a moment for port forwards to establish
sleep 3

# Test if port forwards are working
echo "Testing connections..."
if curl -s http://localhost:8001/health > /dev/null 2>&1; then
    echo -e "${GREEN}✓ User Service accessible at http://localhost:8001${NC}"
else
    echo -e "${RED}✗ User Service port forward may not be ready yet${NC}"
fi

if curl -s http://localhost:8002/health > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Task Service accessible at http://localhost:8002${NC}"
else
    echo -e "${RED}✗ Task Service port forward may not be ready yet${NC}"
fi

if curl -s http://localhost:3000/health > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Frontend accessible at http://localhost:3000${NC}"
else
    echo -e "${RED}✗ Frontend port forward may not be ready yet${NC}"
fi

echo -e "${GREEN}✓ Port forwarding configured${NC}\n"

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}================================${NC}\n"

echo -e "Services are now accessible at:"
echo -e "${GREEN}• Frontend (Web UI): http://localhost:3000${NC}"
echo -e "${GREEN}• User Service API: http://localhost:8001${NC}"
echo -e "${GREEN}• Task Service API: http://localhost:8002${NC}"
echo ""
echo -e "Port forwarding PIDs:"
echo -e "• Frontend: ${FRONTEND_PID}"
echo -e "• User Service: ${USER_PID}"
echo -e "• Task Service: ${TASK_PID}"
echo ""
echo -e "${YELLOW}🌐 Open your browser and visit: http://localhost:3000${NC}"
echo ""
echo -e "${YELLOW}Or test with curl commands:${NC}"
echo "# Health checks"
echo -e "${YELLOW}curl http://localhost:8001/health${NC}"
echo -e "${YELLOW}curl http://localhost:8002/health${NC}"
echo -e "${YELLOW}curl http://localhost:3000/health${NC}"
echo ""
echo "# Create a user"
echo -e "${YELLOW}curl -X POST http://localhost:8001/api/users -H \"Content-Type: application/json\" -d '{\"name\": \"John Doe\", \"email\": \"john@example.com\"}'${NC}"
echo ""
echo "# Create a task"
echo -e "${YELLOW}curl -X POST http://localhost:8002/api/tasks -H \"Content-Type: application/json\" -d '{\"title\": \"Test Task\", \"user_id\": 1, \"status\": \"pending\"}'${NC}"
echo ""
echo -e "${YELLOW}Other Useful Commands:${NC}"
echo "# View logs"
echo -e "${YELLOW}kubectl logs -l app=user-service${NC}"
echo -e "${YELLOW}kubectl logs -l app=task-service${NC}"
echo ""
echo "# Stop port forwarding"
echo -e "${YELLOW}pkill -f port-forward${NC}"
echo ""
echo "# Restart port forwarding"
echo -e "${YELLOW}kubectl port-forward svc/user-service 8001:8001 &${NC}"
echo -e "${YELLOW}kubectl port-forward svc/task-service 8002:8002 &${NC}"
echo ""
echo "# Cleanup everything"
echo -e "${YELLOW}./cleanup.sh${NC}"
