#!/bin/bash
# Run once on jenkins-master after all three servers are up:
#   sudo /opt/project/repo/infra/setup.sh <docker-agent-private-ip> <k8s-node-private-ip> <github-user>/<repo>
# Pushes the code to GitHub, writes the Ansible inventory, wires Jenkins master->slave,
# points registry.local at the Docker host and gives Prometheus its scrape targets.
set -euo pipefail
AGENT=$1; K8S=$2; REPO=$3
GHUSER=${REPO%%/*}
P=/opt/project/repo
KEY=/var/lib/jenkins/.ssh/id_rsa
SSHJ="sudo -u jenkins ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 -i $KEY"
TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H 'X-aws-ec2-metadata-token-ttl-seconds: 60')
MASTER_PUBLIC=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-hostname)

echo "== 1/6 Ansible inventory"
mkdir -p /etc/ansible
sed -e "s/<DOCKER_AGENT_PRIVATE_IP>/$AGENT/" -e "s/<K8S_NODE_PRIVATE_IP>/$K8S/" $P/ansible/inventory.ini.example > /etc/ansible/project-inventory.ini
cp $P/ansible/ansible.cfg /etc/ansible/ansible.cfg
cat /etc/ansible/project-inventory.ini

echo "== 2/6 Waiting for SSH and bootstrap on both hosts"
for h in $AGENT $K8S; do
  until $SSHJ ubuntu@$h test -f /var/local/bootstrap.done; do echo "  waiting for $h ..."; sleep 15; done
  echo "  $h ready"
done

echo "== 3/6 registry.local -> $AGENT"
for h in $AGENT $K8S; do
  $SSHJ ubuntu@$h "grep -q ' registry.local' /etc/hosts || echo '$AGENT registry.local' | sudo tee -a /etc/hosts"
done
$SSHJ ubuntu@$K8S "sudo systemctl restart k3s"
sudo -u jenkins ansible -i /etc/ansible/project-inventory.ini all -m ping

echo "== 4/6 Push source code to github.com/$REPO"
cd $P
git config --global --add safe.directory $P
git config --global user.name "Lambert Mbunya"
git config --global user.email "$GHUSER@users.noreply.github.com"
if [ ! -d .git ]; then git init -q -b main; git add -A; git commit -q -m "XYZ/ABC Technologies app with CI/CD pipeline (Jenkins, Docker, Ansible, Kubernetes, Prometheus, Grafana)"; fi
git remote remove origin 2>/dev/null || true
git remote add origin git@github.com:$REPO.git
GIT_SSH_COMMAND="ssh -i /var/lib/jenkins/.ssh/github_deploy -o StrictHostKeyChecking=accept-new" git push -u origin main

echo "== 5/6 Prometheus targets"
sed -e "s/__AGENT_HOST__/$AGENT/" -e "s/__K8S_HOST__/$K8S/" $P/infra/monitoring/prometheus.yml.tpl > /etc/prometheus/prometheus.yml
systemctl restart prometheus

echo "== 6/6 Jenkins: slave node, credentials and jobs"
sed -e "s/__AGENT_HOST__/$AGENT/" -e "s/__MASTER_PUBLIC__/$MASTER_PUBLIC/" $P/infra/jenkins/casc.yaml.tpl > /var/lib/jenkins/casc.yaml
sed -e "s#__REPO_URL__#https://github.com/$REPO.git#" $P/infra/jenkins/jobs.groovy.tpl > /var/lib/jenkins/jobs.groovy
chown jenkins:jenkins /var/lib/jenkins/casc.yaml /var/lib/jenkins/jobs.groovy
systemctl restart jenkins
until curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/login | grep -q 200; do sleep 5; done
echo
echo "DONE. Jenkins:    http://$MASTER_PUBLIC:8080"
echo "      Prometheus: http://$MASTER_PUBLIC:9090/targets"
echo "      Grafana:    http://$MASTER_PUBLIC:3000"
