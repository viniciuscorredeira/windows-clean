# LimparTemp.ps1 - limpeza diaria de arquivos temporarios (revisao 7, 10/12/2026).
# Roda pela tarefa agendada "LimpezaTemporarios" (todo dia as 14:00, como SYSTEM, prioridade baixa).
# Pastas limpas na execucao normal (so arquivos mais velhos que o limite de dias de cada uma):
#   C:\Windows\Temp ............................ 1 dia
#   C:\Users\<cada conta>\AppData\Local\Temp ... 1 dia
#   C:\Windows\SoftwareDistribution\Download ... 7 dias, e so se nao houver atualizacao esperando reiniciar
#   C:\Users\<cada conta>\AppData\Local\CrashDumps ............... 7 dias (travamentos de programas)
#   C:\Users\<cada conta>\AppData\Local\Microsoft\Windows\INetCache  7 dias (cache de componentes antigos)
#   C:\ProgramData\Microsoft\Windows\WER\ReportArchive e ReportQueue  7 dias (relatorios de erro)
#   C:\Windows\LiveKernelReports ............... 30 dias (dumps grandes do kernel)
#   C:\Windows\Logs\CBS ........................ 30 dias (logs do Windows Update; o atual fica)
#   + cache do Delivery Optimization (pelo comando oficial Delete-DeliveryOptimizationCache)
# Ficam de fora de proposito: Prefetch (acelera a abertura de programas), cache de shaders (evita travadas
# nos jogos), Minidump (diagnostico de tela azul), Lixeira, Downloads e caches de navegador.
# Nao entra em atalhos de pasta (junctions/symlinks), para nunca apagar nada fora da pasta limpa.
# Uso de teste: .\LimparTemp.ps1 -Pastas 'C:\pasta\de\teste' -Log 'C:\pasta\log.txt'
param([string[]]$Pastas, [int]$Dias = 1, [string]$Log = 'C:\ProgramData\LimpezaTemp\Limpeza.log')

$padrao = -not $Pastas
$alvos = @()
$aviso = ''
if ($padrao) {
    $alvos += , @("$env:SystemRoot\Temp", 1)
    Get-ChildItem 'C:\Users' -Directory -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notin 'Public', 'Default', 'Default User', 'All Users' -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
        ForEach-Object {
            $alvos += , @((Join-Path $_.FullName 'AppData\Local\Temp'), 1)
            $alvos += , @((Join-Path $_.FullName 'AppData\Local\CrashDumps'), 7)
            $alvos += , @((Join-Path $_.FullName 'AppData\Local\Microsoft\Windows\INetCache'), 7)
        }
    $alvos += , @("$env:ProgramData\Microsoft\Windows\WER\ReportArchive", 7)
    $alvos += , @("$env:ProgramData\Microsoft\Windows\WER\ReportQueue", 7)
    $alvos += , @("$env:SystemRoot\LiveKernelReports", 30)
    $alvos += , @("$env:SystemRoot\Logs\CBS", 30)
    if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') {
        $aviso = ' | Windows Update esperando reiniciar: SoftwareDistribution\Download pulada'
    } else {
        $alvos += , @("$env:SystemRoot\SoftwareDistribution\Download", 7)
    }
} else {
    foreach ($p in $Pastas) { $alvos += , @($p, $Dias) }
}
$arquivos = 0; $bytes = 0; $emUso = 0; $pastasVazias = 0
$reparse = [IO.FileAttributes]::ReparsePoint

foreach ($alvo in $alvos) {
    $raiz = $alvo[0]; $limite = (Get-Date).AddDays(-$alvo[1])
    if (-not (Test-Path -LiteralPath $raiz -PathType Container)) { continue }
    $dirs = New-Object System.Collections.Generic.List[IO.DirectoryInfo]
    $pilha = New-Object System.Collections.Generic.Stack[IO.DirectoryInfo]
    $pilha.Push((New-Object IO.DirectoryInfo $raiz))
    while ($pilha.Count) {
        $d = $pilha.Pop()
        try { $itens = $d.GetFileSystemInfos() } catch { continue }
        foreach ($i in $itens) {
            if ($i -is [IO.DirectoryInfo]) {
                if ($i.Attributes -band $reparse) { continue }   # atalho de pasta: nao entra
                $dirs.Add($i); $pilha.Push($i)
            } elseif ($i.LastWriteTime -lt $limite) {
                $tam = $i.Length
                try { $i.Attributes = 'Normal'; $i.Delete(); $arquivos++; $bytes += $tam } catch { $emUso++ }
            }
        }
    }
    # Subpastas antigas que ficaram vazias, das mais fundas para cima (a pasta raiz fica)
    foreach ($d in ($dirs | Sort-Object { $_.FullName.Length } -Descending)) {
        try { if ($d.CreationTime -lt $limite -and -not $d.GetFileSystemInfos().Count) { $d.Delete(); $pastasVazias++ } } catch { }
    }
}

# Cache de entrega de atualizacoes (so na execucao normal, nao no teste)
$cacheDO = ''
if ($padrao) {
    try { Delete-DeliveryOptimizationCache -Force -ErrorAction Stop; $cacheDO = ' | cache de atualizacoes limpo' } catch { $cacheDO = ' | cache de atualizacoes: nao limpo' }
}

$linha = '{0:dd/MM/yyyy HH:mm} | {1} arquivo(s), {2:N1} MB | {3} pasta(s) vazia(s) | {4} em uso (ficaram){5}{6}' -f (Get-Date), $arquivos, ($bytes / 1MB), $pastasVazias, $emUso, $cacheDO, $aviso
try {
    $pastaLog = Split-Path -Parent $Log
    if (-not (Test-Path -LiteralPath $pastaLog)) { New-Item -ItemType Directory -Force -Path $pastaLog | Out-Null }
    $antigas = @(Get-Content -LiteralPath $Log -ErrorAction SilentlyContinue | Select-Object -Last 199)
    Set-Content -LiteralPath $Log -Value ($antigas + $linha) -Encoding UTF8
} catch { }
$linha
