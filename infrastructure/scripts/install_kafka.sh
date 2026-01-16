#!/bin/bash
set -e

# --- KAFKA INSTALLATION ---
KAFKA_VERSION=3.6.1
SCALA_VERSION=2.13
KAFKA_DIR=kafka_$SCALA_VERSION-$KAFKA_VERSION

echo "Downloading Kafka $KAFKA_VERSION..."
curl -LO https://archive.apache.org/dist/kafka/$KAFKA_VERSION/$KAFKA_DIR.tgz

tar -xzf $KAFKA_DIR.tgz
sudo mv $KAFKA_DIR /usr/local/kafka

# Add to PATH
echo "export KAFKA_HOME=/usr/local/kafka" >> ~/.bashrc
echo "export PATH=\$PATH:\$KAFKA_HOME/bin" >> ~/.bashrc
source ~/.bashrc

echo "Starting Zookeeper..."
/usr/local/kafka/bin/zookeeper-server-start.sh -daemon /usr/local/kafka/config/zookeeper.properties

echo "Waiting for Zookeeper..."
sleep 10

echo "Starting Kafka Server..."
export KAFKA_HEAP_OPTS="-Xmx512M -Xms512M" # Lower memory usage for t3.small
/usr/local/kafka/bin/kafka-server-start.sh -daemon /usr/local/kafka/config/server.properties

echo "Kafka Installed and Started!"
echo "You can now run the producer."
