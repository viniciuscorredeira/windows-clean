# Guia de formatação: autounattend-oficial.xml

Windows 11 Pro, focado em programação e jogos. Última revisão: 07/12/2026 (otimizações de input lag, conforto para programar, debloat extra e políticas do gpedit; nome da conta escolhido na instalação; View + Menu do controle sem função de Guide; DNS do Google criptografado e placa de rede sem atrasos; idioma Português (Brasil) e WSL2 + Ubuntu viraram opcionais; botões Explorador e Configurações no Menu Iniciar; variante para PC sem TPM 2.0 / Secure Boot).

---

## 1. O que foi verificado

| Verificação | Resultado |
|---|---|
| XML bem formado, com declaração `<?xml ...?>`, sem BOM, só caracteres ASCII (exigências do site) | OK |
| 7 fases do Windows Setup presentes; 20 arquivos embutidos | OK |
| Todos os 13 scripts PowerShell embutidos sem erro de sintaxe | OK |
| Cada script personalizado chamado na fase certa (sistema, usuário padrão, primeiro logon, logon do usuário) | OK |
| Script pós-internet embutido idêntico, byte a byte, ao que foi testado | OK |
| Arquivo gerado idêntico ao do botão "Download" do site (mesmo hash) | OK |
| 11 instaladores (Visual C++ 2008–2022 e DirectX) com assinatura digital válida da Microsoft | OK |
| Script pós-internet testado em 14 cenários simulados, com até 3 logons cada: tudo certo, VC++ falhando, assinatura falsa, Office falhando, Office travado, WSL falhando, WSL parcial, Ubuntu já instalado, idioma falhando, idioma travado, Office só com Excel, barra de tarefas travada, placa de rede já ajustada, erro de acesso ao hardware | Todos OK |
| Comandos de registro novos testados numa chave descartável (valores e tipos conferidos) | OK |
| Valores de energia (USB, PCIe) e chaves da placa de rede conferidos no seu próprio PC (só leitura) | OK |
| Opções cruzadas com as notas do site e com os relatos de problemas no GitHub do gerador | Feito |
| ISO de teste para a VM: criado, montado e conferido (XML idêntico) | OK |

## 2. Problemas encontrados e corrigidos

1. **Crítico:** se um Visual C++ falhasse, o script marcava como instalado do mesmo jeito. Agora a falha é detectada e ele tenta de novo nos próximos logons. Há teste provando a correção.
2. **O Office podia travar tudo.** O script esperava até a janela final "Tudo pronto" do Office ser fechada. Agora espera só o instalador, por no máximo 2 h.
3. **A tarefa tinha limite de 6 h.** Numa internet lenta, isso podia matar o Office ou o WSL no meio da instalação. Agora não há limite de tempo.
4. **A tarefa rodava com prioridade baixa,** o que deixava as instalações mais lentas. Agora roda com prioridade normal.
5. **A janela do PowerShell podia ficar visível,** porque o Terminal do Windows 11 ignora o modo oculto. Se você a fechasse sem querer, a instalação morria. Agora roda 100% escondida.
6. **WSL:** se o Ubuntu já existisse, o script falhava. Agora reconhece a instalação existente, e a saída do instalador vai para o log.
7. **Idioma:** o pacote pt-BR podia trocar a ordem dos teclados. Agora a lista original (US primeiro, ABNT2 depois) é restaurada.
8. **Removido "PreventDeviceApps"** (essa opção tinha sido escolha minha, não sua). Ela também bloqueava os instaladores auxiliares de drivers (áudio, chipset). Era risco de ficar sem som ou sem driver.
9. **Removido "Edge desinstalável"** (decisão sua). Essa opção causa falhas no Windows Update.
10. **Adicionado o botão "Não tenho internet"** como rede de segurança (decisão sua).
11. **Barra de tarefas:** o gerador destrava o layout usando VBScript, que a Microsoft está removendo do Windows. Agora o script pós-internet também destrava, então você nunca fica com a barra presa.
12. **Painel de progresso:** antes não dava para ver a instalação acontecendo. Agora um terminal mostra a barra geral, a % dos downloads, o cronômetro e o aviso "não travou". A instalação continua escondida, então fechar o painel não quebra nada. O pacote de idioma ganhou um limite de 60 min (depois ele virou opcional, por atalho).
13. **Limite de tentativas:** cada etapa tenta no máximo 3 vezes e depois desiste com aviso no log. A tarefa se remove sozinha no final; não fica rodando para sempre.

