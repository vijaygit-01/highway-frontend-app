pipeline {
    agent any

    environment {
        IMAGE_NAME = "vijay0307/highway-frontend"
        IMAGE_TAG  = "v1.${BUILD_NUMBER}"
    }

    stages {
        stage('1. Checkout Source') {
            steps {
                checkout scm
            }
        }

        stage('2. Build Docker Image') {
            steps {
                sh "docker build -t ${IMAGE_NAME}:${IMAGE_TAG} ."
            }
        }

        stage('3. Trivy Security Scan') {
            steps {
                sh "trivy image --severity HIGH,CRITICAL --exit-code 0 ${IMAGE_NAME}:${IMAGE_TAG}"
            }
        }

        stage('4. Push to DockerHub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-creds',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh "echo \$DOCKER_PASS | docker login -u \$DOCKER_USER --password-stdin"
                    sh "docker push ${IMAGE_NAME}:${IMAGE_TAG}"
                }
            }
        }

        stage('5. Deploy to Kubernetes') {
            steps {
                sh "sed -i 's|image: ${IMAGE_NAME}:.*|image: ${IMAGE_NAME}:${IMAGE_TAG}|g' k8s/deployment.yaml"
                withKubeConfig([credentialsId: 'kubeconfig']) {
                    sh "kubectl apply -f k8s/"
                    sh "kubectl rollout status deployment/highway-frontend-app"
                }
            }
        }
    }

    post {
        always {
            sh "docker logout || true"
        }
    }
}
