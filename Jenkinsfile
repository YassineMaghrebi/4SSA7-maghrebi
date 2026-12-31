pipeline {
    agent { node { customWorkspace '/mnt/c/Users/magya/Desktop/4SSA7-maghrebi/.local/jenkins-workspace' } }
    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
    }
    parameters {
        string(name: 'GIT_URL', defaultValue: 'file:///mnt/c/Users/magya/Desktop/4SSA7-maghrebi', description: 'Student Git repository: local Git is the default; use your authorized GitHub repository URL when available.')
    }
    stages {
        stage('Git - checkout') {
            steps {
                deleteDir()
                sh '''
                    export GIT_CONFIG_COUNT=2
                    export GIT_CONFIG_KEY_0=safe.directory
                    export GIT_CONFIG_VALUE_0=/mnt/c/Users/magya/Desktop/4SSA7-maghrebi
                    export GIT_CONFIG_KEY_1=safe.directory
                    export GIT_CONFIG_VALUE_1=/mnt/c/Users/magya/Desktop/4SSA7-maghrebi/.git
                    git clone --branch main --depth 1 "$GIT_URL" .
                    git log -1 --oneline
                '''
            }
        }
        stage('Maven - clean compile') {
            steps { sh 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Compile' }
        }
        stage('Tests + JaCoCo') {
            steps { sh 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Test' }
            post { always { junit allowEmptyResults: true, testResults: 'backend/target/surefire-reports/TEST-*.xml' } }
        }
        stage('SonarQube + Quality Gate') {
            steps {
                withCredentials([string(credentialsId: 'devops-sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh '''
                        export WSLENV="${WSLENV:+$WSLENV:}SONAR_TOKEN"
                        powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Sonar
                    '''
                }
            }
        }
        stage('Maven - package') {
            steps { sh 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Package' }
        }
        stage('Angular - test and build') {
            steps { sh 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Frontend' }
        }
        stage('Docker - build images') {
            steps { sh 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Docker' }
        }
        stage('Continuous Delivery') {
            steps { sh 'powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "$(wslpath -w "$WORKSPACE/ci/run-stage.ps1")" -Stage Deploy' }
        }
    }
    post {
        always {
            archiveArtifacts artifacts: 'backend/target/backend-1.0.0.jar,backend/target/site/jacoco/jacoco.xml', allowEmptyArchive: true, fingerprint: true
        }
    }
}