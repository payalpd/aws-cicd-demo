pipeline {

    agent any

    environment {
        DOCKER_USER = 'payalpd12345'
        IMAGE_NAME = 'aws-cicd-demo'
        APP_SERVER = 'ec2-user@13.201.6.185'
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/payalpd/aws-cicd-demo'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                docker build -t $DOCKER_USER/$IMAGE_NAME:$BUILD_NUMBER .
                docker tag $DOCKER_USER/$IMAGE_NAME:$BUILD_NUMBER \
                $DOCKER_USER/$IMAGE_NAME:latest
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DH_USER',
                        passwordVariable: 'DH_TOKEN'
                    )
                ]) {
                    sh '''
                    echo "$DH_TOKEN" | docker login \
                    -u "$DH_USER" --password-stdin

                    docker push $DOCKER_USER/$IMAGE_NAME:$BUILD_NUMBER
                    docker push $DOCKER_USER/$IMAGE_NAME:latest

                    docker logout
                    '''
                }
            }
        }

        
         stage('Deploy to EC2') {
                steps {
                    sshagent(credentials: ['app-server-ssh']) {

                    sh '''
                    ssh -o StrictHostKeyChecking=accept-new \
                    ec2-user@13.201.6.185 "
                    set -e

                    sudo docker pull payalpd12345/aws-cicd-demo:latest

                    sudo docker rm -f myapp || true

                    sudo docker run -d \
                    --restart unless-stopped \
                    --name myapp \
                    -p 80:80 \
                    payalpd12345/aws-cicd-demo:latest

                    sudo docker ps
                    "
                    '''
                    }
                }
            }

    }

    post {
        success {
            echo 'Application deployed successfully!'
        }

        failure {
            echo 'CI/CD Pipeline Failed!'
        }
    }
}
