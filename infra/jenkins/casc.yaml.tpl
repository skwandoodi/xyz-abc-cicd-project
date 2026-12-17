# Jenkins Configuration as Code. infra/setup.sh fills in __AGENT_HOST__ and __REPO_URL__.
jenkins:
  systemMessage: "XYZ / ABC Technologies CI/CD - master (controller) + docker-agent (slave)"
  numExecutors: 2
  labelString: "built-in master ansible"
  mode: NORMAL
  # Lab setup: Jenkins is reachable only from the owner's IP (security group).
  authorizationStrategy: unsecured
  nodes:
    - permanent:
        name: "docker-agent"
        nodeDescription: "Slave node: Java, Maven, Git, Docker, local registry"
        labelString: "docker-agent maven docker"
        remoteFS: "/home/ubuntu/jenkins"
        numExecutors: 2
        mode: NORMAL
        retentionStrategy: "always"
        launcher:
          ssh:
            host: "__AGENT_HOST__"
            port: 22
            credentialsId: "agent-ssh"
            launchTimeoutSeconds: 120
            maxNumRetries: 10
            retryWaitTime: 15
            sshHostKeyVerificationStrategy: "nonVerifyingKeyVerificationStrategy"
credentials:
  system:
    domainCredentials:
      - credentials:
          - basicSSHUserPrivateKey:
              scope: GLOBAL
              id: "agent-ssh"
              username: "ubuntu"
              description: "Master -> slave SSH key"
              privateKeySource:
                directEntry:
                  privateKey: "${readFile:/var/lib/jenkins/.ssh/id_rsa}"
unclassified:
  location:
    url: "http://__MASTER_PUBLIC__:8080/"
jobs:
  - file: /var/lib/jenkins/jobs.groovy
