# build.ps1 - gera os XMLs a partir do site schneegans.de + scripts de 3-fontes.
# Gera a BASE (sem o atalho de ativacao). Ela NAO vai para o pendrive: as mudancas dela sao levadas
# para o 1-pendrive\autounattend-oficial.xml (ver CLAUDE.md, fluxo de trabalho).
#   .\build.ps1                  -> 4-gerador\base\base-gerada.xml
#   .\build.ps1 -SemRequisitos   -> 4-gerador\base\base-gerada-sem-requisitos.xml (fora de uso)
param([string]$Root, [string]$Out, [switch]$SemRequisitos)
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Root) { $Root = Join-Path $S '..\3-fontes' }
if (-not $Out) { $Out = Join-Path $S $(if ($SemRequisitos) { 'base\base-gerada-sem-requisitos.xml' } else { 'base\base-gerada.xml' }) }
# EscapeDataString do .NET Framework recusa textos acima de ~65 mil caracteres: escapa em pedacos (o papel de parede em base64 passa disso)
$E = { param($s) $n = ($s -replace "`r`n","`n") -replace "`n","`r`n"; $sb = New-Object Text.StringBuilder
  for ($i = 0; $i -lt $n.Length; $i += 32000) { [void]$sb.Append([Uri]::EscapeDataString($n.Substring($i, [Math]::Min(32000, $n.Length - $i)))) }
  $sb.ToString() }

# 1) FirstLogon: grava PosInternet.ps1 (base64) e registra a tarefa agendada
$b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $Root 'PosInternet.ps1')))
$b64v = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $Root 'Progresso.ps1')))
$firstLogon = @"
`$d = 'C:\ProgramData\PosFormatacao'; New-Item -ItemType Directory -Path `$d -Force | Out-Null;
[IO.File]::WriteAllBytes("`$d\PosInternet.ps1", [Convert]::FromBase64String('$b64'));
[IO.File]::WriteAllBytes("`$d\Progresso.ps1", [Convert]::FromBase64String('$b64v'));
`$a = New-ScheduledTaskAction -Execute 'conhost.exe' -Argument '--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "C:\ProgramData\PosFormatacao\PosInternet.ps1"';
`$t = New-ScheduledTaskTrigger -AtLogOn -User "`$env:USERDOMAIN\`$env:USERNAME";
`$p = New-ScheduledTaskPrincipal -UserId "`$env:USERDOMAIN\`$env:USERNAME" -LogonType Interactive -RunLevel Highest;
`$s = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -Priority 4 -MultipleInstances IgnoreNew;
Register-ScheduledTask -TaskName 'PosFormatacao' -Action `$a -Trigger `$t -Principal `$p -Settings `$s -Force | Out-Null;
Start-ScheduledTask -TaskName 'PosFormatacao';
"@
[IO.File]::WriteAllText("$S\firstlogon.ps1", $firstLogon)

# 2) Energia (CMD, primeiro logon)
$energia = [IO.File]::ReadAllText((Join-Path $Root 'Energia.cmd')).TrimEnd()

# 3) Sistema (CMD, fase specialize, como SYSTEM): modo dev, HAGS, sem P2P no Windows Update, sem Game DVR
#    (o WSL2 e opcional: os recursos so sao ligados pelo atalho "Instalar WSL + Ubuntu")
$sistema = @'
reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" /v AllowDevelopmentWithoutDevLicense /t REG_DWORD /d 1 /f
reg.exe add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v DODownloadMode /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Sudo" /v Enabled /t REG_DWORD /d 3 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 1 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Speech" /v AllowSpeechModelUpdate /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v AITEnable /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v DisableInventory /t REG_DWORD /d 1 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v DisablePCA /t REG_DWORD /d 1 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v DisableGraphRecentItems /t REG_DWORD /d 1 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\FindMyDevice" /v AllowFindMyDevice /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowCloudSearch /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowSearchToUseLocation /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v EnableDynamicContentInWSB /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowCortana /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AlwaysUseAutoLangDetection /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" /v Disabled /t REG_DWORD /d 1 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" /v LoggingDisabled /t REG_DWORD /d 1 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\SettingSync" /v DisableSettingSync /t REG_DWORD /d 2 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\SettingSync" /v DisableSettingSyncUserOverride /t REG_DWORD /d 1 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Dsh" /v DisableWidgetsOnLockScreen /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Dsh" /v DisableWidgetsBoard /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoRecentDocsHistory /t REG_DWORD /d 1 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" /v DisabledByGroupPolicy /t REG_DWORD /d 1 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v EnableActivityFeed /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v PublishUserActivities /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v UploadUserActivities /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v AllowCrossDeviceClipboard /t REG_DWORD /d 0 /f
'@.Trim()

