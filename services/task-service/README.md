# Task Service

Manages tasks and assignments for the Task Management application. This service communicates with the User Service to validate user existence.

## Features
- Create new tasks assigned to users
- Retrieve task information
- Update task details and status
- Delete tasks
- List all tasks (with optional filtering)
- Get tasks by user ID

## Inter-Service Communication
This service validates user IDs by making HTTP requests to the User Service API before creating or updating tasks.

## API Endpoints

### Health Check
```
GET /health
Response: {"status": "healthy", "service": "task-service"}
```

### Create Task
```
POST /api/tasks
Body: {
  "title": "Complete assignment",
  "description": "Finish the K8s project",
  "user_id": 1,
  "status": "pending"
}
Response: {
  "message": "Task created successfully",
  "task": {
    "id": 1,
    "title": "Complete assignment",
    "description": "Finish the K8s project",
    "status": "pending",
    "user_id": 1,
    "created_at": "2025-10-23T10:00:00",
    "updated_at": "2025-10-23T10:00:00"
  }
}
```

### Get All Tasks
```
GET /api/tasks
# Optional: Filter by status
GET /api/tasks?status=pending

Response: {
  "count": 2,
  "tasks": [...]
}
```

### Get Task by ID
```
GET /api/tasks/1
Response: {
  "task": {...}
}
```

### Get Tasks by User ID
```
GET /api/tasks/user/1
Response: {
  "user_id": 1,
  "count": 3,
  "tasks": [...]
}
```

### Update Task
```
PUT /api/tasks/1
Body: {
  "title": "Updated title",
  "status": "completed"
}
Response: {
  "message": "Task updated successfully",
  "task": {...}
}
```

### Delete Task
```
DELETE /api/tasks/1
Response: {
  "message": "Task deleted successfully"
}
```

## Task Status Values
- `pending`: Task not started
- `in-progress`: Task being worked on
- `completed`: Task finished

## Running Locally

```bash
# Install dependencies
pip install -r requirements.txt

# Set environment variables (optional)
export DATABASE_URL=postgresql://postgres:postgres@localhost:5432/taskdb
export USER_SERVICE_URL=http://localhost:8001

# Run the service
python app.py
```

## Building Docker Image

```bash
docker build -t your-dockerhub-username/task-service:latest .
docker push your-dockerhub-username/task-service:latest
```

## Environment Variables

- `DATABASE_URL`: PostgreSQL connection string (default: postgresql://postgres:postgres@localhost:5432/taskdb)
- `USER_SERVICE_URL`: URL of the User Service (default: http://localhost:8001)
