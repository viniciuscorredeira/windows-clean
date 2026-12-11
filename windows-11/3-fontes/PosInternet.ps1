# PosInternet.ps1
# Roda escondido a cada logon (tarefa agendada "PosFormatacao") ate concluir tudo:
#  1. Abre o painel de progresso (Progresso.ps1, janela de terminal visivel) e cria o
#     atalho "Progresso da instalacao" na area de trabalho para reabri-lo.
#  2. Espera a internet ficar disponivel (cabo conectado) e garante que a barra de
#     tarefas nao fique travada.
#  3. Instala Visual C++ (2008 a 2015-2026, x86 e x64) e DirectX (runtime legado).
#  4. Baixa e instala o Office basico (O365AppsBasicRetail, pt-br, x64) pelo instalador oficial.
#  5. Cria o atalho opcional "Instalar Portugues (Brasil)" na area de trabalho. O idioma NAO e
#     instalado automaticamente; o atalho roda InstalarPortugues.ps1 quando voce quiser.
#  6. Cria o atalho opcional "Instalar WSL + Ubuntu" (liga os recursos do Windows, pede para
#     reiniciar e depois instala o Ubuntu). O WSL NAO e instalado automaticamente.
#  7. Tira a economia de energia do USB (mouse/teclado/hubs) e da placa de rede.
#  8. Remove o atalho e a propria tarefa agendada.
# O painel so LE o arquivo status.json: fechar o painel nao interrompe nada.
# Cada etapa concluida grava um arquivo .ok e nao roda de novo. Cada etapa tenta no
# maximo 3 vezes (3 logons); depois desiste e grava um arquivo .falhou.
# Log: C:\ProgramData\PosFormatacao\PosInternet.log

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
$dir  = 'C:\ProgramData\PosFormatacao'
$dl   = Join-Path $dir 'downloads'
$log  = Join-Path $dir 'PosInternet.log'
$statusFile = Join-Path $dir 'status.json'
$viewer = Join-Path $dir 'Progresso.ps1'
$task = 'PosFormatacao'
$officeUrl = 'https://c2rsetup.officeapps.live.com/c2r/download.aspx?ProductreleaseID=O365AppsBasicRetail&platform=x64&language=pt-br&version=O16GA'
$officeDir = Join-Path $env:ProgramFiles 'Microsoft Office\root\Office16'
$pol  = 'HKCU:\Software\Policies\Microsoft\Windows\Explorer'
$desk = [Environment]::GetFolderPath('Desktop')
$atalho = Join-Path $desk ('Progresso da instala{0}{1}o.lnk' -f [char]0xE7, [char]0xE3)   # "instalacao" com acentos; o arquivo fica so em ASCII
$atalhoIdioma = Join-Path $desk ('Instalar Portugu{0}s (Brasil).lnk' -f [char]0xEA)
$scriptIdioma = Join-Path $dir 'InstalarPortugues.ps1'
$atalhoWsl = Join-Path $desk 'Instalar WSL + Ubuntu.lnk'
$scriptWsl = Join-Path $dir 'InstalarWSL.ps1'

New-Item -ItemType Directory -Path $dl -Force | Out-Null
Start-Transcript -Path $log -Append | Out-Null
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }

# ---------------------------------------------------------------------------
# Estado compartilhado com o painel (status.json)
# weight = peso na barra geral; exp = duracao tipica em segundos (para etapas sem %)
# ---------------------------------------------------------------------------
$S = [ordered]@{
    phase   = 'starting'
    updated = ''
    steps   = @(
        [ordered]@{ id = 'runtimes';    state = 'pending'; detail = ''; frac = -1; start = ''; weight = 25; exp = 300 },
        [ordered]@{ id = 'office';      state = 'pending'; detail = ''; frac = -1; start = ''; weight = 75; exp = 1200 }
    )
    failures = @()
}

function Save-Status {
    $S.updated = (Get-Date).ToString('o')
    try {
        $tmp = "$statusFile.tmp"
        [IO.File]::WriteAllText($tmp, ($S | ConvertTo-Json -Depth 5))
        Move-Item -LiteralPath $tmp -Destination $statusFile -Force -ErrorAction Stop
    } catch { }
}
function Get-Step($id) { foreach ($st in $S.steps) { if ($st.id -eq $id) { return $st } } }
function Set-Phase($phase) { $S.phase = $phase; Save-Status }
function Set-StepState($id, $state, $detail) {
    $st = Get-Step $id
    $st.state = $state; $st.detail = "$detail"; $st.frac = -1
    if ($state -eq 'running') { $st.start = (Get-Date).ToString('o') }
    Save-Status
}
function Set-StepDetail($id, $detail, $frac) {
    $st = Get-Step $id
    $st.detail = "$detail"; $st.frac = [double]$frac
    Save-Status
}

