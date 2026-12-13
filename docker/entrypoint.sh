#!/usr/bin/env bash
/project/docker/start-cluster.sh || { echo "cluster start failed, see /opt/hadoop/logs"; }
cd /project
exec "$@"
