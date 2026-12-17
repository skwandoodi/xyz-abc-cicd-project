# Task 5: Prometheus scrapes node_exporter on every server (setup.sh fills the IPs)
global:
  scrape_interval: 15s
  evaluation_interval: 15s
scrape_configs:
  - job_name: prometheus
    static_configs:
      - targets: ['localhost:9090']
  - job_name: node
    static_configs:
      - targets: ['localhost:9100']
        labels: { server: jenkins-master }
      - targets: ['__AGENT_HOST__:9100']
        labels: { server: docker-agent }
      - targets: ['__K8S_HOST__:9100']
        labels: { server: k8s-node }