# Write-Host (e nao Write-Output): mensagens de log NAO podem virar valor de retorno das funcoes.
function Write-Log($msg) { Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $msg" }
function Test-Done($name) { Test-Path (Join-Path $dir "$name.ok") }
function Test-Failed($name) { Test-Path (Join-Path $dir "$name.falhou") }
function Set-Done($name)  { New-Item -ItemType File -Path (Join-Path $dir "$name.ok") -Force | Out-Null }
# Conta uma tentativa que falhou. Retorna $true se desistiu (3a falha), $false se vai tentar de novo.
function Register-Failure($name) {
    $f = Join-Path $dir "$name.tentativas"
    $n = 1
    if (Test-Path $f) { $n = [int](Get-Content $f -Raw) + 1 }
    Set-Content -Path $f -Value $n
    if ($n -ge 3) {
        Write-Log "Etapa '$name' falhou $n vezes; desistindo. Veja este log."
        New-Item -ItemType File -Path (Join-Path $dir "$name.falhou") -Force | Out-Null
        Set-Done $name
        return $true
    }
    Write-Log "Etapa '$name' falhou (tentativa $n de 3); tentara de novo no proximo logon."
    return $false
}
# Fecha uma etapa: marca ok, ou registra a falha e mostra no painel se vai tentar de novo.
function Complete-Step($id, [bool]$ok) {
    if ($ok) { Set-Done $id; Set-StepState $id 'ok' ''; return }
    if ([bool](Register-Failure $id | Select-Object -Last 1)) { Set-StepState $id 'fail' '' }
    else { Set-StepState $id 'retry' '' }
}

function Test-Internet {
    try {
        $r = Invoke-WebRequest -Uri 'http://www.msftconnecttest.com/connecttest.txt' -UseBasicParsing -TimeoutSec 10
        return ($r.Content -like 'Microsoft Connect Test*')
    } catch { return $false }
}

# Office conta como instalado se existir Word, Excel ou PowerPoint.
function Test-Office {
    foreach ($exe in 'WINWORD.EXE', 'EXCEL.EXE', 'POWERPNT.EXE') {
        if (Test-Path (Join-Path $officeDir $exe)) { return $true }
    }
    return $false
}

# Baixa um arquivo mostrando a porcentagem no painel.
# A barra da etapa vai de $base ate $base + $span conforme o download avanca.
function Save-File($url, $file, $stepId, $label, $base, $span) {
    $req = [Net.HttpWebRequest]::Create($url)
    $req.Timeout = 60000; $req.ReadWriteTimeout = 120000; $req.AllowAutoRedirect = $true
    $resp = $req.GetResponse()
    try {
        $total = [double]$resp.ContentLength
        $in = $resp.GetResponseStream()
        $out = [IO.File]::Create($file)
        try {
            $buf = New-Object byte[] 262144
            $lido = 0.0; $ultimo = [DateTime]::MinValue
            while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
                $out.Write($buf, 0, $n); $lido += $n
                if (([DateTime]::Now - $ultimo).TotalMilliseconds -ge 500) {
                    $ultimo = [DateTime]::Now
                    Show-Download $stepId $label $lido $total $base $span
                }
            }
            Show-Download $stepId $label $lido $total $base $span
        } finally { $out.Dispose(); $in.Dispose() }
    } finally { $resp.Dispose() }
}
function Show-Download($stepId, $label, $lido, $total, $base, $span) {
    $mb = '{0:N1} MB' -f ($lido / 1MB)
    if ($total -gt 0) {
        $p = [Math]::Min(1.0, $lido / $total)
        Set-StepDetail $stepId ("$label... {0:P0} ($mb de {1:N1} MB)" -f $p, ($total / 1MB)) ($base + $span * $p)
    } else {
        Set-StepDetail $stepId "$label... $mb" $base
    }
}

