# Progresso.ps1
# Painel de progresso da configuracao pos-formatacao.
# Somente LE o arquivo status.json escrito pelo PosInternet.ps1: fechar este painel
# NAO interrompe a instalacao, que continua escondida em segundo plano.
# -Once e -Agora existem so para testes (desenha uma vez, com um relogio fixo).
param(
    [string]$Dir = 'C:\ProgramData\PosFormatacao',
    [switch]$Once,
    [string]$Agora = ''
)
$ErrorActionPreference = 'SilentlyContinue'
$statusFile = Join-Path $Dir 'status.json'
$logFile = Join-Path $Dir 'PosInternet.log'
try { $Host.UI.RawUI.WindowTitle = 'Configurando seu PC' } catch { }
# Windows 10: o console (conhost) vem com a "Edicao Rapida" ligada. Um clique dentro da janela entra
# em modo de selecao e congela o painel (a instalacao continua, so a tela para). Desliga a Edicao
# Rapida so nesta janela. No Windows 11 o painel abre no Terminal, que nao tem esse problema.
if (-not $Once) {
    try {
        Add-Type -Namespace PainelConsole -Name Modo -MemberDefinition @'
[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int nStdHandle);
[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr hConsoleHandle, out uint lpMode);
[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr hConsoleHandle, uint dwMode);
'@
        $entrada = [PainelConsole.Modo]::GetStdHandle(-10)
        $modo = [uint32]0
        if ([PainelConsole.Modo]::GetConsoleMode($entrada, [ref]$modo)) {
            # 0x40 = ENABLE_QUICK_EDIT_MODE (desligada); 0x80 = ENABLE_EXTENDED_FLAGS (necessaria para valer)
            [void][PainelConsole.Modo]::SetConsoleMode($entrada, [uint32](($modo -bor 0x80) -band 0xFFFFFFBF))
        }
    } catch { }
}

$nomes = @{
    'runtimes'    = 'Visual C++ e DirectX'
    'office'      = 'Microsoft Office'
    'idioma-ptbr' = 'Idioma Português (Brasil)'
    'wsl'         = 'WSL + Ubuntu (Linux)'
}
$dicas = @{
    'runtimes'    = 'Costuma levar de 2 a 5 minutos.'
    'office'      = 'Costuma levar de 10 a 30 minutos.'
    'idioma-ptbr' = 'Não travou: esta etapa não mostra porcentagem e leva de 5 a 20 minutos.'
    'wsl'         = 'Costuma levar de 5 a 15 minutos.'
}
$linha = '  ' + ([string][char]0x2500 * 60)

function Get-Agora { if ($Agora) { [datetime]::Parse($Agora) } else { Get-Date } }

function Read-Status {
    try {
        $fs = [IO.File]::Open($statusFile, 'Open', 'Read', 'ReadWrite')
        try { $txt = (New-Object IO.StreamReader($fs)).ReadToEnd() } finally { $fs.Dispose() }
        return ($txt | ConvertFrom-Json)
    } catch { return $null }
}

function Get-Decorrido($st) {
    if (-not $st.start) { return $null }
    try { return (Get-Agora) - [datetime]::Parse($st.start, $null, [Globalization.DateTimeStyles]::RoundtripKind) } catch { return $null }
}

# Fracao concluida de uma etapa (0 a 1). Sem porcentagem real, estima pelo tempo (no maximo 90%).
function Get-Fracao($st) {
    switch ($st.state) {
        'ok'    { return 1.0 }
        'fail'  { return 1.0 }
        'retry' { return 0.0 }   # vai tentar de novo: ainda nao conta como concluida
        'running' {
            if ([double]$st.frac -ge 0) { return [Math]::Min(1.0, [double]$st.frac) }
            $d = Get-Decorrido $st
            if ($d) { return [Math]::Min(0.9, $d.TotalSeconds / [Math]::Max(1, [double]$st.exp)) }
            return 0.0
        }
        default { return 0.0 }
    }
}

function Format-Barra($f, $largura) {
    $f = [Math]::Max(0.0, [Math]::Min(1.0, [double]$f))
    $n = [int][Math]::Round($f * $largura)
    return ([string][char]0x2588 * $n) + ([string][char]0x2591 * ($largura - $n))
}

function Format-Tempo($d) {
    if (-not $d) { return '' }
    return '{0:00}:{1:00}' -f [int][Math]::Floor($d.TotalMinutes), $d.Seconds
}

function L($texto, $cor = 'Gray') { [pscustomobject]@{ T = "$texto"; C = $cor } }

