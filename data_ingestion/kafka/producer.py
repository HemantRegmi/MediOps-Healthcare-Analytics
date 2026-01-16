import time
import json
import random
import uuid
from kafka import KafkaProducer
from datetime import datetime

# Initialize Producer
# Note: Ensure Kafka is running and accessible at localhost:9092 or update the bootstrap_servers
producer = KafkaProducer(
    bootstrap_servers=['localhost:9092'],
    value_serializer=lambda v: json.dumps(v).encode('utf-8')
)

TOPIC_NAME = 'healthcare_data'

def generate_patient_data():
    return {
        "event_type": "patient_checkin",
        "event_id": str(uuid.uuid4()),
        "timestamp": datetime.now().isoformat(),
        "patient_id": f"P{random.randint(1000, 9999)}",
        "department": random.choice(["Cardiology", "Neurology", "Orthopedics", "General"]),
        "vitals": {
            "heart_rate": random.randint(60, 100),
            "temperature": round(random.uniform(97.0, 103.0), 1),
            "blood_pressure": f"{random.randint(110, 130)}/{random.randint(70, 90)}"
        }
    }

def generate_medication_data():
    return {
        "event_type": "medication_dispense",
        "event_id": str(uuid.uuid4()),
        "timestamp": datetime.now().isoformat(),
        "medication_id": f"MED{random.randint(100, 500)}",
        "patient_id": f"P{random.randint(1000, 9999)}",
        "quantity": random.randint(1, 5),
        "cost": round(random.uniform(10.0, 200.0), 2)
    }

def main():
    print(f"Starting Producer to topic: {TOPIC_NAME}")
    try:
        while True:
            # Simulate random events
            if random.random() < 0.7:
                data = generate_patient_data()
            else:
                data = generate_medication_data()
            
            producer.send(TOPIC_NAME, data)
            print(f"Sent: {data}")
            time.sleep(1) # Interval between events
            
    except KeyboardInterrupt:
        print("\nStopping Producer...")
    except Exception as e:
        print(f"Error: {e}")
    finally:
        producer.close()

if __name__ == "__main__":
    main()
