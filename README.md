# XYZ / ABC Technologies - CI/CD Pipeline (DevOps Projects 1 & 2)

Java/Maven web app (Tomcat WAR) delivered through Git -> Jenkins (master + slave) -> Docker -> Ansible -> Kubernetes, monitored with Prometheus + node_exporter + Grafana on AWS EC2.

| Path | Purpose |
|---|---|
| `src/` | Servlets: add/display product (ABC), user + admin login, admin view/add/delete users (XYZ), JUnit tests |
| `Jenkinsfile` | Full declarative pipeline (compile, test, package, Docker, Ansible, K8s) |
| `Dockerfile` | Tomcat 9 image with the WAR deployed as ROOT |
| `ansible/` | `docker-deploy.yml` (build image, push, run container), `k8s-deploy.yml` (pod, deployment, service) |
| `k8s/` | `pod.yaml`, `deployment.yaml`, `service.yaml` (NodePort 30080) |
| `infra/jenkins/` | Jenkins Configuration-as-Code + Job DSL (jobs 01-05, two pipelines, slave node) |
| `infra/monitoring/` | Prometheus scrape config, Grafana datasource + node dashboard |
| `infra/bootstrap-*.sh` | EC2 user data for jenkins-master, docker-agent, k8s-node |
| `infra/setup.sh` | One-time wiring: inventory, registry, Prometheus targets, Jenkins slave, push to GitHub |

Ports: Jenkins 8080, Prometheus 9090, Grafana 3000 (master); app via Jenkins 8081 and via Ansible 8082 (docker-agent); app on Kubernetes 30080 (k8s-node).
Demo logins: admin/admin123, student/student123.
