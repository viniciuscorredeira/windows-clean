# 🔬 Pesquisa de melhorias: Windows 11 (dezembro de 2026)

Resultado de 5 agentes de pesquisa em paralelo, consolidado em 10/12/2026: desempenho e jogos, privacidade e serviços, interface e IA, rede e manutenção, e opções do gerador. **Nada foi implementado ainda.** Este documento é o cardápio para decidir o que entra no XML principal (`autounattend-oficial.xml`, antigo com-atalho).

**Conclusão geral:** o projeto já cobre quase tudo o que tem efeito comprovado em **latência e jogos**. O espaço que sobra está em **privacidade e telemetria**, **serviços e tarefas em segundo plano**, **segurança sem custo de desempenho** e **limpeza da interface**. Vários "tweaks" populares foram confirmados como **placebo** e ficam de fora.

---

## 🗺️ Matriz das 12 categorias

**Legenda:**
- ✅ já coberto
- 🆕 novo recomendado (pacote A)
- 🤔 opcional (pacote B)
- 🖐️ manual, pelo guia
- 🔧 fora do Windows (BIOS, painel do driver, jogo, roteador)
- ❌ placebo, arriscado ou excluído de propósito

| # | Categoria | Situação |
|---|---|---|
| 1 | **Desempenho de hardware** | ✅ CPU no plano Desempenho Máximo: estado mínimo e máximo em 100%, sem core parking, boost agressivo · ✅ HAGS · ✅ PCIe/USB sem economia · 🤔 EPP=0 · 🔧 clocks, XMP/EXPO, Resizable BAR, PBO, temperatura e ventoinhas (BIOS) · ❌ afinidade de CPU e prioridade global |
| 2 | **Latência e responsividade** | ✅ mouse 1:1, USB/HID sem suspensão, moderação de interrupção da rede off, Game Mode, VRR · 🆕 submenus em 100 ms · 🖐️ conferir a taxa de atualização do monitor (maior ganho real) · 🖐️ melhorias de áudio off · 🔧 polling do mouse, Reflex/Anti-Lag, limite de FPS, overdrive do monitor · ❌ timer resolution, Win32PrioritySeparation, MMCSS, fila do mouse |
| 3 | **Gerenciamento de memória** | ✅ Memory Integrity off (F-077) · 🤔 limite de RAM do WSL (`.wslconfig`) · ❌ desligar compressão, pagefile fixo ou zerado, limpadores de standby, LargeSystemCache, DisablePagingExecutive |
| 4 | **Processos e serviços** | ✅ apps de inicialização sem atraso, OneDrive/Teams/Xbox/Widgets removidos · 🆕 DiagTrack, dmwappushservice, MapsBroker, TrkWks desligados · 🆕 tarefas de telemetria desligadas · ✅ manter Windows Search e SysMain (desligar piora) · 🤔 negar segundo plano por app · ❌ prioridade/afinidade global |
| 5 | **Gráficos e renderização** | ✅ HAGS, Game Mode, otimização em janela, VRR · ✅ DirectStorage é automático · 🤔 Auto HDR off (só com monitor HDR) · 🤔 proteger o cache de shaders da limpeza · 🔧 V-Sync, geração de quadros, tamanho do cache de shaders, gerenciamento de cores · ❌ FSE, MPO (excluídos de propósito) |
| 6 | **Rede e conectividade** | ✅ DNS do Google + DoH, placa sem economia, sem moderação, sem Flow Control · 🆕 LLMNR off · 🤔 NetBIOS off, buffers de recepção, Wake-on-LAN off · 🔧 **bufferbloat = roteador (SQM/CAKE)** · ❌ ajustes TCP/UDP, Nagle, NetworkThrottlingIndex, RSS (placebo em placas de 1 Gbps), Teredo off (quebra Xbox) |
| 7 | **Armazenamento e inicialização** | ✅ TRIM ligado, sem último acesso, sem Fast Startup · 🤔 sem nomes 8.3, NVMe sem APST, Storage Sense por política · 🖐️ **Dev Drive** para código (builds até ~30% mais rápidos) · ❌ desligar o flush do cache de gravação, driver NVMe nativo (bloqueado pela Microsoft) |
| 8 | **Interface** | ✅ animações e transparência off, menu clássico, Snap e Alt+Tab ajustados · 🆕 Iniciar sem "Recomendado", Galeria fora do Explorador, sem anúncios no Explorador, IA do Paint e do Bloco de Notas off · 🤔 relógio com segundos, barra sem agrupar, modo compacto, sem "Mais usados" · ❌ mostrar todos os ícones da bandeja (cria uma tarefa a cada 1 min) |
| 9 | **Segurança e privacidade** | ✅ 26 políticas, VBS/HVCI off · 🆕 ~15 políticas novas que valem no Pro, Recall/Click to Do por política, Defender com PUA e prioridade baixa, 2 regras ASR, LSA protegido, Assistência Remota off · ✅ manter SmartScreen e Firewall · ❌ hosts de telemetria, desligar o Defender, Acesso Controlado a Pastas |
| 10 | **Áudio, USB e periféricos** | ✅ USB/HID sempre ligados, sem suspensão seletiva, Game Bar fora do controle · 🖐️ melhorias de áudio off · 🔧 polling rate (software do mouse), portas USB da CPU · ❌ desligar serviços Xbox (XboxGipSvc é do controle) |
| 11 | **Estabilidade e confiabilidade** | ✅ Windows Update automático sem reinício em uso · 🆕 minidumps com parâmetros na tela azul · 🆕 atualizações de outros produtos Microsoft (.NET, VC++) · 🆕 verificar o WinRE · 🤔 **religar a Restauração do Sistema com limite de 8 GB** (desfaz a F-133) · ❌ adiar atualizações de segurança, fixar versão |
| 12 | **Energia e temperatura** | ✅ Desempenho Máximo, sem hibernação, sem suspensão, PCIe ASPM off · 🤔 EPP=0, NVMe sem APST · ❌ power throttling off (só ajuda CPU híbrida, com núcleos P e E) · 🔧 curva de ventoinha, limites térmicos |

