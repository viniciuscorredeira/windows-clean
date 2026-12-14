# 🪟 Funcionalidades: `autounattend-oficial.xml`

Windows 11 Pro instalado e configurado sem intervenção, para um PC de **programação + jogos**: baixa latência ⚡, pouco rodando em segundo plano 🧹 e privacidade 🔒.

> O XML oficial tem **tudo** da base gerada pelo build (`4-gerador\base\base-gerada.xml`) **mais** o atalho de ativação ⭐. Os IDs (F-xxx) são os da [Especificacao-Funcional.md](Especificacao-Funcional.md).

**Legenda de validação:** 🧪 testado em VM (automático ou por inspeção) · 🧩 testado por simulação · 📄 conferido só no arquivo · ⚠️ não validado

---

## ⭐ Exclusivo desta versão

| | Funcionalidade | Descrição | Validação |
|---|---|---|---|
| 🔑 | **Atalho "Ativar o Windows + Office"** | Atalho na área de trabalho pública (todas as contas). Ao clicar, avisa que vai baixar e executar `https://get.activated.win` (Microsoft Activation Scripts, ativador não oficial) e só continua se você responder **S**. O script fica em `C:\ProgramData\PosFormatacao\AtivarWindowsOffice.ps1` e não é apagado pela limpeza da rotina pós-internet. | ⚠️ |

---

## 💿 Instalação e configuração inicial

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🤖 | F-001 | Instalação sem intervenção | Responde sozinho às telas de idioma, edição, licença e tipo de instalação. | 🧪 |
| 💽 | F-002 | Escolha manual do disco | Para na tela de partições, para não apagar outro disco por engano. | 🧪 |
| 🏷️ | F-003 | Windows 11 Pro | Chave genérica de instalação; a ativação oficial vem da licença digital do PC. | 🧪 |
| 🖥️ | F-004 | Nome do PC na instalação | Pede o nome do computador durante a instalação. | 🧪 |
| 📵 | F-005 | "Não tenho internet" | Libera a configuração inicial sem conexão (BypassNRO). | 📄 |
| 📶 | F-006 | Sem tela de Wi-Fi | Pula a etapa de rede sem fio. | 📄 |
| 🙈 | F-007 | Privacidade na configuração | Todas as opções de "Express settings" vêm desligadas. | 📄 |
| 🚫 | F-008 | Sem conta Microsoft | Esconde as telas de conta online. | 🧪 |

## 👤 Conta de usuário

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| ✍️ | F-010 | Conta criada na hora | A tela "Who's going to use this device?" pede o nome da conta; nada fixo no XML. | 🧪 |
| 🛡️ | F-011 | Administrador | A conta criada fica no grupo Administradores. | 🧪 |
| 🔓 | F-012 | Senha opcional | Pode ficar em branco; nenhum script depende de nome ou senha. | 🧪 |
| ♾️ | F-013 | Senha sem expiração | Desliga a expiração de senha das contas locais. | 📄 |

## 🌎 Idioma, região e teclado

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🇺🇸 | F-020 | Windows em inglês | Idioma de exibição en-US, igual ao da mídia. | 🧪 |
| 🇧🇷 | F-021 | Formato brasileiro | Data dd/mm/aaaa, vírgula decimal e R$. | 🧪 |
| ⌨️ | F-022 | Teclados US + ABNT2 | US primeiro, Português (Brasil ABNT2) em segundo. | 🧪 |
| 📍 | F-023 | Localização Brasil | Região geográfica definida como Brasil. | 🧪 |
| 🕒 | F-024 | Fuso de Brasília | E. South America Standard Time. | 🧪 |
| 🔢 | F-025 | Num Lock ligado | Desde a tela de login; Caps Lock e Scroll Lock desligados. | 🧪 |

