# 仅操作本项目，错误时停止
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
Invoke-LocalCompose stop
Get-LocalServer | ForEach-Object {Stop-Process -Id $_.ProcessId}
