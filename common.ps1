# 仅操作本项目，错误时停止
$ErrorActionPreference='Stop'
$env:Path="$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin;$env:Path"
$exe="$PSScriptRoot\bin\ollama.exe"
$env:OLLAMA_HOST='127.0.0.1:11434'
$env:OLLAMA_NO_CLOUD='1'
$env:OLLAMA_MODELS="$PSScriptRoot\models"
$env:OLLAMA_CONTEXT_LENGTH='4096'
$env:OLLAMA_KEEP_ALIVE='5m'
$env:OLLAMA_MAX_LOADED_MODELS='1'
$env:OLLAMA_NUM_PARALLEL='1'
function Invoke-LocalCompose {
 docker compose -p localai -f "$PSScriptRoot/docker/docker-compose.yaml" @args
 if($LASTEXITCODE){throw "Compose 失败 $LASTEXITCODE"}
}
function Get-LocalServer {
 Get-CimInstance Win32_Process -Filter "Name='ollama.exe'" | Where-Object {$_.ExecutablePath -eq $exe -and $_.CommandLine -match ' serve\s*$'}
}