## 🎨 Interface e aparência

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🌙 | F-030 | Tema escuro | Sistema e apps escuros, destaque azul #0078D4. | 🧪 |
| ⬅️ | F-031 | Barra à esquerda | Ícones da barra de tarefas alinhados à esquerda. | 🧪 |
| 🔍 | F-032 | Sem caixa de pesquisa | Remove a pesquisa da barra. | 🧪 |
| 🗂️ | F-033 | Sem Visão de Tarefas | Remove o botão Task View. | 🧪 |
| 📰 | F-034 | Sem widgets | Desliga o painel de widgets, inclusive na tela de bloqueio. | 🧪 |
| 📌 | F-035 | Barra enxuta | Só o Explorador e o Edge fixados. | 🧩 |
| 🧼 | F-036 | Menu Iniciar vazio | Sem atalhos de fábrica. | 🧪 |
| ❌ | F-037 | "Finalizar tarefa" | Botão direito em um app da barra permite encerrá-lo. | 🧪 |
| 📄 | F-038 | Extensões visíveis | Mostra `.exe`, `.txt` etc. | 🧪 |
| 👻 | F-039 | Arquivos ocultos visíveis | Os protegidos do sistema continuam ocultos. | 🧪 |
| ✨ | F-040 | Efeitos visuais enxutos | Só sombra nos ícones, miniaturas, seleção translúcida, arrastar com conteúdo e fontes suavizadas. | 📄 |
| 🔇 | F-041 | Sem sons do sistema | Esquema "Sem sons". | 📄 |
| 🧹 | F-042 | Sem ícone do Edge | Remove o atalho do Edge da área de trabalho. | 🧪 |
| ⏻ | F-043 | Atalhos no Iniciar | Botões Explorador e Configurações ao lado do botão Ligar. | 🧪 |
| 🏝️ | F-044 | Papel de parede Kame House | Imagem embutida no XML, aplicada a cada conta no primeiro logon. Não precisa de internet. || 🧪 |

## 👨‍💻 Produtividade e desenvolvimento

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🛠️ | F-050 | Modo de desenvolvedor | Libera sideload e recursos de desenvolvedor. | 🧪 |
| 📏 | F-051 | Caminhos longos | Mais de 260 caracteres (bom para `node_modules`). | 🧪 |
| 📜 | F-052 | Scripts PowerShell | Política RemoteSigned. | 🧪 |
| 🔐 | F-053 | `sudo` do Windows | Na mesma janela (inline). | 🧪 |
| 🖱️ | F-054 | Menu de contexto clássico | Sem "Mostrar mais opções". | 🧪 |
| 💻 | F-055 | Explorador em "Este Computador" | Em vez de "Início". | 🧪 |
| ⏩ | F-056 | Repetição de tecla rápida | Espera mínima (~0,25 s) antes de repetir. | 🧪 |
| 📋 | F-057 | Histórico do Win+V | Ligado, sem sincronizar com a nuvem. | 🧪 |
| 🕵️ | F-058 | Sem itens recentes | Nem no Explorador nem no Iniciar. | 🧪 |
| 💡 | F-059 | Iniciar sem dicas | Sem recomendações e sem avisos da conta. | 🧪 |
| 🪟 | F-060 | Alt+Tab só com janelas | Abas do navegador ficam de fora. | 🧪 |
| 🖼️ | F-061 | Áreas de trabalho integradas | Barra e Alt+Tab mostram janelas de todas as áreas. | 🧪 |
| 🧲 | F-062 | Snap sem sugestões | O encaixe funciona, sem layouts sugeridos. | 🧪 |
| 🫨 | F-063 | Sem "sacudir janela" | Sacudir não minimiza as outras. | 🧪 |
| 💾 | F-064 | NTFS sem último acesso | O disco não grava a data a cada leitura. | 🧪 |

## 🎮 Desempenho e latência (jogos)

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🚀 | F-070 | HAGS | Agendamento de GPU por hardware ligado. | 🧪 |
| 🎮 | F-071 | Modo de Jogo | Ligado. | 🧪 |
| 🖥️ | F-072 | Jogos em janela otimizados | Modelo de apresentação moderno em DX10/11. | 🧪 |
| 📈 | F-073 | VRR em janela | Taxa de atualização variável também em janela. | 🧪 |
| ⏺️ | F-074 | Sem gravação (Game DVR) | Por política e por usuário. | 🧪 |
| 🎛️ | F-075 | Game Bar fora do controle | O botão Xbox não abre a Game Bar. | 🧪 |
| 🕹️ | F-076 | View + Menu sem overlay | Os dois botões juntos não abrem nada. | 🧪 |
| 🧠 | F-077 | VBS desligada | Integridade da Memória e Credential Guard off. | 🧪 |
| 🎯 | F-078 | Mouse 1:1 | Precisão do ponteiro (aceleração) desligada. | 🧪 |
| ⇧ | F-079 | Sem Teclas de Aderência | Shift 5 vezes não faz nada. | 🧪 |
| ♿ | F-080 | Sem atalhos de acessibilidade | Shift direito 8 s e Num Lock 5 s não abrem janela no jogo. | 🧪 |
| ⏱️ | F-081 | Inicialização sem atraso | Apps de inicialização abrem na hora. | 🧪 |
| 🔌 | F-082 | Sem Inicialização Rápida | Desligar desliga de verdade. | 🧪 |
| 🔊 | F-083 | Volume não abaixa em chamadas | O som do jogo fica como está. | 🧪 |
| 🔕 | F-084 | Notificações desligadas | Sem pop-ups. | 🧪 |
| 🌐 | F-085 | Edge sem pré-carga | Não fica aberto em segundo plano. | 🧪 |