## 3. Otimizações contra input lag (já aplicadas pelo XML)

| Ajuste | O que faz | Quando é aplicado |
|---|---|---|
| USB sem suspensão seletiva e sem economia de link do USB 3 (LPM) | Mouse e teclado não "cochilam" entre um movimento e outro | Primeiro logon (plano de energia) |
| PCIe sem economia de link (ASPM) | Placa de vídeo, SSD e rede respondem sem acordar o link | Primeiro logon (plano de energia) |
| Dispositivos USB/HID sem "permitir que o computador desligue este dispositivo" | O Windows não desliga mouse, teclado ou hubs para economizar | Primeiro logon (script em segundo plano) |
| Placa de rede sem economia de energia (EEE, Green Ethernet, PowerSavingMode, GigaLite) | Menos atraso e variação de ping. Wake-on-LAN não foi mexido | Depois de todos os downloads (a rede pisca 1 vez) |
| Placa de rede sem moderação de interrupção e sem Flow Control | A placa avisa o processador na hora, sem juntar pacotes, e não pausa o envio quando o roteador pede. Corta uma fração de milissegundo, com um pouco mais de uso de CPU | Junto com o item acima |
| DNS do Google (8.8.8.8 / 8.8.4.4 e 2001:4860:4860::8888 / ::8844), sempre criptografado (DNS over HTTPS, sem voltar para texto puro) | A operadora não vê nem intercepta as consultas de DNS. Vale para todas as placas físicas (cabo e Wi-Fi) que existirem no fim da instalação | Depois de todos os downloads |
| Atalhos de Teclas de Filtragem (Shift direito 8 s) e de Alternância (Num Lock 5 s) desligados | Segurar essas teclas em jogo não abre mais a janela que tira o foco do jogo | Na criação do usuário |
| Game Bar não abre pelo botão Xbox do controle | Sem pop-up no meio do jogo | Na criação do usuário |
| View + Menu do controle não viram botão Guide nos apps | Apertar os dois juntos não abre overlay por engano | Na criação do usuário |
| Integridade da Memória (HVCI) e Credential Guard desligados | Tira as proteções de virtualização que custam alguns % de FPS e latência. Se você instalar o WSL2 pelo atalho, o hipervisor dele fica ligado (o WSL2 precisa dele); aí a página "Informações do Sistema" pode mostrar "Segurança baseada em virtualização: Em execução" sem nenhum serviço ativo; isso é normal | Na instalação |

Foram descartados de propósito, porque a pesquisa mostrou que são placebo ou pioram: HPET/dynamic tick, C-states, SystemResponsiveness=0, ajustes de MMCSS, Nagle, NetworkThrottlingIndex, TcpAckFrequency, desligar o autotuning do TCP, "reservar 20% de banda" (QoS), desligar mitigação Spectre, fila do mouse/teclado, chaves FSE do GameConfigStore e desligar o MPO.

**Os maiores ganhos são manuais** e dependem do driver de vídeo, então ficam no passo 14 da seção 5.

**Conforto para programar (também já aplicado):**

