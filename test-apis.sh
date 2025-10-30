#!/bin/bash

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}Testing Task Management APIs${NC}"
echo -e "${BLUE}================================${NC}\n"

# Check if services are accessible
echo -e "${YELLOW}Checking service health...${NC}\n"

echo -e "${GREEN}User Service Health:${NC}"
curl -s http://localhost:8001/health | jq . 2>/dev/null || curl -s http://localhost:8001/health
echo -e "\n"

echo -e "${GREEN}Task Service Health:${NC}"
curl -s http://localhost:8002/health | jq . 2>/dev/null || curl -s http://localhost:8002/health
echo -e "\n"

# Create users
echo -e "${YELLOW}Creating users...${NC}\n"

echo -e "${GREEN}Creating User 1:${NC}"
curl -s -X POST http://localhost:8001/api/users \
  -H "Content-Type: application/json" \
  -d '{"name": "John Doe", "email": "john@example.com"}' | jq . 2>/dev/null || \
curl -s -X POST http://localhost:8001/api/users \
  -H "Content-Type: application/json" \
  -d '{"name": "John Doe", "email": "john@example.com"}'
echo -e "\n"

echo -e "${GREEN}Creating User 2:${NC}"
curl -s -X POST http://localhost:8001/api/users \
  -H "Content-Type: application/json" \
  -d '{"name": "Jane Smith", "email": "jane@example.com"}' | jq . 2>/dev/null || \
curl -s -X POST http://localhost:8001/api/users \
  -H "Content-Type: application/json" \
  -d '{"name": "Jane Smith", "email": "jane@example.com"}'
echo -e "\n"

# Get all users
echo -e "${YELLOW}Fetching all users...${NC}\n"
curl -s http://localhost:8001/api/users | jq . 2>/dev/null || curl -s http://localhost:8001/api/users
echo -e "\n"

# Create tasks
echo -e "${YELLOW}Creating tasks...${NC}\n"

echo -e "${GREEN}Creating Task 1:${NC}"
curl -s -X POST http://localhost:8002/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title": "Complete K8s Assignment", "description": "Build microservices application", "user_id": 1, "status": "in-progress"}' | jq . 2>/dev/null || \
curl -s -X POST http://localhost:8002/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title": "Complete K8s Assignment", "description": "Build microservices application", "user_id": 1, "status": "in-progress"}'
echo -e "\n"

echo -e "${GREEN}Creating Task 2:${NC}"
curl -s -X POST http://localhost:8002/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title": "Write Documentation", "description": "Document the architecture", "user_id": 1, "status": "pending"}' | jq . 2>/dev/null || \
curl -s -X POST http://localhost:8002/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title": "Write Documentation", "description": "Document the architecture", "user_id": 1, "status": "pending"}'
echo -e "\n"

echo -e "${GREEN}Creating Task 3:${NC}"
curl -s -X POST http://localhost:8002/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title": "Record Video", "description": "Record demo video", "user_id": 2, "status": "pending"}' | jq . 2>/dev/null || \
curl -s -X POST http://localhost:8002/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title": "Record Video", "description": "Record demo video", "user_id": 2, "status": "pending"}'
echo -e "\n"

# Get all tasks
echo -e "${YELLOW}Fetching all tasks...${NC}\n"
curl -s http://localhost:8002/api/tasks | jq . 2>/dev/null || curl -s http://localhost:8002/api/tasks
echo -e "\n"

# Get tasks by user
echo -e "${YELLOW}Fetching tasks for User 1...${NC}\n"
curl -s http://localhost:8002/api/tasks/user/1 | jq . 2>/dev/null || curl -s http://localhost:8002/api/tasks/user/1
echo -e "\n"

# Update a task
echo -e "${YELLOW}Updating Task 1 status to 'completed'...${NC}\n"
curl -s -X PUT http://localhost:8002/api/tasks/1 \
  -H "Content-Type: application/json" \
  -d '{"status": "completed"}' | jq . 2>/dev/null || \
curl -s -X PUT http://localhost:8002/api/tasks/1 \
  -H "Content-Type: application/json" \
  -d '{"status": "completed"}'
echo -e "\n"

# Get specific user
echo -e "${YELLOW}Fetching User 1...${NC}\n"
curl -s http://localhost:8001/api/users/1 | jq . 2>/dev/null || curl -s http://localhost:8001/api/users/1
echo -e "\n"

# Get specific task
echo -e "${YELLOW}Fetching Task 1 (should be completed now)...${NC}\n"
curl -s http://localhost:8002/api/tasks/1 | jq . 2>/dev/null || curl -s http://localhost:8002/api/tasks/1
echo -e "\n"

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}Testing Complete!${NC}"
echo -e "${BLUE}================================${NC}\n"

echo -e "${GREEN}Summary of available endpoints:${NC}"
echo -e "User Service (http://localhost:8001):"
echo -e "  GET    /health"
echo -e "  GET    /api/users"
echo -e "  GET    /api/users/<id>"
echo -e "  POST   /api/users"
echo -e "  PUT    /api/users/<id>"
echo -e "  DELETE /api/users/<id>"
echo ""
echo -e "Task Service (http://localhost:8002):"
echo -e "  GET    /health"
echo -e "  GET    /api/tasks"
echo -e "  GET    /api/tasks/<id>"
echo -e "  GET    /api/tasks/user/<user_id>"
echo -e "  POST   /api/tasks"
echo -e "  PUT    /api/tasks/<id>"
echo -e "  DELETE /api/tasks/<id>"
