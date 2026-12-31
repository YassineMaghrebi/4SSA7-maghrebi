param(
  [Parameter(Mandatory=$true)][ValidateSet('Compile','Test','Sonar','Package','Frontend','Docker','Deploy')] [string]$Stage,
  [string]$LabRoot = "$env:USERPROFILE\Desktop\4SSA7-maghrebi",
  [string]$NodeHome = "$env:USERPROFILE\Desktop\4SSA7-maghrebi\.local\node-v24.15.0-win-x64"
)
$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$dockerBin = "$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin"
$env:Path = "$NodeHome;$dockerBin;$env:Path"
$docker = Join-Path $dockerBin 'docker.exe'
function Assert-Exit([string]$label){if($LASTEXITCODE -ne 0){throw "$label failed (exit $LASTEXITCODE)"}}
switch($Stage){
  'Compile' { Set-Location (Join-Path $repo backend); & .\mvnw.cmd -B clean compile; Assert-Exit Maven }
  'Test' { Set-Location (Join-Path $repo backend); & .\mvnw.cmd -B verify; Assert-Exit Tests }
  'Sonar' {
    if(-not $env:SONAR_TOKEN){throw 'Configure Jenkins credential devops-sonar-token first.'}
    Set-Location (Join-Path $repo backend)
    $env:SONAR_HOST_URL='http://localhost:9000'
    & .\mvnw.cmd -B org.sonarsource.scanner.maven:sonar-maven-plugin:5.9.0.7382:sonar '-Dsonar.projectKey=4SSA7-maghrebi' '-Dsonar.projectName=4SSA7-maghrebi' '-Dsonar.host.url=http://localhost:9000' '-Dsonar.qualitygate.wait=true' '-Dsonar.qualitygate.timeout=300'
    Assert-Exit SonarQube
  }
  'Package' { Set-Location (Join-Path $repo backend); & .\mvnw.cmd -B package -DskipTests; Assert-Exit Package }
  'Frontend' {
    Set-Location (Join-Path $repo frontend)
    & "$NodeHome\npm.cmd" ci --no-audit --no-fund; Assert-Exit npm
    & "$NodeHome\npm.cmd" test -- --watch=false; Assert-Exit AngularTests
    & "$NodeHome\npm.cmd" run build; Assert-Exit AngularBuild
  }
  'Docker' {
    Set-Location $repo
    & $docker build -f backend/Dockerfile.ci -t maghrebiyassine-4ssa7-gestionprojets-backend:1.0 backend; Assert-Exit BackendImage
    & $docker build -f frontend/Dockerfile.ci -t maghrebiyassine-4ssa7-gestionprojets-frontend:1.0 frontend; Assert-Exit FrontendImage
  }
  'Deploy' {
    Set-Location $LabRoot
    & $docker compose up -d --no-build mysql backend frontend prometheus grafana; Assert-Exit Deploy
    for($i=0;$i -lt 60;$i++){
      try {
        $r=Invoke-RestMethod 'http://localhost:8095/actuator/health' -TimeoutSec 5
        if($r.status -eq 'UP'){break}
      } catch {}
      Start-Sleep -Seconds 3
    }
    if($r.status -ne 'UP'){throw 'Backend healthcheck did not pass.'}
    $api=Invoke-WebRequest -UseBasicParsing 'http://localhost:4290/api/entreprise/all' -TimeoutSec 10
    if($api.StatusCode -ne 200){throw 'Frontend proxy verification failed.'}
    Write-Host 'Deployment verified: backend health UP and frontend API proxy HTTP 200.'
  }
}