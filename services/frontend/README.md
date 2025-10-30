# Frontend Service

A web-based user interface for the Task Management System.

## Features
- Clean, modern web interface
- Create and manage users
- Create and manage tasks
- Real-time updates
- Responsive design

## Technology
- Python Flask (backend server)
- HTML/CSS/JavaScript (frontend)
- RESTful API communication with User Service and Task Service

## Running Locally

```bash
# Install dependencies
pip install -r requirements.txt

# Run the service
python app.py
```

Access at: http://localhost:3000

## Building Docker Image

```bash
docker build -t your-dockerhub-username/frontend:latest .
docker push your-dockerhub-username/frontend:latest
```

## API Endpoints Used

- User Service: `http://localhost:8001/api/users`
- Task Service: `http://localhost:8002/api/tasks`

## Features

### User Management
- Create new users with name and email
- View all users
- Delete users

### Task Management
- Create tasks with title, description, user assignment, and status
- View all tasks with color-coded status badges
- Update task status
- Delete tasks
- Filter tasks by status

### Status Options
- **Pending**: Not started yet (yellow badge)
- **In Progress**: Currently being worked on (blue badge)
- **Completed**: Finished (green badge)
