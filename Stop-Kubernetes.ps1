Set-Location $PSScriptRoot
$bin="$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin"
$env:Path="$bin;$env:Path"
& "$PSScriptRoot\.local\minikube\minikube.exe" stop -p gestion-4ssa7