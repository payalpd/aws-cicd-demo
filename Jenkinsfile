pipeline {

    agent any

    environment {
        DOCKER_USER = 'your-dockerhub-username'
        IMAGE_NAME = 'aws-cicd-demo'
        APP_SERVER = 'ubuntu@APP_PUBLIC_IP'
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'YOUR_GITHUB_REPOSITORY_URL'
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
                    ssh -o StrictHostKeyChecking=accept-new $APP_SERVER '
                    sudo docker pull $DOCKER_USER/$IMAGE_NAME:latest &&
                    sudo docker rm -f myapp || true
                    sudo docker run -d --restart unless-stopped \
                    --name myapp -p 80:80 \
                    $DOCKER_USER/$IMAGE_NAME:latest
                    '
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