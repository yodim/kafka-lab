# Kafka Benchmark Toolkit — README

## Contents
- Prerequisites  
- Install Kafka on Ubuntu  
- Run as a systemd service  
- TLS configuration (keystore/truststore)  
- SASL/SCRAM authentication and ACLs  
- HA (multi-node) cluster setup  
- Running benchmarks & plotting results

---



## 1. Prerequisites

Install OpenJDK and needed tools:

```bash
sudo apt update
sudo apt install -y openjdk-17-jdk wget curl jq unzip openssl
java -version
```
Create Kafka user and directories:
```
sudo useradd -r -m -s /bin/false kafka
sudo mkdir -p /opt/kafka /var/lib/kafka /var/log/kafka
sudo chown -R kafka:kafka /opt/kafka /var/lib/kafka /var/log/kafka
```



## 2. Download and install Kafka 4.0.1 (binary)
```
cd /opt
sudo -u kafka wget https://downloads.apache.org/kafka/4.0.1/kafka_2.13-4.0.1.tgz
sudo -u kafka tar xzf kafka_2.13-4.0.1.tgz -C /opt --strip-components=1
```
Format storage (KRaft mode)

Generate a cluster ID (do once)
```
cd /opt/kafka
CLUSTER_ID=$(/opt/kafka/bin/kafka-storage.sh random-uuid)
echo $CLUSTER_ID
```
Format each node (Repeat for each node before starting Kafka for the first time).
```
sudo -u kafka /opt/kafka/bin/kafka-storage.sh format -t $CLUSTER_ID -c /opt/kafka/config/server.properties
```


Minimum  ``server.properties`` example for a node:
```
process.roles=broker,controller
node.id=1

controller.quorum.bootstrap.servers=192.168.1.10:9093,192.168.1.11:9093,192.168.1.12:9093
controller.quorum.voters=1@192.168.1.10:9093,2@192.168.1.11:9093,3@192.168.1.12:9093
controller.listener.names=CONTROLLER

listeners=PLAINTEXT://:9092,CONTROLLER://:9093,SSL://:9095,SASL_SSL://:9094
listener.security.protocol.map=CONTROLLER:PLAINTEXT,PLAINTEXT:PLAINTEXT,SSL:SSL,SASL_SSL:SASL_SSL
inter.broker.listener.name=SASL_SSL

log.dirs=/var/lib/kafka-logs
num.partitions=3
offsets.topic.replication.factor=3

authorizer.class.name=kafka.security.authorizer.AclAuthorizer
allow.everyone.if.no.acl.found=false
```
Adjust ports and node IDs on other nodes.



## 3. systemd Setup

Create `/etc/systemd/system/kafka.service`:
```
[Unit]
Description=Apache Kafka
After=network.target

[Service]
User=kafka
Group=kafka
Environment="KAFKA_HEAP_OPTS=-Xms2G -Xmx2G"
WorkingDirectory=/opt/kafka
ExecStart=/opt/kafka/bin/kafka-server-start.sh /opt/kafka/config/server.properties
ExecStop=/opt/kafka/bin/kafka-server-stop.sh
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

Then:
```
sudo systemctl daemon-reload
sudo systemctl enable kafka
sudo systemctl start kafka
sudo journalctl -u kafka -f
```


## 4. TLS Configuration (self-signed example)




## 5. SASL/SCRAM Authentication




## 6. ACL Configuration




## 7. HA (Multi-node) Setup




## 8. Running Performance Tests
Use the provided Bash script:
```
./run_kafka_listener_benchmarks.sh

```


## 9. Plotting Results
Use the provided Python script:
```
python3 plot_graphs.py

```
The script saves PNG files locally.