---

## 🅰️ Pacote A: recomendados (consenso dos agentes, baixo risco)

Fases: **S** = specialize como SYSTEM · **DU** = usuário padrão · **UO** = primeiro logon do usuário · **PI** = rotina pós-internet

### 🔒 Privacidade e telemetria

| ID | Item | Como | Fase | O que pode quebrar |
|---|---|---|---|---|
| N-01 | CEIP desligado | `HKLM\SOFTWARE\Policies\Microsoft\SQMClient\Windows` CEIPEnable=0 | S | Nada |
| N-02 | Sem pedidos de feedback | `...\Windows\DataCollection` DoNotShowFeedbackNotifications=1 | S | Nada |
| N-03 | Limitar logs e dumps enviados à Microsoft | `...\DataCollection` LimitDiagnosticLogCollection=1, LimitDumpCollection=1 | S | Nada (minidumps locais continuam) |
| N-04 | Sem nome do PC na telemetria | `...\DataCollection` AllowDeviceNameInTelemetry=0 | S | Nada |
| N-05 | Sem coleta de escrita, tinta e fala online | `HKLM\SOFTWARE\Policies\Microsoft\InputPersonalization` (3 valores) + `...\Policies\TextInput` AllowLinguisticDataCollection=0 | S | **Ditado por voz (Win+H) para de funcionar** |
| N-06 | Sem experiências personalizadas e sugestões de terceiros | `HKU\DefaultUser\...\Policies\Microsoft\Windows\CloudContent` (2 valores) | DU | Nada |
| N-07 | Sem a tela "Vamos terminar de configurar" | `...\UserProfileEngagement` ScoobeSystemSettingEnabled=0 | DU | Nada |
| N-08 | Tela de bloqueio sem Spotlight | `...\ContentDeliveryManager` RotatingLockScreenEnabled=0 e OverlayEnabled=0 | DU | Imagem fixa na tela de bloqueio |
| N-09 | Sem dicas online nas Configurações | `...\Policies\Explorer` AllowOnlineTips=0 | S | Nada |
| N-10 | Recall e Click to Do travados por política | `...\Policies\Microsoft\Windows\WindowsAI` (3 valores) | S | Nada |
| N-11 | IA do Paint e do Bloco de Notas off | `...\Policies\Paint` (3 valores) + `...\Policies\WindowsNotepad` DisableAIFeatures=1 | S | Só os botões de IA |
| N-12 | Localização desligada | `...\LocationAndSensors` DisableLocation=1 | S | Apps de mapa e clima (já removidos); o fuso é fixo |
| N-13 | Apps sem ativação por voz e sem ler diagnóstico de outros apps | `...\AppPrivacy` (3 valores = 2) | S | Nada |
| N-14 | Pacote de políticas do Edge | `HKLM\SOFTWARE\Policies\Microsoft\Edge`: barra lateral, Compras, Rewards, recomendações, Nova Guia, telemetria, e Background/StartupBoost **obrigatórios** | S | Aviso "Gerenciado pela organização" |
| N-15 | Telemetria opcional do Office off | `HKU\DefaultUser\...\Office\Common\ClientTelemetry` SendTelemetry=3 *(confirmar o caminho)* | DU | Nada (login e ativação ok) |
| N-16 | Telemetria do .NET/PowerShell 7 off (se instalar depois) | Variáveis de sistema `DOTNET_CLI_TELEMETRY_OPTOUT=1`, `POWERSHELL_TELEMETRY_OPTOUT=1` | S | Nada |

