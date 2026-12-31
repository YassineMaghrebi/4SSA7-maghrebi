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
wsl.exe -d Ubuntu-22.04 -- true
& $d compose up -d --no-build
if($LASTEXITCODE -ne 0){Write-Host 'First run: docker compose up -d --build';exit 1}
& $d compose ps
Write-Host 'Frontend: http://localhost:4290 | Jenkins: http://localhost:8080 | Sonar: http://localhost:9000 | Grafana: http://localhost:3000'