// Job DSL: the three CI jobs (Task 2), Docker/Ansible/K8s jobs (Tasks 3-4) and the pipelines.
def repoUrl = '__REPO_URL__'

def gitScm = { ctx ->
  ctx.git {
    remote { url(repoUrl) }
    branch('*/main')
  }
}

job('01-compile') {
  description('Task 2 - Job 1: compile the source code (runs on the slave node)')
  label('docker-agent')
  scm { gitScm(delegate) }
  steps { shell('mvn -B clean compile') }
}

job('02-test') {
  description('Task 2 - Job 2: run the unit tests (runs on the slave node)')
  label('docker-agent')
  scm { gitScm(delegate) }
  steps { shell('mvn -B test') }
  publishers { archiveJunit('target/surefire-reports/*.xml') }
}

job('03-package') {
  description('Task 2 - Job 3: package the WAR. Task 3 enhancement: build the Docker image (Tomcat + WAR) and run it on port 8081')
  label('docker-agent')
  scm { gitScm(delegate) }
  steps {
    shell('''mvn -B package -DskipTests
docker build -t xyz-app:$BUILD_NUMBER -t xyz-app:latest .
docker rm -f xyz-app-jenkins || true
docker run -d --name xyz-app-jenkins -p 8081:8080 xyz-app:$BUILD_NUMBER
docker ps --filter name=xyz-app-jenkins''')
  }
  publishers { archiveArtifacts('target/*.war') }
}

job('04-ansible-docker-deploy') {
  description('Task 4: Jenkins runs the Ansible playbook that builds the image on the Docker host, pushes it and runs the container on port 8082')
  label('built-in')
  scm { gitScm(delegate) }
  steps {
    shell('ansible-playbook -i /etc/ansible/project-inventory.ini ansible/docker-deploy.yml -e build_dir=/home/ubuntu/jenkins/workspace/03-package -e image_tag=latest')
  }
}

job('05-ansible-k8s-deploy') {
  description('Task 4a: Jenkins runs the Ansible playbook that creates the pod, deployment and service on Kubernetes (NodePort 30080)')
  label('built-in')
  scm { gitScm(delegate) }
  steps {
    shell('ansible-playbook -i /etc/ansible/project-inventory.ini ansible/k8s-deploy.yml -e image_tag=latest')
  }
}

pipelineJob('CI-CD-Build-Pipeline') {
  description('Task 2 step 2: pipeline that executes the jobs in order (compile -> test -> package -> Ansible Docker -> Ansible K8s)')
  definition {
    cps {
      sandbox()
      script("""pipeline {
  agent none
  stages {
    stage('Compile')  { steps { build job: '01-compile' } }
    stage('Test')     { steps { build job: '02-test' } }
    stage('Package + Docker image') { steps { build job: '03-package' } }
    stage('Ansible -> Docker container') { steps { build job: '04-ansible-docker-deploy' } }
    stage('Ansible -> Kubernetes') { steps { build job: '05-ansible-k8s-deploy' } }
  }
}""")
    }
  }
}

pipelineJob('CI-CD-Jenkinsfile-Pipeline') {
  description('Single declarative pipeline from the Jenkinsfile in GitHub')
  triggers { scm('H/5 * * * *') }
  definition {
    cpsScm {
      scm { gitScm(delegate) }
      scriptPath('Jenkinsfile')
    }
  }
}

listView('XYZ-ABC CI-CD') {
  jobs { regex('.*') }
  columns { status(); weather(); name(); lastSuccess(); lastFailure(); lastDuration(); buildButton() }
}
