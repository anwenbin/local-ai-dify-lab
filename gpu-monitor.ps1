# 仅操作本项目，错误时停止
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
nvidia-smi
if(Test-Path $exe){& $exe ps}