- Menu do botão direito clássico, sem o "Mostrar mais opções".
- O Explorador abre direto em "Este Computador".
- Repetição de tecla mais rápida: a espera antes de repetir uma tecla segurada cai de ~0,5 s para ~0,25 s. A velocidade já é a máxima por padrão.
- Histórico da área de transferência ligado (**Win+V**): guarda os últimos 25 itens copiados, é apagado ao reiniciar (menos os fixados) e não sincroniza com a nuvem.
- `sudo` do Windows ligado, no modo "na mesma janela": no terminal normal, `sudo comando` pede a confirmação de administrador e roda ali mesmo.
- Num Lock ligado desde a tela de login.
- O volume do jogo e da música não abaixa quando o Windows detecta uma chamada (Discord, Teams).
- Sem arquivos recentes e pastas frequentes no Início do Explorador e nos "Recomendados" do Menu Iniciar. **Efeito colateral (escolha sua):** o botão direito nos ícones da barra de tarefas deixa de mostrar itens recentes (por exemplo, pastas recentes do VS Code). Para voltar: Configurações → Personalização → Iniciar → "Mostrar itens abertos recentemente...".
- Menu Iniciar sem dicas recomendadas e sem avisos da conta Microsoft (fazer backup, entrar com a conta).
- Botões **Explorador de Arquivos** e **Configurações** no Menu Iniciar, ao lado do botão Ligar.

**Componentes antigos removidos (escolha sua):** Quick Assist, Gravador de Passos, WordPad, Painel de Entrada de Matemática, PowerShell ISE, Windows Media Player clássico e reconhecimento de escrita à mão. O Media Player novo e o PowerShell continuam. Se você instalar o pacote pt-BR pelo atalho, ele pode reinstalar a escrita à mão em português; isso é normal e não pesa nada.

**Políticas do gpedit (do PDF, aplicadas como registro na instalação):** 24 políticas, todas conferidas nos modelos oficiais do Windows (ADMX):
- telemetria travada em "só dados obrigatórios", que é o mínimo permitido no Pro;
- sem dicas e sem conteúdo da conta na nuvem;
- dados de fala sem atualização automática;
- sem telemetria de apps, sem coletor de inventário e sem o Assistente de Compatibilidade de Programas;
- Explorador sem "insights" da conta;
- Localizar Meu Dispositivo desligado;
- pesquisa sem nuvem, sem localização, sem destaques e sem Cortana;
- Relatório de Erros sem envio e sem log;
- sem sincronização de configurações;
- widgets também fora da tela de bloqueio;
- sem histórico de documentos recentes;
- ID de anúncio desligado;
- sem feed, publicação e envio de atividades, e sem área de transferência entre dispositivos. O Win+V continua.

Ficaram de fora de propósito:
- **Windows Update "avisar antes de baixar":** deixaria as atualizações de segurança paradas.
- **Mecanismo de Compatibilidade e SwitchBack:** quebram jogos antigos.
- **Apps em segundo plano negados:** quebram notificações e sincronização.
- **Itens que não têm efeito no Windows 11:** Edge antigo, Localizador do Windows 8, Loja (já removida) e IA de PCs Copilot+.

Ficaram de propósito: Windows Hello (necessário para o PIN), Recursos de Mídia (jogos dependem), Cliente OpenSSH (Git/SSH), Ferramenta de Captura (Print Screen), Terminal, Bloco de Notas, Calculadora, Fotos e Paint.

**Edge otimizado (revisões 9 e 10):** o Edge já vem pronto para ser o navegador do dia a dia, sem precisar instalar outro:
- sem Copilot, barra lateral e IA; sem compras, jogos, propagandas e notícias na nova guia;
- **Google** como buscador da barra de endereço, com sugestões enquanto você digita;
- leve: não fica aberto escondido, não abre com o Windows, abas paradas há 5 minutos dormem;
- privacidade: diagnóstico desligado, "Não rastrear" e prevenção de rastreamento Equilibrada;
- extensões **uBlock Origin Lite** (bloqueia anúncios e rastreadores) e **Fluent New Tab** (nova guia limpa) instaladas sozinhas. Dá para desligar, não desinstalar;
- **login de conta bloqueado:** não dá para entrar com conta Microsoft no Edge, então não há sincronização. Antes de formatar, exporte os favoritos (Ctrl+Shift+O → "..." → Exportar favoritos) e depois importe.

O Edge mostra "Seu navegador é gerenciado pela sua organização": é normal, é como o Windows indica as políticas. As opções travadas aparecem em cinza nas configurações; a lista completa está em `edge://policy`.