# Baixa um instalador e so o executa se tiver assinatura digital valida da Microsoft.
# Retorna somente $true ou $false.
function Install-Package($name, $label, $url, $arguments, $i, $n) {
    $file = Join-Path $dl "$name.exe"
    $ok = $false
    try {
        Write-Log "Baixando $name..."
        Save-File $url $file 'runtimes' "Baixando $label ($($i + 1) de $n)" ($i / $n) (0.5 / $n)
        $sig = Get-AuthenticodeSignature -FilePath $file
        $subject = "$($sig.SignerCertificate.Subject)"
        if ($sig.Status -ne 'Valid' -or $subject -notmatch '(^|, )O=Microsoft Corporation(,|$)') {
            Write-Log "ASSINATURA INVALIDA em $name (status=$($sig.Status); assinante=$subject); nao sera executado."
        } else {
            Set-StepDetail 'runtimes' "Instalando $label ($($i + 1) de $n)..." (($i + 0.5) / $n)
            $p = Start-Process -FilePath $file -ArgumentList $arguments -PassThru
            $null = $p.Handle  # garante que o ExitCode fique disponivel depois
            if (-not $p.WaitForExit(30 * 60 * 1000)) {
                Write-Log "$name passou de 30 min; encerrando."
                Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
            } else {
                # 0 = ok; 3010/1641 = ok com reinicio pendente; 1638/5100 = versao igual ou mais nova ja instalada
                $ok = @(0, 1638, 1641, 3010, 5100) -contains $p.ExitCode
                Write-Log "$name terminou com codigo $($p.ExitCode) (ok=$ok)"
            }
        }
    } catch {
        Write-Log "Falha em ${name}: $_"
    } finally {
        Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
    }
    return [bool]$ok
}

# Mouse, teclado e hubs USB: desmarca "permitir que o computador desligue este dispositivo".
# Roda a cada logon ate concluir (pega dispositivos que aparecerem depois de drivers novos).
function Disable-UsbPowerSaving {
    $n = 0
    try {
        Get-CimInstance -Namespace 'root\wmi' -ClassName 'MSPower_DeviceEnable' -ErrorAction Stop |
            Where-Object { $_.Enable -and $_.InstanceName -match '^(USB|HID)\\' } |
            ForEach-Object { $_.Enable = $false; Set-CimInstance -InputObject $_ -ErrorAction Stop; $n++ }
    } catch { Write-Log "Aviso: nao foi possivel ajustar a energia dos dispositivos USB: $_" }
    if ($n -gt 0) { Write-Log "Economia de energia desligada em $n dispositivo(s) USB/HID." }
}

# DNS do Google (IPv4 + IPv6) em todas as placas fisicas, sempre criptografado (DNS over HTTPS).
# AutoUpgrade: o Windows usa DoH sempre que esses servidores estiverem configurados.
# Sem fallback: nunca volta para DNS em texto puro.
function Set-GoogleDns {
    $v4 = '8.8.8.8', '8.8.4.4'
    $v6 = '2001:4860:4860::8888', '2001:4860:4860::8844'
    foreach ($ip in $v4 + $v6) {
        try {
            if (Get-DnsClientDohServerAddress -ServerAddress $ip -ErrorAction SilentlyContinue) {
                Set-DnsClientDohServerAddress -ServerAddress $ip -AutoUpgrade $true -AllowFallbackToUdp $false -ErrorAction Stop | Out-Null
            } else {
                Add-DnsClientDohServerAddress -ServerAddress $ip -DohTemplate 'https://dns.google/dns-query' -AutoUpgrade $true -AllowFallbackToUdp $false -ErrorAction Stop | Out-Null
            }
        } catch { Write-Log "Aviso: nao foi possivel ligar o DNS criptografado para ${ip}: $_" }
    }
    try { $placas = @(Get-NetAdapter -Physical -ErrorAction Stop) }
    catch { Write-Log "Aviso: nao foi possivel listar as placas para o DNS: $_"; return }
    foreach ($a in $placas) {
        try {
            Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses ($v4 + $v6) -ErrorAction Stop
            Write-Log "Rede '$($a.Name)': DNS do Google (criptografado) configurado."
        } catch { Write-Log "Aviso: nao foi possivel configurar o DNS em '$($a.Name)': $_" }
    }
    Clear-DnsClientCache -ErrorAction SilentlyContinue
}

