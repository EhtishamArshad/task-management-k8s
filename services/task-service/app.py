from flask import Flask, request, jsonify
from flask_sqlalchemy import SQLAlchemy
from flask_cors import CORS
from datetime import datetime
import os
import requests

app = Flask(__name__)

# Enable CORS for all routes
CORS(app)

# Database configuration
DATABASE_URL = os.getenv(
    'DATABASE_URL',
    'postgresql://postgres:postgres@localhost:5432/taskdb'
)
app.config['SQLALCHEMY_DATABASE_URI'] = DATABASE_URL
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

# User Service URL for inter-service communication
USER_SERVICE_URL = os.getenv('USER_SERVICE_URL', 'http://localhost:8001')

db = SQLAlchemy(app)

# Task Model
class Task(db.Model):
    __tablename__ = 'tasks'
    
    id = db.Column(db.Integer, primary_key=True)
    title = db.Column(db.String(200), nullable=False)
    description = db.Column(db.Text)
    status = db.Column(db.String(20), default='pending')  # pending, in-progress, completed
    user_id = db.Column(db.Integer, nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    def to_dict(self):
        return {
            'id': self.id,
            'title': self.title,
            'description': self.description,
            'status': self.status,
            'user_id': self.user_id,
            'created_at': self.created_at.isoformat(),
            'updated_at': self.updated_at.isoformat()
        }

# Create tables
with app.app_context():
    db.create_all()

# Helper function to validate user existence
def validate_user(user_id):
    """Call User Service to validate if user exists"""
    try:
        response = requests.get(f'{USER_SERVICE_URL}/api/users/{user_id}', timeout=5)
        return response.status_code == 200
    except requests.exceptions.RequestException as e:
        print(f"Error validating user: {e}")
        return False

# Health check endpoint
@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'healthy', 'service': 'task-service'}), 200

# Create a new task
@app.route('/api/tasks', methods=['POST'])
def create_task():
    try:
        data = request.get_json()
        
        if not data or 'title' not in data or 'user_id' not in data:
            return jsonify({'error': 'Title and user_id are required'}), 400
        
        # Validate user exists by calling User Service
        if not validate_user(data['user_id']):
            return jsonify({'error': 'Invalid user_id. User does not exist'}), 400
        
        # Validate status if provided
        valid_statuses = ['pending', 'in-progress', 'completed']
        status = data.get('status', 'pending')
        if status not in valid_statuses:
            return jsonify({'error': f'Invalid status. Must be one of: {valid_statuses}'}), 400
        
        new_task = Task(
            title=data['title'],
            description=data.get('description', ''),
            status=status,
            user_id=data['user_id']
        )
        
        db.session.add(new_task)
        db.session.commit()
        
        return jsonify({
            'message': 'Task created successfully',
            'task': new_task.to_dict()
        }), 201
    
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500

# Get all tasks
@app.route('/api/tasks', methods=['GET'])
def get_tasks():
    try:
        # Optional filtering by status
        status = request.args.get('status')
        
        if status:
            tasks = Task.query.filter_by(status=status).all()
        else:
            tasks = Task.query.all()
        
        return jsonify({
            'count': len(tasks),
            'tasks': [task.to_dict() for task in tasks]
        }), 200
    except Exception as e:
        return jsonify({'error': str(e)}), 500

# Get a specific task by ID
@app.route('/api/tasks/<int:task_id>', methods=['GET'])
def get_task(task_id):
    try:
        task = Task.query.get(task_id)
        
        if not task:
            return jsonify({'error': 'Task not found'}), 404
        
        return jsonify({'task': task.to_dict()}), 200
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500

# Get all tasks for a specific user
@app.route('/api/tasks/user/<int:user_id>', methods=['GET'])
def get_tasks_by_user(user_id):
    try:
        # Validate user exists
        if not validate_user(user_id):
            return jsonify({'error': 'User not found'}), 404
        
        tasks = Task.query.filter_by(user_id=user_id).all()
        
        return jsonify({
            'user_id': user_id,
            'count': len(tasks),
            'tasks': [task.to_dict() for task in tasks]
        }), 200
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500

# Update a task
@app.route('/api/tasks/<int:task_id>', methods=['PUT'])
def update_task(task_id):
    try:
        task = Task.query.get(task_id)
        
        if not task:
            return jsonify({'error': 'Task not found'}), 404
        
        data = request.get_json()
        
        if 'title' in data:
            task.title = data['title']
        
        if 'description' in data:
            task.description = data['description']
        
        if 'status' in data:
            valid_statuses = ['pending', 'in-progress', 'completed']
            if data['status'] not in valid_statuses:
                return jsonify({'error': f'Invalid status. Must be one of: {valid_statuses}'}), 400
            task.status = data['status']
        
        if 'user_id' in data:
            # Validate new user exists
            if not validate_user(data['user_id']):
                return jsonify({'error': 'Invalid user_id. User does not exist'}), 400
            task.user_id = data['user_id']
        
        task.updated_at = datetime.utcnow()
        db.session.commit()
        
        return jsonify({
            'message': 'Task updated successfully',
            'task': task.to_dict()
        }), 200
    
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500

# Delete a task
@app.route('/api/tasks/<int:task_id>', methods=['DELETE'])
def delete_task(task_id):
    try:
        task = Task.query.get(task_id)
        
        if not task:
            return jsonify({'error': 'Task not found'}), 404
        
        db.session.delete(task)
        db.session.commit()
        
        return jsonify({'message': 'Task deleted successfully'}), 200
    
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8002, debug=True)
