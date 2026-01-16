#!/bin/bash
set -e

CORE_SITE="/usr/local/hadoop/etc/hadoop/core-site.xml"
HIVE_SITE="/usr/local/hive/conf/hive-site.xml"

# 1. Update core-site.xml to use localhost instead of 0.0.0.0
sed -i 's/0.0.0.0:9000/localhost:9000/g' $CORE_SITE

# 2. Create correct hive-site.xml
cat <<EOF > $HIVE_SITE
<configuration>
   <property>
      <name>javax.jdo.option.ConnectionURL</name>
      <value>jdbc:derby:;databaseName=/usr/local/hive/metastore_db;create=true</value>
   </property>
   <property>
      <name>hive.server2.transport.mode</name>
      <value>binary</value>
   </property>
   <property>
      <name>hive.server2.authentication</name>
      <value>NONE</value>
   </property>
   <property>
      <name>hive.metastore.warehouse.dir</name>
      <value>/user/hive/warehouse</value>
   </property>
   <property>
      <name>datanucleus.schema.autoCreateAll</name>
      <value>true</value>
   </property>
</configuration>
EOF

# 3. Restart Services
export PDSH_RCMD_TYPE=ssh
export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
export HADOOP_HOME=/usr/local/hadoop
export HIVE_HOME=/usr/local/hive

echo "Restarting HDFS..."
$HADOOP_HOME/sbin/stop-dfs.sh || true
sleep 5
$HADOOP_HOME/sbin/start-dfs.sh

echo "Restarting HiveServer2..."
pkill -f hiveserver2 || true
sleep 5
nohup $HIVE_HOME/bin/hiveserver2 > ~/hiveserver2.log 2>&1 &
echo "Done."
