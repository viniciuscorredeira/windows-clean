param([string]$Source, [string]$Scenario, [string]$WorkDir, [int]$Run = 1)
# Harness de teste v3: roda a logica REAL de PosInternet.ps1 com todas as acoes externas simuladas.
# Nada e baixado, instalado ou alterado fora de $WorkDir e da chave HKCU:\Software\ClaudeMockTest.
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Path $WorkDir -Force | Out-Null
$leaf = Split-Path $WorkDir -Leaf
$mockLxss = "HKCU:\Software\ClaudeMockTest\$leaf\Lxss"
$mockPol = "HKCU:\Software\ClaudeMockTest\$leaf\Pol"
$code = [IO.File]::ReadAllText($Source)
$subs = [ordered]@{
    "'C:\ProgramData\PosFormatacao'" = "'$WorkDir'"
    "Join-Path `$env:ProgramFiles 'Microsoft Office\root\Office16'" = "'$WorkDir'"
    "'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss'" = "'$mockLxss'"
    "'HKCU:\Software\Policies\Microsoft\Windows\Explorer'" = "'$mockPol'"
    "`"`$env:SystemRoot\System32\wsl.exe`"" = "'C:\mock\wsl.exe'"
    "[Environment]::GetFolderPath('Desktop')" = "'$WorkDir'"
    "function Save-File(" = "function Save-File-Real("
}
foreach ($k in $subs.Keys) { if (-not $code.Contains($k)) { throw "Substituicao nao encontrada: $k" }; $code = $code.Replace($k, $subs[$k]) }
$codeNoComments = ($code -split "`n" | ? { $_.TrimStart() -notlike '#*' }) -join "`n"
if ($codeNoComments -match 'ProgramData|ProgramFiles|Program Files|System32\\wsl|CurrentVersion\\Lxss|Policies|GetFolderPath') { throw 'Substituicao incompleta: caminho real ainda presente' }
Set-Content -Path (Join-Path $WorkDir 'Progresso.ps1') -Value '# painel falso para o teste'
$global:Calls = New-Object System.Collections.Generic.List[string]
$global:Off = 0

function Get-Date { param([string]$Format) $d = (Microsoft.PowerShell.Utility\Get-Date).AddSeconds($global:Off); if ($Format) { $d.ToString($Format) } else { $d } }
function Start-Sleep { param($Seconds, $Milliseconds) $global:Off += [int]$Seconds }
function Write-Host { param([Parameter(ValueFromPipeline)]$Object) process { $global:Calls.Add("LOG $Object") } }
function Start-Transcript { param($Path, [switch]$Append) }
function Stop-Transcript { $global:Calls.Add('STOP-TRANSCRIPT') }
function Invoke-WebRequest { param($Uri, $OutFile, [switch]$UseBasicParsing, $TimeoutSec, $Method)
    return [pscustomobject]@{ Content = 'Microsoft Connect Test' } }
function Save-File($url, $file, $stepId, $label, $base, $span) {
    $global:Calls.Add("DOWNLOAD $(Split-Path $file -Leaf)")
    Show-Download $stepId $label (50MB) (100MB) $base $span
    Set-Content -Path $file -Value 'fake'
    Show-Download $stepId $label (100MB) (100MB) $base $span }
function Get-AuthenticodeSignature { param($FilePath)
    $subj = 'CN=Microsoft Corporation, O=Microsoft Corporation, L=Redmond, S=Washington, C=US'
    if ($Scenario -eq 'badsig' -and $FilePath -like '*vc2008_x86*') { $subj = 'CN=Evil O=Microsoft Corporation Fake' }
    return [pscustomobject]@{ Status = 'Valid'; SignerCertificate = [pscustomobject]@{ Subject = $subj } } }
