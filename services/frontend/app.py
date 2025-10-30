from flask import Flask, render_template, send_from_directory
import os

app = Flask(__name__)

# Serve the main page
@app.route('/')
def index():
    return render_template('index.html')

# Health check
@app.route('/health')
def health():
    return {'status': 'healthy', 'service': 'frontend'}

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=3000, debug=True)
