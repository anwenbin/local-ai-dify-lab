# 在官方安装包校验通过后，依次测试本地模型
$ErrorActionPreference='Stop'
. "$PSScriptRoot/common.ps1"
Set-Location $PSScriptRoot
if(!(Test-Path $exe)){throw '安装包尚未解压'}
& ./serve.ps1
foreach($model in 'qwen3.5:4b','bge-m3','qwen3:8b'){
 & $exe show $model 2>$null
 if($LASTEXITCODE){Write-Warning "$model 尚未就绪";continue}
 $body=@{model=$model;stream=$false}
 if($model -eq 'bge-m3'){
  $endpoint='embed'
  $body.input='虚构制度测试'
 }else{
  $endpoint='generate'
  $body.prompt='请用中文简述知识库检索的作用。'
  $body.think=$false
  $body.options=@{num_predict=128}
 }
 $bytes=[Text.Encoding]::UTF8.GetBytes(($body|ConvertTo-Json))
 $r=Invoke-RestMethod "http://127.0.0.1:11434/api/$endpoint" -Method Post -Body $bytes -ContentType 'application/json' -TimeoutSec 300
 if($endpoint -eq 'embed'){
  if(!$r.embeddings){throw '未生成向量'}
  Write-Output "$model 维数 $($r.embeddings[0].Count)"
 }else{
  if(!$r.response){throw '模型回复为空'}
  Write-Output "$model $($r.response) $([math]::Round(1e9*$r.eval_count/$r.eval_duration,2)) token/s"
 }
 & $exe ps
 nvidia-smi --query-gpu=memory.used,utilization.gpu --format=csv
 $unload=@{model=$model;keep_alive=0}|ConvertTo-Json
 Invoke-RestMethod http://127.0.0.1:11434/api/generate -Method Post -Body $unload -ContentType application/json | Out-Null
}
