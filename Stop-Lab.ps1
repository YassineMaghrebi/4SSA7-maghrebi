Set-Location $PSScriptRoot
$bin = "$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin"
$env:Path = "$bin;$env:Path"
& "$bin\docker.exe" compose stop