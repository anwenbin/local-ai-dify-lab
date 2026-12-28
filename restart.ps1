# 仅操作本项目，错误时停止
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
& "$PSScriptRoot/stop.ps1"
& "$PSScriptRoot/start.ps1"
