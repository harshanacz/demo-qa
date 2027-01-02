// Jenkins pipeline for the Cypress tests.
// It needs Java 21, Node.js 22 and a running MySQL server with the qa_training_app database (see Instructions.md).
pipeline {
  agent any
  environment {
    TZ = 'Asia/Colombo'
  }
  stages {
    stage('Install') {
      steps {
        sh 'java -version && node -v'
        sh 'npm ci'
      }
    }
    stage('Start the application') {
      steps {
        sh '''
          if curl -fs http://localhost:8080/api/health; then
            echo "The application is already running"
            exit 0
          fi
          (cd resources && nohup java -jar qa-training-app.jar > ../app.log 2>&1 &)
          for i in $(seq 60); do
            if curl -fs http://localhost:8080/api/health; then exit 0; fi
            sleep 2
          done
          cat app.log
          exit 1
        '''
      }
    }
    // 17 scenarios fail because of bugs in the application (see README), so this stage ends red.
    stage('Test') {
      steps {
        sh 'npm test'
      }
    }
  }
  post {
    always {
      archiveArtifacts artifacts: 'reports/**, cypress/screenshots/**', allowEmptyArchive: true
    }
  }
}
