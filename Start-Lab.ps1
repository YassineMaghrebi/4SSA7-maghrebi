$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$bin = "$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin"
$env:Path = "$bin;$env:Path"
$d = Join-Path $bin docker.exe
if(-not (Test-Path .env)){
  function New-LocalPassword { 'DevOps-' + [Guid]::NewGuid().ToString('N') + '!' }
  @(
    'MYSQL_DATABASE=springdb'
    'MYSQL_USER=spring'
    ('MYSQL_PASSWORD=' + (New-LocalPassword))
    ('MYSQL_ROOT_PASSWORD=' + (New-LocalPassword))
    ('GRAFANA_ADMIN_PASSWORD=' + (New-LocalPassword))
    'BACKEND_IMAGE=maghrebiyassine-4ssa7-gestionprojets-backend:1.0'
    'FRONTEND_IMAGE=maghrebiyassine-4ssa7-gestionprojets-frontend:1.0'
  ) | Set-Content -Encoding ascii .env
}
& $d desktop start --timeout 120
if($LASTEXITCODE -ne 0){throw 'Docker Desktop failed to start'}
[IO.Directory]::CreateDirectory((Join-Path $PSScriptRoot '.local')) | Out-Null
$pidFile = Join-Path $PSScriptRoot '.local/jenkins-wsl.pid'
$active = $null
if(Test-Path $pidFile){
  $pidValue = [int](Get-Content $pidFile -ErrorAction SilentlyContinue)
  $active = Get-CimInstance Win32_Process -Filter "ProcessId=$pidValue" -ErrorAction SilentlyContinue
  if($active.Name -ne 'wsl.exe' -or $active.CommandLine -notmatch 'Ubuntu-22.04.*sleep infinity'){ $active=$null }
}
if(-not $active){
  $keep = Start-Process -FilePath "$env:WINDIR\System32\wsl.exe" -ArgumentList @('-d','Ubuntu-22.04','--','sleep','infinity') -WindowStyle Hidden -PassThru
  $keep.Id | Set-Content $pidFile
}
wsl.exe -d Ubuntu-22.04 -u root -- systemctl start jenkins
if(Test-Path (Join-Path $PSScriptRoot ".local/windows-agent.secret")){& (Join-Path $PSScriptRoot "Start-JenkinsAgent.ps1")}
& $d compose up -d --no-build
if($LASTEXITCODE -ne 0){Write-Host 'First run: docker compose up -d --build';exit 1}
& $d compose ps
Write-Host 'Frontend: http://localhost:4290 | Jenkins: http://localhost:8080 | Sonar: http://localhost:9000 | Grafana: http://localhost:3000'