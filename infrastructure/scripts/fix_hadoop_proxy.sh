#!/bin/bash
set -e

# Define path
CORE_SITE="$HADOOP_HOME/etc/hadoop/core-site.xml"

echo "Backing up core-site.xml..."
cp $CORE_SITE $CORE_SITE.bak

echo "Updating core-site.xml with ProxyUser settings..."

# Remove the closing </configuration> tag so we can append
sed -i '/<\/configuration>/d' $CORE_SITE

# Append the proxyuser configuration
cat <<EOF >> $CORE_SITE
    <property>
        <name>hadoop.proxyuser.ubuntu.hosts</name>
        <value>*</value>
    </property>
    <property>
        <name>hadoop.proxyuser.ubuntu.groups</name>
        <value>*</value>
    </property>
</configuration>
EOF

echo "Restarting Hadoop..."
$HADOOP_HOME/sbin/stop-dfs.sh
$HADOOP_HOME/sbin/start-dfs.sh

echo "Restarting HiveServer2..."
pkill -f hiveserver2 || true
sleep 5
nohup $HIVE_HOME/bin/hiveserver2 > ~/hiveserver2.log 2>&1 &

echo "Done! Please wait 60 seconds for HiveServer2 to fully start."
