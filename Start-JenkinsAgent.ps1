$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$local=Join-Path $PSScriptRoot '.local'
$secretFile=Join-Path $local 'windows-agent.secret'
$jar=Join-Path $local 'jenkins-agent.jar'
$work=Join-Path $local 'jenkins-agent-work'
$pidFile=Join-Path $local 'jenkins-agent.pid'
if(-not(Test-Path -LiteralPath $secretFile)){throw 'Configure the windows-devops node in Jenkins first.'}
if(Test-Path $pidFile){
  $oldPid=[int](Get-Content $pidFile)
  $p=Get-CimInstance Win32_Process -Filter "ProcessId=$oldPid" -ErrorAction SilentlyContinue
  if($p.Name -eq 'java.exe' -and $p.CommandLine -like "*$jar*"){Write-Host 'Jenkins agent already running.';return}
}
[IO.Directory]::CreateDirectory($work)|Out-Null
for($i=0;$i -lt 60;$i++){try{if((Invoke-WebRequest -UseBasicParsing http://localhost:8080/login -TimeoutSec 5).StatusCode -eq 200){break}}catch{};Start-Sleep -Seconds 2}
Invoke-WebRequest -UseBasicParsing http://localhost:8080/jnlpJars/agent.jar -OutFile $jar -TimeoutSec 60
$java=(Get-Command java.exe).Source
$arguments=@('-jar',('"' + $jar + '"'),'-url','http://localhost:8080/','-secret',('@"' + $secretFile + '"'),'-name','windows-devops','-webSocket','-workDir',('"' + $work + '"'))
$agent=Start-Process -FilePath $java -ArgumentList $arguments -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $local 'jenkins-agent.stdout.log') -RedirectStandardError (Join-Path $local 'jenkins-agent.stderr.log')
$agent.Id|Set-Content $pidFile
Write-Host "Jenkins Windows agent launched; check node windows-devops in Jenkins."