**Por que o uBlock Origin Lite:** o uBlock Origin clássico usa um formato antigo de extensão (Manifest V2) que o Edge doméstico deixou de instalar em novembro de 2026. O Lite é do mesmo autor, no formato novo, e bloqueia anúncios e rastreadores do mesmo jeito para o uso comum.
## 4. Riscos que sobram

Nenhum deles impede o uso do PC.

- **Integridade da Memória e Credential Guard desligados** (decisão sua): perde a proteção da Integridade da Memória e do Credential Guard. A Segurança do Windows pode mostrar o aviso "A integridade da memória está desativada"; é esperado. Se algum jogo ou anti-cheat exigir, ligue de novo em Segurança do Windows → Segurança do dispositivo → Isolamento de núcleo.
- **Economia de energia desligada** em USB, PCIe e rede: o PC gasta alguns watts a mais parado. Em desktop isso não faz diferença.
- **DNS fixo e criptografado:** em rede que bloqueia DNS criptografado (algumas empresas, hotéis, Wi-Fi com página de login) a internet não abre, porque o Windows não volta para o DNS comum. Para usar uma rede assim: Configurações → Rede e Internet → (placa) → Atribuição de servidor DNS → Editar → Automático (DHCP). Uma placa de rede instalada depois (um adaptador Wi-Fi novo, por exemplo) não recebe o DNS do Google sozinha; configure no mesmo lugar.

- **Menu Iniciar "vazio":** em ISOs muito novas, alguns atalhos podem continuar fixados. Basta desafixar manualmente.
- **Ocultar a pesquisa da barra:** em algumas builds do 25H2 o Windows ignora essa opção. Para resolver, clique com o botão direito na barra → Configurações → Pesquisa → Ocultar.
- **Windows Spotlight:** as imagens do dia na tela de bloqueio ficam desativadas por causa da barra personalizada. É só cosmético.
- **Reinício automático:** raramente, o Windows Update reinicia mesmo com a política contra reinício automático.
- **Xbox removido por completo** (decisão sua). Jogos que exigem conta Xbox não vão logar, nem pela Steam (Forza, Minecraft Launcher, Sea of Thieves, Halo etc.). Dá para reinstalar o componente depois, se precisar.
- **Ativação do Windows:** a chave do XML é a genérica de instalação do Pro. Se este PC já teve o Windows Pro ativado, ele reativa sozinho quando entra na internet (licença digital).
- **Office (pacote básico `O365AppsBasicRetail`, pt-BR, x64):**
  - O link funciona e entrega o instalador oficial da Microsoft.
  - Esse código de produto não aparece na lista oficial da Microsoft, então a lista exata de apps só será confirmada no teste em VM. Uma fonte não oficial cita Word, Excel, PowerPoint, OneNote e OneDrive.
  - O script considera o Office instalado se encontrar Word, Excel ou PowerPoint.
  - O Office só fica ativo quando você entrar com a conta que tem a licença correspondente.
  - Se ele trouxer o OneDrive de volta, desinstale em Configurações → Aplicativos.

## 5. Passo a passo da formatação real

**Antes de começar**

1. **Faça backup** de tudo que importa no disco do Windows (C:).
2. **Crie o pendrive** com a **Media Creation Tool** da Microsoft:
   - Idioma: **English (United States)**. O XML instala o Windows em inglês dos EUA; ISO em "English International" ou em português pode dar erro.
   - **Não use as opções de personalização do Rufus.** Ele injeta o próprio arquivo de respostas, que conflita com o seu.
3. **Copie o XML para a raiz do pendrive:**
   - Copie `1-pendrive\autounattend-oficial.xml` e **renomeie para `autounattend.xml`**.
   - Deve haver **só um** XML na raiz (não coloque outro XML junto).
4. **Na BIOS,** confira três itens:
   - virtualização da CPU **ligada** (SVM na AMD, VT-x na Intel);
   - TPM **ligado** (fTPM na AMD, PTT na Intel);
   - Secure Boot **ligado**.
5. **Tire o cabo de rede.**

**Durante a instalação**

