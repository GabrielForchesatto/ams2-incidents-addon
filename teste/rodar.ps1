# Roda as batidas simuladas no Lua 5.3 avulso, a mesma versao do servidor: uma copia por condicao de
# internet, ao mesmo tempo. Nao abre o servidor, a Steam nem a rede.
#   rodar.ps1               resumo do addon do projeto
#   rodar.ps1 -Completo     tudo, caso por caso
#   rodar.ps1 -Addon arq    testa outro arquivo .lua
#   rodar.ps1 -Lua arq      usa o lua53.exe de outra pasta
# O Lua vem do lua-5.3.6_Win64_bin.zip do projeto LuaBinaries (SourceForge): copie lua53.exe e lua53.dll para esta pasta.
param([string]$Addon='',[switch]$Completo,[int[]]$Condicoes=@(1,2,3,4,5,6),[string]$Lua="$PSScriptRoot\lua53.exe")
$ErrorActionPreference='Stop'
if(-not (Test-Path $Lua)){ throw "Falta o Lua 5.3 em $Lua. E o lua-5.3.6_Win64_bin.zip do projeto LuaBinaries (SourceForge)." }
if(-not $Addon){ $Addon=Join-Path (Split-Path $PSScriptRoot -Parent) 'lua\sms_incidents\sms_incidents.lua' }
$u=New-Object Text.UTF8Encoding($false); $todos=@()
$base=Join-Path $env:TEMP "sms_incidents-teste-$(Get-Random)"
$aqui=$PSScriptRoot.Replace('\','/')
try{
  foreach($n in $Condicoes){
    $d="$base\$n"; New-Item -ItemType Directory -Force "$d\lua_output\sms_incidents" | Out-Null
    Copy-Item $Addon "$d\alvo.lua"
    [IO.File]::WriteAllText("$d\lua_output\sms_incidents\ajustes.txt","modo=avisar`ndegrau=9999|aviso|x`n#fim`n",$u)
    $q=Start-Process $Lua -ArgumentList "`"$aqui/principal.lua`"","`"$aqui`"",$n -WorkingDirectory $d -RedirectStandardOutput "$d\saida.txt" -RedirectStandardError "$d\erro.txt" -WindowStyle Hidden -PassThru
    $todos+=New-Object psobject -Property @{ n=$n; d=$d; p=$q }
  }
  $t=Get-Date
  foreach($q in $todos){ $falta=[int][Math]::Max(1,90000-((Get-Date)-$t).TotalMilliseconds); [void]$q.p.WaitForExit($falta) }
  foreach($q in $todos){
    if(-not $q.p.HasExited){ "NAO TERMINOU EM 90 S (condicao $($q.n))"; continue }
    $x=[IO.File]::ReadAllText("$($q.d)\saida.txt"); $l=$x -split "`r?`n"
    if($x -notmatch 'TESTE FIM'){ "NAO CHEGOU AO FIM (condicao $($q.n))"; $l | Select-Object -Last 8; Get-Content "$($q.d)\erro.txt"; continue }
    if($Completo){ $l }else{ $l | Where-Object { $_ -match '^(TOTAL|REGRA|PESO)|ERRO' } }
  }
}finally{
  foreach($q in $todos){ if(-not $q.p.HasExited){ Stop-Process -Id $q.p.Id -Force; $q.p.WaitForExit() } }
  if(Test-Path $base){ Remove-Item $base -Recurse -Force -Confirm:$false }
}
