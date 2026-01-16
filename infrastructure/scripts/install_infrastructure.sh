#!/bin/bash
set -e

# Update & Install Java and Utils
sudo apt-get update
sudo apt-get install -y openjdk-8-jdk wget curl tar ssh pdsh
export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
# Persist JAVA_HOME to bashrc
echo "export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64" >> ~/.bashrc

# --- SSH CONFIGURATION (Required for Hadoop) ---
# Fix pdsh to use ssh instead of rsh
echo "export PDSH_RCMD_TYPE=ssh" >> ~/.bashrc
export PDSH_RCMD_TYPE=ssh

# Generate SSH keys if they don't exist
if [ ! -f ~/.ssh/id_rsa ]; then
    ssh-keygen -t rsa -P '' -f ~/.ssh/id_rsa
    cat ~/.ssh/id_rsa.pub >> ~/.ssh/authorized_keys
    chmod 0600 ~/.ssh/authorized_keys
    # Add localhost to known_hosts to avoid first-time prompt
    ssh-keyscan -H localhost >> ~/.ssh/known_hosts
    ssh-keyscan -H 0.0.0.0 >> ~/.ssh/known_hosts
fi

# --- CLEANUP (Start fresh) ---
echo "Cleaning up previous failed installations..."
rm -rf hadoop-*.tar.gz apache-hive-*.tar.gz
rm -rf hadoop-3.3.6 apache-hive-3.1.3-bin
# Clean up destination directories to avoid "Directory not empty" or "File exists" errors
sudo rm -rf /usr/local/hadoop /usr/local/hive /usr/local/pdi

# --- HADOOP INSTALLATION ---
HADOOP_VERSION=3.3.6
echo "Downloading Hadoop $HADOOP_VERSION..."
# Try Archive first, then Fallback if needed
curl -LO https://archive.apache.org/dist/hadoop/common/hadoop-$HADOOP_VERSION/hadoop-$HADOOP_VERSION.tar.gz

if [ ! -f hadoop-$HADOOP_VERSION.tar.gz ]; then
    echo "Hadoop download failed! Check URL or network."
    exit 1
fi

tar -xzvf hadoop-$HADOOP_VERSION.tar.gz
sudo mv hadoop-$HADOOP_VERSION /usr/local/hadoop
# Set JAVA_HOME in hadoop-env.sh (Crucial for Hadoop to work)
echo "export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64" | sudo tee -a /usr/local/hadoop/etc/hadoop/hadoop-env.sh
echo "export HADOOP_HOME=/usr/local/hadoop" >> ~/.bashrc
echo "export PATH=\$PATH:\$HADOOP_HOME/bin:\$HADOOP_HOME/sbin" >> ~/.bashrc

# --- HIVE INSTALLATION ---
HIVE_VERSION=3.1.3
echo "Downloading Hive $HIVE_VERSION..."
curl -LO https://archive.apache.org/dist/hive/hive-$HIVE_VERSION/apache-hive-$HIVE_VERSION-bin.tar.gz

if [ ! -f apache-hive-$HIVE_VERSION-bin.tar.gz ]; then
    echo "Hive download failed! Check URL or network."
    exit 1
fi

tar -xzvf apache-hive-$HIVE_VERSION-bin.tar.gz
sudo mv apache-hive-$HIVE_VERSION-bin /usr/local/hive
echo "export HIVE_HOME=/usr/local/hive" >> ~/.bashrc
echo "export PATH=\$PATH:\$HIVE_HOME/bin" >> ~/.bashrc

# --- PENTAHO DATA INTEGRATION (PDI) ---
echo "Checking for PDI zip file..."
# Find any pdi-ce-*.zip file (ignoring version mismatch)
PDI_FILE=$(find . -maxdepth 1 -name "pdi-ce-*.zip" | head -n 1)

if [ -n "$PDI_FILE" ]; then
    echo "Found local PDI file: $PDI_FILE. Installing..."
else
    echo "Error: No PDI zip file found (pdi-ce-*.zip)."
    echo "Please download PDI (e.g. version 9.3 or 9.4) manually and upload it."
    echo "Download Link (9.3 is reliable): https://sourceforge.net/projects/pentaho/files/Pentaho%209.3/client-tools/pdi-ce-9.3.0.0-428.zip/download"
    exit 1
fi

sudo apt-get install -y unzip
unzip $PDI_FILE
sudo mv data-integration /usr/local/pdi

# Set PDI Environment
echo "export PENTAHO_HOME=/usr/local/pdi" >> ~/.bashrc
echo "export PATH=\$PATH:\$PENTAHO_HOME" >> ~/.bashrc

# Cleanup
rm *.tar.gz *.zip

echo "Installation Complete! Please ask the user to configure core-site.xml, hdfs-site.xml and hive-site.xml manually or provide config files."