function Start-Process { param($FilePath, $ArgumentList, [switch]$Wait, [switch]$PassThru, [switch]$NoNewWindow, $RedirectStandardOutput, $RedirectStandardError, $ErrorAction)
    $leafName = Split-Path $FilePath -Leaf
    $global:Calls.Add("RUN $leafName $ArgumentList")
    $ec = 0; $exits = $true
    if ($leafName -eq 'powershell.exe') { $global:Calls.Add('VIEWER'); return }
    if ($leafName -eq 'wsl.exe') {
        $global:Calls.Add("WSL $ArgumentList")
        if ($RedirectStandardOutput) { Set-Content -Path $RedirectStandardOutput -Value 'Baixando: Ubuntu 100,0%' }
        if ($Scenario -eq 'wslfail') { $ec = 1 }
        else {
            New-Item -Path "$mockLxss\{fake-guid}" -Force | Out-Null
            Set-ItemProperty -Path "$mockLxss\{fake-guid}" -Name DistributionName -Value 'Ubuntu'
            if ($Scenario -eq 'wslpartial') { $ec = 1 }
        }
    }
    if ($leafName -like 'vc2010_x64*') { $ec = 3010 }
    if ($leafName -like 'vc2013_x86*') { $ec = 1638 }
    if ($leafName -like 'vc2010_x86*') { $ec = 5100 }
    if ($Scenario -eq 'vcfail' -and $leafName -like 'vc2012_x64*') { $ec = 1603 }
    if ($leafName -like 'OfficeSetup*') {
        if ($Scenario -eq 'officehang') { $exits = $false }
        elseif ($Scenario -eq 'officeexcel') { Set-Content -Path (Join-Path $WorkDir 'EXCEL.EXE') -Value 'x' }
        elseif ($Scenario -ne 'officefail') { Set-Content -Path (Join-Path $WorkDir 'WINWORD.EXE') -Value 'x' }
    }
    $o = [pscustomobject]@{ ExitCode = $ec; Handle = [IntPtr]1; Id = 99999; Exits = $exits }
    $o | Add-Member -MemberType ScriptMethod -Name WaitForExit -Value { param($ms) if (-not $this.Exits) { $global:Off += [int]($ms / 1000) }; return $this.Exits }
    if ($PassThru) { return $o } }
function Stop-Process { param($Id, [switch]$Force, $ErrorAction) $global:Calls.Add("KILL $Id") }
function Get-WinUserLanguageList { return 'LISTA-ORIGINAL' }
function Set-WinUserLanguageList { param($LanguageList, [switch]$Force, $ErrorAction) $global:Calls.Add("SET-LANGLIST $LanguageList") }
function Start-Job { param($ScriptBlock)
    $global:Calls.Add("LANGJOB $ScriptBlock")
    $state = switch ($Scenario) { 'langfail' { 'Failed' } 'langhang' { 'Running' } default { 'Completed' } }
    return [pscustomobject]@{ State = $state; ChildJobs = @([pscustomobject]@{ JobStateInfo = [pscustomobject]@{ Reason = [pscustomobject]@{ Message = 'falha simulada do idioma' } } }) } }
function Stop-Job { param($Job, $ErrorAction) $global:Calls.Add('STOP-JOB') }
function Remove-Job { param($Job, [switch]$Force, $ErrorAction) }
function Get-CimInstance { param($Namespace, $ClassName, $Filter, $ErrorAction)
    if ($ClassName -eq 'MSPower_DeviceEnable') {
        if ($Scenario -eq 'hwerro') { throw 'acesso negado simulado' }
        return @(
            [pscustomobject]@{ InstanceName = 'USB\ROOT_HUB30\4&1&0_0'; Enable = $true },
            [pscustomobject]@{ InstanceName = 'HID\VID_046D&PID_C08B\7&1'; Enable = $true },
            [pscustomobject]@{ InstanceName = 'USB\VID_3151&PID_4002\5&2'; Enable = $false },
            [pscustomobject]@{ InstanceName = 'PCI\VEN_10EC&DEV_8168\4&3'; Enable = $true }) }
    $p = @{}; foreach ($k in $PSBoundParameters.Keys) { $p[$k] = $PSBoundParameters[$k] }
    return CimCmdlets\Get-CimInstance @p }
