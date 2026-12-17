#!/bin/bash
# EC2 user data for jenkins-master: Jenkins, Git, Maven, Ansible, Prometheus, node_exporter, Grafana
exec > /var/log/bootstrap.log 2>&1
set -x
export DEBIAN_FRONTEND=noninteractive
hostnamectl set-hostname jenkins-master
mkdir -p /opt/project/repo /opt/pubkeys
echo "__TARBALL__" | base64 -d | tar xz -C /opt/project/repo

apt-get update
apt-get install -y openjdk-21-jdk-headless git maven ansible curl gnupg python3 prometheus prometheus-node-exporter

# --- Grafana (anonymous admin; the port is open only to the owner's IP) ---
mkdir -p /etc/apt/keyrings
curl -fsSL https://apt.grafana.com/gpg.key | gpg --dearmor -o /etc/apt/keyrings/grafana.gpg
echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" > /etc/apt/sources.list.d/grafana.list
apt-get update && apt-get install -y grafana
cp /opt/project/repo/infra/monitoring/grafana/datasource.yml /etc/grafana/provisioning/datasources/project.yml
cp /opt/project/repo/infra/monitoring/grafana/dashboards.yml /etc/grafana/provisioning/dashboards/project.yml
mkdir -p /var/lib/grafana/dashboards && cp /opt/project/repo/infra/monitoring/grafana/node-dashboard.json /var/lib/grafana/dashboards/
chown -R grafana:grafana /var/lib/grafana
cat >> /etc/default/grafana-server <<'G'
GF_AUTH_ANONYMOUS_ENABLED=true
GF_AUTH_ANONYMOUS_ORG_ROLE=Admin
GF_DASHBOARDS_DEFAULT_HOME_DASHBOARD_PATH=/var/lib/grafana/dashboards/node-dashboard.json
G
systemctl enable --now grafana-server

# --- Jenkins (WAR + systemd, setup wizard off, configured as code) ---
useradd -m -d /var/lib/jenkins -s /bin/bash jenkins || true
mkdir -p /usr/share/java /var/lib/jenkins/plugins /var/lib/jenkins/.ssh
curl -fL -o /usr/share/java/jenkins.war https://get.jenkins.io/war-stable/latest/jenkins.war
PM=$(curl -s https://api.github.com/repos/jenkinsci/plugin-installation-manager-tool/releases/latest | python3 -c 'import sys,json;print(json.load(sys.stdin)["tag_name"])' || echo 2.13.2)
curl -fL -o /opt/jenkins-plugin-manager.jar https://github.com/jenkinsci/plugin-installation-manager-tool/releases/download/$PM/jenkins-plugin-manager-$PM.jar
java -jar /opt/jenkins-plugin-manager.jar --war /usr/share/java/jenkins.war -d /var/lib/jenkins/plugins -f /opt/project/repo/infra/jenkins/plugins.txt
ssh-keygen -t rsa -b 4096 -m PEM -N "" -C "jenkins-master" -f /var/lib/jenkins/.ssh/id_rsa
ssh-keygen -t ed25519 -N "" -C "jenkins-master github deploy key" -f /var/lib/jenkins/.ssh/github_deploy
cp /var/lib/jenkins/.ssh/id_rsa.pub /opt/pubkeys/agent.pub
cp /var/lib/jenkins/.ssh/github_deploy.pub /opt/pubkeys/github_deploy.pub
cat > /var/lib/jenkins/casc.yaml <<'C'
jenkins:
  systemMessage: "Waiting for infra/setup.sh"
  authorizationStrategy: unsecured
C
chown -R jenkins:jenkins /var/lib/jenkins
cat > /etc/systemd/system/jenkins.service <<'U'
[Unit]
Description=Jenkins
After=network.target
[Service]
User=jenkins
Environment=JENKINS_HOME=/var/lib/jenkins
ExecStart=/usr/bin/java -Djava.awt.headless=true -Djenkins.install.runSetupWizard=false -Dcasc.jenkins.config=/var/lib/jenkins/casc.yaml -jar /usr/share/java/jenkins.war --httpPort=8080
Restart=always
[Install]
WantedBy=multi-user.target
U
# Public keys only, so the other servers can trust this master
cat > /etc/systemd/system/pubkeys.service <<'U'
[Unit]
Description=Serve public keys on :8000
[Service]
ExecStart=/usr/bin/python3 -m http.server 8000 --directory /opt/pubkeys
Restart=always
[Install]
WantedBy=multi-user.target
U
systemctl daemon-reload
systemctl enable --now jenkins pubkeys prometheus prometheus-node-exporter
touch /var/local/bootstrap.done