### ⚙️ Serviços e tarefas em segundo plano

| ID | Item | Como | Fase | O que pode quebrar |
|---|---|---|---|---|
| N-20 | DiagTrack desligado | `sc.exe config DiagTrack start= disabled` | S | Programa Insider |
| N-21 | dmwappushservice desligado | idem | S | Inscrição em Intune/MDM |
| N-22 | MapsBroker desligado | idem | S | Nada |
| N-23 | TrkWks desligado | idem | S | Atalhos para arquivos movidos entre discos |
| N-24 | Tarefas de telemetria desligadas | `schtasks /Change /Disable`: Compatibility Appraiser (e "Exp"), CEIP Consolidator/UsbCeip, Autochk Proxy, Feedback DmClient (2), DiskDiagnosticDataCollector, MapsToastTask | S ou UO *(testar na VM)* | Nada |

### 🎨 Interface

| ID | Item | Como | Fase | O que pode quebrar |
|---|---|---|---|---|
| N-30 | Iniciar sem a seção "Recomendado" | `...\Policies\Microsoft\Windows\Explorer` HideRecommendedSection=1 | S | *Confirmar na VM que vale no Pro 26300* |
| N-31 | Galeria fora do Explorador | `HKCU\Software\Classes\CLSID\{e88865ea-...}` System.IsPinnedToNameSpaceTree=0 | UO | Nada |
| N-32 | Explorador sem anúncios do OneDrive/M365 | `...\Explorer\Advanced` ShowSyncProviderNotifications=0 | DU | Nada |
| N-33 | Submenus clássicos mais rápidos | `HKU\DefaultUser\Control Panel\Desktop` MenuShowDelay="100" | DU | Nada |

### 🛡️ Segurança sem custo de desempenho

| ID | Item | Como | Fase | O que pode quebrar |
|---|---|---|---|---|
| N-40 | Defender: varredura com prioridade baixa | `Set-MpPreference -EnableLowCpuPriority $true` | UO/PI | Varredura um pouco mais lenta |
| N-41 | Defender: bloquear apps indesejados (PUA) | `Set-MpPreference -PUAProtection Enabled` | UO/PI | Pode marcar keygens, trainers e "otimizadores" (dá para liberar) |
| N-42 | 2 regras ASR: drivers vulneráveis e persistência WMI | `Add-MpPreference -AttackSurfaceReductionRules_Ids 56a863a9-...,e6db77e5-... -Actions Enabled` | PI | Programas de RGB, ventoinha ou overclock com driver antigo (ex.: RTCore64) |
| N-43 | LSA protegido e lista de drivers bloqueados garantidos | `Lsa` RunAsPPL=2, `CI\Config` VulnerableDriverBlocklistEnable=1 | S | Plugins LSA antigos (raros) |
| N-44 | Assistência Remota off | `Remote Assistance` fAllowToGetHelp=0 | S | Nada |
| N-45 | LLMNR off | `...\Windows NT\DNSClient` EnableMulticast=0 | S | Nomes de PC sem DNS na rede local (o mDNS continua) |
| N-46 | Não entrar sozinho depois de reiniciar | Gerador: `DisableAutomaticRestartSignOn=true` | gerador | Nada relevante |

### 🔄 Atualização, estabilidade e limpeza

| ID | Item | Como | Fase | O que pode quebrar |
|---|---|---|---|---|
| N-50 | Atualizar também .NET, VC++ e afins pelo Windows Update | `...\WindowsUpdate\AU` AllowMUUpdateService=1 | S | Mais downloads |
| N-51 | Tela azul legível com minidump pequeno | `CrashControl` CrashDumpEnabled=3, DisplayParameters=1 | S | Perde o dump completo (só serve para análise profunda) |
| N-52 | Remover OneSync e OneNote UWP | Gerador: `RemoveOneSync=true`, `RemoveOneNote=true` | gerador | Nada (*testar na VM*) |
| N-53 | Novas verificações no `Verificar.ps1` | WinRE ativo, TRIM ligado, rede Pública, LSA/blocklist e todos os itens acima | — | — |

---

## 🅱️ Pacote B: opcionais (decisão sua)

