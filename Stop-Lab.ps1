Set-Location $PSScriptRoot
$bin = "$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin"
$env:Path = "$bin;$env:Path"
& "$bin\docker.exe" compose stop
$pidFile=Join-Path $PSScriptRoot '.local/jenkins-wsl.pid'
if(Test-Path $pidFile){
  $pidValue=[int](Get-Content $pidFile)
  $active=Get-CimInstance Win32_Process -Filter "ProcessId=$pidValue" -ErrorAction SilentlyContinue
  if($active.Name -eq 'wsl.exe' -and $active.CommandLine -match 'Ubuntu-22.04.*sleep infinity'){
    wsl.exe -d Ubuntu-22.04 -u root -- systemctl stop jenkins
    Stop-Process -Id $pidValue -ErrorAction SilentlyContinue
  }
}