6. Dê boot pelo pendrive.
7. **Tela de discos:**
   - Selecione **somente o disco do Windows**.
   - Apague as partições **dele** e clique em Next.
   - **Não mexa nos outros discos** (jogos, arquivos).
8. **Caixa pedindo o nome do computador:**
   - Até 15 caracteres: letras, números e hífen.
   - Use um nome diferente do que você vai dar à sua conta.
9. Se aparecer "Let's connect you to a network", clique em **"I don't have internet"**.
10. **Tela "Who's going to use this device?"** (nome da conta):
    - Digite o nome que quiser para a sua conta (até 20 caracteres, sem `\ / [ ] : ; | = , + * ? < > "`). Ela já é criada como **administradora**.
    - Na tela seguinte, de senha, **deixe em branco e clique em Next**. Assim a conta fica sem senha e o Windows não pede perguntas de segurança.
11. O Windows entra sozinho na sua conta. Espere a área de trabalho estabilizar (1–2 min).

**Depois da instalação**

12. **Ligue o cabo de rede.** Em segundo plano, o script instala:
    - Visual C++ e DirectX;
    - Office básico (a janela dele aparece).

    Leva de 15 a 40 minutos. O **painel "Configurando seu PC"** abre sozinho no primeiro logon e mostra o progresso:
    - pede para conectar o cabo;
    - depois mostra a barra geral em %, a % de cada download e o cronômetro das etapas sem porcentagem.

    Fechar o painel **não** interrompe nada. Para reabri-lo, use o atalho "Progresso da instalação" na área de trabalho.

    **Idioma Português (Brasil) (opcional):** o pacote de idioma **não** é instalado sozinho. Na área de trabalho fica o atalho **"Instalar Português (Brasil)"**. Se quiser o pacote, clique nele, aceite o pedido de administrador e espere de 15 a 40 minutos (vem pelo Windows Update e não mostra %). Ele não troca o idioma do Windows e mantém seus teclados. No fim, mostra como trocar o idioma de exibição, se você quiser, e o atalho some sozinho. Se não quiser, apague o atalho, que ele não volta. O formato brasileiro (data, número, R$) e o teclado ABNT2 já vêm configurados de qualquer forma.

    **WSL2 + Ubuntu (opcional):** também **não** é instalado sozinho, e os recursos do Windows que ele usa (Subsistema para Linux e Plataforma de Máquina Virtual) vêm **desligados**. Assim o hipervisor não fica ligado à toa se você não usar Linux. Para instalar, use o atalho **"Instalar WSL + Ubuntu"**:
    1. Clique e aceite o pedido de administrador. Ele liga os recursos e pergunta se pode reiniciar.
    2. Depois de reiniciar, clique **de novo** no atalho. Ele baixa e instala o WSL2 + Ubuntu (5 a 15 minutos) e o atalho some sozinho.
    3. Para criar seu usuário Linux, abra o Terminal e rode `wsl -d Ubuntu`.

    Se aparecer **"Forbidden (403)"**: o GitHub limita a 60 consultas por hora para cada internet sem login. O atalho já tenta um segundo caminho, pela Microsoft. Se os dois falharem, espere 1 hora e clique de novo.

    No final, o painel mostra o resumo e oferece **[R] Reiniciar agora**.
13. Termine as configurações finais:
    - Se instalou o WSL pelo atalho, abra o Ubuntu uma vez para criar seu usuário Linux: `wsl -d Ubuntu`.
    - Entre com a sua conta no Office.
