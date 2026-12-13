#!/usr/bin/env bash
# Pseudo-distributed Hadoop (HDFS + YARN) in one container, no ssh needed.
set -e
mkdir -p /data/nn /data/dn /data/tmp
cd /tmp
[ -d /data/nn/current ] || hdfs namenode -format -force -nonInteractive
hadoop-daemon.sh start namenode
hadoop-daemon.sh start datanode
yarn-daemon.sh start resourcemanager
yarn-daemon.sh start nodemanager
until hdfs dfs -ls / >/dev/null 2>&1; do sleep 2; done
hdfs dfsadmin -safemode wait
for i in $(seq 60); do yarn node -list 2>/dev/null | grep -q RUNNING && break; sleep 2; done
hdfs dfs -mkdir -p /tmp /user/hive/warehouse /user/root
hdfs dfs -chmod -R 777 /tmp /user/hive/warehouse
[ -d /data/metastore_db ] || schematool -dbType derby -initSchema
echo "cluster ready"
