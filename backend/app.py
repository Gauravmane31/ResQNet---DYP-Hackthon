from flask import Flask, request, jsonify
from flask_socketio import SocketIO, emit
import joblib
import numpy as np

app = Flask(__name__)
socketio = SocketIO(app, cors_allowed_origins="*")

# Load ML model
model = joblib.load('../ml_model/priority_model.pkl')

@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'ok'})

@app.route('/prioritize', methods=['POST'])
def prioritize():
    data = request.json
    message = data['message']
    severity = data['severity']
    people_affected = data['people_affected']
    
    # Feature engineering
    severity_num = {'Low': 1, 'Medium': 2, 'Critical': 3}[severity]
    keyword_count = len([word for word in ['help', 'emergency', 'injured', 'fire', 'accident'] if word in message.lower()])
    
    features = np.array([[severity_num, people_affected, keyword_count]])
    priority_score = model.predict(features)[0]
    
    return jsonify({'priority_score': float(priority_score)})

@socketio.on('connect')
def handle_connect():
    print('Client connected')

@socketio.on('sos_update')
def handle_sos_update(data):
    emit('sos_update', data, broadcast=True)

if __name__ == '__main__':
    socketio.run(app, debug=True)