# Placa de rede: desliga os modos de economia de energia (EEE, Green Ethernet etc.)
# e os ajustes que atrasam pacotes (moderacao de interrupcao, controle de fluxo).
# Roda no final: mudar essas opcoes reinicia a conexao por alguns segundos.
function Disable-NicPowerSaving {
    $chaves = '*EEE', 'AdvancedEEE', 'EnableGreenEthernet', 'PowerSavingMode', 'GigaLite', '*InterruptModeration', '*FlowControl'
    try {
        foreach ($a in @(Get-NetAdapter -Physical -ErrorAction Stop)) {
            $mudou = $false
            foreach ($p in @(Get-NetAdapterAdvancedProperty -Name $a.Name -AllProperties -ErrorAction SilentlyContinue)) {
                if ($p.RegistryKeyword -in $chaves -and "$($p.RegistryValue)" -ne '0' -and @($p.ValidRegistryValues) -contains '0') {
                    $p | Set-NetAdapterAdvancedProperty -RegistryValue 0 -NoRestart -ErrorAction Stop
                    Write-Log "Rede '$($a.Name)': $($p.RegistryKeyword) desligado."
                    $mudou = $true
                }
            }
            if ($mudou) { Restart-NetAdapter -Name $a.Name -Confirm:$false -ErrorAction SilentlyContinue }
        }
    } catch { Write-Log "Aviso: nao foi possivel ajustar a energia da placa de rede: $_" }
}
# Abre o painel (se ainda nao estiver aberto). Ele roda separado: fechar o painel nao para nada.
function Open-ProgressWindow {
    if (-not (Test-Path -LiteralPath $viewer)) { return }
    $aberto = Get-CimInstance -ClassName Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -like '*Progresso.ps1*' }
    if (-not $aberto) {
        try { Start-Process -FilePath 'powershell.exe' -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$viewer`"" -ErrorAction Stop }
        catch { Write-Log "Nao foi possivel abrir o painel: $_" }
    }
}
function New-ProgressShortcut {
    if ((Test-Path -LiteralPath $atalho) -or -not (Test-Path -LiteralPath $viewer)) { return }
    try {
        $sh = New-Object -ComObject WScript.Shell
        $lnk = $sh.CreateShortcut($atalho)
        $lnk.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
        $lnk.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$viewer`""
        $lnk.Description = 'Mostra o progresso da configuracao pos-formatacao'
        $lnk.Save()
    } catch { Write-Log "Nao foi possivel criar o atalho do painel: $_" }
}

# Instaladores OPCIONAIS: cada um grava seu script em $dir e cria o atalho na area de trabalho
# uma unica vez (se voce apagar o atalho, ele nao volta). Nada e instalado sem voce clicar.
$conteudoIdioma = @'
# InstalarPortugues.ps1 (opcional, criado pela pos-formatacao)
# Instala o pacote de idioma Portugues (Brasil) pelo Windows Update SEM trocar o idioma de
# exibicao e mantendo a lista de idiomas/teclados (US primeiro, ABNT2 depois).
$eu = $MyInvocation.MyCommand.Path
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$eu`""
    exit
}
$Host.UI.RawUI.WindowTitle = 'Instalar Portugues (Brasil)'
Write-Host 'Instalando o pacote de idioma Portugues (Brasil) pelo Windows Update.'
Write-Host 'Leva de 15 a 40 minutos e nao mostra porcentagem. Nao feche esta janela.'
Write-Host 'O idioma do Windows continua o mesmo; no fim voce escolhe se quer trocar.'
Write-Host ''
$antes = Get-WinUserLanguageList
$ok = $false
try { Install-Language -Language 'pt-BR' -ErrorAction Stop | Out-Null; $ok = $true }
catch { Write-Host "Falhou: $($_.Exception.Message)" -ForegroundColor Red; Write-Host 'Confira a internet e tente de novo pelo mesmo atalho.' }
# Restaura a lista de idiomas/teclados original (o Install-Language mexe nela).
Set-WinUserLanguageList -LanguageList $antes -Force -ErrorAction SilentlyContinue
if ($ok) {
    Write-Host 'Pacote Portugues (Brasil) instalado.' -ForegroundColor Green
    Write-Host 'Para usar o Windows em portugues: Configuracoes > Hora e idioma > Idioma e regiao >'
    Write-Host '"Idioma de exibicao do Windows" > Portugues (Brasil). Depois saia da conta e entre de novo.'
    Get-ChildItem -LiteralPath ([Environment]::GetFolderPath('Desktop')) -Filter 'Instalar Portugu*s (Brasil).lnk' -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue
}
Write-Host ''
Read-Host 'Pressione Enter para fechar'
'@

$conteudoWsl = @'
# InstalarWSL.ps1 (opcional, criado pela pos-formatacao)
# Etapa 1: liga os recursos "Subsistema do Windows para Linux" e "Plataforma de Maquina Virtual"
#          e pede para reiniciar.
# Etapa 2 (clique no atalho de novo depois de reiniciar): instala o WSL2 + Ubuntu.
$eu = $MyInvocation.MyCommand.Path
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$eu`""
    exit
}
$Host.UI.RawUI.WindowTitle = 'Instalar WSL + Ubuntu'
function Remove-Atalho {
    Get-ChildItem -LiteralPath ([Environment]::GetFolderPath('Desktop')) -Filter 'Instalar WSL + Ubuntu.lnk' -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue
}
function Test-Ubuntu {
    $achou = $false
    Get-ChildItem -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss' -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.GetValue('DistributionName') -like 'Ubuntu*') { $achou = $true }
    }
    return $achou
}
if (Test-Ubuntu) {
    Write-Host 'O Ubuntu ja esta instalado. Para usar, abra o Terminal e rode: wsl -d Ubuntu' -ForegroundColor Green
    Remove-Atalho
    Read-Host 'Pressione Enter para fechar'
    exit
}

