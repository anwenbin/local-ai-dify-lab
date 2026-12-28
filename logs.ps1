# 仅操作本项目，错误时停止
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
Invoke-LocalCompose logs --tail 50
if(Test-Path "$PSScriptRoot/server.log"){Get-Content "$PSScriptRoot/server.log" -Tail 40}
