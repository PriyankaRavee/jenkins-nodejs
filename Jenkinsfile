pipeline {
  agent { label 'agent-1' }   // ensure the agent is registered with this label
  environment {
    IMAGE = "sample-app:${env.BUILD_NUMBER}"
    DOCKERHUB_REPO = "priyanka28052000/sample-app" // optional if you will push
  }
  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Install & Test') {
      steps {
        sh 'node --version'
        sh 'npm ci'
        sh 'npm test'
      }
    }

    stage('Build Docker Image') {
      steps {
        script {
          sh "docker build -t ${IMAGE} ."
        }
      }
    }

    stage('Run Container Smoke Test') {
      steps {
        script {
          # run container in background, map port, test it responds, then stop & remove
          sh '''
            docker run -d --name smoke_${BUILD_NUMBER} -p 3001:3000 ${IMAGE}
            sleep 3
            curl -f http://localhost:3001/ || (docker logs smoke_${BUILD_NUMBER}; exit 1)
            docker stop smoke_${BUILD_NUMBER}
            docker rm smoke_${BUILD_NUMBER}
          '''
        }
      }
    }

    stage(' Push Image') {
      when {
        expression { return env.PUSH_IMAGE == 'true' }
      }
      steps {
        withCredentials([string(credentialsId: 'dockerhub-token', variable: 'DH_TOKEN')]) {
          sh 'echo "$DH_TOKEN" | docker login -u yourdockerhubuser --password-stdin'
          sh "docker tag ${IMAGE} ${DOCKERHUB_REPO}:${BUILD_NUMBER}"
          sh "docker push ${DOCKERHUB_REPO}:${BUILD_NUMBER}"
        }
      }
    }
  }

  post {
    success {
      slackSend (channel: '#ci-builds', message: "SUCCESS: ${env.JOB_NAME} #${env.BUILD_NUMBER} (<${env.BUILD_URL}|Open>)")
      emailext subject: "SUCCESS: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
               body: "Build succeeded: ${env.BUILD_URL}",
               to: 'you@example.com'
    }
    failure {
      slackSend (channel: '#ci-builds', message: "FAILED: ${env.JOB_NAME} #${env.BUILD_NUMBER} (<${env.BUILD_URL}|Open>)")
      emailext subject: "FAILED: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
               body: "Build failed: ${env.BUILD_URL}",
               to: 'you@example.com'
    }
  }
}