| Item | Para quê | Por que é opcional |
|---|---|---|
| 🔁 **Religar a Restauração do Sistema** (limite 8 GB) | Desfazer um driver ruim vindo do Windows Update | Inverte a F-133; usa até 8 GB |
| ⏳ Adiar a versão anual em 60 dias | Drivers e anti-cheats se ajustam antes | Ganho pequeno no Pro |
| 🚫 Sem atualizações opcionais de prévia | Menos novidade inesperada | Correções chegam um mês depois |
| ⚡ EPP=0 no plano de energia | Último degrau de desempenho da CPU | Ganho marginal; um pouco mais quente |
| 💾 NVMe sem APST | SSD sem "acordar" | 1 a 3 W a mais; ganho pequeno |
| 📁 Sem nomes 8.3 no NTFS | Criar arquivos mais rápido (node_modules) | Instaladores muito antigos |
| 🧹 Storage Sense por política (30 dias, nunca Downloads) | Limpeza automática | Trava a página de configuração |
| 🐧 Limite de RAM do WSL2 | WSL não segura RAM durante o jogo | Builds grandes no Linux |
| 🕐 Relógio com segundos · 🗂️ barra sem agrupar · 📏 Explorador compacto · 🙈 sem "Mais usados" e "Adicionados recentemente" | Gosto pessoal | Só aparência |
| 📂 Explorador sem detectar o tipo de pasta | Pastas grandes abrem mais rápido | Pastas de música e foto perdem colunas próprias |
| 🔑 ssh-agent automático | Git/SSH sem digitar a senha da chave | Só se usar SSH do Windows |
| 🛡️ Desligar o Smart App Control | Não bloquear executáveis que você compila | Não dá para religar sem reinstalar |
| 🗑️ Remover Relógio, Sticky Notes, Gravador de Som, Câmera | Menos apps | Se usar algum, mantenha |
| 🌐 NetBIOS off · buffers de recepção maiores · Wake-on-LAN off · NTP brasileiro | Ajustes finos de rede | Ganho pequeno |

---

## 🖐️ Checklist manual (vai para o Guia de formatação)

- 🖥️ **Taxa de atualização do monitor** no máximo (Configurações > Vídeo > Avançado). É o maior ganho real de input lag.
- 🎮 **Painel do driver de vídeo (NVIDIA, AMD ou Intel):** modo de baixa latência, energia em desempenho máximo, G-SYNC/FreeSync.
- 🔊 **Melhorias de áudio desligadas** por dispositivo.
- 💻 **Dev Drive** (50 GB ou mais) para repositórios e caches de pacotes.
- ⚙️ **BIOS:** XMP/EXPO, Resizable BAR (com Above 4G), BIOS atualizada.
- 📶 **Roteador:** SQM/Smart Queue (CAKE ou fq_codel) contra bufferbloat; teste no Waveform Bufferbloat Test.
- 🖱️ **Mouse:** polling de 1000 Hz ou mais no software do fabricante.

---

## ⚖️ Conflitos entre agentes (como resolvi)

| Tema | Divergência | Decisão |
|---|---|---|
| Mostrar todos os ícones da bandeja | Interface: Talvez · Gerador: cria uma tarefa a cada 1 min | ❌ Não |
| Limite de CPU na varredura do Defender | Desempenho: Talvez · Rede: placebo | ❌ Não (fica só a prioridade baixa, N-40) |
| Proteção de rede do Defender | Privacidade: Talvez · Rede: ganho pequeno | ❌ Não |
| Teredo off | Rede: Talvez · Privacidade: quebra Xbox | ❌ Não |
| NVMe APST | Desempenho: já está 0 · Rede: 200/2000 ms | 🤔 Conferir na VM antes |
| Restauração do Sistema | Rede: religar | 🤔 Pacote B (decisão sua) |

---

## 📝 Correções na documentação atual

1. **4 políticas aplicadas hoje não fazem efeito no Windows 11 Pro:** `DisableSoftLanding`, `DisableConsumerAccountStateContent` (as duas formam a F-111), `DisableCloudOptimizedContent` e `DisableWindowsConsumerFeatures`. Só valem em Enterprise e Education. No Pro, quem funciona são os valores por usuário de `ContentDeliveryManager`, que o gerador já grava. Atualizar a F-111.
2. **Risco R-04 é maior:** remover o Xbox e a Store também quebra o login em jogos com conta Xbox **mesmo pela Steam** (Minecraft, Forza, Flight Simulator).
3. **Build 26300:** a tarefa de telemetria agora se chama `Microsoft Compatibility Appraiser Exp`.

## ❌ Principais rejeitados (placebo ou arriscado)

SysMain off · Windows Search off · pagefile fixo ou zerado · compressão de memória off · limpadores de standby · `Win32PrioritySeparation` · timer resolution global · MMCSS/GPU Priority · ajustes de TCP/UDP · RSS nesta placa · NVMe nativo via ViVeTool · desligar o flush do cache · `HungAppTimeout`/`AutoEndTasks` · arquivo hosts de telemetria · Acesso Controlado a Pastas · desligar SmartScreen · serviços Xbox · Spooler · NCSI · IPv6 off · mDNS off · `HardenSystemDriveAcl` (atrapalha pastas na raiz do C:) · `HidePowerShellWindows` (esconde a caixa do nome do PC).
