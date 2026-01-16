
import os
import time
import subprocess
import socket

def run_command(command, ignore_errors=False, env=None):
    print(f"Running: {command}")
    try:
        subprocess.check_call(command, shell=True, env=env)
    except subprocess.CalledProcessError as e:
        if not ignore_errors:
            print(f"Error: {e}")
            raise

def wait_for_port(port, timeout=120):
    start = time.time()
    print(f"Waiting for port {port}...")
    while time.time() - start < timeout:
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        result = sock.connect_ex(('localhost', port))
        sock.close()
        if result == 0:
            print(f"Port {port} is OPEN!")
            return True
        time.sleep(2)
    print(f"Timeout waiting for port {port}")
    return False

def reset_hive():
    env = os.environ.copy()
    env["JAVA_HOME"] = "/usr/lib/jvm/java-8-openjdk-amd64"
    env["HADOOP_HOME"] = "/usr/local/hadoop"
    env["HIVE_HOME"] = "/usr/local/hive"
    env["PDSH_RCMD_TYPE"] = "ssh"
    
    # 1. Kill Processes
    print("--- Stopping Services ---")
    run_command("pkill -f HiveServer2 || true", ignore_errors=True, env=env)
    run_command("pkill -f RunJar || true", ignore_errors=True, env=env)
    run_command("/usr/local/hadoop/sbin/stop-dfs.sh || true", ignore_errors=True, env=env)
    time.sleep(5)
    
    # 2. Wipe Metastore
    print("--- Cleaning Metastore ---")
    run_command("rm -rf /usr/local/hive/metastore_db", env=env)
    run_command("rm -rf /home/ubuntu/metastore_db", env=env) # Cleanup potential stray DB
    
    # 3. Start HDFS
    print("--- Starting HDFS ---")
    run_command("/usr/local/hadoop/sbin/start-dfs.sh", env=env)
    if not wait_for_port(9870, 60):
        raise Exception("HDFS NameNode failed to start")
        
    # 4. Init Schema
    print("--- Initializing Schema ---")
    run_command(f"{env['HIVE_HOME']}/bin/schematool -dbType derby -initSchema", env=env)
    
    # 5. Start HiveServer2
    print("--- Starting HiveServer2 ---")
    run_command(f"nohup {env['HIVE_HOME']}/bin/hiveserver2 > ~/hiveserver2.log 2>&1 &", env=env)
    
    # 6. Wait for Port 10000
    if wait_for_port(10000, 180):
        print("\nSUCCESS: HiveServer2 is Ready!")
    else:
        print("\nFAILURE: HiveServer2 took too long.")
        run_command("cat ~/hiveserver2.log | tail -n 20", env=env)

if __name__ == "__main__":
    reset_hive()