## 🔋 Energia

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🏎️ | F-090 | Desempenho Máximo | Plano Ultimate Performance criado e ativado. | 🧪 |
| 🛌 | F-091 | Sem hibernação | Apaga o `hiberfil.sys`. | 🧪 |
| ☀️ | F-092 | Nunca suspende | Monitor apaga em 10 min. | 🧪 |
| 🔘 | F-093 | Botões de energia | Botão de energia desliga; botão de suspensão não faz nada. | 📄 |
| 📴 | F-094 | Menu de energia enxuto | Sem Suspender e sem Bloquear. | 🧪 |
| 🔌 | F-095 | USB sem suspensão seletiva | Mouse e teclado não "dormem". | 🧪 |
| ⚡ | F-096 | USB 3 sem LPM | Sem economia de link. | 🧪 |
| 🧷 | F-097 | PCIe sem ASPM | GPU, SSD e rede sem economia de link. | 🧪 |
| 🖲️ | F-098 | USB/HID sempre ligados | O Windows não desliga esses dispositivos para economizar. | 🧪 |

## 🌐 Rede e DNS

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🧭 | F-100 | DNS do Google | 8.8.8.8 / 8.8.4.4 e IPv6 em todas as placas físicas. | 🧪 |
| 🔒 | F-101 | DNS criptografado (DoH) | Sem voltar para DNS comum. | 🧪 |
| 🌿 | F-102 | Placa sem economia | EEE, Green Ethernet e afins desligados. | 🧩 |
| 📡 | F-103 | Sem moderação de interrupção | A placa avisa a CPU a cada pacote. | 🧩 |
| 🚦 | F-104 | Sem Flow Control | A placa não pausa o envio. | 🧩 |
| 🔄 | F-105 | Windows Update sem P2P | Não troca atualizações com outros PCs. | 🧪 |

## 🔒 Privacidade e políticas de grupo

| | ID | Política | Efeito | Validação |
|---|---|---|---|---|
| 📊 | F-110 | Telemetria | Só o obrigatório (mínimo da edição Pro). | 🧪 |
| ☁️ | F-111 | ~~Conteúdo da nuvem~~ | Removida na revisão 6 (não funcionava no Pro); as dicas continuam desligadas por outro caminho. | ➖ |
| 🗣️ | F-112 | Fala | Sem atualização automática do modelo. | 🧪 |
| 🧾 | F-113 | Compatibilidade de apps | Sem telemetria, inventário e assistente. | 🧪 |
| 📁 | F-114 | Explorador | Sem itens recentes da nuvem. | 🧪 |
| 📍 | F-115 | Localizar Meu Dispositivo | Desligado. | 🧪 |
| 🔎 | F-116 | Pesquisa | Sem nuvem, localização, destaques e Cortana. | 🧪 |
| 🐞 | F-117 | Relatório de Erros | Desligado, inclusive o log. | 🧪 |
| 🔁 | F-118 | Sincronização | Desligada e travada. | 🧪 |
| 📰 | F-119 | Widgets | Desligados no painel e na tela de bloqueio. | 🧪 |
| 🗃️ | F-120 | Documentos recentes | Sem histórico. | 🧪 |
| 🎯 | F-121 | ID de anúncio | Desligado. | 🧪 |
| 🕰️ | F-122 | Atividades | Sem feed, publicação ou envio. | 🧪 |
| 📋 | F-123 | Área de transferência na nuvem | Desligada (o Win+V local continua). | 🧪 |
| 🅱️ | F-124 | Sem Bing no Iniciar | A pesquisa não busca na web. | 🧪 |
| 🛍️ | F-125 | Sem apps sugeridos | Nada de "apps recomendados" instalados sozinhos. | 📄 |
| 👋 | F-126 | Edge sem boas-vindas | Sem assistente na primeira execução. | 🧪 |
| 🧱 | F-127 | WPBT bloqueada | O fabricante não instala programas pela BIOS. | 🧪 |

