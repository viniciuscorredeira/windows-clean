function Show-Check($nome, $ok) { '{0,-44} {1}' -f $nome, $(if ($ok) { 'OK' } else { '<<< FALHOU' }) }
function Get-Reg($p, $n) { (Get-ItemProperty -Path $p -Name $n -ErrorAction SilentlyContinue).$n }
$adv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
$tema = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$menu = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings'
"Computador: $env:COMPUTERNAME   Usuario: $env:USERNAME"
try { $ehAdmin = [bool](Get-LocalGroupMember -SID 'S-1-5-32-544' -ErrorAction Stop | Where-Object { $_.Name -eq "$env:COMPUTERNAME\$env:USERNAME" }) } catch { $ehAdmin = $false }
Show-Check 'Sua conta e administradora' $ehAdmin
Show-Check 'Tema escuro (apps e sistema)' ((Get-Reg $tema AppsUseLightTheme) -eq 0 -and (Get-Reg $tema SystemUsesLightTheme) -eq 0)
Show-Check 'Barra de tarefas a esquerda' ((Get-Reg $adv TaskbarAl) -eq 0)
Show-Check 'Pesquisa oculta na barra' ((Get-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' SearchboxTaskbarMode) -eq 0)
Show-Check 'Extensoes de arquivo visiveis' ((Get-Reg $adv HideFileExt) -eq 0)
Show-Check 'Finalizar tarefa na barra' ((Get-Reg "$adv\TaskbarDeveloperSettings" TaskbarEndTask) -eq 1)
Show-Check 'Plano Desempenho Maximo ativo' ((powercfg.exe /getactivescheme) -match '45e11d98-6d30-4c10-9164-24327a60a3a6')
Show-Check 'Hibernacao desligada' ((Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' HibernateEnabled) -eq 0)
Show-Check 'Sleep/Lock fora do menu de energia' ((Get-Reg $menu ShowSleepOption) -eq 0 -and (Get-Reg $menu ShowLockOption) -eq 0)
Show-Check 'Modo de desenvolvedor' ((Get-Reg 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock' AllowDevelopmentWithoutDevLicense) -eq 1)
Show-Check 'Agendamento de GPU (HAGS)' ((Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' HwSchMode) -eq 2)
Show-Check 'Modo de Jogo' ((Get-Reg 'HKCU:\Software\Microsoft\GameBar' AutoGameModeEnabled) -eq 1)
Show-Check 'Otimizacao de jogos em janela' ((Get-Reg 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences' DirectXUserGlobalSettings) -match 'SwapEffectUpgradeEnable=1')
Show-Check 'VRR em jogos em janela' ((Get-Reg 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences' DirectXUserGlobalSettings) -match 'VRROptimizeEnable=1')
$vbsReg = (Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard' EnableVirtualizationBasedSecurity) -eq 0 -and (Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' Enabled) -eq 0
$dgWmi = Get-CimInstance -Namespace root\Microsoft\Windows\DeviceGuard -ClassName Win32_DeviceGuard -ErrorAction SilentlyContinue
# 1 = Credential Guard, 2 = Integridade da Memoria (HVCI). O VBS "base" pode aparecer rodando sem servicos
# se a Plataforma de Maquina Virtual estiver ligada (o atalho do WSL2 liga) e subir o hipervisor; isso e esperado.
$servicos = @($dgWmi.SecurityServicesRunning)
Show-Check 'Integridade da Memoria e Cred. Guard off' ($vbsReg -and $dgWmi -and -not ($servicos -contains 1 -or $servicos -contains 2))
if ($dgWmi.VirtualizationBasedSecurityStatus -eq 2) { '   (VBS base ativo pelo hipervisor (WSL2), sem servicos de seguranca: normal)' }
# Valores do plano de energia ativo (gravados pelo powercfg no registro; USB3 LPM e oculto no powercfg /q)
$plano = ([regex]::Match((powercfg.exe /getactivescheme), '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}')).Value
function Get-Energia($sub, $item) { $k = Get-Item "HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes\$plano\$sub\$item" -ErrorAction SilentlyContinue; if ($k) { '{0}/{1}' -f $k.GetValue('ACSettingIndex'), $k.GetValue('DCSettingIndex') } }
Show-Check 'USB: suspensao seletiva desligada' ((Get-Energia 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226) -eq '0/0')
Show-Check 'USB 3: economia de link (LPM) desligada' ((Get-Energia 2a737441-1930-4402-8d77-b2bebba308a3 d4e98f31-5ffe-4ce1-be31-1b38b384c009) -eq '0/0')
Show-Check 'PCIe: economia de link (ASPM) desligada' ((Get-Energia 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5) -eq '0/0')
$usbLigados = @(Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue | Where-Object { $_.Enable -and $_.InstanceName -match '^(USB|HID)\\' })
Show-Check 'USB/HID: Windows nao desliga p/ economizar' ($usbLigados.Count -eq 0)
if ($usbLigados) { '   ainda permitem desligar: ' + $usbLigados.Count }
$nicChaves = '*EEE', 'AdvancedEEE', 'EnableGreenEthernet', 'PowerSavingMode', 'GigaLite', '*InterruptModeration', '*FlowControl'
$placas = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue)
$nicLigados = @($placas | ForEach-Object { Get-NetAdapterAdvancedProperty -Name $_.Name -AllProperties -ErrorAction SilentlyContinue } | Where-Object { $_.RegistryKeyword -in $nicChaves -and "$($_.RegistryValue)" -ne '0' })
Show-Check 'Placa de rede ajustada (pos-internet)' ($nicLigados.Count -eq 0)
if ($nicLigados) { '   ainda ligados: ' + (($nicLigados | ForEach-Object RegistryKeyword) -join ', ') + '  (normal antes de terminar os downloads)' }
$googleV4 = '8.8.8.8', '8.8.4.4'; $googleV6 = '2001:4860:4860::8888', '2001:4860:4860::8844'
$semGoogle = @($placas | Where-Object {
    $v4 = @((Get-DnsClientServerAddress -InterfaceIndex $_.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses)
    $v6 = @((Get-DnsClientServerAddress -InterfaceIndex $_.ifIndex -AddressFamily IPv6 -ErrorAction SilentlyContinue).ServerAddresses)
    @($googleV4 + $googleV6 | Where-Object { $_ -notin ($v4 + $v6) }).Count -gt 0 })
Show-Check 'DNS do Google IPv4 + IPv6 (pos-internet)' ($placas.Count -gt 0 -and $semGoogle.Count -eq 0)
if ($semGoogle) { '   sem o DNS do Google: ' + (($semGoogle | ForEach-Object Name) -join ', ') }
$doh = @(Get-DnsClientDohServerAddress -ErrorAction SilentlyContinue | Where-Object { $_.ServerAddress -in ($googleV4 + $googleV6) -and $_.AutoUpgrade -and -not $_.AllowFallbackToUdp })
Show-Check 'DNS criptografado - DoH (pos-internet)' ($doh.Count -eq 4)
Show-Check 'Atalhos de Filtro/Alternancia de teclas off' ((Get-Reg 'HKCU:\Control Panel\Accessibility\Keyboard Response' Flags) -eq '122' -and (Get-Reg 'HKCU:\Control Panel\Accessibility\ToggleKeys' Flags) -eq '58')
Show-Check 'Game Bar nao abre pelo controle' ((Get-Reg 'HKCU:\Software\Microsoft\GameBar' UseNexusForGameBarEnabled) -eq 0)
Show-Check 'View + Menu nao vira botao Guide' ((Get-Reg 'HKCU:\Software\Microsoft\GameBar' GamepadNexusChordEnabled) -eq 0)
Show-Check 'Menu do botao direito classico' (Test-Path 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32')
Show-Check 'Explorador abre em Este Computador' ((Get-Reg $adv LaunchTo) -eq 1)
Show-Check 'Repeticao de tecla rapida' ((Get-Reg 'HKCU:\Control Panel\Keyboard' KeyboardDelay) -eq '0')
Show-Check 'Historico da area de transf. (Win+V)' ((Get-Reg 'HKCU:\Software\Microsoft\Clipboard' EnableClipboardHistory) -eq 1)
Show-Check 'Num Lock ligado ao iniciar' ((([int64](Get-Reg 'HKCU:\Control Panel\Keyboard' InitialKeyboardIndicators)) -band 2) -and (([int64](Get-Reg 'Registry::HKEY_USERS\.DEFAULT\Control Panel\Keyboard' InitialKeyboardIndicators)) -band 2))
Show-Check 'Som nao abaixa em chamadas' ((Get-Reg 'HKCU:\Software\Microsoft\Multimedia\Audio' UserDuckingPreference) -eq 3)
Show-Check 'Explorador/Iniciar sem recentes' ((Get-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer' ShowRecent) -eq 0 -and (Get-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer' ShowFrequent) -eq 0 -and (Get-Reg $adv Start_TrackDocs) -eq 0)
Show-Check 'Iniciar sem dicas e avisos da conta' ((Get-Reg $adv Start_IrisRecommendations) -eq 0 -and (Get-Reg $adv Start_AccountNotifications) -eq 0)
$lugares = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Start' -Name VisiblePlaces -ErrorAction SilentlyContinue).VisiblePlaces
Show-Check 'Iniciar: Explorador e Configuracoes' ($lugares -and [Convert]::ToBase64String($lugares) -eq 'vCSKFAzWiUKggG7Zu6JIgoYIc1KqUUNCn3sndlhGWdQ=')
# Componentes antigos (precisa de Administrador). O pacote pt-BR pode reinstalar a escrita a mao em portugues; isso e esperado.
try {
    $velhos = @(Get-WindowsCapability -Online -ErrorAction Stop | Where-Object { $_.State -eq 'Installed' -and ($_.Name -split '~')[0] -in 'App.Support.QuickAssist', 'App.StepsRecorder', 'Microsoft.Windows.WordPad', 'MathRecognizer', 'Microsoft.Windows.PowerShell.ISE', 'Media.WindowsMediaPlayer', 'Language.Handwriting' -and $_.Name -notmatch 'pt-BR' })
    $velhos += @(Get-AppxPackage -Name MicrosoftCorporationII.QuickAssist)
    Show-Check 'Componentes antigos removidos' ($velhos.Count -eq 0)
    if ($velhos) { '   sobraram: ' + (($velhos | ForEach-Object { if ($_.Name) { $_.Name } }) -join ', ') }
} catch { '{0,-44} {1}' -f 'Componentes antigos removidos', '(rode como Administrador)' }
$pol = 'HKLM:\SOFTWARE\Policies\Microsoft'
$gp = @(
    @("$pol\Windows\DataCollection", 'AllowTelemetry', 1),
    @("$pol\Speech", 'AllowSpeechModelUpdate', 0), @("$pol\Windows\AppCompat", 'AITEnable', 0), @("$pol\Windows\AppCompat", 'DisableInventory', 1), @("$pol\Windows\AppCompat", 'DisablePCA', 1),
    @("$pol\Windows\Explorer", 'DisableGraphRecentItems', 1), @("$pol\FindMyDevice", 'AllowFindMyDevice', 0),
    @("$pol\Windows\Windows Search", 'AllowCloudSearch', 0), @("$pol\Windows\Windows Search", 'AllowSearchToUseLocation', 0), @("$pol\Windows\Windows Search", 'EnableDynamicContentInWSB', 0),
    @("$pol\Windows\Windows Search", 'AllowCortana', 0), @("$pol\Windows\Windows Search", 'AlwaysUseAutoLangDetection', 0),
    @("$pol\Windows\Windows Error Reporting", 'Disabled', 1), @("$pol\Windows\Windows Error Reporting", 'LoggingDisabled', 1),
    @("$pol\Windows\SettingSync", 'DisableSettingSync', 2), @("$pol\Windows\SettingSync", 'DisableSettingSyncUserOverride', 1),
    @("$pol\Dsh", 'DisableWidgetsOnLockScreen', 0), @("$pol\Dsh", 'DisableWidgetsBoard', 0),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer', 'NoRecentDocsHistory', 1), @("$pol\Windows\AdvertisingInfo", 'DisabledByGroupPolicy', 1),
    @("$pol\Windows\System", 'EnableActivityFeed', 0), @("$pol\Windows\System", 'PublishUserActivities', 0), @("$pol\Windows\System", 'UploadUserActivities', 0), @("$pol\Windows\System", 'AllowCrossDeviceClipboard', 0)
)
$gpErrado = @($gp | Where-Object { (Get-Reg $_[0] $_[1]) -ne $_[2] } | ForEach-Object { $_[1] })
Show-Check "Politicas do gpedit ($($gp.Count) itens)" ($gpErrado.Count -eq 0)
if ($gpErrado) { '   diferentes: ' + ($gpErrado -join ', ') }
# Revisao 5 (pacote A): politicas extras de privacidade, Edge, seguranca e estabilidade
$pa = @(
    @("$pol\SQMClient\Windows", 'CEIPEnable', 0), @("$pol\Windows\DataCollection", 'DoNotShowFeedbackNotifications', 1), @("$pol\Windows\DataCollection", 'AllowDeviceNameInTelemetry', 0),
    @("$pol\Windows\DataCollection", 'LimitDiagnosticLogCollection', 1), @("$pol\InputPersonalization", 'AllowInputPersonalization', 0),
    @("$pol\Windows\WindowsAI", 'AllowRecallEnablement', 0), @("$pol\Windows\WindowsAI", 'DisableClickToDo', 1),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint', 'DisableImageCreator', 1), @('HKLM:\SOFTWARE\Policies\WindowsNotepad', 'DisableAIFeatures', 1),
    @("$pol\Edge", 'HubsSidebarEnabled', 0), @("$pol\Edge", 'EdgeShoppingAssistantEnabled', 0), @("$pol\Edge", 'ShowMicrosoftRewards', 0), @("$pol\Edge", 'DiagnosticData', 0),
    @("$pol\Windows\Explorer", 'HideRecommendedSection', 1), @("$pol\Windows NT\DNSClient", 'EnableMulticast', 0),
    @('HKLM:\SYSTEM\CurrentControlSet\Control\Lsa', 'RunAsPPL', 2), @('HKLM:\SYSTEM\CurrentControlSet\Control\CI\Config', 'VulnerableDriverBlocklistEnable', 1),
    @('HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance', 'fAllowToGetHelp', 0), @("$pol\Windows\WindowsUpdate\AU", 'AllowMUUpdateService', 1),
    @('HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl', 'CrashDumpEnabled', 3), @('HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl', 'DisplayParameters', 1),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System', 'DisableAutomaticRestartSignOn', 1)
)
$paErrado = @($pa | Where-Object { (Get-Reg $_[0] $_[1]) -ne $_[2] } | ForEach-Object { $_[1] })
Show-Check "Pacote A: politicas ($($pa.Count) itens)" ($paErrado.Count -eq 0)
if ($paErrado) { '   diferentes: ' + ($paErrado -join ', ') }
$svcLigados = @(Get-Service DiagTrack, dmwappushservice, MapsBroker, TrkWks -ErrorAction SilentlyContinue | Where-Object StartType -ne 'Disabled' | ForEach-Object Name)
Show-Check 'Pacote A: 4 servicos desligados' ($svcLigados.Count -eq 0)
if ($svcLigados) { '   ainda ativos: ' + ($svcLigados -join ', ') }
$tarLigadas = @(Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.State -ne 'Disabled' -and $_.TaskName -in 'Microsoft Compatibility Appraiser', 'Microsoft Compatibility Appraiser Exp', 'Consolidator', 'UsbCeip', 'DmClient', 'DmClientOnScenarioDownload', 'Microsoft-Windows-DiskDiagnosticDataCollector', 'MapsToastTask' } | ForEach-Object TaskName)
Show-Check 'Pacote A: tarefas de telemetria desligadas' ($tarLigadas.Count -eq 0)
if ($tarLigadas) { '   ainda ativas: ' + ($tarLigadas -join ', ') }
$mp = Get-MpPreference -ErrorAction SilentlyContinue
Show-Check 'Pacote A: Defender com prioridade baixa + PUA' ($mp -and $mp.EnableLowCpuPriority -and $mp.PUAProtection -eq 1)
$asr = @($mp.AttackSurfaceReductionRules_Ids)
Show-Check 'Pacote A: 2 regras ASR do Defender' ($asr -contains '56a863a9-875e-4185-98a7-b882c64b5ce5' -and $asr -contains 'e6db77e5-3df2-4cf1-b95a-636979351e5b')
Show-Check 'Pacote A: perfil do usuario (sugestoes, menus)' ((Get-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement' ScoobeSystemSettingEnabled) -eq 0 -and (Get-Reg $adv ShowSyncProviderNotifications) -eq 0 -and (Get-Reg 'HKCU:\Control Panel\Desktop' MenuShowDelay) -eq '100')
Show-Check 'Pacote A: Galeria fora do Explorador' ((Get-Reg 'HKCU:\Software\Classes\CLSID\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}' System.IsPinnedToNameSpaceTree) -eq 0)
# Revisao 6: escolhas do pacote B
Show-Check 'Rev. 6: NTFS sem nomes curtos 8.3' ((Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' NtfsDisable8dot3NameCreation) -eq 1)
Show-Check 'Rev. 6: ssh-agent automatico + GIT_SSH' ((Get-Service ssh-agent -ErrorAction SilentlyContinue).StartType -eq 'Automatic' -and [Environment]::GetEnvironmentVariable('GIT_SSH', 'Machine') -eq 'C:\Windows\System32\OpenSSH\ssh.exe')
Show-Check 'Rev. 6: Iniciar sem Mais usados/Recentes' ((Get-Reg "$pol\Windows\Explorer" ShowOrHideMostUsedApps) -eq 2 -and (Get-Reg "$pol\Windows\Explorer" HideRecentlyAddedApps) -eq 1)
Show-Check 'Rev. 6: Explorador sem detectar tipo de pasta' ((Get-Reg 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell' FolderType) -eq 'NotSpecified')
# Revisao 7: limpeza diaria de temporarios
$tl = Get-ScheduledTask -TaskName LimpezaTemporarios -ErrorAction SilentlyContinue
Show-Check 'Rev. 7: limpeza de temporarios as 14:00' ($tl -and $tl.State -ne 'Disabled' -and $tl.Principal.UserId -match 'SYSTEM' -and ([datetime]$tl.Triggers[0].StartBoundary).ToString('HH:mm') -eq '14:00' -and $tl.Triggers[0].DaysInterval -eq 1 -and (Test-Path 'C:\ProgramData\LimpezaTemp\LimparTemp.ps1'))
Show-Check 'sudo ligado (na mesma janela)' ((Get-Reg 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Sudo' Enabled) -eq 3)
Show-Check 'Windows Update sem upload P2P' ((Get-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' DODownloadMode) -eq 0)
Show-Check 'Gravacao de jogos (Game DVR) desligada' ((Get-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR' AllowGameDVR) -eq 0 -and (Get-Reg 'HKCU:\System\GameConfigStore' GameDVR_Enabled) -eq 0)
Show-Check 'Apps de inicializacao sem atraso' ((Get-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize' StartupDelayInMSec) -eq 0)
Show-Check 'Alt+Tab sem abas do navegador' ((Get-Reg $adv MultiTaskingAltTabFilter) -eq 3)
Show-Check 'Janelas de todas as areas de trabalho' ((Get-Reg $adv VirtualDesktopTaskbarFilter) -eq 0 -and (Get-Reg $adv VirtualDesktopAltTabFilter) -eq 0)
Show-Check 'Snap: layouts e sugestoes desligados' ((Get-Reg $adv EnableSnapAssistFlyout) -eq 0 -and (Get-Reg $adv EnableSnapBar) -eq 0 -and (Get-Reg $adv EnableTaskGroups) -eq 0 -and (Get-Reg $adv SnapAssist) -eq 0 -and (Get-Reg $adv DITest) -eq 0)
Show-Check 'Sacudir janela desligado' ((Get-Reg $adv DisallowShaking) -eq 1)
Show-Check 'Notificacoes desligadas' ((Get-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications' ToastEnabled) -eq 0)
$wslLigados = @(Get-CimInstance Win32_OptionalFeature | Where-Object { $_.Name -in 'Microsoft-Windows-Subsystem-Linux', 'VirtualMachinePlatform' -and $_.InstallState -eq 1 })
Show-Check 'Recursos do WSL desligados (ate usar o atalho)' ($wslLigados.Count -eq 0)
if ($wslLigados) { '   ligados: ' + (($wslLigados | ForEach-Object Name) -join ', ') + '  (normal se voce ja usou o atalho do WSL)' }
Show-Check 'Formato regional pt-BR' ((Get-Culture).Name -eq 'pt-BR')
$tips = (Get-WinUserLanguageList).InputMethodTips -join ','
Show-Check 'Teclados US + ABNT2' ($tips -match '0409:00000409' -and $tips -match '0416:00010416')
Show-Check 'Instalador opcional do idioma pt-BR pronto' (Test-Path 'C:\ProgramData\PosFormatacao\InstalarPortugues.ps1')
Show-Check 'Instalador opcional do WSL + Ubuntu pronto' (Test-Path 'C:\ProgramData\PosFormatacao\InstalarWSL.ps1')
$sobras = Get-AppxPackage | Where-Object { $_.Name -match '^(Microsoft\.(WindowsStore|XboxApp|GamingApp|Xbox\.TCUI|XboxIdentityProvider|XboxGamingOverlay|XboxSpeechToTextOverlay|Copilot|OutlookForWindows|BingNews|BingWeather|BingSearch|Todos|ZuneVideo|YourPhone|GetHelp|Getstarted|MicrosoftSolitaireCollection|Windows\.DevHome|PowerAutomateDesktop|WindowsFeedbackHub|WindowsMaps|People|MicrosoftOfficeHub|549981C3F5F10)|MSTeams|Clipchamp\.Clipchamp|MicrosoftCorporationII\.MicrosoftFamily)$' } | ForEach-Object Name
Show-Check 'Apps removidos (Loja, Xbox, Copilot...)' (-not $sobras)
if ($sobras) { '   sobraram: ' + ($sobras -join ', ') }
Show-Check 'OneDrive removido' (-not (Test-Path "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe"))
Show-Check 'Tarefa PosFormatacao registrada' ([bool](Get-ScheduledTask -TaskName PosFormatacao -ErrorAction SilentlyContinue))
Show-Check 'Script pos-internet aguardando rede' ((Get-Content C:\ProgramData\PosFormatacao\PosInternet.log -ErrorAction SilentlyContinue) -match 'Aguardando internet')
'--- itens extras (opcoes do gerador):'
Show-Check 'Fuso horario de Brasilia' ((Get-TimeZone).Id -eq 'E. South America Standard Time')
Show-Check 'Localizacao Brasil' ((Get-WinHomeLocation).GeoId -eq 32)
Show-Check 'Politica de scripts RemoteSigned' ((Get-ExecutionPolicy -Scope LocalMachine) -eq 'RemoteSigned')
Show-Check 'Caminhos longos liberados' ((Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' LongPathsEnabled) -eq 1)
Show-Check 'NTFS sem ultimo acesso' ((fsutil.exe behavior query disablelastaccess) -match 'DisableLastAccess = [13]')
Show-Check 'Inicializacao rapida desligada' ((Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' HiberbootEnabled) -eq 0)
$sppC = Get-Reg 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SPP\Clients' '{09F7EDC5-294E-4180-AF6A-FB0E6A0E9513}'
Show-Check 'Restauracao do sistema desligada' (-not ("$sppC" -match 'C%3A'))
Show-Check 'Sem criptografia automatica do disco' ((Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\BitLocker' PreventDeviceEncryption) -eq 1)
Show-Check 'WPBT bloqueada (software da BIOS)' ((Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' DisableWpbtExecution) -eq 1)
# Edge otimizado (revisao 9 do Windows 11 / 3 do Windows 10): politicas, Google e extensoes
$edgeK = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'
$edgeErr = @('HubsSidebarEnabled=0,StandaloneHubsSidebarEnabled=0,Microsoft365CopilotChatIconEnabled=0,CopilotPageContext=0,EdgeEntraCopilotPageContext=0,CopilotNewTabPageEnabled=0,NewTabPageBingChatEnabled=0,ComposeInlineEnabled=0,GenAILocalFoundationalModelSettings=1,BuiltInAIAPIsEnabled=0,AIGenThemesEnabled=0,EdgeHistoryAISearchEnabled=0,RemixAvailability=0,TabServicesEnabled=0,EdgeAutofillMlEnabled=0,ShareBrowsingHistoryWithCopilotSearchAllowed=0,BackgroundModeEnabled=0,StartupBoostEnabled=0,LaunchEdgeOnWindowsStartupEnabled=0,SleepingTabsEnabled=1,SleepingTabsTimeout=300,IntensiveWakeUpThrottlingEnabled=1,HardwareAccelerationModeEnabled=1,AutoplayAllowed=0,SearchbarAllowed=0,SearchbarIsEnabledOnStartup=0,EdgeShoppingAssistantEnabled=0,AutofillMembershipsEnabled=0,ShowMicrosoftRewards=0,AllowSurfGame=0,EdgeWorkspacesEnabled=0,SplitScreenEnabled=0,EdgeEDropEnabled=0,ConfigureShare=1,EdgeSidebarCustomizeEnabled=0,EdgeOpenInSidebarEnabled=0,SearchInSidebarEnabled=2,VisualSearchEnabled=0,QuickSearchShowMiniMenu=0,SharedLinksEnabled=0,NewTabPageAppLauncherEnabled=0,FamilySafetySettingsEnabled=0,ShowAcrobatSubscriptionButton=0,ShowPDFDefaultRecommendationsEnabled=0,UploadFromPhoneEnabled=0,NewTabPageContentEnabled=0,NewTabPageHideDefaultTopSites=1,NewTabPageAllowedBackgroundTypes=3,AddressBarTrendingSuggestEnabled=0,ShowRecommendationsEnabled=0,SpotlightExperiencesAndRecommendationsEnabled=0,MicrosoftEdgeInsiderPromotionEnabled=0,DefaultBrowserSettingsCampaignEnabled=0,PinBrowserEssentialsToolbarButton=0,ExtensionsPerformanceDetectorEnabled=0,PinningWizardAllowed=0,InAppSupportEnabled=0,GuidedSwitchEnabled=0,UserFeedbackAllowed=0,HideFirstRunExperience=1,AutoImportAtFirstRun=4,BrowserSignin=0,ImplicitSignInEnabled=0,DiagnosticData=0,UrlDiagnosticDataEnabled=0,Edge3PSerpTelemetryEnabled=0,LocalBrowserDataShareEnabled=0,MicrosoftEditorProofingEnabled=0,MicrosoftEditorSynonymsEnabled=0,TextPredictionEnabled=0,ExperimentationAndConfigurationServiceControl=1,PersonalizationReportingEnabled=0,AlternateErrorPagesEnabled=0,ResolveNavigationErrorsUseWebService=0,ConfigureDoNotTrack=1,TrackingPrevention=2'.Split(',') | Where-Object { $n, $v = $_ -split '='; "$(Get-Reg $edgeK $n)" -ne $v } | ForEach-Object { ($_ -split '=')[0] })
Show-Check "Edge otimizado ($(('HubsSidebarEnabled=0,StandaloneHubsSidebarEnabled=0,Microsoft365CopilotChatIconEnabled=0,CopilotPageContext=0,EdgeEntraCopilotPageContext=0,CopilotNewTabPageEnabled=0,NewTabPageBingChatEnabled=0,ComposeInlineEnabled=0,GenAILocalFoundationalModelSettings=1,BuiltInAIAPIsEnabled=0,AIGenThemesEnabled=0,EdgeHistoryAISearchEnabled=0,RemixAvailability=0,TabServicesEnabled=0,EdgeAutofillMlEnabled=0,ShareBrowsingHistoryWithCopilotSearchAllowed=0,BackgroundModeEnabled=0,StartupBoostEnabled=0,LaunchEdgeOnWindowsStartupEnabled=0,SleepingTabsEnabled=1,SleepingTabsTimeout=300,IntensiveWakeUpThrottlingEnabled=1,HardwareAccelerationModeEnabled=1,AutoplayAllowed=0,SearchbarAllowed=0,SearchbarIsEnabledOnStartup=0,EdgeShoppingAssistantEnabled=0,AutofillMembershipsEnabled=0,ShowMicrosoftRewards=0,AllowSurfGame=0,EdgeWorkspacesEnabled=0,SplitScreenEnabled=0,EdgeEDropEnabled=0,ConfigureShare=1,EdgeSidebarCustomizeEnabled=0,EdgeOpenInSidebarEnabled=0,SearchInSidebarEnabled=2,VisualSearchEnabled=0,QuickSearchShowMiniMenu=0,SharedLinksEnabled=0,NewTabPageAppLauncherEnabled=0,FamilySafetySettingsEnabled=0,ShowAcrobatSubscriptionButton=0,ShowPDFDefaultRecommendationsEnabled=0,UploadFromPhoneEnabled=0,NewTabPageContentEnabled=0,NewTabPageHideDefaultTopSites=1,NewTabPageAllowedBackgroundTypes=3,AddressBarTrendingSuggestEnabled=0,ShowRecommendationsEnabled=0,SpotlightExperiencesAndRecommendationsEnabled=0,MicrosoftEdgeInsiderPromotionEnabled=0,DefaultBrowserSettingsCampaignEnabled=0,PinBrowserEssentialsToolbarButton=0,ExtensionsPerformanceDetectorEnabled=0,PinningWizardAllowed=0,InAppSupportEnabled=0,GuidedSwitchEnabled=0,UserFeedbackAllowed=0,HideFirstRunExperience=1,AutoImportAtFirstRun=4,BrowserSignin=0,ImplicitSignInEnabled=0,DiagnosticData=0,UrlDiagnosticDataEnabled=0,Edge3PSerpTelemetryEnabled=0,LocalBrowserDataShareEnabled=0,MicrosoftEditorProofingEnabled=0,MicrosoftEditorSynonymsEnabled=0,TextPredictionEnabled=0,ExperimentationAndConfigurationServiceControl=1,PersonalizationReportingEnabled=0,AlternateErrorPagesEnabled=0,ResolveNavigationErrorsUseWebService=0,ConfigureDoNotTrack=1,TrackingPrevention=2'.Split(',')).Count) politicas travadas)" ($edgeErr.Count -eq 0)
if ($edgeErr) { '   diferentes: ' + ($edgeErr -join ', ') }
$mse = "$(Get-Reg $edgeK ManagedSearchEngines)"
Show-Check 'Edge: Google como buscador padrao' ($mse -match '"is_default":true' -and $mse -match 'www\.google\.com/search')
$fl = @((Get-ItemProperty "$edgeK\ExtensionInstallForcelist" -ErrorAction SilentlyContinue).PSObject.Properties | Where-Object { $_.Name -match '^\d+$' } | ForEach-Object { ($_.Value -split ';')[0] })
Show-Check 'Edge: uBlock Origin Lite e Fluent New Tab' ($fl -contains 'cimighlppcgcoapaliogpjjdehbnofhn' -and $fl -contains 'hcohjkajcimobdddlnfnfhdfnbapondc')
Show-Check 'Edge com sugestoes de pesquisa (recomendado)' ((Get-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Edge\Recommended' SearchSuggestEnabled) -eq 1)
Show-Check 'Atalho Ativar avisa se faltar o Office' ((Get-Content 'C:\ProgramData\PosFormatacao\AtivarWindowsOffice.ps1' -Raw -ErrorAction SilentlyContinue) -match 'Office ainda nao esta instalado')
Show-Check 'Edge sem boas-vindas e sem pre-carga' ((Get-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' HideFirstRunExperience) -eq 1 -and (Get-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Edge\Recommended' StartupBoostEnabled) -eq 0)
Show-Check 'WU automatico sem reinicio c/ usuario' ((Get-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' AUOptions) -eq 4 -and (Get-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' NoAutoRebootWithLoggedOnUsers) -eq 1)
Show-Check 'Mouse sem aceleracao' ("$(Get-Reg 'HKCU:\Control Panel\Mouse' MouseSpeed)" -eq '0')
Show-Check 'Teclas de Aderencia desligadas' ("$(Get-Reg 'HKCU:\Control Panel\Accessibility\StickyKeys' Flags)" -eq '10')
Show-Check 'Arquivos ocultos visiveis' ((Get-Reg $adv Hidden) -eq 1)
Show-Check 'Sem botao Visao de Tarefas' ((Get-Reg $adv ShowTaskViewButton) -eq 0)
Show-Check 'Pesquisa sem sugestoes da web' ((Get-Reg 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' DisableSearchBoxSuggestions) -eq 1)
$papel = 'C:\Windows\Setup\Scripts\Wallpaper'
$papelJpg = (Test-Path $papel) -and ((Get-Item $papel).Length -eq 265407)
Show-Check 'Papel de parede padrao (Kame House)' ($papelJpg -and (Get-Reg 'HKCU:\Control Panel\Desktop' WallPaper) -eq $papel)
'--- logs da instalacao:'
Get-ChildItem C:\Windows\Setup\Scripts\*.log -ErrorAction SilentlyContinue | ForEach-Object { '   {0} ({1} bytes)' -f $_.Name, $_.Length }
