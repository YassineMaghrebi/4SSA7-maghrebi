pipeline {
    agent any
    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
    }
    triggers { pollSCM('H/15 * * * *') }
    environment {
        WINDOWS_LAB = '/mnt/c/Users/magya/Desktop/4SSA7-maghrebi'
        WINDOWS_BUILD = '/mnt/c/Users/magya/Desktop/4SSA7-maghrebi/.local/jenkins-windows'
        POWERSHELL = '/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe'
    }
    stages {
        stage('Git - checkout') {
            steps {
                deleteDir()
                checkout scm
                sh '''
                    COMMIT=$(git rev-parse HEAD)
                    git log -1 --oneline
                    "$POWERSHELL" -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WINDOWS_LAB/ci/prepare-workspace.ps1")" -Commit "$COMMIT"
                '''
            }
        }
        stage('Maven - clean compile') {
            steps { sh '"$POWERSHELL" -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WINDOWS_BUILD/ci/run-stage.ps1")" -Stage Compile' }
        }
        stage('Tests + JaCoCo') {
            steps { sh '"$POWERSHELL" -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WINDOWS_BUILD/ci/run-stage.ps1")" -Stage Test' }
            post {
                always {
                    sh '''
                        mkdir -p backend/target/surefire-reports backend/target/site/jacoco
                        cp "$WINDOWS_BUILD"/backend/target/surefire-reports/TEST-*.xml backend/target/surefire-reports/ || true
                        cp "$WINDOWS_BUILD/backend/target/site/jacoco/jacoco.xml" backend/target/site/jacoco/ || true
                    '''
                    junit allowEmptyResults: true, testResults: 'backend/target/surefire-reports/TEST-*.xml'
                }
            }
        }
        stage('SonarQube + Quality Gate') {
            steps {
                withCredentials([string(credentialsId: 'devops-sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh '''
                        export WSLENV="${WSLENV:+$WSLENV:}SONAR_TOKEN"
                        "$POWERSHELL" -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WINDOWS_BUILD/ci/run-stage.ps1")" -Stage Sonar
                    '''
                }
            }
        }
        stage('Maven - package') {
            steps { sh '"$POWERSHELL" -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WINDOWS_BUILD/ci/run-stage.ps1")" -Stage Package' }
        }
        stage('Angular - test and build') {
            steps { sh '"$POWERSHELL" -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WINDOWS_BUILD/ci/run-stage.ps1")" -Stage Frontend' }
        }
        stage('Docker - build images') {
            steps { sh '"$POWERSHELL" -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WINDOWS_BUILD/ci/run-stage.ps1")" -Stage Docker' }
        }
        stage('Continuous Delivery') {
            steps { sh '"$POWERSHELL" -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WINDOWS_BUILD/ci/run-stage.ps1")" -Stage Deploy' }
        }
    }
    post {
        always {
            sh '''
                mkdir -p backend/target
                cp "$WINDOWS_BUILD/backend/target/backend-1.0.0.jar" backend/target/ || true
            '''
            archiveArtifacts artifacts: 'backend/target/backend-1.0.0.jar,backend/target/site/jacoco/jacoco.xml', allowEmptyArchive: true, fingerprint: true
        }
    }
}