## 🔄 Windows Update e manutenção

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| ⬇️ | F-130 | Atualizações automáticas | Baixam e instalam sozinhas. | 🧪 |
| 🙅 | F-131 | Sem reinício com usuário | Não reinicia enquanto alguém usa o PC. | 🧪 |
| 🔐 | F-132 | Sem BitLocker automático | A criptografia do disco não liga sozinha. | 🧪 |
| ⏪ | F-133 | Sem Restauração do Sistema | Não reserva espaço para pontos de restauração. | 🧪 |

## 🗑️ Apps e componentes removidos

| | ID | Categoria | Itens | Validação |
|---|---|---|---|---|
| 🏢 | F-140 | Microsoft | Copilot, Recall, Office Hub, Outlook novo, Correio e Calendário, To Do, Teams, Skype, Pessoas, Power Automate, OneDrive. | 🧪 |
| 🎬 | F-141 | Mídia | Clipchamp, Filmes e TV, Paciência, Notícias, Clima, Mapas. | 🧪 |
| ❎ | F-142 | Xbox | Apps Xbox e Game Assist. | 🧪 |
| ⚙️ | F-143 | Sistema | Store, Cortana, Bing, Dev Home, Family, Hub de Comentários, Obter Ajuda, Introdução, Carteira, Vincular ao Celular, Realidade Misturada, 3D. | 🧪 |
| 🦕 | F-144 | Componentes antigos | Quick Assist, Gravador de Passos, WordPad, Math Input, PowerShell ISE, Media Player clássico, escrita à mão, PowerShell 2.0. | 🧪 |

✅ **Mantidos de propósito:** Windows Hello, Recursos de Mídia, OpenSSH, Ferramenta de Captura, Terminal, Bloco de Notas, Calculadora, Fotos, Paint, Media Player novo, PowerShell 5.1 e Edge.

## 📦 Rotina pós-internet (automática)

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🥷 | F-150 | Roda escondida | Tarefa agendada, elevada e sem limite de tempo. | 🧪 |
| 📶 | F-151 | Espera a internet | Testa a conexão a cada 10 s. | 🧪 |
| 📊 | F-152 | Painel "Configurando seu PC" | Barra geral, % de cada download, cronômetro e **[R] Reiniciar** no fim. | 🧪 |
| 🧰 | F-153 | Visual C++ + DirectX | VC++ 2008 a 2022 (x86 e x64) e DirectX legado. | 🧪 |
| 📝 | F-154 | Office básico | Microsoft 365 Apps em pt-BR, x64, pelo instalador oficial. | 🧪 |
| ✒️ | F-155 | Assinatura conferida | Só roda instalador assinado pela Microsoft. | 🧩 |
| 🔁 | F-156 | Novas tentativas | Até 3 vezes, uma por logon. | 🧩 |
| ⏳ | F-157 | Limites de tempo | Office: 2 h + 30 min do Click-to-Run. | 🧩 |
| 🧽 | F-158 | Autolimpeza | Apaga downloads, atalho do painel e a tarefa. | 🧪 |
| 📒 | F-159 | Log completo | `C:\ProgramData\PosFormatacao\PosInternet.log`. | 🧪 |

## 🧩 Atalhos opcionais na área de trabalho

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🇧🇷 | F-160 | "Instalar Português (Brasil)" | Instala o pacote de idioma sem trocar a exibição e mantém os teclados. | 🧪 |
| 🐧 | F-161 | "Instalar WSL + Ubuntu" | 1º clique liga os recursos e reinicia; 2º clique instala o WSL2 + Ubuntu. | 🧪 |
| 🐙 | F-162 | Contorno do GitHub | Se der erro 403, tenta pela Microsoft ou pede para esperar 1 h. | 🧩 |
| 💤 | F-163 | Virtualização só quando usar | O hipervisor fica desligado até instalar o WSL. | 🧪 |

