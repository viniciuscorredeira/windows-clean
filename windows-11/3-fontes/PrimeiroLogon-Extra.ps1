# PrimeiroLogon-Extra.ps1 - roda no primeiro logon, elevado (revisao 5, 10/12/2026).
# 1) Tarefas agendadas de telemetria desligadas (as que nao existirem sao ignoradas)
$tarefas = @(
    @('\Microsoft\Windows\Application Experience\', 'Microsoft Compatibility Appraiser Exp'),
    @('\Microsoft\Windows\Application Experience\', 'Microsoft Compatibility Appraiser'),
    @('\Microsoft\Windows\Customer Experience Improvement Program\', 'Consolidator'),
    @('\Microsoft\Windows\Customer Experience Improvement Program\', 'UsbCeip'),
    @('\Microsoft\Windows\Autochk\', 'Proxy'),
    @('\Microsoft\Windows\Feedback\Siuf\', 'DmClient'),
    @('\Microsoft\Windows\Feedback\Siuf\', 'DmClientOnScenarioDownload'),
    @('\Microsoft\Windows\DiskDiagnostic\', 'Microsoft-Windows-DiskDiagnosticDataCollector'),
    @('\Microsoft\Windows\Maps\', 'MapsToastTask')
)
foreach ($t in $tarefas) {
    try { Disable-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction Stop | Out-Null; "Tarefa desligada: $($t[0])$($t[1])" }
    catch { "Tarefa ignorada (nao existe): $($t[0])$($t[1])" }
}
# 2) Defender: varredura com prioridade baixa de CPU e bloqueio de apps potencialmente indesejados (PUA)
try { Set-MpPreference -EnableLowCpuPriority $true -PUAProtection Enabled -ErrorAction Stop; 'Defender: prioridade baixa e PUA ligados' }
catch { "Defender: falhou ao ajustar preferencias: $($_.Exception.Message)" }
# 3) Defender: 2 regras ASR (drivers assinados vulneraveis; persistencia via WMI)
try {
    Add-MpPreference -AttackSurfaceReductionRules_Ids '56a863a9-875e-4185-98a7-b882c64b5ce5', 'e6db77e5-3df2-4cf1-b95a-636979351e5b' -AttackSurfaceReductionRules_Actions Enabled, Enabled -ErrorAction Stop
    'Defender: regras ASR ligadas'
} catch { "Defender: falhou ao ligar regras ASR: $($_.Exception.Message)" }
# 4) Limpeza diaria de temporarios as 14:00 (revisao 7). O script vem de 3-fontes\LimparTemp.ps1 (base64 trocado pelo build).
#    A pasta so aceita escrita de SYSTEM e Administradores, porque a tarefa roda como SYSTEM.
try {
    $pastaLimpeza = 'C:\ProgramData\LimpezaTemp'
    New-Item -ItemType Directory -Force -Path $pastaLimpeza | Out-Null
    icacls.exe $pastaLimpeza /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-32-545:(OI)(CI)RX' | Out-Null
    [IO.File]::WriteAllBytes("$pastaLimpeza\LimparTemp.ps1", [Convert]::FromBase64String('LIMPAR_TEMP_BASE64'))
    $acao = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$pastaLimpeza\LimparTemp.ps1`""
    $gatilho = New-ScheduledTaskTrigger -Daily -At '14:00'
    $config = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 30) -Priority 7
    $quem = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
    Register-ScheduledTask -TaskName 'LimpezaTemporarios' -Action $acao -Trigger $gatilho -Settings $config -Principal $quem -Description 'Apaga arquivos temporarios com mais de 1 dia, todo dia as 14:00 (ou assim que o PC ligar, se estava desligado). Log: C:\ProgramData\LimpezaTemp\Limpeza.log' -Force | Out-Null
    'Limpeza diaria de temporarios registrada (14:00)'
} catch { "Limpeza diaria: falhou ao registrar: $($_.Exception.Message)" }
