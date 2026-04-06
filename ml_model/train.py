import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_squared_error
import joblib

# Generate sample dataset
np.random.seed(42)
n_samples = 1000

data = {
    'severity': np.random.choice(['Low', 'Medium', 'Critical'], n_samples),
    'people_affected': np.random.randint(1, 50, n_samples),
    'keyword_count': np.random.randint(0, 5, n_samples),
    'priority_score': np.zeros(n_samples)
}

df = pd.DataFrame(data)

# Calculate priority score (higher for critical, more people, more keywords)
severity_map = {'Low': 1, 'Medium': 2, 'Critical': 3}
df['severity_num'] = df['severity'].map(severity_map)
df['priority_score'] = (df['severity_num'] * 0.4 + df['people_affected'] * 0.3 + df['keyword_count'] * 0.3) * 10

# Train model
X = df[['severity_num', 'people_affected', 'keyword_count']]
y = df['priority_score']

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

model = RandomForestRegressor(n_estimators=100, random_state=42)
model.fit(X_train, y_train)

# Evaluate
y_pred = model.predict(X_test)
print(f'MSE: {mean_squared_error(y_test, y_pred)}')

# Save model
joblib.dump(model, 'priority_model.pkl')

print('Model trained and saved.')