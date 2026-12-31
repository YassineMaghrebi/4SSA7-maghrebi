$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$bin="$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin"
$env:Path="$bin;$env:Path"
$docker=Join-Path $bin docker.exe
$kubectl=Join-Path $bin kubectl.exe
$minikube=Join-Path $PSScriptRoot '.local/minikube/minikube.exe'
$profile='gestion-4ssa7'
if(-not(Test-Path -LiteralPath $minikube)){throw 'Install Minikube from the official release first, then place the executable in .local/minikube.'}
if(-not(Test-Path .env)){throw 'Run Start-Lab once to generate local database credentials.'}
function Check([string]$what){if($LASTEXITCODE -ne 0){throw "$what failed (exit $LASTEXITCODE)"}}
$active=@(& $docker compose ps --status running -q)
if($active.Count -gt 0){throw 'Stop the Compose lab with Stop-Lab.bat before starting this 3 GB Minikube cluster.'}
& $minikube start -p $profile --driver=docker --cpus=2 --memory=3072 --disk-size=20g
Check 'Minikube start'
foreach($img in @('mysql:8.0','maghrebiyassine-4ssa7-gestionprojets-backend:1.0','maghrebiyassine-4ssa7-gestionprojets-frontend:1.0')){
  & $minikube image load -p $profile $img; Check "Load $img"
}
& $kubectl --context $profile apply -f k8s/namespace.yaml; Check 'Namespace'
$config=@{}
Get-Content .env | ForEach-Object { if($_ -match '^([A-Z_]+)=(.*)$'){$config[$Matches[1]]=$Matches[2]} }
$payload=@{
 apiVersion='v1';kind='List';items=@(
 @{apiVersion='v1';kind='Secret';metadata=@{name='mysql-secret';namespace='devops'};type='Opaque';stringData=@{
 MYSQL_DATABASE=$config.MYSQL_DATABASE;MYSQL_USER=$config.MYSQL_USER;MYSQL_PASSWORD=$config.MYSQL_PASSWORD;MYSQL_ROOT_PASSWORD=$config.MYSQL_ROOT_PASSWORD}},
 @{apiVersion='v1';kind='Secret';metadata=@{name='spring-secret';namespace='devops'};type='Opaque';stringData=@{
 SPRING_DATASOURCE_USERNAME=$config.MYSQL_USER;SPRING_DATASOURCE_PASSWORD=$config.MYSQL_PASSWORD}}
 )
}
# Pipe the local secrets directly to kubectl rather than committing or displaying them.
($payload | ConvertTo-Json -Depth 8 -Compress) | & $kubectl --context $profile apply -f -
Check 'Secrets'
& $kubectl --context $profile apply -f k8s/mysql-deployment.yaml; Check 'MySQL'
& $kubectl --context $profile -n devops rollout status deployment/mysql --timeout=180s; Check 'MySQL readiness'
& $kubectl --context $profile apply -f k8s/spring-deployment.yaml; Check 'Backend'
& $kubectl --context $profile -n devops rollout status deployment/backend --timeout=240s; Check 'Backend readiness'
& $kubectl --context $profile apply -f k8s/frontend-deployment.yaml; Check 'Frontend'
& $kubectl --context $profile -n devops rollout status deployment/frontend --timeout=120s; Check 'Frontend readiness'
& $kubectl --context $profile get nodes
& $kubectl --context $profile -n devops get pods,svc,pvc
Write-Host 'Frontend: run kubectl --context gestion-4ssa7 -n devops port-forward svc/frontend-service 4301:80'
Write-Host 'Backend: run kubectl --context gestion-4ssa7 -n devops port-forward svc/backend 8097:8080'