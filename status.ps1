# 仅操作本项目，错误时停止
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
Invoke-LocalCompose ps -a
Get-NetTCPConnection -State Listen | Where-Object LocalPort -in 80,443,5003,11434 | Format-Table LocalAddress,LocalPort,OwningProcess
try {Invoke-RestMethod http://127.0.0.1:11434/api/tags} catch {Write-Warning 'Ollama 未就绪'}