14. **Ajustes manuais de latência** (os que mais fazem diferença; o XML não consegue fazer porque dependem do driver e do monitor):
    - [ ] Instale o **driver de vídeo completo do fabricante da placa** (NVIDIA, AMD ou Intel), pelo site oficial dele. O Windows Update só traz um driver básico. Na instalação, escolha a opção personalizada e deixe de fora o que não usa.
    - [ ] Configurações → Sistema → Tela → Tela avançada: coloque **cada monitor na taxa de atualização máxima** dele. O Windows costuma ligar em 60 Hz, e esse é o maior ganho real de input lag.
    - [ ] Ligue a **taxa variável (FreeSync / G-SYNC Compatible)** no menu do monitor (OSD) e depois no painel do driver de vídeo.
    - [ ] No painel do driver de vídeo, ligue o **modo de baixa latência** (Anti-Lag na AMD, Low Latency Mode na NVIDIA). Se o jogo tiver Reflex ou Anti-Lag 2, prefira a opção do jogo.
    - [ ] **Limite de FPS uns 3 abaixo do Hz** do monitor (ex.: 141 num monitor de 144 Hz). Prefira o limitador do próprio jogo; se o jogo não tiver, use o do painel do driver.
    - [ ] Desligue as **sobreposições (overlays)** que não usa: Discord (Configurações → Sobreposição do jogo), Steam (Configurações → Dentro do jogo), Epic Games e a sobreposição do driver de vídeo.