# --- Etapa 1: recursos do Windows ---
$faltam = @()
foreach ($r in 'Microsoft-Windows-Subsystem-Linux', 'VirtualMachinePlatform') {
    $f = Get-WindowsOptionalFeature -Online -FeatureName $r -ErrorAction SilentlyContinue
    if (-not $f -or $f.State -ne 'Enabled') { $faltam += [pscustomobject]@{ Nome = $r; Estado = "$($f.State)" } }
}
if ($faltam.Count -gt 0) {
    $ligar = @($faltam | Where-Object { $_.Estado -ne 'EnablePending' } | ForEach-Object Nome)
    if ($ligar.Count -gt 0) {
        Write-Host 'Etapa 1 de 2: ligando os recursos do Windows para o WSL...'
        try { Enable-WindowsOptionalFeature -Online -FeatureName $ligar -All -NoRestart -ErrorAction Stop | Out-Null }
        catch {
            Write-Host "Falhou: $($_.Exception.Message)" -ForegroundColor Red
            Read-Host 'Pressione Enter para fechar'
            exit
        }
    }
    Write-Host ''
    Write-Host 'Recursos ligados. Falta reiniciar o PC.' -ForegroundColor Green
    Write-Host 'Depois de reiniciar, clique de novo no atalho "Instalar WSL + Ubuntu" para a etapa 2.'
    $resp = Read-Host 'Reiniciar agora? (S/N)'
    if ($resp -match '^[sS]') { Restart-Computer -Force }
    exit
}

# --- Etapa 2: WSL2 + Ubuntu ---
Write-Host 'Etapa 2 de 2: baixando e instalando o WSL2 + Ubuntu (5 a 15 minutos). Nao feche esta janela.'
Write-Host ''
$env:WSL_UTF8 = '1'
$wsl = "$env:SystemRoot\System32\wsl.exe"
# 1a tentativa: download direto (GitHub). Se o GitHub recusar (limite de 60 consultas por hora
# por internet), a 2a tentativa usa o caminho da Microsoft, sem o GitHub.
& $wsl --install --distribution Ubuntu --web-download --no-launch
if (-not (Test-Ubuntu)) {
    Write-Host ''
    Write-Host 'Tentando de novo pelo caminho da Microsoft...'
    & $wsl --install --distribution Ubuntu --no-launch
}
Write-Host ''
if (Test-Ubuntu) {
    Write-Host 'WSL2 + Ubuntu instalados.' -ForegroundColor Green
    Write-Host 'Para criar seu usuario do Linux, abra o Terminal e rode: wsl -d Ubuntu'
    Remove-Atalho
} else {
    Write-Host 'Nao terminou.' -ForegroundColor Red
    Write-Host '- Se apareceu "Forbidden (403)": e o limite do GitHub. Espere 1 hora e clique no atalho de novo.'
    Write-Host '- Se ele pediu para reiniciar: reinicie e clique no atalho de novo.'
    Write-Host '- Fora isso, tire um print desta tela.'
}
Write-Host ''
Read-Host 'Pressione Enter para fechar'
'@

