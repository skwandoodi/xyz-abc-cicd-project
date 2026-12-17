// End-to-end CI/CD pipeline: compile -> test -> package -> Docker -> Ansible -> Kubernetes
pipeline {
    agent { label 'docker-agent' }          // build stages run on the slave node
    options { timestamps(); buildDiscarder(logRotator(numToKeepStr: '10')) }
    environment {
        APP      = 'xyz-app'
        REGISTRY = 'registry.local:5000'
        TAG      = "${env.BUILD_NUMBER}"
        INVENTORY = '/etc/ansible/project-inventory.ini'
    }
    stages {
        stage('Compile') {
            steps { sh 'mvn -B clean compile' }
        }
        stage('Test') {
            steps { sh 'mvn -B test' }
            post { always { junit 'target/surefire-reports/*.xml' } }
        }
        stage('Package') {
            steps {
                sh 'mvn -B package -DskipTests'
                archiveArtifacts artifacts: 'target/*.war', fingerprint: true
                script { env.AGENT_WS = env.WORKSPACE }
            }
        }
        stage('Docker build & run (Jenkins)') {
            steps {
                sh '''
                    docker build -t $APP:$TAG -t $APP:latest .
                    docker rm -f xyz-app-jenkins || true
                    docker run -d --name xyz-app-jenkins -p 8081:8080 $APP:$TAG
                '''
            }
        }
        stage('Ansible: build image, push, run container') {
            agent { label 'built-in' }      // Ansible controller lives on the master
            steps {
                sh "ansible-playbook -i ${INVENTORY} ansible/docker-deploy.yml -e build_dir=${env.AGENT_WS} -e image_tag=${TAG}"
            }
        }
        stage('Ansible: deploy to Kubernetes') {
            agent { label 'built-in' }
            steps {
                sh "ansible-playbook -i ${INVENTORY} ansible/k8s-deploy.yml -e image_tag=${TAG}"
            }
        }
    }
    post {
        success { echo 'Deployed: Docker (8081 Jenkins, 8082 Ansible) and Kubernetes NodePort 30080' }
        failure { echo 'Pipeline failed - check the stage logs above (feedback loop to developers).' }
    }
}
