# TesteDns.ps1 - roda na VM so a parte nova do pos-internet (DNS do Google criptografado e ajustes da placa).
# As duas funcoes abaixo sao copiadas exatamente do PosInternet.ps1.
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'Abra o PowerShell como Administrador e rode de novo.'; Read-Host 'Pressione Enter para fechar'; exit 1 }
function Write-Log($msg) { Write-Host "$(Get-Date -Format 'HH:mm:ss') $msg" }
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

Write-Host '=== Aplicando ===' -ForegroundColor Cyan
Set-GoogleDns
Disable-NicPowerSaving
Start-Sleep -Seconds 8

Write-Host ''
Write-Host '=== Placas fisicas encontradas ===' -ForegroundColor Cyan
Get-NetAdapter -Physical | Format-Table Name, InterfaceDescription, Status -AutoSize | Out-String | Write-Host
Write-Host '=== DNS configurado ===' -ForegroundColor Cyan
Get-NetAdapter -Physical | ForEach-Object { Get-DnsClientServerAddress -InterfaceIndex $_.ifIndex } | Format-Table InterfaceAlias, AddressFamily, ServerAddresses -AutoSize | Out-String | Write-Host
Write-Host '=== DoH do Google ===' -ForegroundColor Cyan
Get-DnsClientDohServerAddress | Where-Object DohTemplate -like '*dns.google*' | Format-Table ServerAddress, AutoUpgrade, AllowFallbackToUdp -AutoSize | Out-String | Write-Host

Write-Host '=== Teste real: resolvendo nomes ===' -ForegroundColor Cyan
Clear-DnsClientCache
$nomes = 'microsoft.com', 'github.com', 'wikipedia.org'
$okNomes = 0
foreach ($n in $nomes) {
    try { $r = Resolve-DnsName $n -Type A -DnsOnly -ErrorAction Stop | Where-Object IPAddress | Select-Object -First 1; Write-Host "  $n -> $($r.IPAddress)"; $okNomes++ }
    catch { Write-Host "  $n -> FALHOU ($($_.Exception.Message))" -ForegroundColor Red }
}
# DNS criptografado conversa com o Google pela porta 443 (HTTPS); DNS comum usa a porta 53.
$https = @(Get-NetTCPConnection -RemotePort 443 -ErrorAction SilentlyContinue | Where-Object { $_.RemoteAddress -in '8.8.8.8', '8.8.4.4', '2001:4860:4860::8888', '2001:4860:4860::8844' })
Write-Host ''
Write-Host ('{0,-44} {1}' -f 'Nomes resolvidos', $(if ($okNomes -eq $nomes.Count) { 'OK' } else { "FALHOU ($okNomes de $($nomes.Count))" }))
Write-Host ('{0,-44} {1}' -f 'Conexao HTTPS com o DNS do Google (DoH)', $(if ($https.Count -gt 0) { "OK ($($https[0].RemoteAddress):443)" } else { 'NAO VISTA' }))
Write-Host ''
Write-Host 'Agora rode o Verificar.ps1 (mesmo DVD) para a conferencia completa.'