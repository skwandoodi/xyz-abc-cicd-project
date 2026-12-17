#!/bin/bash
# EC2 user data for docker-agent (Jenkins slave + Docker host + local image registry)
exec > /var/log/bootstrap.log 2>&1
set -x
export DEBIAN_FRONTEND=noninteractive
MASTER=__MASTER_IP__
hostnamectl set-hostname docker-agent
apt-get update
apt-get install -y openjdk-21-jdk-headless maven git curl docker.io python3-docker prometheus-node-exporter
usermod -aG docker ubuntu
mkdir -p /etc/docker
echo '{"insecure-registries":["registry.local:5000"]}' > /etc/docker/daemon.json
systemctl enable docker && systemctl restart docker
docker run -d --restart always -p 5000:5000 --name registry registry:2
mkdir -p /home/ubuntu/jenkins && chown ubuntu:ubuntu /home/ubuntu/jenkins
until curl -sf http://$MASTER:8000/agent.pub -o /tmp/agent.pub; do sleep 10; done
cat /tmp/agent.pub >> /home/ubuntu/.ssh/authorized_keys
systemctl enable --now prometheus-node-exporter
touch /var/local/bootstrap.done
