#!/bin/bash
# EC2 user data for k8s-node (single-node k3s Kubernetes cluster)
exec > /var/log/bootstrap.log 2>&1
set -x
export DEBIAN_FRONTEND=noninteractive
MASTER=__MASTER_IP__
hostnamectl set-hostname k8s-node
apt-get update
apt-get install -y curl python3-kubernetes prometheus-node-exporter
mkdir -p /etc/rancher/k3s
cat > /etc/rancher/k3s/registries.yaml <<'R'
mirrors:
  "registry.local:5000":
    endpoint:
      - "http://registry.local:5000"
R
curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="--write-kubeconfig-mode 644" sh -
until curl -sf http://$MASTER:8000/agent.pub -o /tmp/agent.pub; do sleep 10; done
cat /tmp/agent.pub >> /home/ubuntu/.ssh/authorized_keys
systemctl enable --now prometheus-node-exporter
touch /var/local/bootstrap.done
