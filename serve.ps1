# 仅操作本项目，错误时停止
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
if(!(Get-LocalServer)){
 if(Get-NetTCPConnection -LocalPort 11434 -State Listen -ErrorAction SilentlyContinue){throw '端口已占用'}
 # 仅让 Ollama 和子进程使用项目临时目录
 $tmpDir=New-Item -ItemType Directory -Path "$PSScriptRoot\runtime-temp" -Force
 $oldTemp=$env:TEMP
 $oldTmp=$env:TMP
 try {
  $env:TEMP=$tmpDir.FullName
  $env:TMP=$tmpDir.FullName
  Start-Process $exe -ArgumentList serve -WindowStyle Hidden -RedirectStandardError "$PSScriptRoot/server.log"
 } finally {
  $env:TEMP=$oldTemp
  $env:TMP=$oldTmp
 }
}
foreach($i in 1..30){
 try {Invoke-RestMethod http://127.0.0.1:11434/api/version;return} catch {Start-Sleep 1}
}
throw '服务未就绪'
