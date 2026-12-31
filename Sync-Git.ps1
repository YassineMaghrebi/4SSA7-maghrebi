$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
git bundle create .local/4SSA7-maghrebi.bundle main
if($LASTEXITCODE -ne 0){throw 'Git bundle failed'}
wsl.exe -d Ubuntu-22.04 -u root -- bash -lc 'set -e; install -d -o jenkins -g jenkins /var/lib/jenkins/local-scm; if test ! -d /var/lib/jenkins/local-scm/4SSA7-maghrebi.git; then runuser -u jenkins -- git clone --bare /mnt/c/Users/magya/Desktop/4SSA7-maghrebi/.local/4SSA7-maghrebi.bundle /var/lib/jenkins/local-scm/4SSA7-maghrebi.git; else runuser -u jenkins -- git -C /var/lib/jenkins/local-scm/4SSA7-maghrebi.git fetch /mnt/c/Users/magya/Desktop/4SSA7-maghrebi/.local/4SSA7-maghrebi.bundle main:main; fi; runuser -u jenkins -- git ls-remote file:///var/lib/jenkins/local-scm/4SSA7-maghrebi.git HEAD'
if($LASTEXITCODE -ne 0){throw 'Jenkins SCM synchronization failed'}