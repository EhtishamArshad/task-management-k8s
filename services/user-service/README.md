# User Service

Manages user accounts and profiles for the Task Management application.

## Features
- Create new users
- Retrieve user information
- Update user details
- Delete users
- List all users

## API Endpoints

### Health Check
```
GET /health
Response: {"status": "healthy", "service": "user-service"}
```

### Create User
```
POST /api/users
Body: {
  "name": "John Doe",
  "email": "john@example.com"
}
Response: {
  "message": "User created successfully",
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "created_at": "2025-10-23T10:00:00"
  }
}
```

### Get All Users
```
GET /api/users
Response: {
  "count": 2,
  "users": [...]
}
```

### Get User by ID
```
GET /api/users/1
Response: {
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "created_at": "2025-10-23T10:00:00"
  }
}
```

### Update User
```
PUT /api/users/1
Body: {
  "name": "Jane Doe",
  "email": "jane@example.com"
}
Response: {
  "message": "User updated successfully",
  "user": {...}
}
```

### Delete User
```
DELETE /api/users/1
Response: {
  "message": "User deleted successfully"
}
```

## Running Locally

```bash
# Install dependencies
pip install -r requirements.txt

# Set environment variable (optional)
export DATABASE_URL=postgresql://postgres:postgres@localhost:5432/taskdb

# Run the service
python app.py
```

## Building Docker Image

```bash
docker build -t your-dockerhub-username/user-service:latest .
docker push your-dockerhub-username/user-service:latest
```

## Environment Variables

- `DATABASE_URL`: PostgreSQL connection string (default: postgresql://postgres:postgres@localhost:5432/taskdb)
