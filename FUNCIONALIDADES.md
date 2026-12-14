# ✨ Todas as funcionalidades do Windows Clean

Lista completa do que o `autounattend.xml` faz, nas duas versões. Cada item tem um código (**F-xxx**) que é o mesmo da especificação técnica de cada versão.

**Legenda:** ✅ incluído · 🔁 incluído com adaptação · ➖ não se aplica a esta versão

| Versão | Especificação técnica (com detalhes, riscos e evidências de teste) |
|---|---|
| 🪟 Windows 11 Pro | [windows-11/2-docs/Especificacao-Funcional.md](windows-11/2-docs/Especificacao-Funcional.md) |
| 🪟 Windows 10 Pro 22H2 | [windows-10/2-docs/Especificacao-Funcional.md](windows-10/2-docs/Especificacao-Funcional.md) |

## 📑 Sumário

1. [Instalação e configuração inicial](#1--instalação-e-configuração-inicial)
2. [Conta de usuário](#2--conta-de-usuário)
3. [Idioma, região e teclado](#3--idioma-região-e-teclado)
4. [Interface e aparência](#4--interface-e-aparência)
5. [Produtividade e programação](#5--produtividade-e-programação)
6. [Desempenho e latência (jogos)](#6--desempenho-e-latência-jogos)
7. [Energia](#7--energia)
8. [Rede e DNS](#8--rede-e-dns)
9. [Privacidade](#9--privacidade)
10. [Windows Update e manutenção](#10--windows-update-e-manutenção)
11. [Aplicativos removidos](#11--aplicativos-removidos)
12. [Rotina pós-internet automática](#12--rotina-pós-internet-automática)
13. [Atalhos opcionais na área de trabalho](#13--atalhos-opcionais-na-área-de-trabalho)
14. [Segurança e serviços em segundo plano](#14--segurança-e-serviços-em-segundo-plano)
15. [Limpeza automática](#15--limpeza-automática)
16. [Microsoft Edge otimizado](#16--microsoft-edge-otimizado)
17. [Só no Windows 10](#17--só-no-windows-10)
18. [O que ficou de fora de propósito](#18--o-que-ficou-de-fora-de-propósito)

---

## 1. 💿 Instalação e configuração inicial

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-001 | Instalação sem intervenção | Responde sozinho às telas de idioma, edição, licença e tipo de instalação. | ✅ | ✅ |
| F-002 | Escolha manual do disco | Para na tela de partições: você escolhe o disco, nada é apagado sem você ver. | ✅ | ✅ |
| F-003 | Edição Pro | Usa a chave pública de instalação do Pro; a ativação vem da licença digital do PC. | ✅ | ✅ |
| F-004 | Nome do computador | Pede o nome do PC durante a instalação. | ✅ | ✅ |
| F-191 | Janela do nome em português | Explica que é o nome **deste computador**, não o da pessoa, e mostra as regras (até 15 caracteres, letras, números e hífen). | ✅ | ✅ |
| F-005 | "Não tenho internet" | Permite terminar a configuração sem rede (BypassNRO). | ✅ | ✅ |
| F-006 | Sem tela de Wi-Fi | Pula a etapa de rede sem fio. | ✅ | ✅ |
| F-007 | Privacidade na configuração | Todas as opções da tela de privacidade vêm desligadas. | ✅ | ✅ |
| F-008 | Sem conta online | Esconde as telas de conta Microsoft. | ✅ | ✅ |

## 2. 👤 Conta de usuário

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-010 | Conta local | O nome da conta é digitado na própria tela do Windows; não há conta fixa no XML. | ✅ | ✅ |
| F-011 | Administrador | A conta criada é administradora. | ✅ | ✅ |
| F-012 | Senha opcional | Pode ficar em branco; nenhum script depende do nome ou da senha. | ✅ | ✅ |
| F-013 | Senha sem validade | A senha não expira. | ✅ | ✅ |

## 3. 🌎 Idioma, região e teclado

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-020 | Windows em inglês | Idioma de exibição en-US, igual ao da ISO. (pt-BR é um atalho opcional, F-160.) | ✅ | ✅ |
| F-021 | Formato brasileiro | Data dd/mm/aaaa, vírgula decimal e R$. | ✅ | ✅ |
| F-022 | Teclados US + ABNT2 | Os dois layouts, US primeiro. | ✅ | ✅ |
| F-023 | Região Brasil | Localização geográfica no Brasil. | ✅ | ✅ |
| F-024 | Horário de Brasília | Fuso E. South America Standard Time. | ✅ | ✅ |
| F-025 | Num Lock ligado | Desde a tela de login. | ✅ | ✅ |

## 4. 🎨 Interface e aparência

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-030 | Tema escuro | Sistema e apps no modo escuro, destaque azul. | ✅ | ✅ |
| F-031 | Barra à esquerda | Ícones da barra de tarefas alinhados à esquerda. | ✅ | ➖ |
| F-032 | Sem pesquisa na barra | Remove a caixa de pesquisa. | ✅ | ✅ |
| F-033 | Sem Visão de Tarefas | Remove o botão Task View. | ✅ | ✅ |
| F-034 | Sem widgets | Desliga o painel de widgets (no 10: "Notícias e interesses", W10-F04). | ✅ | 🔁 |
| F-035 | Barra limpa | Só o Explorador e o Edge fixados. | ✅ | ✅ |
| F-036 | Iniciar vazio | Sem atalhos de fábrica (no 10: sem blocos, W10-F02). | ✅ | 🔁 |
| F-037 | "Finalizar tarefa" | Botão direito num app da barra fecha o programa travado. | ✅ | ➖ |
| F-038 | Extensões visíveis | Mostra `.exe`, `.txt` etc. | ✅ | ✅ |
| F-039 | Arquivos ocultos visíveis | Os protegidos do sistema continuam ocultos. | ✅ | ✅ |
| F-040 | Efeitos visuais enxutos | Só sombra nos ícones, miniaturas, seleção translúcida, conteúdo ao arrastar e fontes suaves. | ✅ | ✅ |
| F-041 | Sem sons do sistema | Esquema "Sem sons". | ✅ | ✅ |
| F-042 | Sem ícone do Edge na área de trabalho | Remove o atalho criado pelo Edge. | ✅ | ✅ |
| F-043 | Atalhos ao lado do Ligar | Explorador e Configurações no Menu Iniciar. | ✅ | ➖ |
| F-044 | Papel de parede | Imagem embutida no próprio XML, aplicada a cada conta, sem internet. | ✅ | ✅ |

## 5. 💻 Produtividade e programação

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-050 | Modo de desenvolvedor | Ligado. | ✅ | ✅ |
| F-051 | Caminhos longos | Mais de 260 caracteres (bom para `node_modules`). | ✅ | ✅ |
| F-052 | Scripts PowerShell | Política RemoteSigned. | ✅ | ✅ |
| F-053 | `sudo` do Windows | Ligado, na mesma janela. | ✅ | ➖ |
| F-054 | Menu de contexto clássico | Botão direito sem "Mostrar mais opções" (o 10 já é assim). | ✅ | ➖ |
| F-055 | Explorador em "Este Computador" | Em vez de "Início"/"Acesso rápido". | ✅ | ✅ |
| F-056 | Teclado rápido | Espera mínima para repetir uma tecla segurada. | ✅ | ✅ |
| F-057 | Histórico da área de transferência | Win+V ligado, sem nuvem. | ✅ | ✅ |
| F-058 | Sem itens recentes | Nada de arquivos recentes e pastas frequentes. | ✅ | ✅ |
| F-059 | Iniciar sem dicas | Sem recomendações e avisos de conta. | ✅ | ✅ |
| F-060 | Alt+Tab só com janelas | Abas do navegador ficam de fora. | ✅ | ✅ |
| F-061 | Áreas de trabalho virtuais | Barra e Alt+Tab mostram janelas de todas. | ✅ | ✅ |
| F-062 | Snap sem sugestões | O encaixe funciona, sem layouts e sugestões. | ✅ | ✅ |
| F-063 | Sem "sacudir janela" | Sacudir não minimiza as outras. | ✅ | ✅ |
| F-064 | NTFS sem "último acesso" | Menos gravação no disco a cada leitura. | ✅ | ✅ |
| F-180 | NTFS sem nomes 8.3 | Criar milhares de arquivos (npm, builds) fica mais rápido. | ✅ | ✅ |
| F-181 | Pastas sem detectar tipo | Pastas grandes abrem mais rápido. | ✅ | ✅ |
| F-182 | ssh-agent automático | O Git usa o agente SSH do Windows: `ssh-add` uma vez e pronto. | ✅ | ✅ |
| F-183 | Iniciar sem listas | Sem "Mais usados" e "Adicionados recentemente". | ✅ | 🔁 |
| F-175 | Interface mais limpa | Sem "Recomendado" e "Galeria", menus abrem em 100 ms, tela de bloqueio sem dicas. | ✅ | 🔁 |

## 6. 🎮 Desempenho e latência (jogos)

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-070 | HAGS | Agendamento de GPU por hardware ligado. | ✅ | ✅ |
| F-071 | Modo de Jogo | Ligado. | ✅ | ✅ |
| F-072 | Jogos em janela otimizados | Modelo de apresentação moderno no DirectX 10/11. No 10 o ajuste é gravado, mas o recurso só existe no Windows 11 e não tem efeito. | ✅ | 🔁 |
| F-073 | VRR em janela | Taxa variável também em janela. | ✅ | ✅ |
| F-074 | Sem gravação de jogos | Game DVR desligado. | ✅ | ✅ |
| F-075 | Botão Xbox não abre a Game Bar | — | ✅ | ✅ |
| F-076 | Controle sem overlay | View + Menu não abrem nada. | ✅ | ✅ |
| F-077 | Sem Integridade da Memória | VBS/HVCI e Credential Guard desligados (mais FPS). | ✅ | ✅ |
| F-078 | Mouse 1:1 | Sem "precisão do ponteiro" (aceleração). | ✅ | ✅ |
| F-079 | Sem Teclas de Aderência | Nem com Shift 5 vezes. | ✅ | ✅ |
| F-080 | Sem atalhos de acessibilidade | Shift direito e Num Lock segurados não abrem nada. | ✅ | ✅ |
| F-081 | Apps de inicialização sem espera | Remove o atraso artificial. | ✅ | ✅ |
| F-082 | Sem Inicialização Rápida | Desligar desliga de verdade. | ✅ | ✅ |
| F-083 | Volume não abaixa em chamadas | O som do jogo fica igual. | ✅ | ✅ |
| F-084 | Sem notificações | Sem pop-ups. | ✅ | ✅ |
| F-085 | Edge sem pré-carga | Não fica aberto escondido. | ✅ | ✅ |

## 7. ⚡ Energia

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-090 | Desempenho Máximo | Plano Ultimate Performance criado e ativo. | ✅ | ✅ |
| F-091 | Sem hibernação | Apaga o `hiberfil.sys`. | ✅ | ✅ |
| F-092 | Nunca suspende | Monitor apaga após 10 min. | ✅ | ✅ |
| F-093 | Botões de energia | Ligar desliga; Suspender não faz nada. | ✅ | ✅ |
| F-094 | Menu de energia enxuto | Sem "Suspender" e "Bloquear". | ✅ | ✅ |
| F-095 | USB sem suspensão seletiva | Mouse e teclado sempre prontos. | ✅ | ✅ |
| F-096 | USB 3 sem economia de link | — | ✅ | ✅ |
| F-097 | PCIe sem economia de link | Placa de vídeo, SSD e rede sem "acordar". | ✅ | ✅ |
| F-098 | USB/HID sempre ligados | Windows não desliga dispositivos para economizar. | ✅ | ✅ |

## 8. 🌐 Rede e DNS

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-100 | DNS do Google | IPv4 e IPv6 em todas as placas físicas. | ✅ | ✅ |
| F-101 | DNS criptografado (DoH) | DNS over HTTPS obrigatório (o 10 usa DNS comum, W10-F07). | ✅ | ➖ |
| F-102 | Placa de rede sem economia | EEE, Green Ethernet e afins desligados. | ✅ | ✅ |
| F-103 | Sem moderação de interrupção | Menos latência por pacote. | ✅ | ✅ |
| F-104 | Sem Flow Control | — | ✅ | ✅ |
| F-105 | Windows Update sem P2P | Não usa sua internet para atualizar outros PCs. | ✅ | ✅ |

## 9. 🔒 Privacidade

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-110 | Telemetria mínima | Só o obrigatório da edição Pro. | ✅ | ✅ |
| F-112 | Fala | Sem atualização automática do modelo de fala. | ✅ | ✅ |
| F-113 | Compatibilidade de apps | Sem telemetria e inventário. | ✅ | ✅ |
| F-114 | Explorador | Sem itens recentes da nuvem. | ✅ | ✅ |
| F-115 | Localizar Meu Dispositivo | Desligado. | ✅ | ✅ |
| F-116 | Pesquisa | Sem nuvem, localização, destaques e Cortana. | ✅ | ✅ |
| F-117 | Relatório de Erros | Desligado. | ✅ | ✅ |
| F-118 | Sincronização | Desligada. | ✅ | ✅ |
| F-119 | Widgets | Desligados (inclusive na tela de bloqueio). | ✅ | 🔁 |
| F-120 | Documentos recentes | Sem histórico. | ✅ | ✅ |
| F-121 | ID de anúncio | Desligado. | ✅ | ✅ |
| F-122 | Atividades | Sem linha do tempo nem envio. | ✅ | ✅ |
| F-123 | Área de transferência na nuvem | Desligada (o Win+V local continua). | ✅ | ✅ |
| F-124 | Sem Bing no Iniciar | A pesquisa não vai para a web. | ✅ | ✅ |
| F-125 | Sem apps sugeridos | Nada instalado "de presente". | ✅ | ✅ |
| F-126 | Edge sem boas-vindas | Sem assistente de primeira execução. | ✅ | ✅ |
| F-127 | Sem software do firmware | Bloqueia programas instalados pela BIOS (WPBT). | ✅ | ✅ |
| F-170 | Menos telemetria | Sem CEIP, feedback, nome do PC na telemetria; .NET e PowerShell sem telemetria. | ✅ | ✅ |
| F-171 | Sem coleta de escrita e voz | Efeito colateral: o ditado Win+H para de funcionar. | ✅ | ✅ |
| F-172 | IA travada | Recall, Click to Do, IA do Paint e do Bloco de Notas bloqueados. | ✅ | ➖ |
| F-173 | Sem sugestões e telas de oferta | Sem a tela "Vamos terminar de configurar seu PC", sem sugestões de terceiros e experiências personalizadas; Office sem telemetria opcional. (A parte do Edge está na seção 16.) | ✅ | ✅ |

## 10. 🔄 Windows Update e manutenção

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-130 | Atualizações automáticas | Comportamento padrão mantido (segurança em dia). | ✅ | ✅ |
| F-131 | Sem reinício com você usando | Horário ativo automático. | ✅ | ✅ |
| F-132 | Sem BitLocker automático | O disco não é criptografado sozinho. | ✅ | ✅ |
| F-133 | Restauração do Sistema desligada | Não reserva espaço em disco. | ✅ | ✅ |
| F-177 | Atualizações e diagnóstico | Update também atualiza .NET e Visual C++; tela azul com detalhes e minidump. | ✅ | ✅ |
| F-184 | Sem políticas inúteis | Ficam de fora políticas que só funcionam nas edições Enterprise/Education e não fariam nada no Pro. | ✅ | ✅ |

## 11. 🧺 Aplicativos removidos

| ID | Grupo | Aplicativos | 11 | 10 |
|---|---|---|:-:|:-:|
| F-140 | Microsoft / produtividade | Copilot, Recall, Office Hub, Outlook (novo), Correio e Calendário, To Do, Teams, Skype, Pessoas, Power Automate, OneDrive. | ✅ | ✅ |
| F-141 | Mídia | Clipchamp, Filmes e TV, Paciência, Notícias, Clima, Mapas. | ✅ | ✅ |
| F-142 | Xbox | Apps Xbox e Game Assist. | ✅ | ✅ |
| F-143 | Sistema e suporte | Microsoft Store, Cortana, Dev Home, Family, Hub de Comentários, Obter Ajuda, Introdução, Carteira, Vincular ao Celular, Realidade Misturada, Visualizador 3D, Paint 3D. | ✅ | ✅ |
| F-144 | Componentes antigos | Assistência Rápida, Gravador de Passos, WordPad, Painel de Matemática, PowerShell ISE, Media Player clássico, escrita à mão, PowerShell 2.0. | ✅ | ✅ |

## 12. 📦 Rotina pós-internet automática

Ao ligar o cabo de rede depois da instalação, um painel **"Configurando seu PC"** abre sozinho e instala o essencial:

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-150 | Execução resiliente | Tarefa agendada, elevada, sem limite de tempo. | ✅ | ✅ |
| F-151 | Espera a internet | Testa a conexão a cada 10 s. | ✅ | ✅ |
| F-152 | Painel de progresso | Barra geral, % de cada download, cronômetro, resumo e **[R] Reiniciar**. | ✅ | ✅ |
| F-153 | Visual C++ e DirectX | 10 pacotes do Visual C++ (2008 a 2022, x86 e x64) e o DirectX legado. | ✅ | ✅ |
| F-154 | Office básico | Word, Excel e PowerPoint em pt-BR, pelo instalador oficial. | ✅ | ✅ |
| F-155 | Assinatura conferida | Só roda instalador assinado pela Microsoft. | ✅ | ✅ |
| F-156 | Novas tentativas | Até 3 vezes, nos logons seguintes. | ✅ | ✅ |
| F-157 | Limites de tempo | O Office tem até 2 h 30. | ✅ | ✅ |
| F-158 | Autolimpeza | No fim apaga downloads, atalho e a própria tarefa. | ✅ | ✅ |
| F-159 | Log | `C:\ProgramData\PosFormatacao\PosInternet.log`. | ✅ | ✅ |
| W10-F13 | Painel não congela | Clique na janela não pausa o painel no console do Windows 10. | ➖ | ✅ |

## 13. 📌 Atalhos opcionais na área de trabalho

| ID | Atalho | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-160 | 🇧🇷 Instalar Português (Brasil) | Instala o idioma sem trocar a exibição; explica como trocar; some depois. | ✅ | ✅ |
| F-161 | 🐧 Instalar WSL + Ubuntu | 1º clique liga os recursos e reinicia; 2º instala o WSL2 + Ubuntu. | ✅ | ✅ |
| F-162 | Contorno do limite do GitHub | Se o download der erro 403, tenta pelo caminho da Microsoft. | ✅ | ✅ |
| F-163 | Virtualização só quando precisar | Hipervisor desligado até instalar o WSL. | ✅ | ✅ |
| — | 🔑 Ativar o Windows + Office | Roda o script de ativação de terceiros (get.activated.win), **só com confirmação S/N**. Veja o [aviso no README](README.md#avisos-importantes). | ✅ | ✅ |
| F-192 | Aviso do Office | O atalho de ativação avisa se o Office ainda não terminou de instalar. | ✅ | ✅ |

## 14. 🔐 Segurança e serviços em segundo plano

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-174 | Menos coisa em segundo plano | Serviços DiagTrack, dmwappushservice, MapsBroker e TrkWks e tarefas de telemetria desligados. | ✅ | ✅ |
| F-176 | Segurança sem custo de desempenho | Drivers vulneráveis bloqueados, Assistência Remota e LLMNR desligados, Defender em prioridade baixa e contra apps indesejados, 2 regras ASR (no 11 também o LSA protegido). | ✅ | 🔁 |

## 15. 🧹 Limpeza automática

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-190 | Limpeza diária às 14:00 | Apaga temporários antigos do Windows e de cada conta, downloads velhos do Windows Update, dumps de erro e logs antigos. **Não mexe** em Prefetch, cache de shaders, Lixeira, Downloads nem cache de navegador. Log em `C:\ProgramData\LimpezaTemp\Limpeza.log`. | ✅ | ✅ |

## 16. 🌐 Microsoft Edge otimizado

O objetivo é que ninguém precise instalar outro navegador.

| ID | Funcionalidade | O que faz | 11 | 10 |
|---|---|---|:-:|:-:|
| F-200 | Edge sem IA | Sem Copilot, barra lateral, escrita com IA, temas e histórico com IA; o modelo de IA local não é baixado. | ✅ | ✅ |
| F-201 | Google como buscador | Barra de endereço pesquisa no Google. | ✅ | ✅ |
| F-193 | Sugestões de pesquisa | O Edge sugere pesquisas enquanto você digita (vem ligado, mas dá para desligar nas configurações). | ✅ | ✅ |
| F-202 | Edge leve e limpo | Não abre com o Windows nem fica escondido; abas dormem após 5 min; sem compras, jogos, Rewards, propagandas e notícias. | ✅ | ✅ |
| F-203 | Sem login de conta | As configurações valem sempre; favoritos vão por exportar/importar. | ✅ | ✅ |
| F-204 | Privacidade | Diagnóstico desligado, "Não rastrear", prevenção de rastreamento Equilibrada. | ✅ | ✅ |
| F-205 | Extensões automáticas | **uBlock Origin Lite** (bloqueia anúncios e rastreadores) e **Fluent New Tab** (nova guia limpa), direto da loja do Edge. | ✅ | ✅ |

## 17. 🪟 Só no Windows 10

| ID | Funcionalidade | O que faz |
|---|---|---|
| W10-F02 | Iniciar sem blocos | Menu Iniciar sem os blocos dinâmicos de fábrica. |
| W10-F04 | Barra sem "Notícias e interesses" e "Reunir agora" | — |
| W10-F05 | Barra sem Cortana e Pessoas | — |
| W10-F06 | Update preso no 22H2 | O Windows Update não tenta "atualizar" para o Windows 11. |
| W10-F09 | Apps do 10 removidos | Também tira Paint 3D, Visualizador 3D, Skype, Portal de Realidade Mista e OneNote. |

## 18. 🚫 O que ficou de fora de propósito

Ajustes que **não** entram de propósito: os populares em "packs de otimização" sem ganho comprovado ou com risco, e opções que foram avaliadas e não escolhidas:

| Item | Por quê |
|---|---|
| HPET, C-states, MMCSS, `SystemResponsiveness=0` | Sem ganho medível nos Windows atuais; alguns pioram a latência. |
| Nagle, `TcpAckFrequency`, autotuning do TCP, "reservar 20% de banda" | Placebo: jogos usam UDP. |
| Desligar mitigações de Spectre, MPO, filas de mouse/teclado | Risco de segurança ou instabilidade. |
| Windows Update "avisar antes de baixar" | Deixaria correções de segurança paradas. |
| Windows Update com banda limitada | Avaliado e não escolhido. |
| Desligar o Mecanismo de Compatibilidade e o SwitchBack | Quebra jogos antigos. |
| Desinstalar o Edge | Causa falhas no Windows Update. |
| Bloquear apps em segundo plano | Quebra notificações e sincronização. |
| Bloquear apps de dispositivo (PreventDeviceApps) | Impediria os programas auxiliares de drivers (áudio, chipset). |
| Drivers pelo XML e programas via winget | Avaliados e não escolhidos: driver de vídeo e chipset são passos manuais, do site do fabricante. |
