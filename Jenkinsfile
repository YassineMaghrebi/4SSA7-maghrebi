pipeline {
    agent { label 'windows-devops' }
    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
    }
    triggers { pollSCM('H/15 * * * *') }
    stages {
        stage('Git - checkout') {
            steps {
                checkout scm
                bat 'git log -1 --oneline'
            }
        }
        stage('Maven - clean compile') {
            steps { bat 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ci\\run-stage.ps1 -Stage Compile' }
        }
        stage('Tests + JaCoCo') {
            steps { bat 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ci\\run-stage.ps1 -Stage Test' }
            post { always { junit allowEmptyResults: true, testResults: 'backend/target/surefire-reports/TEST-*.xml' } }
        }
        stage('SonarQube + Quality Gate') {
            steps {
                withCredentials([string(credentialsId: 'devops-sonar-token', variable: 'SONAR_TOKEN')]) {
                    bat 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ci\\run-stage.ps1 -Stage Sonar'
                }
            }
        }
        stage('Maven - package') {
            steps { bat 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ci\\run-stage.ps1 -Stage Package' }
        }
        stage('Angular - test and build') {
            steps { bat 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ci\\run-stage.ps1 -Stage Frontend' }
        }
        stage('Docker - build images') {
            steps { bat 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ci\\run-stage.ps1 -Stage Docker' }
        }
        stage('Continuous Delivery') {
            steps { bat 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ci\\run-stage.ps1 -Stage Deploy' }
        }
    }
    post { always { archiveArtifacts artifacts: 'backend/target/backend-1.0.0.jar,backend/target/site/jacoco/jacoco.xml', allowEmptyArchive: true, fingerprint: true } }
}