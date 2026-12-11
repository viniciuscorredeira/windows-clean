# papel-de-parede-com-atalho.ps1
# Copia o papel de parede da base gerada (4-gerador\base\base-gerada.xml) para o
# 1-pendrive\autounattend-oficial.xml (antigo com-atalho), que vem de uma versao antiga do gerador
# (elementos gen:File) e por isso nao pode ser gerado de novo sem mudar o resto do arquivo.
# O arquivo alvo tem acentos (UTF-8 sem BOM): e lido e gravado assim.
# Insere os mesmos 4 trechos que o gerador poe na versao principal:
#   1) GetWallpaper.ps1 e SetWallpaper.ps1 (depois do SetColorTheme.ps1)
#   2) gravacao da imagem na fase specialize (depois do bloco da WPBT)
#   3) aplicacao do papel de parede no primeiro logon de cada conta (depois do SetColorTheme.ps1)
#   4) a consulta do gerador no comentario do topo (WallpaperMode=Script, com o marcador)
param(
  [string]$Principal = (Join-Path $PSScriptRoot 'base\base-gerada.xml'),
  [string]$Alvo = (Join-Path $PSScriptRoot '..\1-pendrive\autounattend-oficial.xml'),
  [string]$Out
)
$ErrorActionPreference = 'Stop'
if (-not $Out) { $Out = $Alvo }
$m = [IO.File]::ReadAllText((Resolve-Path $Principal), [Text.Encoding]::ASCII)
$utf8 = New-Object Text.UTF8Encoding $false
$a = [IO.File]::ReadAllText((Resolve-Path $Alvo), $utf8)
if ($a -match 'GetWallpaper\.ps1') { throw 'O arquivo alvo ja tem papel de parede.' }
$nl = if ($a.Contains("`r`n")) { "`r`n" } else { "`n" }
$m = $m.Replace("`r`n", "`n")

function Get-Unico($texto, $padrao) {
  $r = [regex]::Matches($texto, $padrao, 'Singleline')
  if ($r.Count -ne 1) { throw "Trecho encontrado $($r.Count) vezes (esperado 1): $padrao" }
  $r[0]
}
function Set-Depois($texto, $ancora, $novo) {
  $n = ([regex]::Matches($texto, [regex]::Escape($ancora))).Count
  if ($n -ne 1) { throw "Ancora encontrada $n vezes (esperado 1): $ancora" }
  $texto.Replace($ancora, $ancora + $novo)
}

# 1) arquivos embutidos
$arquivos = (Get-Unico $m '\t\t<File path="C:\\Windows\\Setup\\Scripts\\GetWallpaper\.ps1">.*?\t\t</File>\n\t\t<File path="C:\\Windows\\Setup\\Scripts\\SetWallpaper\.ps1">.*?\t\t</File>\n').Value
$arquivos = $arquivos.Replace('<File path=', '<gen:File path=').Replace('</File>', '</gen:File>')
# 2) specialize
$specialize = (Get-Unico $m "\t\{\n\t\ttry \{\n\t\t  \`$bytes = &amp; 'C:\\Windows\\Setup\\Scripts\\GetWallpaper\.ps1';.*?\n\t\};\n").Value
# 3) primeiro logon
$userOnce = (Get-Unico $m "\t\{\n\t\t&amp; 'C:\\Windows\\Setup\\Scripts\\SetWallpaper\.ps1';\n\t\};\n").Value
# 4) consulta no comentario
$q = (Get-Unico $m 'WallpaperMode=Script&WallpaperScript=[^&]+').Value

$a = $a.Replace("`r`n", "`n")
$a = Set-Depois $a "Set-ItemProperty @params -Value `$palette -Type 'Binary' -Force;`n};`n`t`t</gen:File>`n" $arquivos
$a = Set-Depois $a "/v `"DisableWpbtExecution`" /t REG_DWORD /d 1 /f;`n`t};`n" $specialize
$a = Set-Depois $a "`t`t&amp; 'C:\Windows\Setup\Scripts\SetColorTheme.ps1';`n`t};`n" $userOnce
if (([regex]::Matches($a, 'WallpaperMode=Default')).Count -ne 1) { throw 'WallpaperMode=Default nao encontrado 1 vez no comentario' }
$a = $a.Replace('WallpaperMode=Default', $q)

[IO.File]::WriteAllText($Out, $a.Replace("`n", $nl), $utf8)
"papel de parede incluido em $Out"
