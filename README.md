# Task Management Microservices Application

A cloud-native task management system built with microservices architecture, deployed on Kubernetes.

## 📋 Overview

This application demonstrates a microservices-based architecture with the following components:
- **Frontend Service**: Web-based user interface
- **User Service**: Manages user accounts and profiles
- **Task Service**: Manages tasks and assignments
- **PostgreSQL Database**: Persistent data storage

## 🏗️ Architecture

```
┌─────────────┐
│   Browser   │
└──────┬──────┘
       │
       ▼
┌──────────────────────────────────────┐
│       Kubernetes Cluster             │
│                                      │
│  ┌────────────┐                     │
│  │  Frontend  │                     │
│  │ (Port 3000)│                     │
│  └──────┬─────┘                     │
│         │                            │
│         ▼                            │
│  ┌──────────────┐  ┌─────────────┐ │
│  │ User Service │  │Task Service │ │
│  │  (Port 8001) │◄─┤ (Port 8002) │ │
│  └──────┬───────┘  └──────┬──────┘ │
│         │                 │         │
│         └────────┬────────┘         │
│                  ▼                  │
│         ┌────────────────┐          │
│         │   PostgreSQL   │          │
│         │  (Port 5432)   │          │
│         └────────────────┘          │
│                                      │
└──────────────────────────────────────┘
```

## ✨ Features

### Frontend (Web UI)
- Create and manage users
- Create and manage tasks
- Real-time updates
- Color-coded task status

### User Service
- Create new users
- Get user details
- Update user information
- Delete users
- List all users

### Task Service
- Create tasks assigned to users
- Get task details
- Update task status and details
- Delete tasks
- List all tasks
- Filter tasks by user

## 🚀 Quick Start

### Prerequisites
- Docker & Docker Hub account
- Kubernetes cluster (Minikube, Kind, or cloud provider)
- kubectl configured
- Python 3.9+ (for local development)

### Local Development (Docker Compose)

```bash
# Start all services
docker-compose up --build

# Access the application
# Frontend: http://localhost:3000
# User Service: http://localhost:8001
# Task Service: http://localhost:8002

# Test User Service
curl http://localhost:8001/api/users

# Test Task Service
curl http://localhost:8002/api/tasks
```

### Kubernetes Deployment

**Important:** Before deploying, replace `your-dockerhub-username` in the deployment files:
- `k8s/user-service/deployment.yaml`
- `k8s/task-service/deployment.yaml`

```bash
# Build and push images to Docker Hub
cd services/user-service
docker build -t <your-dockerhub-username>/user-service:latest .
docker push <your-dockerhub-username>/user-service:latest

cd ../task-service
docker build -t <your-dockerhub-username>/task-service:latest .
docker push <your-dockerhub-username>/task-service:latest

cd ../frontend
docker build -t <your-dockerhub-username>/frontend:latest .
docker push <your-dockerhub-username>/frontend:latest

# Deploy to Kubernetes
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/database/
kubectl apply -f k8s/user-service/
kubectl apply -f k8s/task-service/
kubectl apply -f k8s/frontend/

# Check deployment status
kubectl get pods
kubectl get services

# Access the application
minikube service frontend --url
# Or use port forwarding:
kubectl port-forward svc/frontend 3000:3000
```

**Then open your browser and visit: http://localhost:3000**

## 📡 API Endpoints

### User Service (Port 8001)

```bash
# Create a user
POST /api/users
Body: {"name": "John Doe", "email": "john@example.com"}

# Get all users
GET /api/users

# Get specific user
GET /api/users/<id>

# Update user
PUT /api/users/<id>
Body: {"name": "Jane Doe", "email": "jane@example.com"}

# Delete user
DELETE /api/users/<id>
```

### Task Service (Port 8002)

```bash
# Create a task
POST /api/tasks
Body: {"title": "Complete assignment", "description": "Finish K8s project", "user_id": 1, "status": "pending"}

# Get all tasks
GET /api/tasks

# Get specific task
GET /api/tasks/<id>

# Get tasks by user
GET /api/tasks/user/<user_id>

# Update task
PUT /api/tasks/<id>
Body: {"title": "Updated title", "status": "completed"}

# Delete task
DELETE /api/tasks/<id>
```

## 🔧 Technology Stack

- **Backend**: Python 3.9, Flask
- **Database**: PostgreSQL 13
- **ORM**: SQLAlchemy
- **Containerization**: Docker
- **Orchestration**: Kubernetes
- **Container Registry**: Docker Hub

## 👨‍💻 Author

Ehtisham Arshad - Cloud Computing Assignment

## 📄 License

This project is for educational purposes as part of a university assignment.