# 4) Usuario padrao (CMD): jogos em janela + VRR, Modo de Jogo, sem gravacao de jogos, sem atraso nos apps de inicializacao, Multitarefa (Alt+Tab/Snap/areas de trabalho), notificacoes desligadas, atalhos de acessibilidade off, guarda do Game Bar
$defaultUser = @'
reg.exe add "HKU\DefaultUser\Software\Microsoft\DirectX\UserGpuPreferences" /v DirectXUserGlobalSettings /t REG_SZ /d "SwapEffectUpgradeEnable=1;VRROptimizeEnable=1;" /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\GameBar" /v AutoGameModeEnabled /t REG_DWORD /d 1 /f
reg.exe add "HKU\DefaultUser\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v StartupDelayInMSec /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v MultiTaskingAltTabFilter /t REG_DWORD /d 3 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v VirtualDesktopTaskbarFilter /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v VirtualDesktopAltTabFilter /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v DisallowShaking /t REG_DWORD /d 1 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v EnableSnapAssistFlyout /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v EnableSnapBar /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v EnableTaskGroups /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v SnapAssist /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v DITest /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v ToastEnabled /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Control Panel\Accessibility\Keyboard Response" /v Flags /t REG_SZ /d 122 /f
reg.exe add "HKU\DefaultUser\Control Panel\Accessibility\ToggleKeys" /v Flags /t REG_SZ /d 58 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\GameBar" /v UseNexusForGameBarEnabled /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\GameBar" /v GamepadNexusChordEnabled /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Control Panel\Keyboard" /v KeyboardDelay /t REG_SZ /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Clipboard" /v EnableClipboardHistory /t REG_DWORD /d 1 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Multimedia\Audio" /v UserDuckingPreference /t REG_DWORD /d 3 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer" /v ShowRecent /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer" /v ShowFrequent /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_TrackDocs /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_IrisRecommendations /t REG_DWORD /d 0 /f
reg.exe add "HKU\DefaultUser\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_AccountNotifications /t REG_DWORD /d 0 /f
'@.Trim()

# 5) Barra de tarefas: Explorador + Edge
$taskbar = @'
<LayoutModificationTemplate xmlns="http://schemas.microsoft.com/Start/2014/LayoutModification" xmlns:defaultlayout="http://schemas.microsoft.com/Start/2014/FullDefaultLayout" xmlns:start="http://schemas.microsoft.com/Start/2014/StartLayout" xmlns:taskbar="http://schemas.microsoft.com/Start/2014/TaskbarLayout" Version="1">
  <CustomTaskbarLayoutCollection PinListPlacement="Replace">
    <defaultlayout:TaskbarLayout>
      <taskbar:TaskbarPinList>
        <taskbar:DesktopApp DesktopApplicationID="Microsoft.Windows.Explorer" />
        <taskbar:DesktopApp DesktopApplicationID="MSEdge" />
      </taskbar:TaskbarPinList>
    </defaultlayout:TaskbarLayout>
  </CustomTaskbarLayoutCollection>
</LayoutModificationTemplate>
'@.Trim()

# 6) Papel de parede padrao: a imagem vai embutida (base64) no proprio XML
#    O gerador roda este script na instalacao e usa os bytes devolvidos como papel de parede de todos os usuarios.
#    O site so aceita a consulta por GET e recusa a imagem inteira (HTTP 414), entao a consulta leva um marcador
#    e o marcador e trocado pela imagem depois do download (passo final, no fim deste arquivo).
$marcador = 'PAPEL_DE_PAREDE_BASE64'
$b64w = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $S 'assets\PapelDeParede.jpg')))
$wallpaper = "[Convert]::FromBase64String('$marcador');"

# 7) Scripts extras (revisao 5) vindos de 3-fontes. A consulta ao site ja esta perto do limite de ~64 KB,
#    entao cada um vai como uma linha-marcador pequena e e trocado pelo conteudo real depois do download
#    (mesma tecnica do papel de parede; passo final, no fim deste arquivo).
$extras = [ordered]@{
  'rem MARCADOR_SISTEMA_EXTRA'         = 'Sistema-Extra.cmd'
  'rem MARCADOR_USUARIO_PADRAO_EXTRA'  = 'UsuarioPadrao-Extra.cmd'
  '# MARCADOR_PRIMEIRO_LOGON_EXTRA'    = 'PrimeiroLogon-Extra.ps1'
  '# MARCADOR_CADA_USUARIO_EXTRA'      = 'CadaUsuario-Extra.ps1'
}

