# Deployment Instructions

Quick guide to deploy the Task Management application to Kubernetes.

## Prerequisites

- Docker installed and logged in (`docker login`)
- Kubernetes cluster running (Minikube recommended for local)
- kubectl installed and configured
- Your Docker Hub username

## Quick Start

### 1. Update Docker Hub Username

Replace `your-dockerhub-username` in these files with your actual username:
- `k8s/user-service/deployment.yaml` (line 18)
- `k8s/task-service/deployment.yaml` (line 18)

### 2. Build and Push Images

```bash
# Build User Service
cd services/user-service
docker build -t <your-dockerhub-username>/user-service:latest .
docker push <your-dockerhub-username>/user-service:latest

# Build Task Service
cd ../task-service
docker build -t <your-dockerhub-username>/task-service:latest .
docker push <your-dockerhub-username>/task-service:latest

cd ../..
```

### 3. Start Kubernetes (Minikube)

```bash
minikube start --driver=docker --cpus=4 --memory=4096
minikube addons enable metrics-server
```

### 4. Deploy to Kubernetes

```bash
# Deploy everything in order
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/database/
kubectl apply -f k8s/user-service/
kubectl apply -f k8s/task-service/

# Wait for pods to be ready
kubectl get pods -w
```

### 5. Access Services

```bash
# Get service URLs (Minikube)
minikube service user-service --url
minikube service task-service --url

# Or use port forwarding
kubectl port-forward svc/user-service 8001:8001
kubectl port-forward svc/task-service 8002:8002
```

### 6. Test the Application

```bash
# Create a user
curl -X POST http://localhost:8001/api/users \
  -H "Content-Type: application/json" \
  -d '{"name": "Test User", "email": "test@example.com"}'

# Create a task
curl -X POST http://localhost:8002/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title": "Test Task", "description": "Testing", "user_id": 1, "status": "pending"}'

# Get all users
curl http://localhost:8001/api/users

# Get all tasks
curl http://localhost:8002/api/tasks
```

## Verify Everything Works

```bash
# Check all resources
kubectl get all

# Check HPA
kubectl get hpa

# Check logs
kubectl logs -l app=user-service
kubectl logs -l app=task-service

# Test scaling
kubectl scale deployment user-service --replicas=3
kubectl get pods
```

## Cleanup

```bash
# Delete all resources
kubectl delete -f k8s/task-service/
kubectl delete -f k8s/user-service/
kubectl delete -f k8s/database/
kubectl delete -f k8s/secrets.yaml

# Stop Minikube
minikube stop
```

## Troubleshooting

See [TESTING.md](TESTING.md) for detailed troubleshooting guide.

### Common Issues

**Pods not starting?**
```bash
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

**Can't access services?**
```bash
# Use port-forward instead of NodePort
kubectl port-forward svc/user-service 8001:8001
```

**HPA not working?**
```bash
minikube addons enable metrics-server
kubectl get hpa
```

## Next Steps

- See [TESTING.md](TESTING.md) for comprehensive testing guide
- See [ARCHITECTURE.md](ARCHITECTURE.md) for architecture details
- See service READMEs for API documentation:
  - `services/user-service/README.md`
  - `services/task-service/README.md`