function Set-CimInstance { param($InputObject, $ErrorAction) $global:Calls.Add("SETCIM $($InputObject.InstanceName) Enable=$($InputObject.Enable)") }
function Get-NetAdapter { param([switch]$Physical, $ErrorAction)
    if ($Scenario -eq 'hwerro') { throw 'sem placa simulado' }
    return @([pscustomobject]@{ Name = 'Ethernet'; ifIndex = 7 }) }
function Get-NetAdapterAdvancedProperty { param($Name, [switch]$AllProperties, $ErrorAction)
    $val = if ($Scenario -eq 'nicjafeito') { '0' } else { '1' }
    return @(
        [pscustomobject]@{ RegistryKeyword = '*EEE'; RegistryValue = @($val); ValidRegistryValues = @('0','1') },
        [pscustomobject]@{ RegistryKeyword = 'EnableGreenEthernet'; RegistryValue = @($val); ValidRegistryValues = @('0','1') },
        [pscustomobject]@{ RegistryKeyword = 'PowerSavingMode'; RegistryValue = @($val); ValidRegistryValues = @('0','1') },
        [pscustomobject]@{ RegistryKeyword = 'GigaLite'; RegistryValue = @($val); ValidRegistryValues = @('0','1') },
        [pscustomobject]@{ RegistryKeyword = 'AdvancedEEE'; RegistryValue = @('0'); ValidRegistryValues = @('0','1') },
        [pscustomobject]@{ RegistryKeyword = '*InterruptModeration'; RegistryValue = @($val); ValidRegistryValues = @('0','1') },
        [pscustomobject]@{ RegistryKeyword = '*FlowControl'; RegistryValue = @($(if ($val -eq '0') { '0' } else { '3' })); ValidRegistryValues = @('0','1','2','3') },
        [pscustomobject]@{ RegistryKeyword = '*WakeOnMagicPacket'; RegistryValue = @('1'); ValidRegistryValues = @('0','1') },
        [pscustomobject]@{ RegistryKeyword = '*SpeedDuplex'; RegistryValue = @('0'); ValidRegistryValues = @('0','1','2') }) }
function Set-NetAdapterAdvancedProperty { param([Parameter(ValueFromPipeline)]$InputObject, $RegistryValue, [switch]$NoRestart)
    process { $global:Calls.Add("SETNIC $($InputObject.RegistryKeyword)=$RegistryValue norestart=$NoRestart") } }
function Get-DnsClientDohServerAddress { param($ServerAddress, $ErrorAction) if ($ServerAddress -ne '2001:4860:4860::8844') { [pscustomobject]@{ ServerAddress = $ServerAddress } } }
function Set-DnsClientDohServerAddress { param($ServerAddress, $AutoUpgrade, $AllowFallbackToUdp, $ErrorAction) $global:Calls.Add("DOHSET $ServerAddress auto=$AutoUpgrade fallback=$AllowFallbackToUdp") }
function Add-DnsClientDohServerAddress { param($ServerAddress, $DohTemplate, $AutoUpgrade, $AllowFallbackToUdp, $ErrorAction) $global:Calls.Add("DOHADD $ServerAddress $DohTemplate auto=$AutoUpgrade fallback=$AllowFallbackToUdp") }
function Set-DnsClientServerAddress { param($InterfaceIndex, $ServerAddresses, $ErrorAction)
    if ($Scenario -eq 'dnserro') { throw 'dns negado simulado' }
    $global:Calls.Add("DNSSET if=$InterfaceIndex $($ServerAddresses -join ',')") }
function Clear-DnsClientCache { param($ErrorAction) $global:Calls.Add('DNSFLUSH') }
function Restart-NetAdapter { param($Name, $Confirm, $ErrorAction) $global:Calls.Add("RESTARTNIC $Name") }
function Unregister-ScheduledTask { param($TaskName, $Confirm, $ErrorAction) $global:Calls.Add("UNREGISTER $TaskName") }