15. **(Opcional) Dev Drive para os seus projetos.** É um volume ReFS feito para código: o antivírus o verifica em modo de desempenho, então `npm install`, `pip install`, `git clone` e compilações ficam mais rápidos. Não use para jogos nem arquivos comuns.
    1. Configurações → Sistema → Armazenamento → Configurações avançadas de armazenamento → Discos e volumes → **Criar Dev Drive**.
    2. Escolha uma das formas:
       - **Criar novo VHD:** um arquivo `.vhdx` dentro do seu disco de arquivos (por exemplo, `D:\DevDrive.vhdx`). É o mais simples, porque não mexe nas partições. Marque "Expansão dinâmica" para ele só ocupar o que usar.
       - **Espaço não alocado:** se você deixou espaço livre sem partição em algum disco.
    3. Tamanho mínimo: **50 GB**. Prefira um SSD; num HD o ganho some.
    4. Dê uma letra (por exemplo, `X:`) e um nome (`Dev`).
    5. Confira o modo de desempenho do antivírus, no PowerShell como Administrador (troque `X:` pela letra escolhida):

       ```powershell
       fsutil devdrv query X:
       ```

       Deve aparecer que é um Dev Drive confiável ("trusted").
    6. Coloque seus repositórios em `X:\` e aponte os caches de pacotes para lá:

       ```powershell
       npm config set cache X:\caches\npm --global
       ```

       ```powershell
       setx PIP_CACHE_DIR X:\caches\pip
       ```

**Logs, se algo der errado**

- `C:\ProgramData\PosFormatacao\PosInternet.log`: Office, VC++, DNS e placa de rede.
- `C:\Windows\Setup\Scripts\*.log`: etapas da instalação.

**Plano de resgate (sem precisar de outro PC)**

Se algo travar durante a instalação:

1. Aperte **Shift+F10** para abrir o Prompt de Comando.
2. Renomeie o XML no pendrive. Exemplo, se o pendrive for D: `ren D:\autounattend.xml desligado.xml`.
3. Reinicie. A instalação volta a ser a normal, manual.

## 6. Teste em máquina virtual (recomendado antes da formatação real)

Para a VM, o PC precisa de folga de RAM e disco: a VM usa 8 GB de RAM, 4 núcleos e até 100 GB de disco (cresce conforme o uso, uns 40 GB na prática).

**Preparação (uma vez)**

1. Baixe a ISO do Windows 11 em microsoft.com/software-download/windows11. Escolha "Download Windows 11 Disk Image (ISO) for x64 devices", idioma **English (United States)**.
2. Salve numa pasta (por exemplo `bancada\windows-11`, na raiz do repositório; ela fica fora do GitHub) estes arquivos:
   - `autounattend-oficial.xml`
   - `CriarVM-Teste.ps1`
3. Abra o **PowerShell como Administrador** e ative o Hyper-V:

   ```powershell
   Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -All
   ```

4. Reinicie o PC quando pedir.

**Criar a VM**

5. No PowerShell como Administrador, ajuste o caminho da ISO e rode:

   ```powershell
   powershell.exe -ExecutionPolicy Bypass -File "$env:USERPROFILE\Documents\Projetos\windows-clean\bancada\windows-11\CriarVM-Teste.ps1" -IsoWindows "$env:USERPROFILE\Downloads\Win11_25H2_English_x64.iso"
   ```

   O script:
   - cria um ISO pequeno com o XML já renomeado para `autounattend.xml`;
   - cria a VM "Teste-XML" com TPM, Secure Boot e virtualização aninhada (para o WSL2 funcionar dentro dela);
   - deixa a rede **desconectada**, igual ao cabo fora.

**Rodar o teste**

6. Abra o **Gerenciador do Hyper-V**, clique duas vezes em "Teste-XML" e depois em **Iniciar**. **Aperte qualquer tecla** quando aparecer "Press any key to boot from CD or DVD".
7. Siga a instalação como na formatação real: escolha o disco vazio, digite o nome do PC, crie sua conta (senha em branco) e espere a área de trabalho.
8. **Confira dentro da VM:**
   - [ ] Tema escuro, barra à esquerda só com Iniciar + Explorador + Edge
   - [ ] Sem Loja, Xbox, OneDrive, Teams, Copilot, notícias e widgets
   - [ ] Extensões de arquivo visíveis; "Finalizar tarefa" no clique direito da barra
   - [ ] Botão direito numa pasta mostra o menu clássico; Win+V abre o histórico; `sudo whoami` funciona no terminal; Num Lock aceso no login; Explorador sem "Recentes"
   - [ ] `powercfg /getactivescheme` mostra "Ultimate Performance"
   - [ ] No menu de energia não há "Sleep"; hibernação desligada
   - [ ] Configurações → Sistema → Para desenvolvedores: Modo de desenvolvedor ligado
   - [ ] Teclados: US e Português (ABNT2); formato de data e número brasileiro

   **Conferência automática:** no PowerShell do **seu PC** (Administrador), troque o DVD do XML pelo ISO do verificador:

   ```powershell
   Get-VMDvdDrive -VMName Teste-XML | Where-Object Path -like '*autounattend.iso' | Set-VMDvdDrive -Path "$env:USERPROFILE\Documents\Projetos\windows-clean\bancada\windows-11\verificar10.iso"
   ```

   Dentro da VM, abra o PowerShell como Administrador e rode:

   ```powershell
   powershell.exe -ExecutionPolicy Bypass -File "$((Get-Volume -FileSystemLabel VERIFICAR).DriveLetter):\Verificar.ps1"
   ```

   Tudo deve dar **OK**, menos "Placa de rede ajustada", "DNS do Google IPv4 + IPv6" e "DNS criptografado - DoH", que só passam depois dos downloads. Depois dos downloads, "Tarefa PosFormatacao registrada" passa a dar FALHOU, e isso é bom: o script terminou e apagou a própria tarefa. Na VM não existem USB nem placa de rede física de verdade, então essas duas conferências passam sem testar nada; no PC real elas valem. "Recursos do WSL desligados" só dá FALHOU se você já usou o atalho do WSL. Se aparecer a linha "VBS base ativo pelo hipervisor (WSL2)", é só informativa: o que importa é a Integridade da Memória e o Credential Guard estarem desligados.
9. **"Ligue o cabo".** No PowerShell do **seu PC** (Administrador), rode:

   ```powershell
   Connect-VMNetworkAdapter -VMName Teste-XML -SwitchName 'Default Switch'
   ```

   Dentro da VM, acompanhe o log:

   ```powershell
   Get-Content C:\ProgramData\PosFormatacao\PosInternet.log -Wait
   ```

10. **Quando terminar:**
    1. Reinicie a VM.
    2. Confira quais apps do Office vieram no Menu Iniciar (Word, Excel, PowerPoint...) e se o OneDrive voltou.
    3. (Opcional) Teste o atalho "Instalar WSL + Ubuntu": clique, reinicie, clique de novo e confira que `wsl -l -v` lista o Ubuntu.
    4. Confira que `Get-ScheduledTask PosFormatacao` dá erro (a tarefa se removeu) e que os atalhos "Instalar Português (Brasil)" e "Instalar WSL + Ubuntu" estão na área de trabalho.

**Se algo falhar,** me mande o conteúdo do `PosInternet.log` e dos `C:\Windows\Setup\Scripts\*.log`.

**Limpeza depois do teste** (ou antes de recriar a VM com um XML novo)

```powershell
Stop-VM -Name Teste-XML -TurnOff -Force -ErrorAction SilentlyContinue
```

```powershell
Remove-VM -Name Teste-XML -Force
```

```powershell
Remove-Item "$env:PUBLIC\Documents\Hyper-V\Teste-XML" -Recurse -Force
```

O Hyper-V pode ficar ativo, já que o PC vai ser formatado de qualquer jeito.

## 7. Variante para PC sem TPM 2.0 / Secure Boot

Para um PC que o instalador do Windows 11 recusa (sem TPM 2.0, sem Secure Boot, processador fora da lista ou menos de 4 GB de RAM), use a variante sem requisitos. **Hoje ela está fora de uso** (guardada em `9-legado\xmls-fora-de-uso`, sem o atalho de ativação e sem as revisões futuras).

**O que muda:** só a checagem de requisitos. Na fase de instalação, o XML grava três chaves (`HKLM\SYSTEM\Setup\LabConfig`: `BypassTPMCheck`, `BypassSecureBootCheck` e `BypassRAMCheck`), e o instalador deixa de bloquear. É uma opção do próprio gerador (Bypass Windows 11 requirements check). Todo o resto é idêntico ao XML principal: debloat, latência, DNS com DoH, `sudo`, rotina pós-internet, atalhos opcionais e verificador.

**Como usar:** igual ao passo a passo da seção 5, com duas diferenças:

1. Copie `autounattend-dev-games-sem-requisitos.xml` (de `9-legado\xmls-fora-de-uso`) para a raiz do pendrive e **renomeie para `autounattend.xml`**. Deve haver só um XML na raiz.
2. Na BIOS, ligue o fTPM (AMD) ou PTT (Intel) e o Secure Boot **se existirem**. A variante funciona com eles ligados ou desligados, e ligados é melhor (veja os limites abaixo).

**Limites:**

- **Só funciona dando boot pelo pendrive.** Se você rodar o `setup.exe` de dentro de outro Windows (atualização), a fase de instalação não roda e a checagem volta.
- **Processador muito antigo não roda o Windows 11 de jeito nenhum.** Desde a versão 24H2 o Windows exige as instruções SSE4.2 e POPCNT. Intel antes do Core i de 1ª geração (2008) e AMD antes do FX (2011) não têm; nesse caso o Windows 11 nem inicia, com ou sem o bypass.
- **Atualizações:** a Microsoft não garante atualizações em hardware fora dos requisitos. Na prática as atualizações mensais chegam, mas a troca de versão anual (ex.: 25H2 → 26H2) pode não ser oferecida pelo Windows Update. Nesse caso, reinstale com o pendrive e esta variante. As Configurações podem mostrar o aviso "Requisitos do sistema não atendidos"; é só um aviso.
- **Anti-cheat:** alguns jogos exigem TPM 2.0 e/ou Secure Boot ligados (ex.: Valorant, Battlefield 6 e Call of Duty recentes). Sem eles, esses jogos não abrem, e o bypass não resolve.

**Teste em VM sem TPM e sem Secure Boot** (simula o PC antigo). Faça a limpeza da seção 6 e crie a VM com `-SemRequisitos`:

```powershell
powershell.exe -ExecutionPolicy Bypass -File "$env:USERPROFILE\Documents\Projetos\windows-clean\bancada\windows-11\CriarVM-Teste.ps1" -IsoWindows "$env:USERPROFILE\Downloads\Windows11_Client_x64_en-us_26300_9457.iso" -Xml "$env:USERPROFILE\Documents\Projetos\windows-clean\bancada\windows-11\autounattend-sem-requisitos.xml" -SemRequisitos
```

Siga o `Roteiro-Teste-Final.md` a partir da Fase 1. O resultado esperado é o mesmo do XML principal: o instalador não deve mostrar "This PC can't run Windows 11".