$rm = 'OneSync','OneNote','3DViewer','BingSearch','Clipchamp','Copilot','Cortana','DevHome','Family','FeedbackHub','GameAssist','GetHelp','MailCalendar','Maps','Store','MixedReality','ZuneVideo','News','Office365','OneDrive','Outlook','Paint3D','People','PowerAutomate','PowerShell2','Recall','Skype','Solitaire','Teams','GetStarted','ToDo','Wallet','Weather','XboxApps','YourPhone','QuickAssist','StepsRecorder','WordPad','MathInputPanel','PowerShellISE','WindowsMediaPlayer','Handwriting'

$q = @(
 'LanguageMode=Unattended','UILanguage=en-US','Locale=en-US','Keyboard=00000409','UseKeyboard2=true','Locale2=pt-BR','Keyboard2=00010416','GeoLocation=32',
 'PEMode=Default','BypassNetworkCheck=true','WindowsEditionMode=Generic','WindowsEdition=pro','ProcessorArchitecture=amd64',
 'ComputerNameMode=Prompt','TimeZoneMode=Explicit','TimeZone=E.+South+America+Standard+Time',
 'UserAccountMode=InteractiveLocal','PasswordExpirationMode=Unlimited','LockoutMode=Default',
 'HideFiles=HiddenSystem','ShowFileExtensions=true','ShowEndTask=true',
 'TaskbarSearch=Hide','TaskbarIconsMode=Custom',('TaskbarIconsXml=' + (& $E $taskbar)),
 'DisableWidgets=true','LeftTaskbar=true','HideTaskViewButton=true','DisableBingResults=true','StartTilesMode=Default','StartPinsMode=Empty',
 'DisableFastStartup=true','DisableSystemRestore=true','EnableLongPaths=true','AllowPowerShellScripts=true','DisableLastAccess=true','PreventAutomaticReboot=true','TurnOffSystemSounds=true','DisableAppSuggestions=true','PreventDeviceEncryption=true','HideEdgeFre=true','DisableEdgeStartupBoost=true','DisablePointerPrecision=true','DisableWpbt=true',
 'EffectsMode=Custom','ListviewShadow=true','ThumbnailsOrIcon=true','ListviewAlphaSelect=true','DragFullWindows=true','FontSmoothing=true',
 'DeleteEdgeDesktopIcon=true','DesktopIconsMode=Default','StartFoldersMode=Custom','StartFolderFileExplorer=true','StartFolderSettings=true','CoreIsolationMode=Disabled','ClassicContextMenu=true','LaunchToThisPC=true','WifiMode=Skip','ExpressSettings=DisableAll','LockKeysMode=Configure','CapsLockInitial=Off','CapsLockBehavior=Toggle','NumLockInitial=On','NumLockBehavior=Toggle','ScrollLockInitial=Off','ScrollLockBehavior=Toggle','StickyKeysMode=Disabled',
 'ColorMode=Custom','SystemColorTheme=Dark','AppsColorTheme=Dark','AccentColor=%230078d4','WallpaperMode=Script',('WallpaperScript=' + (& $E $wallpaper)),'LockScreenMode=Default'
) + ($rm | % { "Remove$_=true" }) + @(
 'AppLockerMode=Skip','DisableAutomaticRestartSignOn=true',
 ('SystemScript0=' + (& $E $sistema)), 'SystemScriptType0=Cmd',
 ('SystemScript1=' + (& $E 'rem MARCADOR_SISTEMA_EXTRA')), 'SystemScriptType1=Cmd',
 ('DefaultUserScript0=' + (& $E $defaultUser)), 'DefaultUserScriptType0=Cmd',
 ('DefaultUserScript1=' + (& $E 'rem MARCADOR_USUARIO_PADRAO_EXTRA')), 'DefaultUserScriptType1=Cmd',
 ('FirstLogonScript0=' + (& $E $firstLogon)), 'FirstLogonScriptType0=Ps1',
 ('FirstLogonScript1=' + (& $E $energia)), 'FirstLogonScriptType1=Cmd',
 ('FirstLogonScript2=' + (& $E '# MARCADOR_PRIMEIRO_LOGON_EXTRA')), 'FirstLogonScriptType2=Ps1',
 ('UserOnceScript0=' + (& $E '# MARCADOR_CADA_USUARIO_EXTRA')), 'UserOnceScriptType0=Ps1'
)
# Variante para PC sem TPM 2.0 / Secure Boot / CPU suportada
if ($SemRequisitos) { $q += 'BypassRequirementsCheck=true' }
[IO.File]::WriteAllText("$S\q3.txt", ($q -join '&'))
curl.exe -s -f -G --data "@$S\q3.txt" -o $Out "https://schneegans.de/windows/unattend-generator/view/"
"curl exit=$LASTEXITCODE"
if ($LASTEXITCODE -ne 0) { exit 1 }

