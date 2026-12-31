param([Parameter(Mandatory=$true)][ValidatePattern('^[0-9a-fA-F]{40}$')][string]$Commit)
$ErrorActionPreference='Stop'
$lab=Split-Path -Parent $PSScriptRoot
$checkout=Join-Path $lab '.local\jenkins-windows'
$remote='https://github.com/YassineMaghrebi/4SSA7-maghrebi.git'
if(-not(Test-Path -LiteralPath $checkout)){
  git clone --no-checkout $remote $checkout
  if($LASTEXITCODE -ne 0){throw 'Windows CI checkout failed'}
}
if(-not(Test-Path -LiteralPath (Join-Path $checkout '.git'))){throw 'CI directory is not a Git repository'}
$actual=git -C $checkout remote get-url origin
if($actual -ne $remote){throw 'Unexpected CI repository'}
git -C $checkout fetch origin main
if($LASTEXITCODE -ne 0){throw 'CI Git fetch failed'}
git -C $checkout checkout --detach $Commit
if($LASTEXITCODE -ne 0){throw 'Cannot checkout requested commit'}
$head=git -C $checkout rev-parse HEAD
if($head -ne $Commit){throw 'CI checkout commit mismatch'}
Write-Output "Windows build workspace uses verified commit $head"