## 🚀 Pacote A: otimizações extras (revisão 5, 10/12/2026)

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 📉 | F-170 | Menos telemetria | Sem CEIP, sem pedidos de feedback, sem nome do PC nos dados, logs de diagnóstico limitados, .NET e PowerShell sem telemetria. || 🧪 |
| ⌨️ | F-171 | Sem coleta de escrita e voz | Não envia o que você digita ou escreve; apps não ativam por voz. ⚠️ O ditado (Win+H) para de funcionar. || 🧪 |
| 🤖 | F-172 | IA travada | Recall e Click to Do bloqueados; Paint e Bloco de Notas sem botões de IA. || 🧪 |
| 🌐 | F-173 | Edge e Office mais limpos | Edge sem barra lateral, Compras, Rewards, anúncios e segundo plano; Office sem telemetria opcional; sem a tela "Vamos terminar de configurar seu PC". || 🧪 |
| ⚙️ | F-174 | Menos coisa escondida | 4 serviços e ~9 tarefas agendadas de telemetria desligados; OneNote e OneSync removidos. || 🧪 |
| 🧹 | F-175 | Interface mais limpa | Iniciar sem "Recomendado", Explorador sem "Galeria" e sem anúncios, submenus 4× mais rápidos. || 🧪 |
| 🛡️ | F-176 | Segurança sem perder desempenho | Defender em prioridade baixa + bloqueio de apps indesejados, 2 regras contra drivers maliciosos, LSA protegido, sem Assistência Remota e sem LLMNR. ⚠️ Programa antigo de RGB/ventoinha pode ser bloqueado. || 🧪 |
| 🔄 | F-177 | Atualizações e diagnóstico | Windows Update também atualiza .NET e Visual C++; tela azul mostra o código do erro e salva minidump. || 🧪 |

## 🅱️ Revisão 6: escolhas do pacote B (10/12/2026)

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 📁 | F-180 | Sem nomes curtos 8.3 | Criar milhares de arquivos (npm, builds) fica mais rápido. || 🧪 |
| 📂 | F-181 | Explorador mais rápido | Não adivinha o tipo de pasta; pastas grandes abrem mais rápido. Música e fotos perdem colunas especiais. || 🧪 |
| 🔑 | F-182 | ssh-agent automático | Git com chave SSH: `ssh-add` uma vez e não pede mais a senha. || 🧪 |
| 🪟 | F-183 | Iniciar sem listas | Sem "Mais usados" e "Adicionados recentemente". || 🧪 |
| 🧹 | F-184 | Limpeza | Tiradas 2 políticas que não funcionavam no Windows Pro. || 🧪 |

## 🧹 Revisão 7: limpeza automática (10/12/2026)

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🕑 | F-190 | Limpeza diária às 14:00 | Apaga arquivos com mais de 1 dia do Temp do Windows e de cada conta, com mais de 7 dias da pasta de downloads do Windows Update (`SoftwareDistribution\Download`, pulada se houver atualização esperando reiniciar); com mais de 7 dias dos relatórios de travamento (CrashDumps, WER) e do cache INetCache; com mais de 30 dias dos dumps do kernel (LiveKernelReports) e dos logs CBS; e o cache de atualizações. Se o PC estava desligado às 14h, roda quando ligar. Não mexe em Prefetch, cache de shaders dos jogos, Lixeira, Downloads nem documentos. Log em `C:\ProgramData\LimpezaTemp\Limpeza.log`. | 🧪 |

## 🛠️ Revisão 8: correções pedidas (10/12/2026)

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🏷️ | F-191 | Nome do computador em português | A janela que pede o nome do PC está em português e explica que é o nome do computador, não o seu (a sua conta vem na etapa seguinte). | 🧪 |
| ⚠️ | F-192 | Aviso do Office no atalho Ativar | Se o Office ainda não terminou de instalar, o atalho avisa para esperar o painel antes de ativar o Office. | 🧪 |
| 🔎 | F-193 | Sugestões de pesquisa no Edge | O Edge volta a sugerir pesquisas enquanto você digita; dá para desligar nas configurações dele. | 🧪 |

## 🌐 Revisão 9: Edge otimizado (10/12/2026)

| | ID | Funcionalidade | Descrição | Validação |
|---|---|---|---|---|
| 🤖 | F-200 | Edge sem IA | Sem Copilot, barra lateral, escrita com IA e modelo de IA baixado no PC. | 🧪 |
| 🔎 | F-201 | Google como buscador | A barra de endereço pesquisa no Google, com as sugestões do Google. | 🧪 |
| ⚡ | F-202 | Edge leve e limpo | Não fica aberto escondido, abas paradas dormem, sem compras, jogos, propagandas e notícias. | 🧪 |
| 🔒 | F-203 | Sem login de conta | Ninguém conecta conta Microsoft no Edge; favoritos vão por exportar/importar. | 🧪 |
| 🛡️ | F-204 | Privacidade no Edge | Diagnóstico desligado, "Não rastrear" e prevenção de rastreamento Equilibrada. | 🧪 |
| 🧩 | F-205 | Extensões automáticas | uBlock Origin Lite e Fluent New Tab já vêm instaladas (Lite desde a revisão 10, porque o uBlock Origin clássico deixou de instalar). | 📄 |