function New-OptionalShortcut($marcador, $lnkPath, $scriptPath, $conteudo, $descricao) {
    try { [IO.File]::WriteAllText($scriptPath, $conteudo) }
    catch { Write-Log "Nao foi possivel gravar ${scriptPath}: $_"; return }
    if (Test-Done $marcador) { return }
    try {
        $sh = New-Object -ComObject WScript.Shell
        $lnk = $sh.CreateShortcut($lnkPath)
        $lnk.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
        $lnk.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""
        $lnk.Description = $descricao
        $lnk.Save()
        Set-Done $marcador
        Write-Log "Atalho opcional criado: $descricao"
    } catch { Write-Log "Nao foi possivel criar o atalho ($descricao): $_" }
}

# --- Inicio: mostra no painel o que ja foi feito em logons anteriores ---
foreach ($st in $S.steps) {
    if (Test-Failed $st.id) { $st.state = 'fail' } elseif (Test-Done $st.id) { $st.state = 'ok' }
}
$S.phase = 'waiting'
Save-Status
New-ProgressShortcut
New-OptionalShortcut 'atalho-idioma' $atalhoIdioma $scriptIdioma $conteudoIdioma 'Instala o pacote de idioma Portugues (Brasil) (opcional)'
New-OptionalShortcut 'atalho-wsl' $atalhoWsl $scriptWsl $conteudoWsl 'Instala o WSL2 + Ubuntu (opcional)'
Open-ProgressWindow
Disable-UsbPowerSaving

Write-Log 'Aguardando internet...'
while (-not (Test-Internet)) { Start-Sleep -Seconds 10 }
Write-Log 'Internet conectada.'
Set-Phase 'running'

# --- 0. Barra de tarefas: seguranca extra ---
# O gerador fixa Explorador + Edge travando o layout e depois o destrava com um VBScript.
# Se o VBScript nao existir nesta versao do Windows, o layout ficaria travado para sempre;
# aqui ele e destravado de qualquer forma (os icones fixados continuam).
try {
    if ((Get-ItemProperty -Path $pol -Name 'LockedStartLayout' -ErrorAction Stop).LockedStartLayout -eq 1) {
        Set-ItemProperty -Path $pol -Name 'LockedStartLayout' -Value 0 -Type DWord -ErrorAction Stop
        Write-Log 'Layout da barra de tarefas destravado (LockedStartLayout=0).'
    }
} catch { }

# --- 1. Visual C++ e DirectX ---
if (-not (Test-Done 'runtimes')) {
    Set-StepState 'runtimes' 'running' 'Preparando...'
    $vcNew = '/install /quiet /norestart'
    $pkgs = @(
        @('vc2015-2022_x64', 'Visual C++ 2015-2022 (64 bits)', 'https://aka.ms/vc14/vc_redist.x64.exe', $vcNew),
        @('vc2015-2022_x86', 'Visual C++ 2015-2022 (32 bits)', 'https://aka.ms/vc14/vc_redist.x86.exe', $vcNew),
        @('vc2013_x64', 'Visual C++ 2013 (64 bits)', 'https://aka.ms/highdpimfc2013x64enu', $vcNew),
        @('vc2013_x86', 'Visual C++ 2013 (32 bits)', 'https://aka.ms/highdpimfc2013x86enu', $vcNew),
        @('vc2012_x64', 'Visual C++ 2012 (64 bits)', 'https://download.microsoft.com/download/1/6/B/16B06F60-3B20-4FF2-B699-5E9B7962F9AE/VSU_4/vcredist_x64.exe', $vcNew),
        @('vc2012_x86', 'Visual C++ 2012 (32 bits)', 'https://download.microsoft.com/download/1/6/B/16B06F60-3B20-4FF2-B699-5E9B7962F9AE/VSU_4/vcredist_x86.exe', $vcNew),
        @('vc2010_x64', 'Visual C++ 2010 (64 bits)', 'https://download.microsoft.com/download/1/6/5/165255E7-1014-4D0A-B094-B6A430A6BFFC/vcredist_x64.exe', '/q /norestart'),
        @('vc2010_x86', 'Visual C++ 2010 (32 bits)', 'https://download.microsoft.com/download/1/6/5/165255E7-1014-4D0A-B094-B6A430A6BFFC/vcredist_x86.exe', '/q /norestart'),
        @('vc2008_x64', 'Visual C++ 2008 (64 bits)', 'https://download.microsoft.com/download/5/D/8/5D8C65CB-C849-4025-8E95-C3966CAFD8AE/vcredist_x64.exe', '/q'),
        @('vc2008_x86', 'Visual C++ 2008 (32 bits)', 'https://download.microsoft.com/download/5/D/8/5D8C65CB-C849-4025-8E95-C3966CAFD8AE/vcredist_x86.exe', '/q'),
        @('directx_web', 'DirectX', 'https://download.microsoft.com/download/1/7/1/1718CCC4-6315-4D8E-9543-8E28A4E18C4C/dxwebsetup.exe', '/Q')
    )
    $allOk = $true
    for ($i = 0; $i -lt $pkgs.Count; $i++) {
        $p = $pkgs[$i]
        if (Test-Done "pkg-$($p[0])") { continue }   # pacote ja instalado num logon anterior
        if ([bool](Install-Package $p[0] $p[1] $p[2] $p[3] $i $pkgs.Count | Select-Object -Last 1)) { Set-Done "pkg-$($p[0])" }
        else { $allOk = $false }
    }
    if ($allOk) { Write-Log 'Visual C++ e DirectX concluidos.' }
    Complete-Step 'runtimes' $allOk
}