# Passo final: troca o marcador pela imagem em base64 so no GetWallpaper.ps1 embutido.
# O comentario com a URL do gerador (topo do XML) mantem o marcador escapado, como registro. O XML continua so ASCII, sem BOM.
$xml = [IO.File]::ReadAllText($Out, [Text.Encoding]::ASCII)
$n = ([regex]::Matches($xml, [regex]::Escape($wallpaper))).Count
if ($n -ne 1) { throw "Script do papel de parede encontrado $n vezes no XML (esperado 1)" }
$xml = $xml.Replace($wallpaper, "[Convert]::FromBase64String('$b64w');")
"papel de parede embutido: $($b64w.Length) caracteres base64"

# Troca cada linha-marcador dos scripts extras pelo arquivo de 3-fontes (CRLF, so ASCII, com &, < e > escapados para XML).
# O comentario do topo tem os marcadores escapados (rem%20MARCADOR...), entao a linha literal so existe no arquivo embutido.
foreach ($m in $extras.Keys) {
  $n = ([regex]::Matches($xml, [regex]::Escape($m))).Count
  if ($n -ne 1) { throw "Marcador '$m' encontrado $n vezes no XML (esperado 1)" }
  $txt = [IO.File]::ReadAllText((Join-Path $Root $extras[$m])).Trim()
  if ($txt -match '[^\x00-\x7F]') { throw "$($extras[$m]) tem caracteres fora do ASCII" }
  $txt = (($txt -replace "`r`n", "`n") -replace "`n", "`r`n").Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;')
  $xml = $xml.Replace($m, $txt)
  "script extra embutido: $($extras[$m])"
}
# Script da limpeza diaria (revisao 7): vai em base64 dentro do PrimeiroLogon-Extra.ps1, no lugar do marcador.
$lt = 'LIMPAR_TEMP_BASE64'
$n = ([regex]::Matches($xml, $lt)).Count
if ($n -ne 1) { throw "Marcador $lt encontrado $n vezes no XML (esperado 1)" }
$xml = $xml.Replace($lt, [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $Root 'LimparTemp.ps1'))))
"script extra embutido: LimparTemp.ps1 (base64)"
# Janela do nome do computador (GetComputerName.ps1 do gerador) em portugues, explicando que nao e o nome
# da conta. O XML continua so ASCII: os acentos sao montados com [char] quando o script roda.
$nomePc = [ordered]@{
  "`$title = 'Computer name';" = "`$title = 'Nome do computador';"
  "'Enter a valid computer name:'" = '("Digite o nome DESTE COMPUTADOR (exemplo: PC-GAMER).`n`nN{0}O coloque o seu nome aqui: a sua conta de usu{1}rio`n{2} criada na pr{3}xima etapa.`n`nRegras: at{2} 15 caracteres, s{3} letras, n{4}meros e h{5}fen,`nsem espa{6}os e n{7}o pode ser s{3} n{4}meros." -f [char]0xC3, [char]0xE1, [char]0xE9, [char]0xF3, [char]0xFA, [char]0xED, [char]0xE7, [char]0xE3)'
  "`"'`${candidate}' is not a valid computer name.`"" = '("''{0}'' n{1}o {2} um nome v{3}lido.`nUse at{2} 15 caracteres: letras, n{4}meros e h{5}fen, sem espa{6}os." -f $candidate, [char]0xE3, [char]0xE9, [char]0xE1, [char]0xFA, [char]0xED, [char]0xE7)'
}
foreach ($m in $nomePc.Keys) {
  $n = ([regex]::Matches($xml, [regex]::Escape($m))).Count
  if ($n -ne 1) { throw "Texto da janela do nome do computador encontrado $n vezes: $m" }
  $xml = $xml.Replace($m, $nomePc[$m])
}
"janela do nome do computador em portugues"
[IO.File]::WriteAllText($Out, $xml, (New-Object Text.ASCIIEncoding))
