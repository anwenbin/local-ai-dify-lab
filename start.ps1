# 仅操作本项目，错误时停止
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
if(!(Get-Process 'com.docker.backend' -ErrorAction SilentlyContinue)){
 Start-Process "$env:LOCALAPPDATA\Programs\DockerDesktop\Docker Desktop.exe" -WindowStyle Hidden
}
for($i=0;$i -lt 60;$i++){
 try {docker info --format '{{.ServerVersion}}' 2>$null | Out-Null; if(!$LASTEXITCODE){break}} catch {}
 Start-Sleep 2
}
if($i -eq 60){throw 'Docker 引擎尚未就绪，请检查 Docker Desktop。'}
Invoke-LocalCompose up -d
if(Test-Path $exe){& "$PSScriptRoot/serve.ps1"}
else{Write-Warning '已启动 Dify。Ollama 尚未完成安装。'}
foreach($i in 1..90){
 try {
  $state=Invoke-RestMethod http://localhost/console/api/setup -TimeoutSec 4
  if($state.step -eq 'finished'){Write-Output 'Dify 已就绪 http://localhost/';return}
 }catch {}
 Start-Sleep 2
}
throw 'Dify 初始化超时，请查看 logs.ps1。'