# --- 2. Office ---
if (-not (Test-Done 'office')) {
    Set-StepState 'office' 'running' 'Preparando...'
    if (-not (Test-Office)) {
        $setup = Join-Path $dl 'OfficeSetup.exe'
        try {
            Write-Log 'Baixando instalador do Office...'
            Save-File $officeUrl $setup 'office' 'Baixando o instalador do Office' 0 0.03
            Write-Log 'Executando instalador do Office...'
            Set-StepDetail 'office' 'Instalando: acompanhe a porcentagem na janela do Office.' -1
            # Espera so o instalador (nao a arvore de processos) e no maximo 2 h:
            # a janela final "Tudo pronto" do Office nao pode travar as proximas etapas.
            $pr = Start-Process -FilePath $setup -PassThru
            $null = $pr.Handle
            if ($pr.WaitForExit(120 * 60 * 1000)) { Write-Log "Instalador do Office terminou com codigo $($pr.ExitCode)" }
            else { Write-Log 'Instalador do Office ainda aberto apos 2 h; seguindo em frente.' }
        } catch {
            Write-Log "Falha ao baixar/iniciar o Office: $_"
        }
        # O Click-to-Run pode terminar depois do instalador: espera ate mais 30 min.
        $limite = (Get-Date).AddMinutes(30)
        if (-not (Test-Office)) { Set-StepDetail 'office' 'Finalizando a instalacao do Office...' -1 }
        while (-not (Test-Office) -and (Get-Date) -lt $limite) { Start-Sleep -Seconds 30 }
        Remove-Item -LiteralPath $setup -Force -ErrorAction SilentlyContinue
    }
    if (Test-Office) { Write-Log 'Office instalado.' } else { Write-Log 'Office ainda nao instalado.' }
    Complete-Step 'office' (Test-Office)
}

# --- 5. Rede (depois de todos os downloads): DNS do Google criptografado e placa ajustada ---
Set-GoogleDns
Disable-NicPowerSaving

# --- Conclusao ---
$tudo = (Test-Done 'runtimes') -and (Test-Done 'office')
if ($tudo) {
    $falhas = @(Get-ChildItem -Path $dir -Filter '*.falhou' -ErrorAction SilentlyContinue | ForEach-Object { $_.BaseName })
    if ($falhas.Count -gt 0) { Write-Log "Concluido COM FALHAS nas etapas: $($falhas -join ', '). Veja as mensagens acima." }
    else { Write-Log 'Tudo concluido com sucesso.' }
    Write-Log 'Removendo tarefa agendada.'
    Remove-Item -LiteralPath $dl -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $atalho -Force -ErrorAction SilentlyContinue
    $S.failures = $falhas
    Set-Phase 'done'
} else {
    Write-Log 'Pendente; tentara novamente no proximo logon.'
    Set-Phase 'pending'
}
Stop-Transcript | Out-Null
if ($tudo) { Unregister-ScheduledTask -TaskName $task -Confirm:$false -ErrorAction SilentlyContinue }