if ($Scenario -eq 'wslpre' -and $Run -eq 1) {
    New-Item -Path "$mockLxss\{pre}" -Force | Out-Null; Set-ItemProperty -Path "$mockLxss\{pre}" -Name DistributionName -Value 'Ubuntu' }
if ($Scenario -eq 'locked' -and $Run -eq 1) { New-Item -Path $mockPol -Force | Out-Null; New-ItemProperty -Path $mockPol -Name LockedStartLayout -Value 1 -PropertyType DWord -Force | Out-Null }

. ([scriptblock]::Create($code))

$markers = (Get-ChildItem $WorkDir -Filter '*.ok' | % BaseName | ? { $_ -notlike 'pkg-*' }) -join ','
$fails = (Get-ChildItem $WorkDir -Filter '*.falhou' | % BaseName) -join ','
$runs = @($global:Calls | ? { $_ -like 'RUN *' -and $_ -notlike 'RUN powershell.exe*' -and $_ -notlike 'RUN wsl.exe*' }).Count
$wsl = @($global:Calls | ? { $_ -like 'WSL *' }).Count
$viewerCalls = @($global:Calls | ? { $_ -eq 'VIEWER' }).Count
$unregIdx = $global:Calls.IndexOf(($global:Calls | ? { $_ -like 'UNREGISTER*' } | Select -First 1))
$stopIdx = $global:Calls.IndexOf('STOP-TRANSCRIPT')
$st = Get-Content (Join-Path $WorkDir 'status.json') -Raw | ConvertFrom-Json
$estados = ($st.steps | % { "$($_.id)=$($_.state)" }) -join ' '
$lnk = @(Get-ChildItem $WorkDir -Filter '*.lnk').Count
"[$Scenario run $Run] exec=$runs wsl=$wsl ok=[$markers] falhou=[$fails] removida=$($unregIdx -ge 0) transcript_antes=$(if($unregIdx -ge 0){$stopIdx -lt $unregIdx}else{'n/a'}) painel_aberto=$viewerCalls atalho=$lnk locked=$((Get-ItemProperty $mockPol -ErrorAction SilentlyContinue).LockedStartLayout)"
"   status: fase=$($st.phase) $estados falhas=[$($st.failures -join ',')]"
$setcim = ($global:Calls | ? { $_ -like 'SETCIM*' } | % { ($_ -split ' ')[1].Split('\')[0] }) -join ','
$setnic = ($global:Calls | ? { $_ -like 'SETNIC*' } | % { ($_ -split ' ')[1] }) -join ','
$idxNic = $global:Calls.IndexOf(($global:Calls | ? { $_ -like 'SETNIC*' -or $_ -like '*placa de rede*' } | Select -First 1))
$idxUltimaEtapa = [Math]::Max($global:Calls.IndexOf(($global:Calls | ? { $_ -like 'WSL *' } | Select -Last 1)), $global:Calls.IndexOf(($global:Calls | ? { $_ -like 'LANGJOB*' } | Select -Last 1)))
"   usb_desligados=[$setcim] rede=[$setnic] reinicios_rede=$(@($global:Calls | ? { $_ -like 'RESTARTNIC*' }).Count) rede_depois_das_etapas=$(if ($idxNic -ge 0) { $idxNic -gt $idxUltimaEtapa } else { 'n/a' })"
"   dns=[$(($global:Calls | ? { $_ -like 'DOH*' -or $_ -like 'DNS*' }) -join ' | ')]"
$global:Calls | ? { $_ -match 'ASSINATURA|desistindo|codigo 1603|Falha|ainda aberto|60 min|COM FALHAS|ja estava|KILL|STOP-JOB|destravado|painel|Aviso|dispositivo|desligado\.' } | % { '   ' + ($_ -replace '^LOG \S+ \S+ ', '') }
