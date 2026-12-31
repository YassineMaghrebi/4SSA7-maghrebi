pipeline {
    agent { node { label 'built-in'; customWorkspace '/mnt/c/Users/magya/Desktop/4SSA7-maghrebi/.local/jenkins-workspace' } }
    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
    }
    triggers { pollSCM('H/15 * * * *') }
    parameters {
        string(name: 'GIT_URL', defaultValue: 'https://github.com/YassineMaghrebi/4SSA7-maghrebi.git', description: 'Student GitHub repository; the synchronized private local Git remote is an offline alternative.')
    }
    stages {
        stage('Git - checkout') {
            steps {
                deleteDir()
                sh '''
                    git clone --branch main --depth 1 "$GIT_URL" .
                    git log -1 --oneline
                '''
            }
        }
        stage('Maven - clean compile') {
            steps { sh '/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Compile' }
        }
        stage('Tests + JaCoCo') {
            steps { sh '/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Test' }
            post { always { junit allowEmptyResults: true, testResults: 'backend/target/surefire-reports/TEST-*.xml' } }
        }
        stage('SonarQube + Quality Gate') {
            steps {
                withCredentials([string(credentialsId: 'devops-sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh '''
                        export WSLENV="${WSLENV:+$WSLENV:}SONAR_TOKEN"
                        /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Sonar
                    '''
                }
            }
        }
        stage('Maven - package') {
            steps { sh '/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Package' }
        }
        stage('Angular - test and build') {
            steps { sh '/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Frontend' }
        }
        stage('Docker - build images') {
            steps { sh '/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Docker' }
        }
        stage('Continuous Delivery') {
            steps { sh '/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Deploy' }
        }
    }
    post {
        always {
            archiveArtifacts artifacts: 'backend/target/backend-1.0.0.jar,backend/target/site/jacoco/jacoco.xml', allowEmptyArchive: true, fingerprint: true
        }
    }
}