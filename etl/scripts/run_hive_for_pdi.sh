#!/bin/bash
set -e
echo "PDI is starting the Hive Views Creation Process..."
export HADOOP_HEAPSIZE=4096
export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
export HADOOP_HOME=/usr/local/hadoop
# Ensure Tables Exist (Via Beeline server connection - No Lock!)
/usr/local/hive/bin/beeline -u jdbc:hive2://localhost:10000 -n ubuntu -f /home/ubuntu/healthcare_project/hive/ddl/create_tables.hql

echo "Running Hive Views Creation (Schema-on-Read)..."
# Using Beeline (JDBC) to avoid Derby lock issues
# connect to default to avoid "Database does not exist" on startup, then switch
/usr/local/hive/bin/beeline -u "jdbc:hive2://localhost:10000/healthcare_db" -n ubuntu -f /home/ubuntu/healthcare_project/hive/ddl/create_views.hql

if [ $? -eq 0 ]; then
    echo "Hive Views created successfully!"
else
    echo "Hive Views creation failed!"
    exit 1
fi
echo "PDI has finished the Hive Views Creation Process."
