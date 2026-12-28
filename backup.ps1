# 仅操作本项目，错误时停止
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
# 停写后归档，恢复原先运行的服务
$running=@(Invoke-LocalCompose ps --services --status running)
if(!$running.Count){throw '没有运行中的项目服务'}
$dest="$PSScriptRoot\backup-$(Get-Date -Format yyyyMMdd-HHmmss-fff).tar"
try {
 Invoke-LocalCompose stop
 $folder=$dest+'.volumes'
 New-Item -ItemType Directory -Path $folder | Out-Null
 foreach($part in 'home','workspace'){
  $volume="localai_dify_agent_local_sandbox_$part"
  docker volume inspect $volume | Out-Null
  if($LASTEXITCODE){throw '找不到沙箱卷'}
  docker run --rm --network none -v "${volume}:/src:ro" -v "${folder}:/out" busybox tar -cf "/out/$part.tar" -C /src .
  if($LASTEXITCODE){throw '沙箱备份失败'}
 }
 # 在 Linux 容器内读取只读挂载，保留插件目录的符号链接
 $leaf=Split-Path $dest -Leaf
 docker run --rm --network none -v "${PSScriptRoot}/docker:/source/docker:ro" -v "${folder}:/out" busybox tar -cf /out/main.tar -C /source docker
 if($LASTEXITCODE){throw '归档失败'}
 foreach($name in 'home','workspace','main'){
  docker run --rm --network none -v "${folder}:/out:ro" busybox tar -tf "/out/$name.tar" | Out-Null
  if($LASTEXITCODE){throw '归档校验失败'}
 }
 Move-Item -LiteralPath "$folder/main.tar" -Destination $dest
 Write-Output $dest
} finally {Invoke-LocalCompose start @running}
