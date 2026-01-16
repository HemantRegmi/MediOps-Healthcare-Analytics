from kafka import KafkaConsumer
import json
import os
import time
from datetime import datetime

# Configuration
TOPIC_NAME = 'healthcare_data'
HDFS_STAGING_DIR = '/tmp/healthcare_staging' # Local path, to be moved to HDFS via 'hdfs dfs -put' or use HDFS client

# Check if HDFS client is available (using subprocess for hdfs dfs commands is common if python-libhdfs is not set up)
import subprocess

def write_to_hdfs(filename, content):
    """
    Writes content to a local temp file and then puts it to HDFS.
    """
    local_path = f"/tmp/{filename}"
    with open(local_path, 'w') as f:
        f.write(content)
    
    # HDFS command
    hdfs_dest = f"/user/healthcare/raw/{filename}"
    print(f"Moving {local_path} to HDFS {hdfs_dest}...")
    
    # Un-comment the following lines to enable actual HDFS put
    # Actual HDFS put using absolute path
    subprocess.run(["/usr/local/hadoop/bin/hdfs", "dfs", "-mkdir", "-p", "/user/healthcare/raw"], check=False)
    subprocess.run(["/usr/local/hadoop/bin/hdfs", "dfs", "-put", local_path, hdfs_dest], check=True)
    os.remove(local_path) 
    
    # For now, just keep local for testing
    print(f"Simulated HDFS write: Saved to {local_path}")

consumer = KafkaConsumer(
    TOPIC_NAME,
    bootstrap_servers=['localhost:9092'],
    auto_offset_reset='earliest',
    enable_auto_commit=True,
    group_id='hdfs_ingest_group',
    value_deserializer=lambda x: json.loads(x.decode('utf-8'))
)

def main():
    print("Starting HDFS Ingest Consumer...")
    batch_data = []
    batch_size = 10
    
    for message in consumer:
        data = message.value
        batch_data.append(json.dumps(data))
        
        if len(batch_data) >= batch_size:
            timestamp = datetime.now().strftime("%Y%m%d%H%M%S")
            filename = f"health_data_{timestamp}.json"
            content = "\n".join(batch_data)
            write_to_hdfs(filename, content)
            batch_data = [] # Reset batch

if __name__ == "__main__":
    main()
