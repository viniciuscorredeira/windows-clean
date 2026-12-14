# Especificação Funcional e Relatório de Validação

**Arquivo de resposta de instalação automática do Windows 11 Pro: perfil Desenvolvimento + Jogos**

| Campo | Valor |
|---|---|
| Documento | QA-AUTOUNATTEND-001 |
| Artefato | `autounattend-oficial.xml` (até 10/12/2026: `autounattend-dev-games-com-atalho-windows-office.xml`) |
| Tamanho | 542.589 bytes |
| SHA-256 | `B31CD506496377C55C32B93514B0647FCF16077CC2EEA7F297AFA8C7609055B4` |
| Plataforma | Windows 11 Pro, x64, UEFI com TPM 2.0 e Secure Boot |
| Mídia validada | ISO oficial em inglês (EUA), build 26300 |
| Data | 10/12/2026 |
| Elaborado por | Equipe de Qualidade |
| Situação | **Aprovado para uso** (revisão 9 aprovada em VM em 10/12/2026; revisão 10, troca para o uBlock Origin Lite, com teste em VM pendente: L-12) |

---

## Sumário

1. [Objetivo](#1-objetivo)
2. [Escopo e premissas](#2-escopo-e-premissas)
3. [Componentes entregues](#3-componentes-entregues)
4. [Legenda de validação](#4-legenda-de-validação)
5. [Funcionalidades](#5-funcionalidades)
6. [Itens excluídos intencionalmente](#6-itens-excluídos-intencionalmente)
7. [Riscos conhecidos e mitigação](#7-riscos-conhecidos-e-mitigação)
8. [Evidências de validação](#8-evidências-de-validação)
9. [Limitações e pendências](#9-limitações-e-pendências)
10. [Histórico de revisões](#10-histórico-de-revisões)
11. [Apêndice A: variante sem requisitos](#apêndice-a-variante-sem-requisitos-fora-de-uso)

---

## 1. Objetivo

Este documento lista todas as funcionalidades do arquivo `autounattend-oficial.xml` e registra a validação de cada uma. O arquivo instala e configura o Windows 11 Pro sem intervenção para um PC de uso pessoal, voltado a programação e jogos. Ele prioriza baixa latência, pouca coisa rodando em segundo plano e privacidade.

## 2. Escopo e premissas

**Dentro do escopo:** tudo o que o arquivo aplica, desde a instalação até o fim do script pós-internet, além dos dois instaladores opcionais que ele deixa prontos.

**Fora do escopo:** drivers de vídeo e de chipset, configuração do monitor e ajustes no aplicativo do fabricante da placa de vídeo. Esses passos ficam documentados como manuais no `Guia-Formatacao.md`.

**Premissas de uso:**

| Nº | Premissa |
|---|---|
| P-01 | A mídia de instalação é a ISO oficial da Microsoft em **inglês (EUA)**. |
| P-02 | O arquivo é copiado para a raiz do pendrive com o nome `autounattend.xml`. |
| P-03 | O **cabo de rede fica desconectado** até a área de trabalho aparecer. |
| P-04 | A escolha do disco de destino é **manual**, para o instalador não apagar outro disco por engano. |
| P-05 | O usuário escolhe o nome do computador e o nome da conta durante a instalação, com a senha em branco. |

## 3. Componentes entregues

| Componente | Função |
|---|---|
| `autounattend-oficial.xml` | Arquivo de resposta oficial (o único em `1-pendrive`): 7 fases do Windows Setup e 26 arquivos embutidos (inclui o papel de parede e os 3 scripts do pacote A). É a base gerada pelo `build.ps1` (`4-gerador\base\base-gerada.xml`, 541.483 bytes, SHA-256 `EE67DD628FD904B62DB40C9A2EBE4BBE641843461310F7F9BC12644DE271BC61`) mais o atalho "Ativar o Windows + Office" (baixa e executa get.activated.win após confirmação S/N; não validado). |
| `PosInternet.ps1` (embutido) | Rotina pós-internet: espera a rede, instala os runtimes e o Office e aplica os ajustes de rede. Roda escondida, como tarefa agendada. |
| `Progresso.ps1` (embutido) | Painel "Configurando seu PC": mostra o andamento da rotina pós-internet. Só lê o estado, então fechá-lo não interrompe nada. |
| `InstalarPortugues.ps1` (gerado) | Instalador opcional do pacote de idioma Português (Brasil). |
| `InstalarWSL.ps1` (gerado) | Instalador opcional do WSL2 + Ubuntu. |
| `Verificar.ps1` | Ferramenta de conferência pós-instalação: 88 verificações (78 até a revisão 5, e não 77 como estava escrito; +4 da revisão 6; +1 da revisão 7; +2 da revisão 8; +3 da revisão 9) (17 delas para opções do gerador; a do papel de parede entrou em 09/12 e as 7 do pacote A em 10/12). |
| `autounattend-dev-games-sem-requisitos.xml` | Variante para PC sem TPM 2.0 / Secure Boot (Apêndice A). **Fora de uso desde 10/12/2026**, guardada em `9-legado\xmls-fora-de-uso`. |
| `CriarVM-Teste.ps1` | Cria a máquina virtual Hyper-V usada nos testes. Com `-SemRequisitos`, cria a VM sem TPM e sem Secure Boot. |
| `Guia-Formatacao.md` | Procedimento de uso, riscos e ajustes manuais. |
| `Roteiro-Teste-Final.md` | Roteiro do teste final em VM, item por item. |

## 4. Legenda de validação

| Código | Significado |
|---|---|
| **VM-A** | Conferido automaticamente pelo `Verificar.ps1` numa instalação completa em VM. |
| **VM-I** | Conferido por inspeção (visual ou por comando) numa instalação completa em VM. |
| **SIM** | Conferido por testes simulados do script, com as ações externas substituídas por simulações. |
| **XML** | Presente no arquivo e conferido na revisão estática (opção nativa do gerador schneegans.de ou comando dos scripts), sem medição individual do efeito. |

---

## 5. Funcionalidades

### 5.1 Instalação e configuração inicial

| ID | Funcionalidade | Descrição | Fase | Validação |
|---|---|---|---|---|
| F-001 | Instalação sem intervenção | Responde sozinho às telas do instalador: idioma, edição, licença e tipo de instalação. | windowsPE | VM-I |
| F-002 | Escolha manual do disco | O instalador para na tela de partições para o usuário escolher o disco. | windowsPE | VM-I |
| F-003 | Edição Pro com chave genérica | Usa a chave pública de instalação do Windows 11 Pro. A ativação acontece pela licença digital do hardware. | windowsPE | VM-I |
| F-004 | Nome do computador na instalação | Pede o nome do PC durante a instalação. | specialize | VM-I |
| F-005 | Opção "Não tenho internet" | Libera a configuração inicial sem conexão (BypassNRO), como rede de segurança. | specialize | XML |
| F-006 | Configuração inicial sem rede Wi-Fi | Pula a tela de Wi-Fi. | oobeSystem | XML |
| F-007 | Privacidade da configuração inicial | Todas as opções de privacidade da tela "Express settings" vêm desligadas. | oobeSystem | XML |
| F-008 | Sem telas de conta online | Esconde as telas de conta Microsoft. | oobeSystem | VM-I |

### 5.2 Conta de usuário

| ID | Funcionalidade | Descrição | Fase | Validação |
|---|---|---|---|---|
| F-010 | Conta local criada na tela do Windows | A própria tela "Who's going to use this device?" pede o nome da conta. Não existe conta fixa no XML. | oobeSystem | VM-I |
| F-011 | Conta administradora | A conta criada fica no grupo Administradores. | oobeSystem | VM-A |
| F-012 | Senha opcional | A senha pode ficar em branco. Nenhum script depende do nome nem da senha da conta. | oobeSystem | VM-I |
| F-013 | Senha sem expiração | Desliga a expiração de senha das contas locais. | specialize | XML |

### 5.3 Idioma, região e teclado

| ID | Funcionalidade | Descrição | Fase | Validação |
|---|---|---|---|---|
| F-020 | Windows em inglês (EUA) | Idioma de exibição en-US, igual ao da mídia. | windowsPE | VM-I |
| F-021 | Formato regional brasileiro | Data dd/mm/aaaa, vírgula decimal e R$ (`Set-Culture pt-BR` no primeiro logon do usuário). | Logon do usuário | VM-A |
| F-022 | Teclados US + ABNT2 | Dois layouts: US primeiro e Português (Brasil ABNT2) em segundo. | windowsPE | VM-A |
| F-023 | Localização Brasil | Região geográfica definida como Brasil. | oobeSystem | VM-A |
| F-024 | Fuso horário de Brasília | E. South America Standard Time. | specialize | VM-A |
| F-025 | Num Lock ligado | Ligado desde a tela de login. Caps Lock e Scroll Lock começam desligados. | specialize | VM-A |

### 5.4 Interface e aparência

| ID | Funcionalidade | Descrição | Fase | Validação |
|---|---|---|---|---|
| F-030 | Tema escuro | Sistema e aplicativos no modo escuro, com cor de destaque azul (#0078D4). | Primeiro logon | VM-A |
| F-031 | Barra de tarefas à esquerda | Ícones alinhados à esquerda. | Criação do usuário | VM-A |
| F-032 | Pesquisa oculta | Remove a caixa de pesquisa da barra. | Criação do usuário | VM-A |
| F-033 | Sem Visão de Tarefas | Remove o botão Task View da barra. | Criação do usuário | VM-A |
| F-034 | Sem widgets | Desliga o painel de widgets, inclusive na tela de bloqueio. | specialize | VM-A |
| F-035 | Ícones fixados | Barra com apenas o Explorador e o Edge. Garantia extra: a rotina pós-internet destrava o layout se ele ficar preso. | specialize / pós-internet | SIM |
| F-036 | Menu Iniciar vazio | Sem atalhos fixados de fábrica. | specialize | VM-I |
| F-037 | "Finalizar tarefa" na barra | Botão direito em um app da barra oferece "Finalizar tarefa". | Criação do usuário | VM-A |
| F-038 | Extensões de arquivo visíveis | Mostra `.exe`, `.txt` etc. | Criação do usuário | VM-A |
| F-039 | Arquivos ocultos visíveis | Mostra arquivos ocultos. Os arquivos protegidos do sistema continuam ocultos. | Criação do usuário | VM-A |
| F-040 | Efeitos visuais enxutos | Só ficam a sombra nos ícones, as miniaturas, o retângulo de seleção translúcido, mostrar o conteúdo ao arrastar e a suavização de fontes. | Primeiro logon | XML |
| F-041 | Sons do sistema desligados | Esquema de sons "Sem sons". | Criação do usuário | XML |
| F-042 | Sem ícone do Edge na área de trabalho | Remove o atalho criado pelo Edge. | specialize | VM-I |
| F-043 | Atalhos ao lado do botão Ligar | O Menu Iniciar mostra os botões **Explorador de Arquivos** e **Configurações** ao lado do botão de energia. | Primeiro logon | VM-I |
| F-044 | Papel de parede padrão | Imagem "Kame House" (JPG 1536×864, 265.407 bytes, origem `4-gerador\assets\PapelDeParede.jpg`) embutida no XML em base64. É gravada em `C:\Windows\Setup\Scripts\Wallpaper` na fase specialize e aplicada a cada conta no primeiro logon. Não depende de internet nem de arquivo no pendrive. | specialize / Primeiro logon | VM-A ² |

² O site do gerador só aceita a configuração pela URL (GET) e recusa a imagem inteira (HTTP 414). O `build.ps1` pede o XML com um marcador no lugar da imagem e troca o marcador pela imagem em base64 depois do download. Fora esse script, o arquivo é idêntico ao do gerador; o comentário com a URL, no topo do XML, mantém o marcador.

### 5.5 Produtividade e desenvolvimento

| ID | Funcionalidade | Descrição | Fase | Validação |
|---|---|---|---|---|
| F-050 | Modo de desenvolvedor | Libera o sideload de apps e os recursos de desenvolvedor. | specialize | VM-A |
| F-051 | Caminhos longos | Libera caminhos com mais de 260 caracteres (útil para `node_modules`). | specialize | VM-A |
| F-052 | Scripts PowerShell liberados | Política de execução RemoteSigned. | specialize | VM-A |
| F-053 | `sudo` do Windows | Ligado no modo "na mesma janela" (inline). | specialize | VM-A |
| F-054 | Menu de contexto clássico | Botão direito sem "Mostrar mais opções". | Criação do usuário | VM-A |
| F-055 | Explorador abre em "Este Computador" | Em vez de "Início". | Criação do usuário | VM-A |
| F-056 | Repetição de tecla rápida | A espera antes de repetir uma tecla segurada cai para o mínimo (~0,25 s). | Criação do usuário | VM-A |
| F-057 | Histórico da área de transferência | Win+V ligado, sem sincronizar com a nuvem. | Criação do usuário | VM-A |
| F-058 | Sem itens recentes | Sem arquivos recentes nem pastas frequentes no Explorador e no Menu Iniciar. | Criação do usuário | VM-A |
| F-059 | Menu Iniciar sem dicas | Sem recomendações e sem avisos da conta Microsoft. | Criação do usuário | VM-A |
| F-060 | Alt+Tab só com janelas | Abas do navegador não aparecem no Alt+Tab. | Criação do usuário | VM-A |
| F-061 | Áreas de trabalho virtuais integradas | A barra e o Alt+Tab mostram as janelas de todas as áreas de trabalho. | Criação do usuário | VM-A |
| F-062 | Snap sem sugestões | Desliga os layouts e sugestões do Snap e os grupos de abas. O encaixe de janelas continua funcionando. | Criação do usuário | VM-A |
| F-063 | Sacudir janela desligado | Sacudir uma janela não minimiza as outras. | Criação do usuário | VM-A |
| F-064 | Sem último acesso no NTFS | O disco deixa de gravar a data do último acesso a cada leitura. | specialize | VM-A |
### 5.6 Desempenho e latência (jogos)

| ID | Funcionalidade | Descrição | Fase | Validação |
|---|---|---|---|---|
| F-070 | Agendamento de GPU por hardware (HAGS) | Ligado. | specialize | VM-A |
| F-071 | Modo de Jogo | Ligado. | Criação do usuário | VM-A |
| F-072 | Otimização de jogos em janela | Modelo de apresentação moderno em jogos DirectX 10/11 em janela. | Criação do usuário | VM-A |
| F-073 | VRR em jogos em janela | Taxa de atualização variável também em janela. | Criação do usuário | VM-A |
| F-074 | Gravação de jogos (Game DVR) desligada | Por política e por usuário. | specialize / Criação do usuário | VM-A |
| F-075 | Game Bar não abre pelo controle | O botão Xbox não abre a Game Bar. | Criação do usuário | VM-A |
| F-076 | View + Menu sem função de Guide | Apertar os dois botões juntos não abre overlay nos apps. | Criação do usuário | VM-A |
| F-077 | Integridade da Memória e Credential Guard desligados | Desliga a segurança baseada em virtualização e a integridade de código protegida por hipervisor. | specialize | VM-A |
| F-078 | Precisão do ponteiro desligada | Mouse sem aceleração (movimento 1:1). | Criação do usuário | VM-A |
| F-079 | Teclas de Aderência desligadas | Inclusive o atalho de apertar Shift 5 vezes. | Criação do usuário | VM-A |
| F-080 | Atalhos de acessibilidade desligados | Segurar o Shift direito por 8 s (Teclas de Filtragem) ou o Num Lock por 5 s (Teclas de Alternância) não abre janela no meio do jogo. | Criação do usuário | VM-A |
| F-081 | Apps de inicialização sem atraso | Remove a espera artificial antes de abrir os apps de inicialização. | Criação do usuário | VM-A |
| F-082 | Sem Inicialização Rápida | Desligar desliga de verdade, sem hibernação híbrida. | specialize | VM-A |
| F-083 | Volume não abaixa em chamadas | O Windows não reduz o som do jogo quando detecta uma chamada. | Criação do usuário | VM-A |
| F-084 | Notificações desligadas | Sem pop-ups de notificação. | Criação do usuário | VM-A |
| F-085 | Sem aceleração de inicialização do Edge | O Edge não fica pré-carregado em segundo plano. | specialize | VM-A |
### 5.7 Energia

| ID | Funcionalidade | Descrição | Fase | Validação |
|---|---|---|---|---|
| F-090 | Plano "Desempenho Máximo" | O plano Ultimate Performance é criado e ativado. | Primeiro logon | VM-A |
| F-091 | Hibernação desligada | Desliga a hibernação e apaga o `hiberfil.sys`. | Primeiro logon | VM-A |
| F-092 | PC nunca suspende | A suspensão fica desligada. O monitor apaga após 10 min. | Primeiro logon | VM-I |
| F-093 | Botões de energia | O botão de energia desliga o PC e o botão de suspensão não faz nada, em todos os planos. | Primeiro logon | XML |
| F-094 | Menu de energia enxuto | Sem "Suspender" e sem "Bloquear" no menu de energia. | Primeiro logon | VM-A |
| F-095 | USB sem suspensão seletiva | Mouse e teclado não entram em economia entre um uso e outro. | Primeiro logon | VM-A |
| F-096 | USB 3 sem economia de link (LPM) | Ajuste oculto do plano, aplicado direto. | Primeiro logon | VM-A |
| F-097 | PCIe sem economia de link (ASPM) | Placa de vídeo, SSD e rede sem acordar o link. | Primeiro logon | VM-A |
| F-098 | USB/HID sempre ligados | Desmarca "Permitir que o computador desligue este dispositivo" em todos os dispositivos USB e HID. | Primeiro logon | VM-A |

### 5.8 Rede e DNS

| ID | Funcionalidade | Descrição | Fase | Validação |
|---|---|---|---|---|
| F-100 | DNS do Google | 8.8.8.8 / 8.8.4.4 e 2001:4860:4860::8888 / ::8844 em todas as placas físicas. | Pós-internet | VM-A |
| F-101 | DNS criptografado (DoH) | DNS over HTTPS automático para os 4 endereços, sem voltar para DNS comum. Na VM houve conexão HTTPS real com 8.8.8.8. | Pós-internet | VM-A |
| F-102 | Placa de rede sem economia de energia | EEE, Advanced EEE, Green Ethernet, Power Saving Mode e Gigabit Lite desligados, quando a placa tem essas opções. | Pós-internet | VM-A ¹ |
| F-103 | Moderação de interrupção desligada | A placa avisa o processador a cada pacote. | Pós-internet | VM-A ¹ |
| F-104 | Flow Control desligado | A placa não pausa o envio quando o roteador pede. | Pós-internet | VM-A ¹ |
| F-105 | Windows Update sem P2P | Não envia nem recebe atualizações de outros PCs. | specialize | VM-A |

¹ A placa virtual do Hyper-V não tem essas opções, então na VM a verificação passa sem testar nada. A lógica foi conferida por simulação (SIM) e as opções foram confirmadas numa placa de rede física, só por leitura.

### 5.9 Privacidade e políticas de grupo

São 24 políticas aplicadas (26 até a revisão 5; F-184 tirou 2 sem efeito no Pro) como registro na instalação e conferidas nos modelos oficiais do Windows (ADMX). Validação: **VM-A**, numa única verificação que confere os 24 valores.

| ID | Política | Efeito |
|---|---|---|
| F-110 | Telemetria | Só os dados obrigatórios (mínimo permitido na edição Pro). |
| F-111 | ~~Conteúdo da nuvem~~ | **Removida na revisão 6 (F-184):** as 2 políticas só valem no Enterprise/Education. |
| F-112 | Fala | Sem atualização automática do modelo de fala. |
| F-113 | Compatibilidade de apps | Sem telemetria de apps, sem coletor de inventário e sem o Assistente de Compatibilidade de Programas. |
| F-114 | Explorador | Sem itens recentes vindos da conta na nuvem. |
| F-115 | Localizar Meu Dispositivo | Desligado. |
| F-116 | Pesquisa | Sem pesquisa na nuvem, sem localização, sem destaques da pesquisa, sem Cortana e sem detecção automática de idioma. |
| F-117 | Relatório de Erros | Desligado, inclusive o log. |
| F-118 | Sincronização de configurações | Desligada, sem o usuário poder religar. |
| F-119 | Widgets | Desligados no painel e na tela de bloqueio. |
| F-120 | Documentos recentes | Sem histórico. |
| F-121 | ID de anúncio | Desligado. |
| F-122 | Atividades | Sem feed, sem publicação e sem envio de atividades. |
| F-123 | Área de transferência entre dispositivos | Desligada. O histórico local (Win+V) continua. |

Outras opções de privacidade do gerador. Validação: **VM-A** para F-124, F-126 e F-127; **XML** para F-125.

| ID | Funcionalidade | Descrição |
|---|---|---|
| F-124 | Sem resultados do Bing | A pesquisa do Menu Iniciar não busca na web. |
| F-125 | Sem sugestões de apps | Sem apps sugeridos e sem instalação silenciosa de "apps recomendados". |
| F-126 | Sem tela de boas-vindas do Edge | O Edge não abre o assistente de primeira execução. |
| F-127 | Sem software injetado pelo firmware | Bloqueia a tabela WPBT, que permite ao fabricante instalar programas a partir da BIOS. |

### 5.10 Windows Update e manutenção

| ID | Funcionalidade | Descrição | Fase | Validação |
|---|---|---|---|---|
| F-130 | Atualizações automáticas | Baixam e instalam sozinhas (comportamento padrão mantido). | specialize | VM-A |
| F-131 | Sem reinício automático com usuário logado | O Windows Update não reinicia o PC enquanto alguém está usando. O horário ativo é ajustado automaticamente. | specialize | VM-A |
| F-132 | Sem criptografia automática do disco | O BitLocker automático (Device Encryption) não é ativado. | specialize | VM-A |
| F-133 | Restauração do Sistema desligada | Não reserva espaço para pontos de restauração. | specialize | VM-A |
### 5.11 Remoção de aplicativos e componentes

Validação: **VM-A** (apps removidos, OneDrive removido, componentes antigos removidos).

| ID | Categoria | Itens removidos |
|---|---|---|
| F-140 | Microsoft / produtividade | Copilot, Recall, Office Hub (Microsoft 365), Outlook (novo), Correio e Calendário, To Do, Teams, Skype, Pessoas, Power Automate, OneDrive. |
| F-141 | Mídia e entretenimento | Clipchamp, Filmes e TV, Paciência (Solitaire), Notícias, Clima, Mapas. |
| F-142 | Jogos e Xbox | Aplicativos Xbox e Game Assist. |
| F-143 | Sistema e suporte | Microsoft Store, Cortana, pesquisa do Bing, Dev Home, Family, Hub de Comentários, Obter Ajuda, Introdução, Carteira, Vincular ao Celular, Realidade Misturada, Visualizador 3D, Paint 3D. |
| F-144 | Componentes antigos | Quick Assist, Gravador de Passos, WordPad, Painel de Entrada de Matemática, PowerShell ISE, Windows Media Player clássico, reconhecimento de escrita à mão, PowerShell 2.0. |

**Mantidos de propósito:** Windows Hello, Recursos de Mídia, cliente OpenSSH, Ferramenta de Captura, Terminal, Bloco de Notas, Calculadora, Fotos, Paint, Media Player novo, PowerShell 5.1 e Edge.

### 5.12 Rotina pós-internet automática

| ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|
| F-150 | Execução escondida e resiliente | Tarefa agendada no logon, com privilégio elevado e sem limite de tempo. Roda sem janela, então nada é interrompido por engano. | VM-I |
| F-151 | Espera pela internet | Confere a conexão a cada 10 s pelo teste oficial da Microsoft (msftconnecttest). | VM-I |
| F-152 | Painel "Configurando seu PC" | Mostra a barra geral, o % de cada download, um cronômetro nas etapas sem porcentagem e o resumo final com a opção **[R] Reiniciar**. Atalho "Progresso da instalação" para reabrir. | VM-I |
| F-153 | Visual C++ e DirectX | Visual C++ 2008, 2010, 2012, 2013 e 2015–2022, x86 e x64 (10 pacotes), mais o DirectX (runtime legado). | VM-I |
| F-154 | Microsoft Office básico | `O365AppsBasicRetail`, pt-BR, x64, pelo instalador oficial da Microsoft. | VM-I |
| F-155 | Verificação de assinatura | Cada instalador baixado só roda com assinatura digital válida de "Microsoft Corporation". | SIM |
| F-156 | Novas tentativas | Uma etapa que falha é tentada de novo no logon seguinte, até 3 vezes. Depois disso, é registrada como falha. | SIM |
| F-157 | Limites de tempo | O instalador do Office tem 2 h e o Click-to-Run tem mais 30 min para terminar. | SIM |
| F-158 | Autolimpeza | Quando tudo dá certo, apaga os downloads, o atalho do painel e a própria tarefa agendada. | VM-A |
| F-159 | Log completo | `C:\ProgramData\PosFormatacao\PosInternet.log`. | VM-I |

### 5.13 Instaladores opcionais

Os dois atalhos aparecem na área de trabalho uma única vez. Se o usuário apagar um deles, ele não é recriado.

| ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|
| F-160 | Atalho "Instalar Português (Brasil)" | Instala o pacote de idioma pelo Windows Update sem trocar o idioma de exibição e restaura a lista de teclados. No fim, explica como trocar o idioma e apaga o próprio atalho. | VM-A (presença), SIM (lógica) |
| F-161 | Atalho "Instalar WSL + Ubuntu" | **1º clique:** liga o Subsistema para Linux e a Plataforma de Máquina Virtual e oferece reiniciar. **2º clique:** instala o WSL2 + Ubuntu e apaga o atalho. | VM-I (fluxo completo) |
| F-162 | Contorno do limite do GitHub | Se o download direto receber "Forbidden (403)", tenta de novo pelo caminho da Microsoft. Se os dois falharem, orienta a esperar 1 hora. | SIM |
| F-163 | Recursos de virtualização desligados até o uso | Sem o hipervisor ligado enquanto o WSL não é instalado. | VM-A |

---

### 5.14 Pacote A: otimizações extras (revisão 5)

Ajustes de baixo risco escolhidos na pesquisa de 10/12/2026. Ficam em `3-fontes\Sistema-Extra.cmd` (specialize, SYSTEM), `3-fontes\UsuarioPadrao-Extra.cmd` (perfil padrão) e `3-fontes\PrimeiroLogon-Extra.ps1` (primeiro logon), mais 3 opções do gerador. Validação: **VM-A** (teste de 10/12/2026), pelas 7 verificações novas do `Verificar.ps1`.

| ID | Funcionalidade | Descrição |
|---|---|---|
| F-170 | Menos telemetria | Sem programa de experiência (CEIP), sem pedidos de feedback, sem nome do PC na telemetria, logs e dumps de diagnóstico limitados, sem telemetria do .NET CLI e do PowerShell. |
| F-171 | Sem coleta de escrita e voz | Sem personalização de digitação e tinta, sem coleta linguística, sem ativação de apps por voz, sem localização do sistema. **Efeito colateral:** o ditado por voz (Win+H) para de funcionar. |
| F-172 | IA travada | Recall e Click to Do bloqueados por política; Paint sem Cocreator, preenchimento generativo e criador de imagens; Bloco de Notas sem recursos de IA. |
| F-173 | Edge mais limpo | Sem barra lateral, assistente de compras, Rewards, recomendações, conteúdo da nova guia, campanha de navegador padrão e dados opcionais; sem rodar em segundo plano. Sem conteúdo personalizado e sugestões de terceiros; Office sem telemetria opcional. A tela "Vamos terminar de configurar seu PC" não aparece. |
| F-174 | Menos coisa em segundo plano | Serviços DiagTrack, dmwappushservice, MapsBroker e TrkWks desligados; tarefas agendadas de compatibilidade (Appraiser), CEIP, Autochk, Feedback, diagnóstico de disco e Mapas desligadas. Apps OneNote e OneSync removidos. |
| F-175 | Interface mais limpa | Menu Iniciar sem "Recomendado"; Explorador sem "Galeria" e sem anúncios do provedor de sincronização; submenus abrem em 100 ms (antes 400 ms); tela de bloqueio sem imagens rotativas com dicas. |
| F-176 | Segurança sem custo de desempenho | LSA protegido (modo auditável), lista de drivers vulneráveis bloqueados, Assistência Remota e LLMNR desligados, Defender com varredura em prioridade baixa e bloqueio de apps indesejados (PUA), 2 regras ASR (drivers vulneráveis, persistência via WMI). Sem login automático após atualização. **Risco:** programa antigo de RGB ou ventoinha com driver vulnerável pode ser bloqueado. |
| F-177 | Atualizações e diagnóstico | Windows Update também atualiza outros produtos Microsoft (.NET, Visual C++); tela azul mostra os parâmetros do erro e salva um minidump. |

### 5.15 Revisão 6: escolhas do pacote B

Escolhidas pelo usuário em 10/12/2026. Ficam em `3-fontes\Sistema-Extra.cmd` e no novo `3-fontes\CadaUsuario-Extra.ps1` (roda no primeiro logon de cada conta; também passou a levar o `Set-Culture` e a chave da Galeria, antes na consulta ao gerador). Validação: **VM-A** (teste de 10/12/2026, seção 8.6), pelas 4 verificações novas do `Verificar.ps1`.

| ID | Funcionalidade | Descrição |
|---|---|---|
| F-180 | NTFS sem nomes curtos 8.3 | `NtfsDisable8dot3NameCreation=1`: criar muitos arquivos (npm, builds) fica mais rápido. Instaladores muito antigos que dependem de nomes 8.3 podem falhar. |
| F-181 | Explorador sem detectar tipo de pasta | Todas as pastas abrem como "Itens gerais": pastas grandes abrem mais rápido; pastas de música e fotos perdem as colunas próprias. |
| F-182 | ssh-agent automático | O serviço `ssh-agent` do Windows inicia sozinho e a variável `GIT_SSH` aponta para `C:\Windows\System32\OpenSSH\ssh.exe`, então o Git usa o agente (`ssh-add` uma vez e não pede mais a senha da chave). |
| F-183 | Iniciar sem listas | Sem "Mais usados" e sem "Adicionados recentemente" no Menu Iniciar (políticas `ShowOrHideMostUsedApps=2` e `HideRecentlyAddedApps=1`). |
| F-184 | Limpeza de políticas sem efeito no Pro | Removidas `DisableSoftLanding` e `DisableConsumerAccountStateContent` (F-111), que só valem no Enterprise/Education. As outras 2 citadas na pesquisa (`DisableCloudOptimizedContent`, `DisableWindowsConsumerFeatures`) nunca estiveram no XML. As dicas continuam desligadas pelos valores por usuário do `ContentDeliveryManager`, gravados pelo gerador. |

### 5.16 Revisão 7: limpeza diária de temporários

Pedida pelo usuário em 10/12/2026. A lógica fica em `3-fontes\LimparTemp.ps1`; o `PrimeiroLogon-Extra.ps1` grava esse script em `C:\ProgramData\LimpezaTemp` (base64 trocado pelo `build.ps1` no lugar do marcador `LIMPAR_TEMP_BASE64`) e registra a tarefa. Validação: **VM-A** (teste de 10/12/2026, seção 8.7); lógica aprovada em teste com pasta simulada (13 casos, inclusive atalho de pasta apontando para fora do Temp e o limite de 7 dias); o `Verificar.ps1` tem 1 verificação nova.

| ID | Funcionalidade | Descrição |
|---|---|---|
| F-190 | Limpeza diária de temporários | Tarefa agendada **LimpezaTemporarios**: todo dia às **14:00**, como SYSTEM, prioridade baixa, limite de 30 min; se o PC estava desligado, roda assim que ligar. Apaga arquivos com **mais de 1 dia** de `C:\Windows\Temp` e do `AppData\Local\Temp` de cada conta; com **mais de 7 dias** de `C:\Windows\SoftwareDistribution\Download` (pulada no dia em que houver atualização esperando reiniciar); com **mais de 7 dias** do `AppData\Local\CrashDumps` e do `AppData\Local\Microsoft\Windows\INetCache` de cada conta e dos relatórios de erro (`ProgramData\Microsoft\Windows\WER\ReportArchive` e `ReportQueue`); com **mais de 30 dias** de `C:\Windows\LiveKernelReports` e `C:\Windows\Logs\CBS`; e as subpastas antigas que ficarem vazias. Limpa o cache do Delivery Optimization pelo comando oficial. **Fora de propósito:** Prefetch (acelera a abertura de programas; decisão do usuário), cache de shaders (evita travadas nos jogos), Minidump, Lixeira, Downloads e caches de navegador. Não entra em atalhos de pasta (junctions), arquivo em uso fica. Log das últimas 200 execuções em `C:\ProgramData\LimpezaTemp\Limpeza.log`. A pasta só aceita escrita de SYSTEM e Administradores. |

### 5.17 Revisão 8: correções pedidas pelo usuário

Pedidas pelo usuário em 10/12/2026 (valem também para o projeto do Windows 10). Validação: **VM-A** (teste de 10/12/2026, seção 8.8).

| ID | Funcionalidade | Descrição |
|---|---|---|
| F-191 | Janela do nome do computador em português | O `build.ps1` troca os textos do `GetComputerName.ps1` do gerador: título "Nome do computador", explicação de que é o nome DESTE COMPUTADOR e **não** o nome do usuário (a conta é criada na etapa seguinte), regras (até 15 caracteres, letras, números e hífen, sem espaços, não só números) e mensagem de nome inválido. Os acentos são montados com `[char]` na hora, porque o XML da base é ASCII. A validação do nome continua a do gerador. |
| F-192 | Atalho "Ativar" avisa se faltar o Office | Antes da confirmação S/N, o script do atalho confere se Word, Excel ou PowerPoint já estão em `Program Files\Microsoft Office\root\Office16`. Se não estiverem, avisa (em vermelho) que a ativação do Office só funciona depois que o painel terminar de instalar o Office e sugere responder N e voltar depois. Se o Office já estiver instalado, segue direto. Texto sem acentos, para não aparecer trocado. |
| F-193 | Edge com sugestões de pesquisa | Política **recomendada** `Edge\Recommended\SearchSuggestEnabled=1`: o Edge volta a sugerir pesquisas enquanto se digita na barra de endereços, e o usuário pode desligar nas configurações do Edge. Nenhuma política do XML desligava as sugestões de propósito (conferido na documentação da Microsoft das políticas usadas). |

### 5.18 Revisão 9: Edge otimizado

Pedida pelo usuário em 10/12/2026, a partir do arquivo `Edge-Otimizar.reg` que ele montou para o próprio Edge (vale também para o Windows 10). Cada política foi conferida na documentação da Microsoft. Fica no `3-fontes\Sistema-Extra.cmd`, no lugar das 11 políticas de Edge do pacote A (que continuam, agora dentro do bloco). Validação: **aprovada em VM** em 10/12/2026, no Windows 11 e no Windows 10 (o usuário testou: tudo funcionando, incluindo Google e as 2 extensões); os 80 comandos foram rodados numa chave de registro descartável (80 de 80 OK, JSON do Google lido de volta corretamente).

| ID | Funcionalidade | Descrição |
|---|---|---|
| F-200 | Edge sem IA | 16 políticas: sem barra lateral e Copilot (ícone, leitura da página, nova guia, Bing Chat), sem escrita com IA, modelo de IA local proibido e apagado, sem IA para sites, sem temas e histórico com IA, sem Remix, sem sugestão de agrupar abas, sem autopreenchimento por IA na nuvem e sem histórico na busca do Copilot. |
| F-201 | Google como buscador | `ManagedSearchEngines` com o Google como padrão e as sugestões do Google (o `&` da URL vai como `\u0026` no JSON, porque o cmd quebraria a linha). Mais a sugestão de pesquisa recomendada da F-193. **Fica fora** a `NewTabPageSearchBox=redirect`, que só vale com a política de buscador de PC de empresa. Confirmar no teste em VM (a documentação não cita restrição para `ManagedSearchEngines`). |
| F-202 | Edge leve e limpo | Desempenho (não roda escondido, não abre com o Windows, abas dormem em 5 min, abas de fundo gastam menos CPU, aceleração de hardware, vídeo automático limitado, sem barra de pesquisa na área de trabalho) e 35 políticas de recursos desnecessários (compras, Rewards, jogo do surf, Workspaces, tela dividida, Drop, compartilhar, pesquisa visual, mini menu, Office, Família, Acrobat, celular, nova guia sem conteúdo, atalhos e fundo, propagandas, dicas, boas-vindas e importação). |
| F-203 | Login de conta bloqueado | `BrowserSignin=0` e `ImplicitSignInEnabled=0` (decisão do usuário): as políticas valem sempre, porque perfis com conta Microsoft pessoal ignoram boa parte delas. Sem sincronização; favoritos vão por exportar/importar `.html`. |
| F-204 | Privacidade no Edge | Diagnóstico **desligado** (0, decisão do usuário; o `.reg` dele usava 1), sem telemetria de pesquisas e URLs, sem histórico na pesquisa do Windows, corretor local, só configurações da Microsoft (sem experimentos), páginas de erro sem serviço web, "Não rastrear" e prevenção de rastreamento Equilibrada. |
| F-205 | Extensões automáticas | `ExtensionInstallForcelist` com **uBlock Origin Lite** (`cimighlppcgcoapaliogpjjdehbnofhn`, desde a revisão 10) e **Fluent New Tab** (`hcohjkajcimobdddlnfnfhdfnbapondc`), da loja do Edge (o único lugar permitido em PC fora de domínio). A pessoa pode desligar, não desinstalar. **Revisão 10:** até a revisão 9 era o uBlock Origin clássico (`odfafepnkmbhccpbejgmiehpchacaeak`, formato antigo Manifest V2); a Microsoft encerrou esse formato no Edge doméstico em novembro de 2026 e o usuário confirmou que ele deixou de instalar (Windows 10, 14/12/2026), então foi trocado pelo uBlock Origin Lite (mesmo autor, Manifest V3). O PopUpOFF ficou de fora (só existe na loja do Chrome). |

Ficaram de fora: 3 políticas que não existem (`CommercialCopilotContextMenuEnabled`, `CopilotCoworkToolActionsEnabled`, `CopilotAddressBarSuggestionsEnabled`) e 6 obsoletas (`WebWidgetAllowed`, `EdgeWalletCheckoutEnabled`, `WalletDonationEnabled`, `AllowGamesMenu`, `MicrosoftOfficeMenuEnabled`, `PromotionalTabsEnabled`). Tudo é política obrigatória (travada nas configurações), por decisão do usuário, menos as sugestões de pesquisa.

## 6. Itens excluídos intencionalmente

| Item | Motivo da exclusão |
|---|---|
| HPET / dynamic tick, C-states, SystemResponsiveness=0, ajustes de MMCSS | Sem ganho mensurável nos Windows atuais; alguns pioram a latência. |
| Nagle, TcpAckFrequency, NetworkThrottlingIndex, desligar autotuning do TCP, "reservar 20% de banda" (QoS) | Placebo; os jogos usam UDP. Desligar o autotuning pode reduzir a velocidade. |
| Desligar mitigações de Spectre, fila do mouse/teclado, chaves FSE, desligar o MPO | Risco de segurança ou instabilidade, sem ganho comprovado. |
| Windows Update "avisar antes de baixar" | Deixaria atualizações de segurança paradas. |
| Desligar o Mecanismo de Compatibilidade e o SwitchBack | Quebra jogos antigos. |
| Negar apps em segundo plano | Quebra notificações e sincronização. |
| "Edge desinstalável" | Causa falhas no Windows Update. |
| Bloqueio de apps de dispositivo (PreventDeviceApps) | Impediria instaladores auxiliares de drivers (áudio, chipset). |
| Windows Update com banda limitada | Não escolhido pelo usuário. |
| Drivers fora do Windows Update e instalação de programas via winget | Não escolhidos pelo usuário. |

## 7. Riscos conhecidos e mitigação

| ID | Risco | Impacto | Mitigação |
|---|---|---|---|
| R-01 | Integridade da Memória e Credential Guard desligados | Menos proteção contra drivers maliciosos | Religar em Segurança do Windows → Isolamento de núcleo, se algum jogo ou anti-cheat exigir. |
| R-02 | DNS criptografado sem fallback | Sem internet em redes que bloqueiam DoH (empresas, hotéis, Wi-Fi com página de login) | Voltar o DNS para Automático (DHCP) nas configurações da placa. |
| R-03 | Placa de rede instalada depois da instalação | Não recebe o DNS do Google sozinha | Configurar manualmente em Configurações → Rede e Internet. |
| R-04 | Xbox removido | Jogos que exigem conta Xbox não fazem login | Reinstalar os componentes do Xbox, se precisar. |
| R-05 | Microsoft Store removida | Apps da Loja não podem ser instalados | Reinstalar a Loja, se precisar. O WSL tem um caminho alternativo. |
| R-06 | Limite da API do GitHub (60 consultas/hora por IP) | A instalação direta do WSL pode recusar o download | Contornado: o atalho tenta pela Microsoft e orienta a esperar 1 hora (F-162). |
| R-07 | Economia de energia desligada | Alguns watts a mais com o PC parado | Aceito para desktop. |
| R-08 | Office por conta | O Office só ativa com a conta que tem a licença | Entrar com a conta da licença. |
| R-09 | Reinício pelo Windows Update | Raro, mesmo com a política | Nenhuma; comportamento do Windows. |

## 8. Evidências de validação

### 8.1 Validação estática do arquivo

| Verificação | Resultado |
|---|---|
| XML bem formado, sem BOM, só ASCII | Aprovado |
| Arquivo idêntico ao do botão "Download" do gerador | Aprovado |
| 21 arquivos embutidos e scripts PowerShell sem erro de sintaxe | Aprovado |
| Scripts embutidos idênticos, byte a byte, aos testados | Aprovado |
| Valores de política conferidos nos ADMX oficiais do Windows | Aprovado |

### 8.2 Testes simulados

| Escopo | Cenários | Resultado |
|---|---|---|
| Rotina pós-internet | Tudo certo; Visual C++ falhando; assinatura falsa; Office falhando ou travado; barra de tarefas travada; placa de rede já ajustada; sem acesso ao hardware; erro de DNS; segundo logon com os atalhos opcionais apagados | Todos aprovados |
| Instalador do idioma | Sucesso; falha sem internet | Aprovados |
| Instalador do WSL | Recursos desligados; GitHub com 403; tudo falhando; Ubuntu já instalado | Aprovados |

### 8.3 Instalação completa em máquina virtual (07/12/2026)

**Ambiente:** Hyper-V geração 2, 4 vCPUs, 8 GB de RAM, TPM virtual, Secure Boot e virtualização aninhada.

| Etapa | Resultado |
|---|---|
| Instalação até a área de trabalho, com nome do PC e da conta escolhidos na hora | Aprovado |
| Verificador antes da internet | Aprovado (só as 2 verificações de DNS falharam, como esperado) |
| Rotina pós-internet: Visual C++/DirectX e Office | Aprovado |
| DNS do Google + DoH: conexão HTTPS real com 8.8.8.8, nomes resolvidos | Aprovado |
| Verificador final (52 verificações) | **Aprovado.** 51 OK; "Tarefa PosFormatacao registrada" falhou como esperado, porque a tarefa se apagou ao concluir (F-158). |
| Atalho "Instalar WSL + Ubuntu" (2 cliques e reinício) | Aprovado: Ubuntu listado em WSL 2, atalho removido |

### 8.4 Teste final em máquina virtual (07/12/2026)

Executado conforme o `Roteiro-Teste-Final.md` (QA-AUTOUNATTEND-002), com a VM recriada do zero, o artefato conferido pelo hash e o verificador com 69 verificações.

| Fase | Resultado |
|---|---|
| 0. Recriar a VM (hash do artefato conferido) | Aprovado |
| 1. Instalação | Aprovado |
| 2. Primeiro logon sem internet, incluindo os botões do Menu Iniciar (F-043) | Aprovado |
| 3. Internet e rotina pós-internet | Aprovado |
| 4. Verificação final (69 verificações) e prova do DNS criptografado | Aprovado |
| 5. Instaladores opcionais: WSL2 + Ubuntu e Português (Brasil) | Aprovado |

### 8.5 Teste do XML oficial em máquina virtual (10/12/2026)

Artefato: `autounattend-oficial.xml` (revisão 5, SHA-256 `33793FFB...2DB2D7`), em VM Hyper-V recriada do zero com o `CriarVM-Teste.ps1`, verificador `verificar5.iso` com 77 verificações.

| Fase | Resultado |
|---|---|
| 1. Instalação | Aprovado |
| 2. Primeiro logon sem internet | Aprovado: tudo OK menos os 2 itens de DNS, que só passam depois da internet (esperado). Papel de parede (F-044) e as 7 verificações do pacote A (F-170 a F-177) OK |
| 3. Internet e rotina pós-internet | Aprovado: o painel percebeu a rede e instalou sozinho |
| 4. Verificação final | Aprovado: tudo OK menos "Tarefa PosFormatacao registrada" (esperado: a tarefa se apaga ao concluir, F-158) |

Não exercitados neste teste: a prova de conexão do DoH na porta 443, as verificações manuais da fase 4, a fase 5 e o atalho "Ativar o Windows + Office" (de propósito: não foi clicado).

### 8.6 Teste da revisão 6 em máquina virtual (10/12/2026)

Artefato: `autounattend-oficial.xml` (revisão 6, SHA-256 `4C63CA15...B984C2DA`), em VM nova, com a `verificar6.iso` (82 verificações).

| Fase | Resultado |
|---|---|
| 1. Instalação | Aprovado |
| 2. Primeiro logon sem internet | Aprovado: tudo OK menos os 2 itens de DNS (esperado); as 4 verificações "Rev. 6" e as políticas (24 itens) OK |
| 3. Internet e rotina pós-internet | Aprovado |
| 4. Verificação final | Aprovado: 81 de 82 OK; só "Tarefa PosFormatacao registrada" falhou (esperado, F-158). DNS do Google e DoH OK |
| Extra: ssh-agent (F-182) | Aprovado: `ssh-keygen` + `ssh-add` respondeu "Identity added" (numa conta nova é preciso criar a pasta `.ssh` antes do `ssh-keygen`) |

### 8.7 Teste da revisão 7 em máquina virtual (10/12/2026)

Artefato: `autounattend-oficial.xml` (revisão 7, SHA-256 `4B3AA02E...2F75CC746`), em VM nova, com a `verificar7.iso` (83 verificações).

| Fase | Resultado |
|---|---|
| 1. Instalação | Aprovado |
| 2 a 4. Primeiro logon, internet e verificação final | Aprovado: tudo OK menos "Tarefa PosFormatacao registrada" (esperado, F-158); a verificação "Rev. 7" OK |
| Extra: limpeza diária (F-190) | Aprovado: o log `Limpeza.log` registrou 4 execuções sem erro. A VM foi instalada depois das 14:00 e a tarefa rodou sozinha ao ligar (recuperação do horário perdido). Numa execução, com atualização esperando reiniciar, pulou o `SoftwareDistribution\Download` e anotou o aviso. Noutra apagou 636 arquivos (29,1 MB). A execução manual (`Start-ScheduledTask`) também gravou o log. Nenhum arquivo em uso foi forçado. |

### 8.8 Teste da revisão 8 em máquina virtual (10/12/2026)

Artefato: `autounattend-oficial.xml` (revisão 8, SHA-256 `73027063...9733FFB4C`), com a `verificar8.iso` (85 verificações). Resultado relatado pelo usuário: tudo funcionando (janela do nome do computador em português, aviso do Office no atalho Ativar, sugestões de pesquisa no Edge e verificador).

## 9. Limitações e pendências

| ID | Item | Situação |
|---|---|---|
| L-01 | Atalho do idioma pt-BR | **Resolvido:** aprovado no teste final em VM (fase 5 do roteiro). |
| L-02 | Ajustes da placa de rede não são testáveis em VM | Aceito: lógica aprovada em simulação; opções confirmadas na placa real, só por leitura. |
| L-03 | Itens ainda marcados como **XML** (configuração inicial, efeitos visuais, sons, botões de energia, expiração de senha, sugestões de apps) | Conferidos no arquivo, sem medição individual do efeito. |
| L-04 | Ajustes que dependem do driver e do monitor | Fora do escopo; ficam como passos manuais no `Guia-Formatacao.md`. |
| L-06 | Papel de parede (F-044) | **Resolvido:** aprovado no teste em VM de 10/12/2026 (verificação "Papel de parede padrão" OK). |
| L-07 | Pacote A (F-170 a F-177) | **Resolvido:** aprovado no teste em VM de 10/12/2026 (as 7 verificações do pacote A OK). |
| L-08 | Revisão 6 (F-180 a F-184) | **Resolvido:** aprovado no teste em VM de 10/12/2026 (seção 8.6). |
| L-09 | Revisão 7: limpeza diária (F-190) | **Resolvido:** aprovado no teste em VM de 10/12/2026 (seção 8.7). |
| L-10 | Revisão 8 (F-191 a F-193) | **Resolvido:** aprovado no teste em VM de 10/12/2026 (seção 8.8). |
| L-11 | Revisão 9: Edge otimizado (F-200 a F-205) | **Resolvida em 10/12/2026:** testada pelo usuário em VM no Windows 11 e no Windows 10; tudo funcionando. |
| L-12 | Revisão 10: uBlock Origin Lite no lugar do uBlock Origin (F-205) | **Parcial:** validada no arquivo; em 14/12/2026 o mesmo valor de `ExtensionInstallForcelist` instalou o uBlock Origin Lite no Windows 10 real do usuário. Falta conferir numa VM do Windows 11 que ele aparece em `edge://extensions`. |
| L-05 | Variante sem requisitos (Apêndice A) | **Pendente:** validada só na revisão estática; falta a instalação em VM sem TPM e sem Secure Boot. |

## 10. Histórico de revisões

| Data | Mudança |
|---|---|
| 05/12/2026 | Versão base aprovada em VM: instalação sem intervenção, pós-internet (Visual C++/DirectX, Office, idioma, WSL) e painel de progresso. |
| 06/12/2026 | Otimizações de latência (USB, PCIe, placa de rede, atalhos de acessibilidade, Game Bar, VBS); conforto para programar; remoção de componentes antigos; 26 políticas de grupo; conta escolhida na instalação. |
| 06/12/2026 | View + Menu sem função de Guide; DNS do Google com DoH; moderação de interrupção e Flow Control desligados. |
| 06/12/2026 | Idioma pt-BR e WSL2 + Ubuntu viram atalhos opcionais; recursos de virtualização desligados até o uso. |
| 07/12/2026 | Validação completa em VM nova, com o atalho do WSL aprovado. Documento emitido. |
| 07/12/2026 | Revisão 1: botões Explorador e Configurações no Menu Iniciar (F-043). Hash e tamanho do artefato atualizados. |
| 07/12/2026 | Revisão 2: verificador ampliado para 69 verificações; teste final em VM aprovado em todas as fases; 17 itens passam de XML para validação em VM; L-01 resolvida. |
| 07/12/2026 | Revisão 3: variante `autounattend-dev-games-sem-requisitos.xml` para PC sem TPM 2.0 / Secure Boot (Apêndice A); `CriarVM-Teste.ps1` ganha a opção `-SemRequisitos`. O artefato principal não mudou. |
| 09/12/2026 | Revisão 4: papel de parede padrão embutido (F-044) nos dois artefatos; o `build.ps1` passa a trocar o marcador da imagem depois do download; verificador com 70 verificações. Hash e tamanho dos artefatos atualizados. Teste em VM pendente (L-06). |
| 10/12/2026 | Revisão 5: pacote A (F-170 a F-177) nos três XMLs. Os scripts extras ficam em `3-fontes` e entram no XML por linhas-marcador trocadas depois do download (a consulta ao gerador está perto do limite de 64 KB). Verificador com 77 verificações. Observação: 4 políticas antigas (DisableSoftLanding, DisableConsumerAccountStateContent da F-111, DisableCloudOptimizedContent, DisableWindowsConsumerFeatures) só valem no Enterprise/Education; ficam, sem efeito no Pro. Revisão anterior guardada em `9-legado\revisao-4`. Hash e tamanho dos artefatos atualizados. Teste em VM pendente (L-07). |
| 10/12/2026 | Consolidação: o com-atalho passa a ser o único XML de uso, renomeado para `autounattend-oficial.xml` (conteúdo idêntico). A base do build vai para `4-gerador\base\base-gerada.xml`; a variante sem requisitos fica fora de uso em `9-legado\xmls-fora-de-uso`. |
| 10/12/2026 | Teste do XML oficial em VM aprovado (seção 8.5): papel de parede e pacote A validados; L-06 e L-07 resolvidas. |
| 10/12/2026 | Revisão 6: escolhas do pacote B (F-180 a F-184); novo `3-fontes\CadaUsuario-Extra.ps1` (UserOnce por marcador, a consulta ao gerador caiu para 62.944 caracteres). Verificador com 82 verificações. Revisão 5 guardada em `9-legado\revisao-5`. Teste em VM pendente (L-08). |
| 10/12/2026 | Revisão 6 aprovada em VM (seção 8.6); L-08 resolvida. |
| 10/12/2026 | Revisão 7: limpeza diária de temporários às 14:00 (F-190), novo `3-fontes\LimparTemp.ps1`. Verificador com 83 verificações. Revisão 6 guardada em `9-legado\revisao-6`. Teste em VM pendente (L-09). |
| 10/12/2026 | Revisão 7 aprovada em VM (seção 8.7); L-09 resolvida. |
| 10/12/2026 | Revisão 8: janela do nome do computador em português (F-191), aviso de Office no atalho Ativar (F-192), sugestões de pesquisa do Edge (F-193). Verificador com 85 verificações. Revisão 7 guardada em `9-legado\revisao-7`. Teste em VM pendente (L-10). |
| 10/12/2026 | Revisão 8 aprovada em VM (seção 8.8); L-10 resolvida. |
| 10/12/2026 | Revisão 9: Edge otimizado (F-200 a F-205), a partir do `Edge-Otimizar.reg` do usuário: 76 políticas travadas, Google, sugestões recomendadas e 2 extensões automáticas. Verificador com 88 verificações. Revisão 8 guardada em `9-legado\revisao-8`. Teste em VM pendente (L-11). |
| 10/12/2026 | Revisão 9 aprovada em VM pelo usuário (Windows 11 e Windows 10); L-11 resolvida. |
| 14/12/2026 | Revisão 10: uBlock Origin Lite (`cimighlppcgcoapaliogpjjdehbnofhn`) no lugar do uBlock Origin, que deixou de instalar por ser Manifest V2 (F-205). Verificador com a checagem trocada (continua com 88). Revisão 9 guardada em `9-legado\revisao-9`. Teste em VM pendente (L-12). |

## Apêndice A: variante sem requisitos (fora de uso)

> Desde 10/12/2026 o único XML em uso é o `autounattend-oficial.xml`. Esta variante ficou guardada em `9-legado\xmls-fora-de-uso` (revisão 5, sem o atalho de ativação).

| Campo | Valor |
|---|---|
| Artefato | `autounattend-dev-games-sem-requisitos.xml` |
| Tamanho | 523.402 bytes |
| SHA-256 | `276D3ADC7DA2E08887E7984C640F636F2301352B8D33A9497BEE8EA2A573EEED` |
| Plataforma | Windows 11 Pro, x64, em PC sem TPM 2.0, sem Secure Boot ou com menos de 4 GB de RAM |
| Situação | **Validação estática aprovada; teste em VM pendente (L-05)** |

**Diferença para o artefato principal:** uma única opção do gerador, `BypassRequirementsCheck`. Ela acrescenta à fase windowsPE três comandos que gravam em `HKLM\SYSTEM\Setup\LabConfig` (registro do ambiente de instalação, que não passa para o Windows instalado):

| ID | Funcionalidade | Descrição | Fase | Validação |
|---|---|---|---|---|
| F-V01 | Pular a checagem de requisitos | `BypassTPMCheck`, `BypassSecureBootCheck` e `BypassRAMCheck` = 1. O instalador deixa de recusar o PC. | windowsPE | XML |

Todas as funcionalidades da seção 5 valem para a variante sem mudança. O `Verificar.ps1` é o mesmo; nenhuma das verificações depende de TPM ou Secure Boot.

**Validação estática:**

| Verificação | Resultado |
|---|---|
| Gerado pelo `4-gerador\build.ps1 -SemRequisitos`; a mesma execução sem a opção reproduz o artefato principal byte a byte | Aprovado |
| Comparação com o artefato principal: só a linha da consulta do gerador e o bloco de 3 comandos da fase windowsPE | Aprovado |
| XML bem formado, sem BOM, só ASCII | Aprovado |

**Riscos específicos:**

| ID | Risco | Impacto | Mitigação |
|---|---|---|---|
| R-10 | Hardware fora dos requisitos | A Microsoft não garante atualizações; a troca de versão anual pode não ser oferecida | Reinstalar com o pendrive e esta variante. |
| R-11 | Processador sem SSE4.2 e POPCNT | O Windows 11 (24H2 em diante) não inicia; o bypass não resolve | Nenhuma; o hardware não é compatível. |
| R-12 | Anti-cheat que exige TPM 2.0 ou Secure Boot | Alguns jogos não abrem | Ligar fTPM/PTT e Secure Boot na BIOS, se existirem. |
| R-13 | Atualização pelo `setup.exe` de dentro do Windows | A fase windowsPE não roda e a checagem volta | Instalar sempre dando boot pelo pendrive. |