function Get-Linhas($s, $giro) {
    L ''
    L '  CONFIGURANDO SEU PC' 'Cyan'
    L $linha 'DarkGray'
    if (-not $s) { L ''; L "  $giro  Preparando..." 'White'; return }

    if ($s.phase -in 'starting', 'waiting') {
        L ''
        L "  $giro  Conecte o cabo de rede para continuar." 'Yellow'
        L '     A instalação começa sozinha assim que a internet chegar.' 'Gray'
    } else {
        $soma = 0.0; $pesos = 0.0
        foreach ($st in $s.steps) { $soma += [double]$st.weight * (Get-Fracao $st); $pesos += [double]$st.weight }
        $geral = if ($pesos -gt 0) { $soma / $pesos } else { 0 }
        L ''
        L '  Progresso geral' 'White'
        L ('  {0}  {1,3:N0}%' -f (Format-Barra $geral 40), ($geral * 100)) 'Green'
    }
    L ''

    foreach ($st in $s.steps) {
        $nome = $nomes[[string]$st.id]
        switch ($st.state) {
            'ok'      { L "  [OK] $nome" 'Green' }
            'fail'    { L "  [X]  $nome" 'Red'
                        L '       Não foi possível concluir. Os detalhes estão no log.' 'Red' }
            'retry'   { L "  [!]  $nome" 'Yellow'
                        L '       Falhou desta vez; será tentado de novo depois de reiniciar o PC.' 'Yellow' }
            'running' {
                L ('  [>>] {0}{1}' -f $nome.PadRight(42), (Format-Tempo (Get-Decorrido $st))) 'Cyan'
                if ($st.detail) { L "       $($st.detail)" 'White' }
                if ([double]$st.frac -ge 0) { L ('       {0} {1,3:N0}%' -f (Format-Barra $st.frac 30), ([double]$st.frac * 100)) 'Cyan' }
                else { L "       $giro trabalhando..." 'Cyan' }
                L "       $($dicas[[string]$st.id])" 'DarkGray'
            }
            default   { L "  [  ] $nome" 'DarkGray' }
        }
    }

    L ''
    L $linha 'DarkGray'
    switch ($s.phase) {
        'done' {
            $falhas = @($s.failures | Where-Object { $_ })
            if ($falhas.Count -eq 0) { L '  TUDO PRONTO! Seu PC está configurado.' 'Green' }
            else {
                L ('  Concluído, mas com falha em: ' + (($falhas | ForEach-Object { $nomes[[string]$_] }) -join ', ')) 'Yellow'
                L "  Detalhes: $logFile" 'Gray'
            }
            L '  Reinicie o PC para finalizar.' 'White'
        }
        'pending' {
            L '  Algumas etapas falharam e serão tentadas de novo quando o Windows iniciar.' 'Yellow'
            L '  Reinicie o PC para tentar novamente.' 'White'
        }
        default {
            L '  Você pode usar o PC normalmente enquanto isso.' 'Gray'
            L '  Pode fechar esta janela: a instalação continua em segundo plano.' 'Gray'
            L '  Para reabrir: atalho "Progresso da instalação" na área de trabalho.' 'Gray'
        }
    }
}

$script:largAnterior = -1
$script:qtdAnterior = 0
function Show-Linhas($linhas) {
    if ($Once) { $linhas | ForEach-Object { $_.T }; return }
    try {
        $larg = [Console]::WindowWidth - 1
        if ($larg -ne $script:largAnterior) { Clear-Host; $script:largAnterior = $larg }
        [Console]::CursorVisible = $false
        [Console]::SetCursorPosition(0, 0)
        foreach ($l in $linhas) {
            $t = $l.T; if ($t.Length -gt $larg) { $t = $t.Substring(0, $larg) }
            Write-Host $t.PadRight($larg) -ForegroundColor $l.C
        }
        for ($i = $linhas.Count; $i -lt $script:qtdAnterior; $i++) { Write-Host (' ' * $larg) }
        $script:qtdAnterior = $linhas.Count
    } catch {
        Clear-Host
        foreach ($l in $linhas) { Write-Host $l.T -ForegroundColor $l.C }
    }
}

$giros = '|', '/', '-', '\'
$k = 0
$ultimo = $null
while ($true) {
    $s = Read-Status
    if ($s) { $ultimo = $s } else { $s = $ultimo }
    Show-Linhas @(Get-Linhas $s $giros[$k % 4])
    $k++
    if ($Once) { return }
    if ($s -and $s.phase -in 'done', 'pending') { break }
    Start-Sleep -Milliseconds 1000
}

try { [Console]::CursorVisible = $true } catch { }
Write-Host ''
Write-Host '  [R] Reiniciar agora        [qualquer outra tecla] Fechar' -ForegroundColor White
$tecla = [Console]::ReadKey($true)
if ($tecla.Key -eq 'R') {
    Write-Host '  Reiniciando em 5 segundos...' -ForegroundColor Cyan
    shutdown.exe /r /t 5 /c 'Reiniciando para concluir a configuracao do PC.'
}
